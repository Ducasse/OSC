"
Integration tests: an OSCJSender talking to an OSCJReceiver over UDP on the loopback interface, on a free port picked by the system. Uses semaphores with timeouts, never fixed sleeps.
"
Class {
	#name : 'OSCJLoopbackTest',
	#superclass : 'TestCase',
	#instVars : [
		'sender',
		'receiver',
		'received',
		'arrival'
	],
	#category : 'OSC-JUCEStyle-Tests-Loopback',
	#package : 'OSC-JUCEStyle-Tests',
	#tag : 'Loopback'
}

{ #category : 'helpers' }
OSCJLoopbackTest >> awaitArrival [
	"Wait for the next signal from a listener; fail the test on timeout."

	self assert: (arrival waitTimeoutSeconds: 5) not description: 'Nothing received within 5 seconds'
]

{ #category : 'helpers' }
OSCJLoopbackTest >> awaitArrivals: aCount [

	aCount timesRepeat: [ self awaitArrival ]
]

{ #category : 'running' }
OSCJLoopbackTest >> setUp [

	super setUp.
	received := OrderedCollection new.
	arrival := Semaphore new.
	receiver := OSCJReceiver new.
	receiver deliverRealtime.
	self assert: (receiver connectToPort: 0).
	sender := OSCJSender new.
	self assert: (sender connectTo: '127.0.0.1' port: receiver port)
]

{ #category : 'running' }
OSCJLoopbackTest >> tearDown [

	sender disconnect.
	receiver disconnect.
	super tearDown
]

{ #category : 'tests' }
OSCJLoopbackTest >> testAddressListenerGetsMatchingMessagesOnly [

	| matching |
	matching := OrderedCollection new.
	receiver onAddress: '/synth/1/freq' do: [ :m |
			matching add: m.
			arrival signal ].
	receiver addListener: (OSCJBlockListener onMessage: [ :m | arrival signal ]).
	sender send: '/synth/2/freq' with: 1.
	sender send: '/synth/*/freq' with: 2.
	sender send: '/synth/1/freq' with: 3.
	"3 signals from the catch-all listener + 2 from the address listener"
	self awaitArrivals: 5.
	self assert: matching size equals: 2.
	self assert: (matching collect: [ :m | m arguments first int32 ] as: Array) equals: #( 2 3 )
]

{ #category : 'tests' }
OSCJLoopbackTest >> testBundleIsFlattenedToMessageListeners [

	| bundleListener bundle |
	bundleListener := OSCJBlockListener onBundle: [ :b | received add: b ].
	receiver addListener: bundleListener.
	receiver onMessage: [ :m |
		received add: m.
		arrival signal ].
	bundle := OSCJBundle new.
	bundle
		addElement: (OSCJMessage address: '/a' arguments: { 1 });
		addElement: ((OSCJBundle new)
				 addElement: (OSCJMessage address: '/b' arguments: { 2 });
				 yourself).
	self assert: (sender send: bundle).
	self awaitArrivals: 2.
	self assert: received size equals: 4.
	self assert: received first isBundle.
	self assert: (received at: 2) isMessage.
	self assert: (received at: 3) isBundle.
	self assert: (received at: 4) addressPattern asString equals: '/b'
]

{ #category : 'tests' }
OSCJLoopbackTest >> testDisconnectAndReconnect [

	self assert: receiver disconnect.
	self deny: receiver isConnected.
	self deny: receiver disconnect.
	self assert: (receiver connectToPort: 0).
	self assert: receiver isConnected.
	self assert: (sender connectTo: '127.0.0.1' port: receiver port).
	receiver onMessage: [ :m | arrival signal ].
	sender send: '/again' arguments: #().
	self awaitArrival
]

{ #category : 'tests' }
OSCJLoopbackTest >> testFormatErrorHandlerGetsBadBytes [

	| bad rawSocket |
	bad := #[ 1 2 3 4 ].
	receiver registerFormatErrorHandler: [ :bytes |
		received add: bytes.
		arrival signal ].
	rawSocket := Socket newUDP.
	[ rawSocket sendUDPData: bad toHost: #[ 127 0 0 1 ] port: receiver port ] ensure: [ rawSocket closeAndDestroy ].
	self awaitArrival.
	self assert: received first equals: bad.
	"The receiver keeps working afterwards."
	receiver onMessage: [ :m | arrival signal ].
	sender send: '/ok' arguments: #().
	self awaitArrival
]

{ #category : 'tests' }
OSCJLoopbackTest >> testMessageArrivesWithAllArgumentTypes [

	| message |
	receiver onMessage: [ :m |
		received add: m.
		arrival signal ].
	message := OSCJMessage address: '/juce/all' arguments: { 1. 2.5. 'three'. #[ 4 ]. (OSCJColour red: 5 green: 6 blue: 7 alpha: 8) }.
	self assert: (sender send: message).
	self awaitArrival.
	self assert: received first equals: message
]

{ #category : 'tests' }
OSCJLoopbackTest >> testRealtimeDeliveryRunsInReceivingProcess [

	| listenerProcess |
	receiver onMessage: [ :m |
		listenerProcess := Processor activeProcess.
		arrival signal ].
	sender send: '/rt' arguments: #().
	self awaitArrival.
	self deny: listenerProcess equals: Processor activeProcess.
	self assert: listenerProcess name equals: 'OSCJReceiver'
]

{ #category : 'tests' }
OSCJLoopbackTest >> testRemoveListener [

	| listener |
	listener := receiver onMessage: [ :m | received add: m ].
	receiver onMessage: [ :m | arrival signal ].
	receiver removeListener: listener.
	sender send: '/x' arguments: #().
	self awaitArrival.
	self assertEmpty: received
]

{ #category : 'tests' }
OSCJLoopbackTest >> testSendToOtherTarget [

	| other  |
	other := OSCJReceiver new.
	other deliverRealtime.
	[
	self assert: (other connectToPort: 0).
	other onMessage: [ :m | arrival signal ].
	self assert: (sender sendToIPAddress: '127.0.0.1' port: other port message: (OSCJMessage address: '/elsewhere')).
	self awaitArrival ] ensure: [ other disconnect ]
]

{ #category : 'tests' }
OSCJLoopbackTest >> testSenderFailuresAnswerFalse [

	| fresh |
	fresh := OSCJSender new.
	self deny: fresh isConnected.
	self deny: (fresh send: (OSCJMessage address: '/a')).
	self deny: (fresh connectTo: '127.0.0.1' port: 0).
	self deny: (fresh connectTo: '127.0.0.1' port: 70000).
	self deny: (fresh send: 'not a valid address' arguments: #()).
	self deny: (sender send: 'no slash' arguments: #()).
	self deny: (sender send: '/big' with: (ByteArray new: 70000))
]
