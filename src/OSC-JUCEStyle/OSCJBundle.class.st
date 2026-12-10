"
An OSC bundle: a time tag and a list of elements, each an OSCJMessage or a nested OSCJBundle. Counterpart of juce::OSCBundle.
The default time tag is OSCJTimeTag immediately.

	(OSCJBundle timeTag: OSCJTimeTag now)
		addElement: (OSCJMessage address: '/a' arguments: { 1 });
		yourself.
"
Class {
	#name : 'OSCJBundle',
	#superclass : 'Object',
	#instVars : [
		'timeTag',
		'elements'
	],
	#category : 'OSC-JUCEStyle-Packets',
	#package : 'OSC-JUCEStyle',
	#tag : 'Packets'
}

{ #category : 'instance creation' }
OSCJBundle class >> new [

	^ self timeTag: OSCJTimeTag immediately
]

{ #category : 'instance creation' }
OSCJBundle class >> readFrom: aByteArray [
	"Decode a bundle from its wire format. Signal OSCJFormatError if it is malformed or is a plain message."

	| packet |
	packet := OSCJDecoder decode: aByteArray.
	packet isBundle ifFalse: [ ^ OSCJFormatError signal: 'Expected an OSC bundle but found a message' ].
	^ packet
]

{ #category : 'instance creation' }
OSCJBundle class >> timeTag: anOSCJTimeTag [

	^ self basicNew setTimeTag: anOSCJTimeTag
]

{ #category : 'comparing' }
OSCJBundle >> = anObject [

	^ self class == anObject class and: [
		  timeTag = anObject timeTag and: [ elements = anObject elements ] ]
]

{ #category : 'adding' }
OSCJBundle >> addElement: aMessageOrBundle [

	({
		 OSCJMessage.
		 self class } includes: aMessageOrBundle class) ifFalse: [
		^ OSCJFormatError signal: 'A bundle element must be an OSCJMessage or an OSCJBundle' ].
	elements add: aMessageOrBundle
]

{ #category : 'converting' }
OSCJBundle >> asByteArray [
	"The OSC 1.0 wire format."

	^ OSCJEncoder encode: self
]

{ #category : 'accessing' }
OSCJBundle >> at: anIndex [

	^ elements at: anIndex
]

{ #category : 'enumerating' }
OSCJBundle >> do: aBlock [

	elements do: aBlock
]

{ #category : 'accessing' }
OSCJBundle >> elements [
	^ elements
]

{ #category : 'comparing' }
OSCJBundle >> hash [

	^ timeTag hash bitXor: elements hash
]

{ #category : 'testing' }
OSCJBundle >> isBundle [
	^ true
]

{ #category : 'testing' }
OSCJBundle >> isEmpty [
	^ elements isEmpty
]

{ #category : 'testing' }
OSCJBundle >> isMessage [
	^ false
]

{ #category : 'printing' }
OSCJBundle >> printOn: aStream [

	aStream
		nextPutAll: 'OSCJBundle(';
		print: elements size;
		nextPutAll: ' elements, ';
		print: timeTag;
		nextPut: $)
]

{ #category : 'initialization' }
OSCJBundle >> setTimeTag: anOSCJTimeTag [

	timeTag := anOSCJTimeTag.
	elements := OrderedCollection new
]

{ #category : 'accessing' }
OSCJBundle >> size [
	^ elements size
]

{ #category : 'accessing' }
OSCJBundle >> timeTag [
	^ timeTag
]

{ #category : 'accessing' }
OSCJBundle >> timeTag: anOSCJTimeTag [
	timeTag := anOSCJTimeTag
]
