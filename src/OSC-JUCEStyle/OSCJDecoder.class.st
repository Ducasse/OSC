"
Decodes OSC 1.0 wire-format bytes into an OSCJMessage or OSCJBundle.
Signals OSCJFormatError on malformed input (truncated data, missing terminators, bad sizes, unknown argument types, bad addresses). Like JUCE, a message that has no type tag string at all is accepted and read as having no arguments.
Supported argument types: i f s b r. Others (T F N I h d t ...) are rejected, as in JUCE.
Use OSCJDecoder decode: aByteArray.
"
Class {
	#name : 'OSCJDecoder',
	#superclass : 'Object',
	#instVars : [
		'bytes',
		'position',
		'limit'
	],
	#category : 'OSC-JUCEStyle-Codec',
	#package : 'OSC-JUCEStyle',
	#tag : 'Codec'
}

{ #category : 'decoding' }
OSCJDecoder class >> decode: aByteArray [

	^ self new decode: aByteArray
]

{ #category : 'testing' }
OSCJDecoder >> atEnd [
	^ position > limit
]

{ #category : 'decoding' }
OSCJDecoder >> decode: aByteArray [

	aByteArray class == ByteArray ifFalse: [ ^ OSCJFormatError signal: 'OSC data must be a ByteArray' ].
	bytes := aByteArray.
	position := 1.
	limit := aByteArray size.
	limit \\ 4 = 0 ifFalse: [ ^ OSCJFormatError signal: 'OSC packet size must be a multiple of 4' ].
	limit = 0 ifTrue: [ ^ OSCJFormatError signal: 'Empty OSC packet' ].
	^ self readPacket
]

{ #category : 'private' }
OSCJDecoder >> ensureAvailable: aCount [

	aCount < 0 | (limit - position + 1 < aCount) ifTrue: [
		OSCJFormatError signal: 'OSC packet is truncated' ]
]

{ #category : 'reading' }
OSCJDecoder >> readArgumentOfType: aCharacter [

	| word |
	aCharacter = $i ifTrue: [ ^ OSCJArgument int32: self readInt32 ].
	aCharacter = $f ifTrue: [
		word := self readUInt32.
		^ OSCJArgument float32: (Float fromIEEE32Bit: word) ].
	aCharacter = $s ifTrue: [ ^ OSCJArgument string: self readString ].
	aCharacter = $b ifTrue: [ ^ OSCJArgument blob: self readBlobBytes ].
	aCharacter = $r ifTrue: [ ^ OSCJArgument colour: (OSCJColour fromInt32: self readUInt32) ].
	^ OSCJFormatError signal: 'Unsupported OSC argument type: ' , aCharacter printString
]

{ #category : 'reading' }
OSCJDecoder >> readBlobBytes [

	| size result |
	size := self readInt32.
	size < 0 ifTrue: [ ^ OSCJFormatError signal: 'Negative OSC blob size' ].
	self ensureAvailable: size.
	result := bytes copyFrom: position to: position + size - 1.
	position := position + size.
	self skipPadding.
	^ result
]

{ #category : 'reading' }
OSCJDecoder >> readBundle [

	| bundle size |
	self readString = '#bundle' ifFalse: [ ^ OSCJFormatError signal: 'Bad OSC bundle header' ].
	self ensureAvailable: 8.
	bundle := OSCJBundle timeTag: (OSCJTimeTag raw: (bytes copyFrom: position to: position + 7) asInteger).
	position := position + 8.
	[ self atEnd ] whileFalse: [
			size := self readInt32.
			(size > 0 and: [ size \\ 4 = 0 ]) ifFalse: [
				^ OSCJFormatError signal: ('Bad OSC bundle element size: {1}' format: { size printString }) ].
			self ensureAvailable: size.
			bundle addElement: (self class new decode: (bytes copyFrom: position to: position + size - 1)).
			position := position + size ].
	^ bundle
]

{ #category : 'reading' }
OSCJDecoder >> readInt32 [

	| unsigned |
	unsigned := self readUInt32.
	^ unsigned >= 16r80000000
		  ifTrue: [ unsigned - 16r100000000 ]
		  ifFalse: [ unsigned ]
]

{ #category : 'reading' }
OSCJDecoder >> readMessage [

	| message tags |
	message := OSCJMessage address: self readString.
	self atEnd ifTrue: [ ^ message ].
	tags := self readString.
	(tags notEmpty and: [ tags first = $, ]) ifFalse: [
		^ OSCJFormatError signal: 'OSC type tag string must start with a comma' ].
	tags allButFirst do: [ :each |
		message addArgument: (self readArgumentOfType: each) ].
	^ message
]

{ #category : 'reading' }
OSCJDecoder >> readPacket [

	| first |
	first := bytes first.
	first = 35 ifTrue: [ ^ self readBundle ].
	first = 47 ifTrue: [ ^ self readMessage ].
	^ OSCJFormatError signal: 'An OSC packet must start with / or #bundle'
]

{ #category : 'reading' }
OSCJDecoder >> readString [
	"A NUL terminated UTF-8 string padded to a multiple of 4 bytes."

	| end result |
	end := bytes indexOf: 0 startingAt: position ifAbsent: 0.
	(end = 0 or: [ end > limit ]) ifTrue: [
		^ OSCJFormatError signal: 'Unterminated OSC string' ].
	result := [ (bytes copyFrom: position to: end - 1) utf8Decoded ]
		          on: Error
		          do: [ :error | ^ OSCJFormatError signal: 'Invalid UTF-8 in OSC string' ].
	position := end + 1.
	self skipPadding.
	^ result
]

{ #category : 'reading' }
OSCJDecoder >> readUInt32 [

	| result |
	self ensureAvailable: 4.
	result := (bytes copyFrom: position to: position + 3) asInteger.
	position := position + 4.
	^ result
]

{ #category : 'private' }
OSCJDecoder >> skipPadding [

	| padded |
	padded := (position - 1 + 3) // 4 * 4 + 1.
	padded > (limit + 1) ifTrue: [ ^ OSCJFormatError signal: 'OSC packet is truncated' ].
	position := padded
]
