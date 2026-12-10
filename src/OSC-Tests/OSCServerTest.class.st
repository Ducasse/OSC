Class {
	#name : 'OSCServerTest',
	#superclass : 'TestCase',
	#instVars : [
		'server'
	],
	#category : 'OSC-Tests',
	#package : 'OSC-Tests'
}

{ #category : 'helpers' }
OSCServerTest >> sendBytes: aByteArray [
	| socket |
	Socket initializeNetwork.
	socket := Socket newUDP.
	[ socket
		sendUDPData: aByteArray
		toHost: NetNameResolver localHostAddress
		port: server port ]
		ensure: [ socket close; destroy ]
]

{ #category : 'running' }
OSCServerTest >> setUp [
	super setUp.
	"A random port in the dynamic range, to avoid clashing with a fixed one."
	server := OSCServer listenOnPort: 49152 + 16000 atRandom
]

{ #category : 'running' }
OSCServerTest >> tearDown [
	server ifNotNil: [ server terminate ].
	super tearDown
]

{ #category : 'tests' }
OSCServerTest >> testCallbackReceivesAddressAndFirstArgument [
	| received |
	server messageCallback: [ :address :value | received := { address . value } ].
	self sendBytes: OSCMessage example1 bytes.
	self assert: (self waitUntil: [ received notNil ]).
	self assert: received equals: #( '/example1' 100 )
]

{ #category : 'tests' }
OSCServerTest >> testMalformedPacketIsDroppedAndServerKeepsRunning [
	self sendBytes: #[47 97 0 0 44 105 0 0 0 1] "truncated int32".
	self sendBytes: OSCMessage example1 bytes.
	self assert: (self waitUntil: [ server hasMessage ]).
	self assert: server nextMessage equals: #( '/example1' 100 ).
	self deny: server hasMessage
]

{ #category : 'tests' }
OSCServerTest >> testSendAndReceive [
	self sendBytes: OSCMessage example1 bytes.
	self assert: (self waitUntil: [ server hasMessage ]).
	self assert: server nextMessage equals: #( '/example1' 100 )
]

{ #category : 'tests' }
OSCServerTest >> testTerminateReleasesPort [
	| port |
	port := server port.
	server terminate.
	server := OSCServer listenOnPort: port.
	self sendBytes: OSCMessage example1 bytes.
	self assert: (self waitUntil: [ server hasMessage ])
]

{ #category : 'helpers' }
OSCServerTest >> waitUntil: aBlock [
	"Poll for at most 2 seconds. Answer whether aBlock became true."
	200 timesRepeat: [
		aBlock value ifTrue: [ ^ true ].
		10 milliSeconds wait ].
	^ aBlock value
]
