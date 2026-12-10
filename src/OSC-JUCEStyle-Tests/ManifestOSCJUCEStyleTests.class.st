"
Please describe the package using the class comment of the included manifest class. The manifest class also includes other additional metadata for the package. These meta data are used by other tools such as the SmalllintManifestChecker and the critics Browser
"
Class {
	#name : 'ManifestOSCJUCEStyleTests',
	#superclass : 'PackageManifest',
	#category : 'OSC-JUCEStyle-Tests-Manifest',
	#package : 'OSC-JUCEStyle-Tests',
	#tag : 'Manifest'
}

{ #category : 'code-critics' }
ManifestOSCJUCEStyleTests class >> ruleTempsReadBeforeWrittenRuleV1FalsePositive [

	<ignoreForCoverage>
	^ #(#(#(#RGMethodDefinition #(#OSCJLoopbackTest #testRealtimeDeliveryRunsInReceivingProcess #false)) #'2026-12-10T21:12:38.959634+01:00') )
]
