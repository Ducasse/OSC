"
Matches one part of an OSC address pattern against one part of an address, following the OSC 1.0 specification:
- ? matches any single character
- * matches zero or more characters
- [abc] [a-f] matches one character of a set or range; [!abc] matches one character not in the set
- {foo,bar} matches one of the listed strings
An unterminated [ or { never matches. Used by OSCJAddressPattern>>matches:.
"
Class {
	#name : 'OSCJPatternMatcher',
	#superclass : 'Object',
	#instVars : [
		'pattern',
		'target'
	],
	#category : 'OSC-JUCEStyle-Values',
	#package : 'OSC-JUCEStyle',
	#tag : 'Values'
}

{ #category : 'matching' }
OSCJPatternMatcher class >> pattern: aPatternString matches: aTargetString [

	^ self new
		  setPattern: aPatternString target: aTargetString;
		  match
]

{ #category : 'private' }
OSCJPatternMatcher >> addRangeTo: set at: dashIndex [
	"dashIndex is the index of a $- inside a character set. Add the range (or a literal dash) to set. Answer the index of the last pattern character consumed, or nil if the range is malformed."

	| next |
	dashIndex = pattern size ifTrue: [ ^ nil ].
	next := pattern at: dashIndex + 1.
	next = $] ifTrue: [
		set add: $-.
		^ dashIndex ].
	(set isEmpty or: [ ',{}' includes: next ]) ifTrue: [ ^ nil ].
	set last asInteger + 1 to: next asInteger do: [ :code |
		set add: (Character value: code) ].
	^ dashIndex + 1

]

{ #category : 'matching' }
OSCJPatternMatcher >> match [

	^ self matchPattern: 1 target: 1
]

{ #category : 'private' }
OSCJPatternMatcher >> matchAlternatives: someStrings after: patternIndex target: targetIndex [

	^ someStrings anySatisfy: [ :each |
		  (self target: targetIndex startsWith: each) and: [ self matchPattern: patternIndex target: targetIndex + each size ] ]
]

{ #category : 'private' }
OSCJPatternMatcher >> matchCharSet: aCollection negated: negated after: patternIndex target: targetIndex [

	| found |
	aCollection isEmpty ifTrue: [ ^ self matchPattern: patternIndex target: targetIndex ].
	targetIndex > target size ifTrue: [ ^ false ].
	found := aCollection includes: (target at: targetIndex).
	found = negated ifTrue: [ ^ false ].
	^ self matchPattern: patternIndex target: targetIndex + 1
]

{ #category : 'private' }
OSCJPatternMatcher >> matchCharSetAt: start target: targetIndex [
	"start is the index just after the opening bracket."

	| set negated skipUntil |
	set := OrderedCollection new.
	negated := false.
	skipUntil := 0.
	start to: pattern size do: [ :i |
			| c |
			i > skipUntil ifTrue: [
					c := pattern at: i.
					c = $] ifTrue: [
							^ self
								  matchCharSet: set
								  negated: negated
								  after: i + 1
								  target: targetIndex ].
					c = $-
						ifTrue: [
								skipUntil := self addRangeTo: set at: i.
								skipUntil ifNil: [ ^ false ] ]
						ifFalse: [
								(c = $! and: [ set isEmpty and: [ negated not ] ])
									ifTrue: [ negated := true ]
									ifFalse: [ set add: c ] ] ] ].
	^ false
]

{ #category : 'private' }
OSCJPatternMatcher >> matchPattern: patternIndex target: targetIndex [

	| c |
	patternIndex > pattern size ifTrue: [ ^ targetIndex > target size ].
	c := pattern at: patternIndex.
	c = $? ifTrue: [
		^ targetIndex <= target size and: [
			  self matchPattern: patternIndex + 1 target: targetIndex + 1 ] ].
	c = $* ifTrue: [
		targetIndex to: target size + 1 do: [ :k |
			(self matchPattern: patternIndex + 1 target: k) ifTrue: [ ^ true ] ].
		^ false ].
	c = ${ ifTrue: [ ^ self matchStringSetAt: patternIndex + 1 target: targetIndex ].
	c = $[ ifTrue: [ ^ self matchCharSetAt: patternIndex + 1 target: targetIndex ].
	^ targetIndex <= target size and: [
		  (target at: targetIndex) = c and: [
			  self matchPattern: patternIndex + 1 target: targetIndex + 1 ] ]
]

{ #category : 'private' }
OSCJPatternMatcher >> matchStringSetAt: start target: targetIndex [
	"start is the index just after the opening brace."

	| alternatives current c |
	alternatives := OrderedCollection new.
	current := WriteStream on: String new.
	start to: pattern size do: [ :i |
		c := pattern at: i.
		c = $}
			ifTrue: [
				alternatives add: current contents.
				^ self matchAlternatives: alternatives after: i + 1 target: targetIndex ].
		c = $,
			ifTrue: [
				alternatives add: current contents.
				current := WriteStream on: String new ]
			ifFalse: [ current nextPut: c ] ].
	^ false
]

{ #category : 'initialization' }
OSCJPatternMatcher >> setPattern: aPatternString target: aTargetString [

	pattern := aPatternString.
	target := aTargetString
]

{ #category : 'private' }
OSCJPatternMatcher >> target: targetIndex startsWith: aString [

	^ target size - targetIndex + 1 >= aString size and: [
		  (target copyFrom: targetIndex to: targetIndex + aString size - 1) = aString ]
]
