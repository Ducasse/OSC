"
A concrete OSC address, like '/synth/1/freq': what an OSCJAddressPattern is matched against, for example to register a listener on an OSCJReceiver.
Counterpart of juce::OSCAddress. Same rules as an address pattern, but wildcard characters (* ? [ ] { } ,) are not allowed.
"
Class {
	#name : 'OSCJAddress',
	#superclass : 'OSCJAddressPattern',
	#category : 'OSC-JUCEStyle-Values',
	#package : 'OSC-JUCEStyle',
	#tag : 'Values'
}

{ #category : 'accessing' }
OSCJAddress class >> disallowedCharacters [
	^ ' #*,?/[]{}'
]
