"
An OSC message: an address pattern followed by zero or more arguments. Counterpart of juce::OSCMessage.

	(OSCJMessage address: '/synth/freq') addFloat32: 440.0; addInt32: 1; yourself.
	OSCJMessage address: '/synth/freq' arguments: { 440.0. 1 }.

address: accepts a String or an OSCJAddressPattern; arguments given as plain Smalltalk values are wrapped by OSCJArgument class>>from:. The add... methods answer the receiver so they can be cascaded or chained.
asByteArray gives the wire format; OSCJMessage readFrom: decodes it.
"
Class {
	#name : 'OSCJMessage',
	#superclass : 'Object',
	#instVars : [
		'addressPattern',
		'arguments'
	],
	#category : 'OSC-JUCEStyle-Packets',
	#package : 'OSC-JUCEStyle',
	#tag : 'Packets'
}

{ #category : 'instance creation' }
OSCJMessage class >> address: aStringOrPattern [

	^ self basicNew setAddress: aStringOrPattern
]

{ #category : 'instance creation' }
OSCJMessage class >> address: aStringOrPattern arguments: aCollection [

	| message |
	message := self address: aStringOrPattern.
	message addArguments: aCollection.
	^ message
]

{ #category : 'instance creation' }
OSCJMessage class >> readFrom: aByteArray [
	"Decode a message from its wire format. Signal OSCJFormatError if it is malformed or is a bundle."

	| packet |
	packet := OSCJDecoder decode: aByteArray.
	packet isMessage ifFalse: [ ^ OSCJFormatError signal: 'Expected an OSC message but found a bundle' ].
	^ packet
]

{ #category : 'comparing' }
OSCJMessage >> = anObject [

	^ self class == anObject class and: [
		  addressPattern = anObject addressPattern and: [
			  arguments = anObject arguments ] ]
]

{ #category : 'adding' }
OSCJMessage >> addArgument: anArgument [
	"Add an OSCJArgument or a plain Smalltalk value (Integer, Float, String, ByteArray, OSCJColour)."

	arguments add: (OSCJArgument from: anArgument)
]

{ #category : 'adding' }
OSCJMessage >> addArguments: aCollection [

	aCollection do: [ :each | self addArgument: each ]
]

{ #category : 'adding' }
OSCJMessage >> addBlob: aByteArray [

	arguments add: (OSCJArgument blob: aByteArray)
]

{ #category : 'adding' }
OSCJMessage >> addColour: anOSCJColour [

	arguments add: (OSCJArgument colour: anOSCJColour)
]

{ #category : 'adding' }
OSCJMessage >> addFloat32: aNumber [

	arguments add: (OSCJArgument float32: aNumber)
]

{ #category : 'adding' }
OSCJMessage >> addInt32: anInteger [

	arguments add: (OSCJArgument int32: anInteger)
]

{ #category : 'adding' }
OSCJMessage >> addString: aString [

	arguments add: (OSCJArgument string: aString)
]

{ #category : 'accessing' }
OSCJMessage >> addressPattern [
	^ addressPattern
]

{ #category : 'accessing' }
OSCJMessage >> addressPattern: aStringOrPattern [

	addressPattern := aStringOrPattern isString
		                  ifTrue: [ OSCJAddressPattern fromString: aStringOrPattern ]
		                  ifFalse: [ aStringOrPattern ]
]

{ #category : 'accessing' }
OSCJMessage >> arguments [
	"The OSCJArguments, in order. Treat as read-only; use the add methods to extend."

	^ arguments
]

{ #category : 'converting' }
OSCJMessage >> asByteArray [
	"The OSC 1.0 wire format."

	^ OSCJEncoder encode: self
]

{ #category : 'accessing' }
OSCJMessage >> at: anIndex [

	^ arguments at: anIndex
]

{ #category : 'adding' }
OSCJMessage >> clear [
	"Remove all arguments."

	arguments removeAll
]

{ #category : 'enumerating' }
OSCJMessage >> do: aBlock [

	arguments do: aBlock
]

{ #category : 'comparing' }
OSCJMessage >> hash [

	^ addressPattern hash bitXor: arguments hash
]

{ #category : 'testing' }
OSCJMessage >> isBundle [
	^ false
]

{ #category : 'testing' }
OSCJMessage >> isEmpty [
	"True if the message has no arguments."

	^ arguments isEmpty
]

{ #category : 'testing' }
OSCJMessage >> isMessage [
	^ true
]

{ #category : 'printing' }
OSCJMessage >> printOn: aStream [

	aStream
		nextPutAll: 'OSCJMessage(';
		nextPutAll: addressPattern asString.
	arguments do: [ :each |
		aStream
			space;
			print: each value ].
	aStream nextPut: $)
]

{ #category : 'initialization' }
OSCJMessage >> setAddress: aStringOrPattern [

	self addressPattern: aStringOrPattern.
	arguments := OrderedCollection new
]

{ #category : 'accessing' }
OSCJMessage >> size [
	"The number of arguments."

	^ arguments size
]
