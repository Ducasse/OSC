"
Sends OSC messages and bundles to a host over UDP. Counterpart of juce::OSCSender.

	sender := OSCJSender new.
	sender connectTo: '127.0.0.1' port: 9001.
	sender send: '/juce/rotaryknob' with: 0.5.
	sender send: (OSCJMessage address: '/juce/fader' arguments: { 1. 0.25 }).
	sender disconnect.

As in JUCE, nothing raises on network trouble: connect... and send... answer true on success and false on failure (bad host name, not connected, packet too large, socket error).
connectToSocket:host:port: reuses an existing UDP socket that you keep ownership of; disconnect then leaves it open.
"
Class {
	#name : 'OSCJSender',
	#superclass : 'Object',
	#instVars : [
		'socket',
		'ownsSocket',
		'targetAddress',
		'targetPort'
	],
	#category : 'OSC-JUCEStyle-Network',
	#package : 'OSC-JUCEStyle',
	#tag : 'Network'
}

{ #category : 'accessing' }
OSCJSender class >> maximumPacketSize [
	"Largest payload that fits in one UDP datagram."

	^ 65507
]

{ #category : 'connecting' }
OSCJSender >> connectTo: aHostName port: aPortNumber [
	"Open a UDP socket and set the default target. Answer true on success."

	self disconnect.
	^ self
		  connectToSocket: [
			  Socket initializeNetwork.
			  Socket newUDP ]
		  host: aHostName
		  port: aPortNumber
		  owned: true
]

{ #category : 'connecting' }
OSCJSender >> connectToSocket: aSocket host: aHostName port: aPortNumber [
	"Send through an existing UDP socket (not closed by disconnect). Answer true on success."

	self disconnect.
	^ self connectToSocket: aSocket host: aHostName port: aPortNumber owned: false
]

{ #category : 'private' }
OSCJSender >> connectToSocket: aSocketOrBlock host: aHostName port: aPortNumber owned: aBoolean [

	| address newSocket |
	^ [
	  address := self resolve: aHostName.
	  (address isNil or: [ (aPortNumber isInteger and: [ aPortNumber between: 1 and: 65535 ]) not ])
		  ifTrue: [ false ]
		  ifFalse: [
			  newSocket := aSocketOrBlock value.
			  socket := newSocket.
			  ownsSocket := aBoolean.
			  targetAddress := address.
			  targetPort := aPortNumber.
			  true ] ]
		  on: Error
		  do: [ :error | false ]
]

{ #category : 'connecting' }
OSCJSender >> disconnect [
	"Forget the target and close the socket if this sender created it. Answer true if it was connected."

	| wasConnected |
	wasConnected := self isConnected.
	[ (socket notNil and: [ ownsSocket ]) ifTrue: [ socket closeAndDestroy ] ]
		ensure: [
			socket := nil.
			targetAddress := nil.
			targetPort := nil ].
	^ wasConnected

]

{ #category : 'testing' }
OSCJSender >> isConnected [

	^ socket notNil and: [ targetAddress notNil ]
]

{ #category : 'private' }
OSCJSender >> messageFor: anAddressPattern arguments: aCollection [

	^ [ OSCJMessage address: anAddressPattern arguments: aCollection ]
		  on: OSCJFormatError
		  do: [ :error | nil ]
]

{ #category : 'private' }
OSCJSender >> resolve: aHostName [
	"Answer the IPv4 address (a ByteArray) of aHostName, or nil."

	aHostName isString ifFalse: [ ^ nil ].
	Socket initializeNetwork.
	^ NetNameResolver addressForName: aHostName timeout: 5
]

{ #category : 'sending' }
OSCJSender >> send: aMessageOrBundle [
	"Send to the target given to connectTo:port:. Answer true on success."

	self isConnected ifFalse: [ ^ false ].
	^ self sendBytesOf: aMessageOrBundle to: targetAddress port: targetPort
]

{ #category : 'sending' }
OSCJSender >> send: anAddressPattern arguments: aCollection [
	"Build a message from the address pattern (a String or OSCJAddressPattern) and arguments (plain values or OSCJArguments), and send it."

	^ self send: (self messageFor: anAddressPattern arguments: aCollection)
]

{ #category : 'sending' }
OSCJSender >> send: anAddressPattern with: anArgument [

	^ self send: anAddressPattern arguments: { anArgument }
]

{ #category : 'sending' }
OSCJSender >> send: anAddressPattern with: arg1 with: arg2 [

	^ self send: anAddressPattern arguments: { arg1. arg2 }
]

{ #category : 'sending' }
OSCJSender >> send: anAddressPattern with: arg1 with: arg2 with: arg3 [

	^ self send: anAddressPattern arguments: { arg1. arg2. arg3 }
]

{ #category : 'private' }
OSCJSender >> sendBytesOf: aPacket to: anAddress port: aPort [

	| bytes |
	aPacket ifNil: [ ^ false ].
	^ [
	  bytes := aPacket asByteArray.
	  bytes size <= self class maximumPacketSize and: [
		  (socket sendUDPData: bytes toHost: anAddress port: aPort) = bytes size ] ]
		  on: Error
		  do: [ :error | false ]
]

{ #category : 'sending' }
OSCJSender >> sendToIPAddress: aHostName port: aPortNumber address: anAddressPattern arguments: aCollection [

	^ self
		  sendToIPAddress: aHostName
		  port: aPortNumber
		  packet: (self messageFor: anAddressPattern arguments: aCollection)
]

{ #category : 'sending' }
OSCJSender >> sendToIPAddress: aHostName port: aPortNumber bundle: aBundle [

	^ self sendToIPAddress: aHostName port: aPortNumber packet: aBundle
]

{ #category : 'sending' }
OSCJSender >> sendToIPAddress: aHostName port: aPortNumber message: aMessage [
	"Send to a different target than the connected one. Needs a connected sender (for its socket)."

	^ self sendToIPAddress: aHostName port: aPortNumber packet: aMessage
]

{ #category : 'private' }
OSCJSender >> sendToIPAddress: aHostName port: aPortNumber packet: aPacket [

	| address |
	self isConnected ifFalse: [ ^ false ].
	address := [ self resolve: aHostName ] on: Error do: [ :error | nil ].
	address ifNil: [ ^ false ].
	^ self sendBytesOf: aPacket to: address port: aPortNumber
]
