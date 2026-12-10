"
Encode a message with OSCMessage, decode it with OSCParser and check we get the arguments back.
"
Class {
	#name : 'OSCRoundTripTest',
	#superclass : 'TestCase',
	#category : 'OSC-Tests',
	#package : 'OSC-Tests'
}

{ #category : 'helpers' }
OSCRoundTripTest >> assertRoundTrip: anArray [
	| decoded |
	decoded := OSCParser parse: (OSCMessage for: anArray) bytes readStream.
	self assert: decoded size equals: 1.
	self assert: decoded first equals: anArray
]

{ #category : 'tests' }
OSCRoundTripTest >> testAddressOnly [
	self assertRoundTrip: { '/sc/run' }
]

{ #category : 'tests' }
OSCRoundTripTest >> testBerkeleyExample3 [
	"Example 3 uses floats exactly representable in 32 bits (example 2 does not)."
	self assertRoundTrip: OSCMessage exampleBerkeley3Message
]

{ #category : 'tests' }
OSCRoundTripTest >> testBlobWithTrailingValue [
	"No encoder for blobs yet: decode hand-written bytes. The int after the blob checks the alignment."
	| decoded |
	decoded := OSCParser parse: #[47 98 0 0 44 98 105 0 0 0 0 3 1 2 3 0 0 0 0 7] readStream.
	self assert: decoded first equals: { '/b' . #[1 2 3] . 7 }
]

{ #category : 'tests' }
OSCRoundTripTest >> testBooleansAndNil [
	| decoded |
	decoded := OSCParser parse: #[47 98 0 0 44 84 70 78 0 0 0 0] readStream.
	self assert: decoded first equals: { '/b' . true . false . nil }
]

{ #category : 'tests' }
OSCRoundTripTest >> testFloats [
	"Values exactly representable in 32 bits."
	self assertRoundTrip: { '/f' . 1.5 . -0.25 . 0.0 . 1024.0 }
]

{ #category : 'tests' }
OSCRoundTripTest >> testIntegers [
	self assertRoundTrip: { '/i' . 0 . 1 . -1 . -1000 . 16r7FFFFFFF }
]

{ #category : 'tests' }
OSCRoundTripTest >> testMixedArguments [
	self assertRoundTrip: { '/mix' . 3 . 'abc' . 0.5 . 'abcd' . -7 }
]

{ #category : 'tests' }
OSCRoundTripTest >> testStringsOfEveryAlignment [
	"Lengths 1 to 9 cover every position of the string relative to a 32-bit boundary."
	1 to: 9 do: [ :n |
		self assertRoundTrip: { '/s' . (String new: n withAll: $a) . 7 } ]
]

{ #category : 'tests' }
OSCRoundTripTest >> testTwoMessagesInOneDatagram [
	| decoded |
	decoded := OSCParser parse: (OSCMessage example1 bytes , OSCMessage example3 bytes) readStream.
	self assert: decoded asArray equals: { { '/example1' . 100 } . { '/example3' . 20 . 30 . 'bla' } }
]
