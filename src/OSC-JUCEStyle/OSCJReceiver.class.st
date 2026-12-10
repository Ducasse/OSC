"
Listens on a UDP port for OSC messages and bundles and hands them to listeners. Counterpart of juce::OSCReceiver.

	receiver := OSCJReceiver new.
	receiver connectToPort: 9001.
	receiver onAddress: '/juce/rotaryknob' do: [ :message | message at: 1 ].
	receiver addListener: aListener.            ""every message and bundle""
	receiver addListener: aListener forAddress: '/juce/fader'.
	receiver disconnect.

Listeners are objects implementing oscMessageReceived: and oscBundleReceived:; subclass OSCJListener, which provides do-nothing defaults for both. A listener added for an OSCJAddress only gets messages whose address pattern matches that address (wildcards in the incoming pattern are honoured). Bundles are delivered as in JUCE: oscBundleReceived: for the bundle, then each element in order, nested bundles included, so messages inside bundles reach message listeners too.

Delivery thread (the counterpart of JUCE's MessageLoopCallback / RealtimeCallback): by default listeners run in the Pharo UI process (deliverOnUIThread); deliverRealtime calls them straight from the receiving process, which is faster and lower latency but must not touch Morphic.

Malformed datagrams are dropped; registerFormatErrorHandler: lets you see their bytes. connectToSocket: lets you use a socket you bound yourself (it is not closed by disconnect).
"
Class {
	#name : 'OSCJReceiver',
	#superclass : 'Object',
	#instVars : [
		'socket',
		'ownsSocket',
		'process',
		'listeners',
		'addressListeners',
		'formatErrorHandler',
		'deliversOnUIThread',
		'mutex'
	],
	#category : 'OSC-JUCEStyle-Network',
	#package : 'OSC-JUCEStyle',
	#tag : 'Network'
}

