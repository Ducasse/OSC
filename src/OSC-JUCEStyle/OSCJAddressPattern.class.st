"
An OSC address pattern, the destination of an OSC message, e.g. '/synth/*/freq' or '/mixer/ch[1-4]/{mute,solo}'.
Counterpart of juce::OSCAddressPattern. Must start with '/'. Parts may contain the OSC 1.0 wildcards ? * [set] [!set] {alt,alt}; space and # are not allowed. A trailing '/' is ignored.
Use matches: to test the pattern against a concrete OSCJAddress.
"
Class {
	#name : 'OSCJAddressPattern',
	#superclass : 'Object',
	#instVars : [
		'symbols',
		'asString',
		'hasWildcards'
	],
	#category : 'OSC-JUCEStyle-Values',
	#package : 'OSC-JUCEStyle',
	#tag : 'Values'
}

{ #category : 'accessing' }
OSCJAddressPattern class >> disallowedCharacters [
	^ ' #/'
]

{ #category : 'instance creation' }
OSCJAddressPattern class >> fromString: aString [
	"Answer a pattern for aString, or signal OSCJFormatError if it is not a valid address pattern."

	^ self basicNew setString: aString
]

{ #category : 'private' }
OSCJAddressPattern class >> tokenise: aString [
	"Split an address into its parts, validating it. Answer an Array of Strings."

	| parts |
	aString isString ifFalse: [ ^ OSCJFormatError signal: 'OSC address must be a string' ].
	aString isEmpty ifTrue: [ ^ OSCJFormatError signal: 'OSC address cannot be empty' ].
	aString first = $/ ifFalse: [ ^ OSCJFormatError signal: 'OSC address must start with a forward slash' ].
	parts := (aString substrings: '/') asArray.
	parts do: [ :part |
			part do: [ :c |
					((c asInteger between: 32 and: 126) and: [ (self disallowedCharacters includes: c) not ]) ifFalse: [
						^ OSCJFormatError signal: ('Character not allowed in OSC address: {1}' format: { c printString }) ] ] ].
	^ parts
]

{ #category : 'comparing' }
OSCJAddressPattern >> = anObject [

	^ self class == anObject class and: [ asString = anObject asString ]
]

{ #category : 'converting' }
OSCJAddressPattern >> asString [
	^ asString
]

{ #category : 'testing' }
OSCJAddressPattern >> containsWildcards [
	^ hasWildcards
]

{ #category : 'comparing' }
OSCJAddressPattern >> hash [
	^ asString hash
]

{ #category : 'testing' }
OSCJAddressPattern >> matches: anOSCJAddress [
	"True if the concrete address is selected by this pattern."

	| addressSymbols |
	hasWildcards ifFalse: [ ^ asString = anOSCJAddress asString ].
	addressSymbols := anOSCJAddress symbols.
	symbols size = addressSymbols size ifFalse: [ ^ false ].
	symbols with: addressSymbols do: [ :pattern :target |
		(OSCJPatternMatcher pattern: pattern matches: target) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'printing' }
OSCJAddressPattern >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: asString;
		nextPut: $)
]

{ #category : 'initialization' }
OSCJAddressPattern >> setString: aString [

	symbols := self class tokenise: aString.
	asString := aString trimRight: [ :c | c = $/ ].
	asString ifEmpty: [ asString := '/' ].
	hasWildcards := asString includesAny: '*?{}[]'
]

{ #category : 'accessing' }
OSCJAddressPattern >> symbols [
	"The parts between slashes."

	^ symbols
]
