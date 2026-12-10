"
Tests for OSCJArgument, OSCJColour, OSCJTimeTag, OSCJMessage and OSCJBundle.
"
Class {
	#name : 'OSCJValuesTest',
	#superclass : 'TestCase',
	#category : 'OSC-JUCEStyle-Tests-Values',
	#package : 'OSC-JUCEStyle-Tests',
	#tag : 'Values'
}

{ #category : 'tests' }
OSCJValuesTest >> testArgumentFromPlainValues [

	self assert: (OSCJArgument from: 3) isInt32.
	self assert: (OSCJArgument from: 3.5) isFloat32.
	self assert: (OSCJArgument from: 'x') isString.
	self assert: (OSCJArgument from: #sym) string equals: 'sym'.
	self assert: (OSCJArgument from: #[ 1 2 ]) isBlob.
	self assert: (OSCJArgument from: (OSCJColour red: 1 green: 2 blue: 3 alpha: 4)) isColour.
	self should: [ OSCJArgument from: Object new ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJValuesTest >> testArgumentGettersAnswerDefaultsForWrongType [

	| argument |
	argument := OSCJArgument int32: 7.
	self assert: argument isInt32.
	self deny: argument isFloat32.
	self assert: argument int32 equals: 7.
	self assert: argument float32 equals: 0.0.
	self assert: argument string equals: ''.
	self assert: argument blob equals: ByteArray new
]

{ #category : 'tests' }
OSCJValuesTest >> testBundleBuilding [

	| bundle inner |
	bundle := OSCJBundle new.
	self assert: bundle timeTag isImmediately.
	inner := OSCJBundle new.
	bundle
		addElement: (OSCJMessage address: '/a');
		addElement: inner.
	self assert: bundle size equals: 2.
	self assert: bundle elements first isMessage.
	self assert: bundle elements last isBundle.
	self should: [ bundle addElement: 3 ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJValuesTest >> testColourPacking [

	| colour |
	colour := OSCJColour red: 16r11 green: 16r22 blue: 16r33 alpha: 16r44.
	self assert: colour asInt32 equals: 16r11223344.
	self assert: (OSCJColour fromInt32: 16r11223344) equals: colour.
	self assert: (OSCJColour fromInt32: 16r11223344 - 16r100000000) equals: colour.
	self should: [ OSCJColour red: 256 green: 0 blue: 0 alpha: 0 ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJValuesTest >> testInt32Range [

	self shouldnt: [ OSCJArgument int32: 16r7FFFFFFF ] raise: OSCJFormatError.
	self shouldnt: [ OSCJArgument int32: -16r80000000 ] raise: OSCJFormatError.
	self should: [ OSCJArgument int32: 16r80000000 ] raise: OSCJFormatError.
	self should: [ OSCJArgument int32: 1.5 ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJValuesTest >> testMessageBuilding [

	| message |
	message := OSCJMessage address: '/synth/freq'.
	self assert: message isEmpty.
	message
		addInt32: 1;
		addFloat32: 2.5;
		addString: 'hi';
		addBlob: #[ 9 ];
		addColour: (OSCJColour red: 1 green: 2 blue: 3);
		addArgument: 42.
	self assert: message size equals: 6.
	self assert: (message at: 2) float32 equals: 2.5.
	self assert: (message at: 6) int32 equals: 42.
	message clear.
	self assert: message isEmpty.
	self assert: message addressPattern asString equals: '/synth/freq'
]

{ #category : 'tests' }
OSCJValuesTest >> testMessageRejectsBadAddress [

	self should: [ OSCJMessage address: 'nope' ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJValuesTest >> testTimeTagDateAndTimeRoundTrip [

	| moment tag back |
	moment := DateAndTime fromUnixTime: 1700000000.
	tag := OSCJTimeTag fromDateAndTime: moment + (Duration milliSeconds: 500).
	self assert: tag raw >> 32 equals: 1700000000 + 2208988800.
	self assert: (tag raw bitAnd: 16rFFFFFFFF) equals: 16r80000000.
	back := tag asDateAndTime.
	self assert: back asUnixTime equals: 1700000000.
	self assert: back nanoSecond equals: 500000000
]

{ #category : 'tests' }
OSCJValuesTest >> testTimeTagImmediately [

	self assert: OSCJTimeTag immediately isImmediately.
	self assert: OSCJTimeTag immediately raw equals: 1.
	self deny: (OSCJTimeTag raw: 2) isImmediately.
	self assert: OSCJTimeTag immediately asByteArray equals: #[ 0 0 0 0 0 0 0 1 ]
]
