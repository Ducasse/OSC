"
Tests for OSCJAddress, OSCJAddressPattern and the OSC 1.0 wildcard matching.
"
Class {
	#name : 'OSCJAddressTest',
	#superclass : 'TestCase',
	#category : 'OSC-JUCEStyle-Tests-Address',
	#package : 'OSC-JUCEStyle-Tests',
	#tag : 'Address'
}

{ #category : 'helpers' }
OSCJAddressTest >> assertPattern: aPattern matches: anAddress [

	self assert: ((OSCJAddressPattern fromString: aPattern) matches: (OSCJAddress fromString: anAddress)) description: aPattern , ' should match ' , anAddress
]

{ #category : 'helpers' }
OSCJAddressTest >> denyPattern: aPattern matches: anAddress [

	self deny: ((OSCJAddressPattern fromString: aPattern) matches: (OSCJAddress fromString: anAddress)) description: aPattern , ' should not match ' , anAddress
]

{ #category : 'tests' }
OSCJAddressTest >> testAddressAcceptsValid [

	#( '/' '/a' '/a/' '/a/bcd/' '/abcd/efgh/ijkLMNOPq/666r/s' ) do: [ :each |
		self shouldnt: [ OSCJAddress fromString: each ] raise: OSCJFormatError ]
]

{ #category : 'tests' }
OSCJAddressTest >> testAddressRejectsInvalid [

	#( '' 'noleadingslash' '/with space' '/hash#' '/star*' '/comma,' '/q?' '/open[' '/close]' '/brace{' '/brace}' '/tab	' ) do: [ :each |
		self should: [ OSCJAddress fromString: each ] raise: OSCJFormatError description: each ].
	self should: [ OSCJAddress fromString: '/caf' , (String with: (Character value: 233)) ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJAddressTest >> testCharacterSets [

	self assertPattern: '/a/[abc]' matches: '/a/b'.
	self denyPattern: '/a/[abc]' matches: '/a/d'.
	self assertPattern: '/a/[a-c]x' matches: '/a/bx'.
	self assertPattern: '/a/[0-9]' matches: '/a/7'.
	self denyPattern: '/a/[0-9]' matches: '/a/x'.
	self assertPattern: '/a/[!abc]' matches: '/a/d'.
	self denyPattern: '/a/[!abc]' matches: '/a/a'.
	self assertPattern: '/a/[a-]' matches: '/a/-'.
	self denyPattern: '/a/[abc' matches: '/a/a'
]

{ #category : 'tests' }
OSCJAddressTest >> testEqualityIgnoresTrailingSlash [

	self assert: (OSCJAddress fromString: '/a/b/') equals: (OSCJAddress fromString: '/a/b').
	self assert: (OSCJAddress fromString: '/a/b/') asString equals: '/a/b'.
	self assert: (OSCJAddress fromString: '/') asString equals: '/'
]

{ #category : 'tests' }
OSCJAddressTest >> testLiteralPatternMatching [

	self assertPattern: '/a/b' matches: '/a/b'.
	self assertPattern: '/a/b/' matches: '/a/b'.
	self denyPattern: '/a/b' matches: '/a/c'.
	self denyPattern: '/a/b' matches: '/a/b/c'.
	self denyPattern: '/a/b/c' matches: '/a/b'
]

{ #category : 'tests' }
OSCJAddressTest >> testMixedWildcards [

	self assertPattern: '/mixer/ch[1-4]/{mute,solo}' matches: '/mixer/ch3/solo'.
	self denyPattern: '/mixer/ch[1-4]/{mute,solo}' matches: '/mixer/ch5/solo'.
	self assertPattern: '/*/ch?/*' matches: '/mixer/ch1/gain'
]

{ #category : 'tests' }
OSCJAddressTest >> testPatternAllowsWildcardsButNotSpaceOrHash [

	self shouldnt: [ OSCJAddressPattern fromString: '/a/*/b?[0-9]{x,y}' ] raise: OSCJFormatError.
	self should: [ OSCJAddressPattern fromString: '/a b' ] raise: OSCJFormatError.
	self should: [ OSCJAddressPattern fromString: '/a#' ] raise: OSCJFormatError
]

{ #category : 'tests' }
OSCJAddressTest >> testPatternContainsWildcards [

	self deny: (OSCJAddressPattern fromString: '/a/b') containsWildcards.
	#( '/a/*' '/a/?' '/a/[a]' '/a/{b,c}' ) do: [ :each |
		self assert: (OSCJAddressPattern fromString: each) containsWildcards ]
]

{ #category : 'tests' }
OSCJAddressTest >> testQuestionMark [

	self assertPattern: '/a/?' matches: '/a/b'.
	self assertPattern: '/a/b?d' matches: '/a/bcd'.
	self denyPattern: '/a/?' matches: '/a/bc'.
	self denyPattern: '/a/b?' matches: '/a/b'.
	self denyPattern: '/a/?' matches: '/a/b/c'
]

{ #category : 'tests' }
OSCJAddressTest >> testStar [

	self assertPattern: '/a/*' matches: '/a/anything'.
	self assertPattern: '/*/b' matches: '/x/b'.
	self assertPattern: '/a/*' matches: '/a/x'.
	self assertPattern: '/a/b*d' matches: '/a/bd'.
	self assertPattern: '/a/b*d' matches: '/a/bxxxd'.
	self assertPattern: '/a/*b*' matches: '/a/xxbyy'.
	self denyPattern: '/a/*' matches: '/a/b/c'.
	self denyPattern: '/a/b*d' matches: '/a/bxe'
]

{ #category : 'tests' }
OSCJAddressTest >> testStringSets [

	self assertPattern: '/a/{foo,bar}' matches: '/a/foo'.
	self assertPattern: '/a/{foo,bar}' matches: '/a/bar'.
	self denyPattern: '/a/{foo,bar}' matches: '/a/baz'.
	self assertPattern: '/a/x{foo,bar}y' matches: '/a/xbary'.
	self denyPattern: '/a/{foo,bar}' matches: '/a/foobar'.
	self denyPattern: '/a/{foo,bar' matches: '/a/foo'
]
