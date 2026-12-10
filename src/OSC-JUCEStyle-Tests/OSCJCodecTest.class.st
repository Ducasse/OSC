"
Tests for the OSC 1.0 wire encoding and decoding of OSCJMessage and OSCJBundle.
"
Class {
	#name : 'OSCJCodecTest',
	#superclass : 'TestCase',
	#category : 'OSC-JUCEStyle-Tests-Codec',
	#package : 'OSC-JUCEStyle-Tests',
	#tag : 'Codec'
}

{ #category : 'helpers' }
OSCJCodecTest >> roundTrip: aPacket [

	^ OSCJDecoder decode: aPacket asByteArray
]

{ #category : 'tests' }
OSCJCodecTest >> testBundleRoundTrip [

	| bundle copy |
	bundle := OSCJBundle timeTag: (OSCJTimeTag raw: 16r1122334455667788).
	bundle
		addElement: (OSCJMessage address: '/a' arguments: { 1 });
		addElement: ((OSCJBundle timeTag: OSCJTimeTag immediately)
				 addElement: (OSCJMessage address: '/b' arguments: { 'x'. 2.5 });
				 yourself).
	copy := self roundTrip: bundle.
	self assert: copy equals: bundle
]

{ #category : 'tests' }
OSCJCodecTest >> testBundleWireFormat [

	| bundle expected |
	bundle := OSCJBundle new.
	bundle addElement: (OSCJMessage address: '/a').
	expected := '#bundle' asByteArray , #[ 0 ] , #[ 0 0 0 0 0 0 0 1 ] , #[ 0 0 0 8 ] , '/a' asByteArray , #[ 0 0 ] , #[ 44 0 0 0 ].
	self assert: bundle asByteArray equals: expected
]

{ #category : 'tests' }
OSCJCodecTest >> testDecodeMessageWithoutTypeTag [

	| message |
	message := OSCJMessage readFrom: '/ping' asByteArray , #[ 0 0 0 ].
	self assert: message addressPattern asString equals: '/ping'.
	self assert: message isEmpty
]

{ #category : 'tests' }
OSCJCodecTest >> testEmptyMessageWireFormat [

	self assert: (OSCJMessage address: '/a') asByteArray equals: '/a' asByteArray , #[ 0 0 44 0 0 0 ]
]

{ #category : 'tests' }
OSCJCodecTest >> testFloatMessageWireFormat [
	"Example from the OSC 1.0 specification: /oscillator/4/frequency ,f 440.0"

	| expected |
	expected := '/oscillator/4/frequency' asByteArray , #[ 0 44 102 0 0 16r43 16rDC 0 0 ].
	self assert: (OSCJMessage address: '/oscillator/4/frequency' arguments: { 440.0 }) asByteArray equals: expected.
	self assert: (OSCJMessage readFrom: expected) equals: (OSCJMessage address: '/oscillator/4/frequency' arguments: { 440.0 })
]

{ #category : 'tests' }
OSCJCodecTest >> testMalformedPacketsSignalFormatError [

	{ ByteArray new.
	#[ 1 2 3 ].
	#[ 1 2 3 4 ].
	'/a' asByteArray , #[ 0 0 ] , ',i' asByteArray , #[ 0 0 ].
	'/a' asByteArray , #[ 0 0 ] , 'i' asByteArray , #[ 0 0 0 ].
	'/a' asByteArray , #[ 0 0 ] , ',x' asByteArray , #[ 0 0 ].
	'/a' asByteArray , #[ 0 0 ] , ',b' asByteArray , #[ 0 0 ] , #[ 0 0 0 99 ].
	'/a' asByteArray , #[ 0 0 ] , ',b' asByteArray , #[ 0 0 ] , #[ 255 255 255 255 ].
	'/abcd' asByteArray , #[ 1 1 1 ].
	'#bundle' asByteArray , #[ 0 ] , #[ 0 0 0 0 0 0 ].
	'#bundle' asByteArray , #[ 0 ] , #[ 0 0 0 0 0 0 0 1 ] , #[ 0 0 0 100 ] , #[ 1 2 3 4 ] } do: [ :each |
		self should: [ OSCJDecoder decode: each ] raise: OSCJFormatError description: each printString ]
]

{ #category : 'tests' }
OSCJCodecTest >> testMessageRoundTripAllTypes [

	| message copy |
	message := OSCJMessage address: '/all/types'.
	message
		addInt32: -5;
		addInt32: 16r7FFFFFFF;
		addFloat32: 0.5;
		addString: 'hello';
		addString: '';
		addString: 'four';
		addBlob: #[ 1 2 3 4 5 ];
		addBlob: ByteArray new;
		addColour: (OSCJColour red: 10 green: 20 blue: 30 alpha: 40).
	copy := self roundTrip: message.
	self assert: copy equals: message.
	self assert: message asByteArray size \\ 4 equals: 0
]

{ #category : 'tests' }
OSCJCodecTest >> testReadFromChecksPacketKind [

	self should: [ OSCJMessage readFrom: OSCJBundle new asByteArray ] raise: OSCJFormatError.
	self should: [ OSCJBundle readFrom: (OSCJMessage address: '/a') asByteArray ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJCodecTest >> testStringPadding [

	1 to: 9 do: [ :n |
		| message copy |
		message := OSCJMessage address: '/s' arguments: { (String new: n withAll: $x) }.
		self assert: message asByteArray size \\ 4 equals: 0.
		copy := self roundTrip: message.
		self assert: copy equals: message ]
]

{ #category : 'tests' }
OSCJCodecTest >> testUtf8String [

	| message |
	message := OSCJMessage address: '/u' arguments: { (String with: (Character value: 252)) }.
	self assert: (self roundTrip: message) equals: message
]
