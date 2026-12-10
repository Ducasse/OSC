"
An OSCJListener made of blocks: what OSCJReceiver>>onMessage: and onAddress:do: register. Keep the answered listener if you want to removeListener: it later.
"
Class {
	#name : 'OSCJBlockListener',
	#superclass : 'OSCJListener',
	#instVars : [
		'messageBlock',
		'bundleBlock'
	],
	#category : 'OSC-JUCEStyle-Network',
	#package : 'OSC-JUCEStyle',
	#tag : 'Network'
}

{ #category : 'instance creation' }
OSCJBlockListener class >> onBundle: aOneArgBlock [

	^ self new setMessageBlock: nil bundleBlock: aOneArgBlock
]

{ #category : 'instance creation' }
OSCJBlockListener class >> onMessage: aOneArgBlock [

	^ self new setMessageBlock: aOneArgBlock bundleBlock: nil
]

{ #category : 'receiving' }
OSCJBlockListener >> oscBundleReceived: anOSCJBundle [

	bundleBlock ifNotNil: [ bundleBlock value: anOSCJBundle ]
]

{ #category : 'receiving' }
OSCJBlockListener >> oscMessageReceived: anOSCJMessage [

	messageBlock ifNotNil: [ messageBlock value: anOSCJMessage ]
]

{ #category : 'initialization' }
OSCJBlockListener >> setMessageBlock: aMessageBlock bundleBlock: aBundleBlock [

	messageBlock := aMessageBlock.
	bundleBlock := aBundleBlock
]
