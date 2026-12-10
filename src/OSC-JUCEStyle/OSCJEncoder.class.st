"
Encodes an OSCJMessage or OSCJBundle into the OSC 1.0 wire format (answers a ByteArray).
Strings are UTF-8, NUL terminated and padded to a multiple of 4 bytes; numbers are big-endian; a message always carries a type tag string (',' alone when it has no arguments); a bundle is '#bundle', a time tag and size-prefixed elements.
Use OSCJEncoder encode: aPacket, or aPacket asByteArray.
"
Class {
	#name : 'OSCJEncoder',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'OSC-JUCEStyle-Codec',
	#package : 'OSC-JUCEStyle',
	#tag : 'Codec'
}

{ #category : 'encoding' }
OSCJEncoder class >> encode: aMessageOrBundle [

	^ self new encode: aMessageOrBundle
]

{ #category : 'encoding' }
OSCJEncoder >> encode: aMessageOrBundle [

	stream := ByteArray new writeStream.
	self writePacket: aMessageOrBundle.
	^ stream contents
]

{ #category : 'writing' }
OSCJEncoder >> pad [
	"Pad with zero bytes to the next multiple of 4."

	[ stream position \\ 4 = 0 ] whileFalse: [ stream nextPut: 0 ]
]

{ #category : 'writing' }
OSCJEncoder >> writeArgument: anArgument [

	anArgument isInt32 ifTrue: [ ^ self writeInt32: anArgument int32 ].
	anArgument isFloat32 ifTrue: [ ^ stream nextPutAll: (anArgument float32 asIEEE32BitWord asByteArrayOfSize: 4) ].
	anArgument isString ifTrue: [ ^ self writeString: anArgument string ].
	anArgument isColour ifTrue: [ ^ stream nextPutAll: (anArgument colour asInt32 asByteArrayOfSize: 4) ].
	anArgument isBlob ifFalse: [ ^ self ].
	self writeInt32: anArgument blob size.
	stream nextPutAll: anArgument blob.
	^ self pad
]

{ #category : 'writing' }
OSCJEncoder >> writeBundle: aBundle [

	self writeString: '#bundle'.
	stream nextPutAll: aBundle timeTag asByteArray.
	aBundle do: [ :each |
		| bytes |
		bytes := self class encode: each.
		self writeInt32: bytes size.
		stream nextPutAll: bytes ]
]

{ #category : 'writing' }
OSCJEncoder >> writeInt32: anInteger [

	stream nextPutAll: ((anInteger bitAnd: 16rFFFFFFFF) asByteArrayOfSize: 4)
]

{ #category : 'writing' }
OSCJEncoder >> writeMessage: aMessage [

	self writeString: aMessage addressPattern asString.
	self writeString: (String streamContents: [ :tags |
			 tags nextPut: $,.
			 aMessage do: [ :each | tags nextPut: each type ] ]).
	aMessage do: [ :each | self writeArgument: each ]
]

{ #category : 'writing' }
OSCJEncoder >> writePacket: aMessageOrBundle [

	aMessageOrBundle isBundle
		ifTrue: [ self writeBundle: aMessageOrBundle ]
		ifFalse: [ self writeMessage: aMessageOrBundle ]
]

{ #category : 'writing' }
OSCJEncoder >> writeString: aString [

	stream
		nextPutAll: aString utf8Encoded;
		nextPut: 0.
	self pad
]
