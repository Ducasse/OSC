"
OSCParser is a message parser.
Its main method is parse: which returns a collection of messages. 
"
Class {
	#name : 'OSCParser',
	#superclass : 'Object',
	#instVars : [
		'byteStream',
		'message',
		'types'
	],
	#category : 'OSC-Kernel',
	#package : 'OSC',
	#tag : 'Kernel'
}

{ #category : 'parse' }
OSCParser class >> parse: aByteStream [
	| messageArrays messageArray |		
	messageArrays := OrderedCollection new.	
	[aByteStream atEnd] whileFalse: [
		messageArray := (self new initializeFor: aByteStream) parse.
		messageArray ifNotNil: [
			messageArrays add: messageArray asArray 
		]
	].
	^messageArrays
]

{ #category : 'private' }
OSCParser >> ensureAvailable: anInteger [
	"Signal an OSCParseError unless anInteger more bytes can be read."
	(byteStream size - byteStream position) >= anInteger ifFalse: [
		^ OSCParseError signal: 'Truncated OSC packet: expected ' , anInteger asString , ' more byte(s)' ]
]

{ #category : 'initialization' }
OSCParser >> initializeFor: aByteStream [
	byteStream := aByteStream.
	message := OrderedCollection new.
	types := OrderedCollection new.
]

{ #category : 'accessing' }
OSCParser >> parse [
	self 
		parseHeader;
		parseTypes;
		parseValues.
	^message asArray
]

{ #category : 'action' }
OSCParser >> parseBlob [
	"A blob is an int32 size followed by that many bytes, padded to a 32-bit boundary."
	| size |
	self ensureAvailable: 4.
	size := byteStream nextInt32.
	size < 0 ifTrue: [ ^ OSCParseError signal: 'Negative OSC blob size: ' , size asString ].
	self ensureAvailable: size.
	message add: (byteStream next: size).
	self skipPadding
]

{ #category : 'accessing' }
OSCParser >> parseBundle [
	self 
		parseHeader;
		parseTimestamp;
		parseMessage.
	^message asArray
]

{ #category : 'accessing' }
OSCParser >> parseBundleHeader [
	|header|
	header := (byteStream upTo: 0) copyWithout: 0.
	message add: (ZnCharacterEncoder ascii decodeBytes: header).

]

{ #category : 'accessing' }
OSCParser >> parseFloat [
	self ensureAvailable: 4.
	message add: (Float fromIEEE32Bit: (byteStream binary nextNumber: 4))
]

{ #category : 'accessing' }
OSCParser >> parseHeader [
	|header|
	header := (byteStream upTo: $, asInteger) copyWithout: 0.
	message add: (ZnCharacterEncoder ascii decodeBytes: header).

]

{ #category : 'accessing' }
OSCParser >> parseInt32 [
	self ensureAvailable: 4.
	message add: byteStream nextInt32
]

{ #category : 'accessing' }
OSCParser >> parseMessage [
	self 
		parseHeader;
		parseTypes;
		parseValues.
	^message asArray
]

{ #category : 'accessing' }
OSCParser >> parseNextValueTyped: aType [
	aType = 105 "i" ifTrue: [^self parseInt32].
	aType = 102 "f" ifTrue: [^self parseFloat].
	aType = 115 "s" ifTrue: [^self parseString].
	aType = 98  "b" ifTrue: [^self parseBlob].
	aType = 84  "T" ifTrue: [^message add: true].
	aType = 70  "F" ifTrue: [^message add: false].
	aType = 78  "N" ifTrue: [^message add: nil].
	^ OSCParseError signal: 'Unsupported OSC type tag: ' , aType asCharacter asString
]

{ #category : 'parse' }
OSCParser >> parseString [
	message add: (ZnCharacterEncoder ascii decodeBytes: (byteStream upTo: 0)).
	self skipPadding
	
]

{ #category : 'accessing' }
OSCParser >> parseTimestamp [ 
   |byteTimestamp |
	byteTimestamp:= (9 to: 16) collect: [ :i | byteStream contents at: i ].
	"byteTimeStamp should be transformed into a readable date"
	message add: byteTimestamp .
	
	
]

{ #category : 'action' }
OSCParser >> parseTypes [
	"Collect the type tags up to the terminating null, then skip the padding.
	Unknown tags are kept: parseValues reports them."
	| next |
	[ byteStream atEnd ifTrue: [ ^ self ].
	next := byteStream next.
	next = 0 ] whileFalse: [ types add: next ].
	self skipPadding
]

{ #category : 'accessing' }
OSCParser >> parseValues [
	| aTypeStream |
	aTypeStream := ReadStream on: types.
	[aTypeStream atEnd] whileFalse: [self parseNextValueTyped: aTypeStream next]
]

{ #category : 'private' }
OSCParser >> skipPadding [
	"Skip the nulls that bring the stream position up to a 32-bit boundary."
	((4 - (byteStream position \\ 4)) \\ 4) timesRepeat: [
		byteStream atEnd ifFalse: [ byteStream next ] ]
]
