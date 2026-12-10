Class {
	#name : 'OSCJMonitorPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'monitor'
	],
	#category : 'OSC-JUCEStyle-Tests-Monitor',
	#package : 'OSC-JUCEStyle-Tests',
	#tag : 'Monitor'
}

{ #category : 'helpers' }
OSCJMonitorPresenterTest >> log [

	^ monitor instVarNamed: 'log'
]

{ #category : 'running' }
OSCJMonitorPresenterTest >> setUp [

	super setUp.
	monitor := OSCJMonitorPresenter new.
	"deliver straight from dispatch:, not through the UI process"
	monitor receiver deliverRealtime
]

{ #category : 'running' }
OSCJMonitorPresenterTest >> tearDown [

	monitor receiver disconnect.
	super tearDown
]

{ #category : 'tests' }
OSCJMonitorPresenterTest >> testAddLineKeepsOnlyTheLastLines [

	OSCJMonitorPresenter maxLogSize + 5 timesRepeat: [ monitor addLine: 'x' ].
	self assert: self log size equals: OSCJMonitorPresenter maxLogSize
]

{ #category : 'tests' }
OSCJMonitorPresenterTest >> testBundleAndItsMessagesAreLogged [

	monitor receiver dispatch: ((OSCJBundle timeTag: OSCJTimeTag now)
			 addElement: (OSCJMessage address: '/a' arguments: { 1 });
			 yourself).
	self assert: self log size equals: 2.
	self assert: (self log first includesSubstring: 'OSCJBundle').
	self assert: (self log last includesSubstring: '/a')
]

{ #category : 'tests' }
OSCJMonitorPresenterTest >> testClearEmptiesTheLog [

	monitor addLine: 'x'.
	monitor clearButtonClicked.
	self assert: self log isEmpty
]

{ #category : 'tests' }
OSCJMonitorPresenterTest >> testInitiallyDisconnected [

	self deny: monitor receiver isConnected.
	self assert: (monitor instVarNamed: 'statusLabel') label equals: 'Status: Disconnected'
]

{ #category : 'tests' }
OSCJMonitorPresenterTest >> testMessageOfAnyAddressIsLogged [

	monitor receiver dispatch: (OSCJMessage address: '/juce/rotaryknob' arguments: { 0.5 }).
	monitor receiver dispatch: (OSCJMessage address: '/other' arguments: { 'text' }).
	self assert: self log size equals: 2.
	self assert: (self log first includesSubstring: '/juce/rotaryknob').
	self assert: (self log last includesSubstring: '/other')
]

{ #category : 'tests' }
OSCJMonitorPresenterTest >> testPortValidation [

	#( 1 9001 65535 ) do: [ :port | self assert: (monitor isValidOscPort: port) ].
	{ 0. -1. 65536. nil. 'abc' } do: [ :port | self deny: (monitor isValidOscPort: port) ]
]
