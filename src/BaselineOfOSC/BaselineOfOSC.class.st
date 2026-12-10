Class {
	#name : 'BaselineOfOSC',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfOSC',
	#package : 'BaselineOfOSC'
}

{ #category : 'baselines' }
BaselineOfOSC >> baseline: spec [
	<baseline>
	
	spec
		for: #pharo
		do: [ 
			spec
				package: 'OSC'.
			spec
				package: 'OSC-Tests'
				with: [ spec requires: #( 'OSC') ].
			"JUCE-style API (OSCJ* classes), independent of the legacy OSC package"
			spec package: 'OSC-JUCEStyle'.
			spec
				package: 'OSC-JUCEStyle-Tests'
				with: [ spec requires: #( 'OSC-JUCEStyle') ].
			"Spec2 monitor window, like the OSCMonitor of the JUCE tutorial"
			spec
				package: 'OSC-JUCEStyle-Monitor'
				with: [ spec requires: #( 'OSC-JUCEStyle') ].
			"default stays the legacy packages only: existing users load exactly what they always did"
			spec
				group: 'default' with: #( 'OSC' 'OSC-Tests' );
				group: 'JUCEStyle' with: #( 'OSC-JUCEStyle' );
				group: 'JUCEStyleMonitor' with: #( 'OSC-JUCEStyle' 'OSC-JUCEStyle-Monitor' );
				group: 'JUCEStyleTests' with: #( 'OSC-JUCEStyle' 'OSC-JUCEStyle-Tests' );
				group: 'all' with: #( 'default' 'JUCEStyleTests' 'JUCEStyleMonitor' ) ]
]
