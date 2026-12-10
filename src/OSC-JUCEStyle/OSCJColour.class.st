"
A 32-bit RGBA colour, the payload of an OSC 'r' argument. Counterpart of juce::OSCColour.
Each component is an integer in 0..255.
"
Class {
	#name : 'OSCJColour',
	#superclass : 'Object',
	#instVars : [
		'red',
		'green',
		'blue',
		'alpha'
	],
	#category : 'OSC-JUCEStyle-Values',
	#package : 'OSC-JUCEStyle',
	#tag : 'Values'
}

{ #category : 'instance creation' }
OSCJColour class >> fromInt32: anInteger [
	"Unpack 0xRRGGBBAA. Accepts the unsigned or the two's complement signed form."

	| bits |
	bits := anInteger \\ 16r100000000.
	^ self
		red: ((bits >> 24) bitAnd: 255)
		green: ((bits >> 16) bitAnd: 255)
		blue: ((bits >> 8) bitAnd: 255)
		alpha: (bits bitAnd: 255)
]

{ #category : 'instance creation' }
OSCJColour class >> red: r green: g blue: b [

	^ self red: r green: g blue: b alpha: 255
]

{ #category : 'instance creation' }
OSCJColour class >> red: r green: g blue: b alpha: a [

	^ self basicNew
		  setRed: r green: g blue: b alpha: a;
		  yourself
]

{ #category : 'comparing' }
OSCJColour >> = anObject [

	^ self class == anObject class and: [
		  self asInt32 = anObject asInt32 ]
]

{ #category : 'accessing' }
OSCJColour >> alpha [
	^ alpha
]

{ #category : 'converting' }
OSCJColour >> asInt32 [
	"Packed as 0xRRGGBBAA, unsigned."

	^ (red << 24) + (green << 16) + (blue << 8) + alpha
]

{ #category : 'accessing' }
OSCJColour >> blue [
	^ blue
]

{ #category : 'accessing' }
OSCJColour >> green [
	^ green
]

{ #category : 'comparing' }
OSCJColour >> hash [

	^ self asInt32 hash
]

{ #category : 'printing' }
OSCJColour >> printOn: aStream [

	aStream
		nextPutAll: 'OSCJColour(';
		print: red;
		space;
		print: green;
		space;
		print: blue;
		space;
		print: alpha;
		nextPut: $)
]

{ #category : 'accessing' }
OSCJColour >> red [
	^ red
]

{ #category : 'initialization' }
OSCJColour >> setRed: r green: g blue: b alpha: a [

	{
		r.
		g.
		b.
		a } do: [ :each |
			(each isInteger and: [ each between: 0 and: 255 ]) ifFalse: [
				OSCJFormatError signal: ('Colour component out of range 0..255: {1}' format: { each printString }) ] ].
	red := r.
	green := g.
	blue := b.
	alpha := a
]
