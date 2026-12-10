Class {
	#name : 'OSCBundleTest',
	#superclass : 'TestCase',
	#category : 'OSC-Tests',
	#package : 'OSC-Tests'
}

{ #category : 'tests' }
OSCBundleTest >> testElementIsPrefixedByItsSize [
	| message bundle bytes |
	message := OSCMessage for: { '/test' . 99 }.
	bundle := OSCBundle for: { message }.
	bytes := bundle bytes.
	self assert: (bytes copyFrom: 17 to: 20) asInteger equals: message bytes size.
	self assert: (bytes copyFrom: 21 to: bytes size) equals: message bytes
]

{ #category : 'tests' }
OSCBundleTest >> testHeader [
	| bytes |
	bytes := (OSCBundle for: { OSCMessage for: { '/test' . 99 } }) bytes.
	self assert: (bytes first: 8) equals: #[35 98 117 110 100 108 101 0]
]

{ #category : 'tests' }
OSCBundleTest >> testNTPTimeStampHalfSecond [
	| time |
	time := (DateAndTime fromUnixTime: 0) + 500 milliSeconds.
	self assert: time asNTPTimeStamp equals: #[16r83 16rAA 16r7E 16r80 128 0 0 0]
]

{ #category : 'tests' }
OSCBundleTest >> testNTPTimeStampOfUnixEpoch [
	"Unix epoch is 2208988800 seconds after the NTP epoch (1900)."
	self
		assert: (DateAndTime fromUnixTime: 0) asNTPTimeStamp
		equals: #[16r83 16rAA 16r7E 16r80 0 0 0 0]
]

{ #category : 'tests' }
OSCBundleTest >> testNTPTimeStampWithLatencyAddsFiftyMilliseconds [
	"0.05 * 2^32 = 214748364.8 = 16r0CCCCCCC"
	self
		assert: (DateAndTime fromUnixTime: 0) asNTPTimeStampWithLatency
		equals: #[16r83 16rAA 16r7E 16r80 16r0C 16rCC 16rCC 16rCC]
]

{ #category : 'tests' }
OSCBundleTest >> testTimeTagIsCloseToNow [
	"No exact comparison with the clock: allow a couple of seconds of drift."
	| bytes seconds expected |
	bytes := (OSCBundle for: { OSCMessage for: { '/test' . 99 } }) bytes.
	seconds := (bytes copyFrom: 9 to: 12) asInteger.
	expected := DateAndTime now asUnixTime + 2208988800.
	self assert: (expected - seconds) abs <= 2
]