{ #category : 'accessing' }
OSCJReceiver class >> receiveBufferSize [
	^ 65536
]

{ #category : 'listeners' }
OSCJReceiver >> addListener: aListener [
	"aListener gets every message and bundle."

	mutex critical: [ listeners add: aListener ].
	^ aListener
]

{ #category : 'listeners' }
OSCJReceiver >> addListener: aListener forAddress: anAddressOrString [
	"aListener only gets messages whose address pattern matches the address (an OSCJAddress, or a String that is made into one)."

	| address |
	address := anAddressOrString isString
		           ifTrue: [ OSCJAddress fromString: anAddressOrString ]
		           ifFalse: [ anAddressOrString ].
	mutex critical: [ addressListeners add: aListener -> address ].
	^ aListener
]

{ #category : 'connecting' }
OSCJReceiver >> connectToPort: aPortNumber [
	"Bind a UDP socket to the port (0 picks a free one, see port) and start receiving. Answer true on success."

	self disconnect.
	^ [
	  Socket initializeNetwork.
	  self startReceivingOn: (Socket newUDP setPort: aPortNumber; yourself) owned: true.
	  true ]
		  on: Error
		  do: [ :error |
			  self disconnect.
			  false ]
]

{ #category : 'connecting' }
OSCJReceiver >> connectToSocket: aSocket [
	"Receive on an existing, already bound UDP socket (not closed by disconnect). Answer true on success."

	self disconnect.
	^ [
	  self startReceivingOn: aSocket owned: false.
	  true ]
		  on: Error
		  do: [ :error |
			  self disconnect.
			  false ]
]

{ #category : 'private' }
OSCJReceiver >> deliver: aPacket [

	deliversOnUIThread
		ifTrue: [ UIManager default defer: [ self dispatch: aPacket ] ]
		ifFalse: [
			[ self dispatch: aPacket ]
				on: Error
				do: [ :error | ('OSC listener failed: ' , error messageText asString) traceCr ] ]
]

{ #category : 'delivery' }
OSCJReceiver >> deliverOnUIThread [
	"Default: listeners run in the UI process, so they can safely use Morphic."

	deliversOnUIThread := true
]

{ #category : 'delivery' }
OSCJReceiver >> deliverRealtime [
	"Listeners run in the receiving process, with minimal latency. Do not touch Morphic from them."

	deliversOnUIThread := false
]

{ #category : 'connecting' }
OSCJReceiver >> disconnect [
	"Stop receiving and close the socket if this receiver created it. Answer true if it was connected."

	| wasConnected |
	wasConnected := self isConnected.
	process ifNotNil: [ process terminate ].
	process := nil.
	[ (socket notNil and: [ ownsSocket ]) ifTrue: [ socket closeAndDestroy ] ]
		ensure: [ socket := nil ].
	^ wasConnected

]

{ #category : 'private' }
OSCJReceiver >> dispatch: aPacket [

	| snapshot allListeners byAddress |
	snapshot := mutex critical: [
			            {
				            listeners copy.
				            addressListeners copy } ].
	allListeners := snapshot first.
	byAddress := snapshot last.
	aPacket isBundle
		ifTrue: [ self dispatchBundle: aPacket to: allListeners addressed: byAddress ]
		ifFalse: [ self dispatchMessage: aPacket to: allListeners addressed: byAddress ]
]

{ #category : 'private' }
OSCJReceiver >> dispatchBundle: aBundle to: allListeners addressed: byAddress [

	allListeners do: [ :each | each oscBundleReceived: aBundle ].
	aBundle do: [ :element |
			element isBundle
				ifTrue: [ self dispatchBundle: element to: allListeners addressed: byAddress ]
				ifFalse: [ self dispatchMessage: element to: allListeners addressed: byAddress ] ]
]

{ #category : 'private' }
OSCJReceiver >> dispatchMessage: aMessage to: allListeners addressed: byAddress [

	allListeners do: [ :each | each oscMessageReceived: aMessage ].
	byAddress do: [ :association |
		(aMessage addressPattern matches: association value) ifTrue: [
			association key oscMessageReceived: aMessage ] ]
]

{ #category : 'private' }
OSCJReceiver >> handleDatagram: someBytes [

	| packet |
	packet := [ OSCJDecoder decode: someBytes ]
		          on: OSCJFormatError
		          do: [ :error |
			          formatErrorHandler ifNotNil: [ formatErrorHandler value: someBytes ].
			          ^ self ].
	self deliver: packet
]

{ #category : 'initialization' }
OSCJReceiver >> initialize [

	super initialize.
	listeners := OrderedCollection new.
	addressListeners := OrderedCollection new.
	deliversOnUIThread := true.
	mutex := Semaphore forMutualExclusion
]

{ #category : 'testing' }
OSCJReceiver >> isConnected [

	^ process notNil and: [ socket notNil ]
]

{ #category : 'listeners' }
OSCJReceiver >> onAddress: anAddressOrString do: aOneArgBlock [
	"Run the block with each message matching the address. Answers the listener, to be removed with removeListener:."

	^ self
		  addListener: (OSCJBlockListener onMessage: aOneArgBlock)
		  forAddress: anAddressOrString
]

{ #category : 'listeners' }
OSCJReceiver >> onMessage: aOneArgBlock [
	"Run the block with every message received. Answers the listener, to be removed with removeListener:."

	^ self addListener: (OSCJBlockListener onMessage: aOneArgBlock)
]

{ #category : 'accessing' }
OSCJReceiver >> port [
	"The local UDP port being listened on, or nil when not connected."

	^ socket ifNotNil: [ socket localPort ]
]

{ #category : 'private' }
OSCJReceiver >> receiveLoop [

	| buffer result ready |
	buffer := ByteArray new: self class receiveBufferSize.
	[ socket notNil and: [ socket isValid ] ] whileTrue: [
		ready := true.
		socket
			waitForDataFor: 1
			ifClosed: [ ready := false. ^ self ]
			ifTimedOut: [ ready := false ].
		ready ifTrue: [
			result := socket receiveUDPDataInto: buffer.
			result first > 0 ifTrue: [
				self handleDatagram: (buffer copyFrom: 1 to: result first) ] ] ]
]

{ #category : 'listeners' }
OSCJReceiver >> registerFormatErrorHandler: aOneArgBlock [
	"The block gets the bytes (a ByteArray) of each datagram that could not be decoded. It runs in the receiving process."

	formatErrorHandler := aOneArgBlock
]

{ #category : 'listeners' }
OSCJReceiver >> removeListener: aListener [
	"Remove every registration of the listener, with or without an address."

	mutex critical: [
		listeners remove: aListener ifAbsent: [  ].
		addressListeners removeAll: (addressListeners select: [ :each | each key == aListener ]) ]
]

{ #category : 'private' }
OSCJReceiver >> startReceivingOn: aSocket owned: aBoolean [

	socket := aSocket.
	ownsSocket := aBoolean.
	process := [ self receiveLoop ] forkAt: Processor userBackgroundPriority named: 'OSCJReceiver'
]
