"
One argument of an OSC message: an int32, float32, string, blob or colour.
Counterpart of juce::OSCArgument. Build with the class-side constructors (int32:, float32:, string:, blob:, colour:) or let from: pick the type from a Smalltalk value (Integer, Float, String/Symbol, ByteArray, OSCJColour).
As in JUCE, a getter for the wrong type answers a neutral default (0, 0.0, '', an empty ByteArray, a transparent black colour) instead of failing: test with isInt32 etc. first if it matters.
"
Class {
	#name : 'OSCJArgument',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value'
	],
	#category : 'OSC-JUCEStyle-Values',
	#package : 'OSC-JUCEStyle',
	#tag : 'Values'
}

{ #category : 'instance creation' }
OSCJArgument class >> blob: aByteArray [

	^ self basicNew setType: $b value: aByteArray asByteArray copy
]

{ #category : 'instance creation' }
OSCJArgument class >> colour: anOSCJColour [

	^ self basicNew setType: $r value: anOSCJColour
]

{ #category : 'instance creation' }
OSCJArgument class >> float32: aNumber [

	^ self basicNew setType: $f value: aNumber asFloat
]

{ #category : 'instance creation' }
OSCJArgument class >> from: anObject [
	"Answer an argument for a plain Smalltalk value, or anObject itself when it already is an OSCJArgument."

	anObject class == self ifTrue: [ ^ anObject ].
	anObject isInteger ifTrue: [ ^ self int32: anObject ].
	anObject isFloat ifTrue: [ ^ self float32: anObject ].
	anObject isString ifTrue: [ ^ self string: anObject asString ].
	anObject class == ByteArray ifTrue: [ ^ self blob: anObject ].
	anObject class == OSCJColour ifTrue: [ ^ self colour: anObject ].
	^ OSCJFormatError signal: ('Cannot make an OSC argument from {1}' format: { anObject printString })
]

{ #category : 'instance creation' }
OSCJArgument class >> int32: anInteger [

	(anInteger isInteger and: [ anInteger between: -16r80000000 and: 16r7FFFFFFF ]) ifFalse: [
		^ OSCJFormatError signal: 'Not a 32-bit integer: ' , anInteger printString ].
	^ self basicNew setType: $i value: anInteger
]

{ #category : 'instance creation' }
OSCJArgument class >> string: aString [

	^ self basicNew setType: $s value: aString asString
]

{ #category : 'comparing' }
OSCJArgument >> = anObject [

	^ self class == anObject class and: [
		  type = anObject type and: [ value = anObject value ] ]
]

{ #category : 'accessing' }
OSCJArgument >> blob [

	^ self isBlob
		  ifTrue: [ value ]
		  ifFalse: [ ByteArray new ]
]

{ #category : 'accessing' }
OSCJArgument >> colour [

	^ self isColour
		  ifTrue: [ value ]
		  ifFalse: [ OSCJColour red: 0 green: 0 blue: 0 alpha: 0 ]
]

{ #category : 'accessing' }
OSCJArgument >> float32 [

	^ self isFloat32
		  ifTrue: [ value ]
		  ifFalse: [ 0.0 ]
]

{ #category : 'comparing' }
OSCJArgument >> hash [

	^ type hash bitXor: value hash
]

{ #category : 'accessing' }
OSCJArgument >> int32 [

	^ self isInt32
		  ifTrue: [ value ]
		  ifFalse: [ 0 ]
]

{ #category : 'testing' }
OSCJArgument >> isBlob [
	^ type == $b
]

{ #category : 'testing' }
OSCJArgument >> isColour [
	^ type == $r
]

{ #category : 'testing' }
OSCJArgument >> isFloat32 [
	^ type == $f
]

{ #category : 'testing' }
OSCJArgument >> isInt32 [
	^ type == $i
]

{ #category : 'testing' }
OSCJArgument >> isString [
	^ type == $s
]

{ #category : 'printing' }
OSCJArgument >> printOn: aStream [

	aStream
		nextPutAll: 'OSCJArgument(';
		nextPut: type;
		space;
		print: value;
		nextPut: $)
]

{ #category : 'initialization' }
OSCJArgument >> setType: aCharacter value: anObject [

	type := aCharacter.
	value := anObject
]

{ #category : 'accessing' }
OSCJArgument >> string [

	^ self isString
		  ifTrue: [ value ]
		  ifFalse: [ '' ]
]

{ #category : 'accessing' }
OSCJArgument >> type [
	"The OSC type tag character: $i $f $s $b or $r."

	^ type
]

{ #category : 'evaluating' }
OSCJArgument >> value [
	"The raw Smalltalk value, whatever the type."

	^ value
]
