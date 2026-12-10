"
Malformed input must give a clear OSCParseError (or nothing), never a random error or a silent corruption.
"
Class {
	#name : 'OSCParserErrorTest',
	#superclass : 'TestCase',
	#category : 'OSC-Tests',
	#package : 'OSC-Tests'
}

{ #category : 'tests' }
OSCParserErrorTest >> testBlobLargerThanPacket [
	self
		should: [ OSCParser parse: #[47 98 0 0 44 98 0 0 0 0 0 9 1 2] readStream ]
		raise: OSCParseError
]

{ #category : 'tests' }
OSCParserErrorTest >> testEmptyStreamGivesNoMessage [
	self assert: (OSCParser parse: #[] readStream) isEmpty
]

{ #category : 'tests' }
OSCParserErrorTest >> testTruncatedFloat [
	self
		should: [ OSCParser parse: #[47 102 0 0 44 102 0 0 63 128] readStream ]
		raise: OSCParseError
]

{ #category : 'tests' }
OSCParserErrorTest >> testTruncatedInt32 [
	self
		should: [ OSCParser parse: #[47 97 0 0 44 105 0 0 0 1] readStream ]
		raise: OSCParseError
]

{ #category : 'tests' }
OSCParserErrorTest >> testUnknownTypeTag [
	"'x' (120) is not an OSC 1.0 type tag"
	self
		should: [ OSCParser parse: #[47 97 0 0 44 120 0 0] readStream ]
		raise: OSCParseError
]
