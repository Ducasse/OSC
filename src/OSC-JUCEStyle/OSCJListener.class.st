"
Base class for objects that receive OSC from an OSCJReceiver (counterpart of juce::OSCReceiver::Listener). Listeners must understand both oscMessageReceived: and oscBundleReceived:; this class provides do-nothing defaults.
Subclass and override what you need.
"
Class {
	#name : 'OSCJListener',
	#superclass : 'Object',
	#category : 'OSC-JUCEStyle-Network',
	#package : 'OSC-JUCEStyle',
	#tag : 'Network'
}

{ #category : 'receiving' }
OSCJListener >> oscBundleReceived: anOSCJBundle [
	"Called for each bundle received (and each nested bundle), before its messages. Does nothing by default."
]

{ #category : 'receiving' }
OSCJListener >> oscMessageReceived: anOSCJMessage [
	"Called for each message received, including messages inside bundles. Does nothing by default."
]
