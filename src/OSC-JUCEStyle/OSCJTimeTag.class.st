"
An OSC time tag: a 64-bit NTP timestamp (seconds since 1900 in the high 32 bits, fraction of a second in the low 32).
Counterpart of juce::OSCTimeTag. The value 1 means 'immediately' (use the class-side immediately).
"
Class {
	#name : 'OSCJTimeTag',
	#superclass : 'Object',
	#instVars : [
		'raw'
	],
	#category : 'OSC-JUCEStyle-Values',
	#package : 'OSC-JUCEStyle',
	#tag : 'Values'
}

{ #category : 'instance creation' }
OSCJTimeTag class >> fromDateAndTime: aDateAndTime [

	| nanos seconds fraction |
	nanos := (aDateAndTime - (DateAndTime fromUnixTime: 0)) asNanoSeconds.
	seconds := nanos // 1000000000 + self secondsFrom1900To1970.
	fraction := (nanos \\ 1000000000) * 16r100000000 // 1000000000.
	^ self raw: (seconds << 32) + fraction
]

{ #category : 'constants' }
OSCJTimeTag class >> immediately [
	"Special time tag: process the bundle as soon as it arrives."

	^ self raw: 1
]

{ #category : 'instance creation' }
OSCJTimeTag class >> now [

	^ self fromDateAndTime: DateAndTime now
]

{ #category : 'instance creation' }
OSCJTimeTag class >> raw: anInteger [

	(anInteger isInteger and: [ anInteger between: 0 and: 16rFFFFFFFFFFFFFFFF ]) ifFalse: [
		^ OSCJFormatError signal: 'Not a 64-bit unsigned time tag: ' , anInteger printString ].
	^ self basicNew setRaw: anInteger
]

{ #category : 'constants' }
OSCJTimeTag class >> secondsFrom1900To1970 [
	^ 2208988800
]

{ #category : 'comparing' }
OSCJTimeTag >> < anOSCJTimeTag [
	^ raw < anOSCJTimeTag raw
]

{ #category : 'comparing' }
OSCJTimeTag >> = anObject [
	^ self class == anObject class and: [ raw = anObject raw ]
]

{ #category : 'converting' }
OSCJTimeTag >> asByteArray [
	"The 8 big-endian bytes sent on the wire."

	^ raw asByteArrayOfSize: 8
]

{ #category : 'converting' }
OSCJTimeTag >> asDateAndTime [

	| seconds nanos |
	seconds := (raw >> 32) - self class secondsFrom1900To1970.
	nanos := ((raw bitAnd: 16rFFFFFFFF) * 1000000000 + 16r80000000) // 16r100000000.
	^ (DateAndTime fromUnixTime: seconds) + (Duration nanoSeconds: nanos)
]

{ #category : 'comparing' }
OSCJTimeTag >> hash [
	^ raw hash
]

{ #category : 'testing' }
OSCJTimeTag >> isImmediately [
	^ raw = 1
]

{ #category : 'printing' }
OSCJTimeTag >> printOn: aStream [

	aStream
		nextPutAll: 'OSCJTimeTag(';
		print: raw;
		nextPut: $)
]

{ #category : 'accessing' }
OSCJTimeTag >> raw [
	^ raw
]

{ #category : 'initialization' }
OSCJTimeTag >> setRaw: anInteger [
	raw := anInteger
]
