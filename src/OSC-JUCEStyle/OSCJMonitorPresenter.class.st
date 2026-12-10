"
A Spec2 OSC monitor, the counterpart of the OSCMonitor of the JUCE tutorial. It listens on a UDP port and logs every OSC message and bundle received (whatever the address), as well as invalid packets.

	OSCJMonitorPresenter open.

Type a port, press Connect, and send something to that port, e.g. from an OSCJSender. Clear empties the log.
"
Class {
	#name : 'OSCJMonitorPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'receiver',
		'portField',
		'connectButton',
		'clearButton',
		'statusLabel',
		'logList',
		'log'
	],
	#category : 'OSC-JUCEStyle-Monitor',
	#package : 'OSC-JUCEStyle',
	#tag : 'Monitor'
}

{ #category : 'accessing' }
OSCJMonitorPresenter class >> defaultPort [

	^ 9001
]

{ #category : 'accessing' }
OSCJMonitorPresenter class >> maxLogSize [

	^ 1000
]

{ #category : 'world menu' }
OSCJMonitorPresenter class >> open [

	<script>
	^ self new open
]

{ #category : 'logging' }
OSCJMonitorPresenter >> addLine: aString [

	log add: Time now print24 , '  ' , aString.
	[ log size > self class maxLogSize ] whileTrue: [ log removeFirst ].
	logList items: log asArray.
	logList selectIndex: log size
]

{ #category : 'simple dialog helpers' }
OSCJMonitorPresenter >> alert: aString [

	UIManager default alert: aString title: 'OSC'
]

{ #category : 'actions' }
OSCJMonitorPresenter >> clearButtonClicked [

	log removeAll.
	logList items: #(  )
]

{ #category : 'actions' }
OSCJMonitorPresenter >> connect [

	| port |
	port := portField text trimBoth asInteger.
	(self isValidOscPort: port) ifFalse: [
		^ self alert: 'Error: you have entered an invalid UDP port number.' ].
	(receiver connectToPort: port)
		ifTrue: [ connectButton label: 'Disconnect' ]
		ifFalse: [ self alert: 'Error: could not connect to port ' , port printString ]
]

{ #category : 'actions' }
OSCJMonitorPresenter >> connectButtonClicked [

	receiver isConnected
		ifTrue: [ self disconnect ]
		ifFalse: [ self connect ].
	self updateConnectionStatusLabel
]

{ #category : 'layout' }
OSCJMonitorPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: (SpBoxLayout newLeftToRight
				   spacing: 4;
				   add: (self newLabel
					    label: 'UDP port:';
					    yourself)
				   expand: false;
				   add: portField width: 80;
				   add: connectButton expand: false;
				   add: clearButton expand: false;
				   yourself)
		  expand: false;
		  add: statusLabel expand: false;
		  add: logList;
		  yourself
]

{ #category : 'actions' }
OSCJMonitorPresenter >> disconnect [

	receiver disconnect
		ifTrue: [ connectButton label: 'Connect' ]
		ifFalse: [ self alert: 'An unknown error occurred while trying to disconnect from the UDP port.' ]
]

{ #category : 'initialization' }
OSCJMonitorPresenter >> initializePresenters [

	log := OrderedCollection new.
	receiver := OSCJReceiver new.
	portField := self newTextInput
		             text: self class defaultPort printString;
		             yourself.
	connectButton := self newButton
		                 label: 'Connect';
		                 action: [ self connectButtonClicked ];
		                 yourself.
	clearButton := self newButton
		               label: 'Clear';
		               action: [ self clearButtonClicked ];
		               yourself.
	statusLabel := self newLabel.
	logList := self newList.
	self updateConnectionStatusLabel.
	self setUpReceiver
]

{ #category : 'initialization' }
OSCJMonitorPresenter >> initializeWindow: aWindowPresenter [

	super initializeWindow: aWindowPresenter.
	aWindowPresenter
		title: 'OSC Monitor';
		initialExtent: 700 @ 400;
		whenClosedDo: [ receiver disconnect ]
]

{ #category : 'testing' }
OSCJMonitorPresenter >> isValidOscPort: anInteger [

	^ anInteger isInteger and: [ anInteger > 0 and: [ anInteger < 65536 ] ]
]

{ #category : 'accessing' }
OSCJMonitorPresenter >> receiver [

	^ receiver
]

{ #category : 'initialization' }
OSCJMonitorPresenter >> setUpReceiver [

	"Listeners run on the UI process by default, so they can update the presenter."
	receiver addListener: (OSCJBlockListener new
			 setMessageBlock: [ :message | self addLine: message printString ]
			 bundleBlock: [ :bundle | self addLine: bundle printString ];
			 yourself).
	receiver registerFormatErrorHandler: [ :bytes |
		UIManager default defer: [
			self addLine: 'Invalid OSC packet (' , bytes size printString , ' bytes)' ] ]
]

{ #category : 'initialization' }
OSCJMonitorPresenter >> updateConnectionStatusLabel [

	statusLabel label: (receiver isConnected
			 ifTrue: [ 'Status: Connected to UDP port ' , receiver port printString ]
			 ifFalse: [ 'Status: Disconnected' ])
]
