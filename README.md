# OSC
Originally developed and license under MIT by Markus Gaelli and then Simon Holland. Now cleaned and maintained by S. Ducasse. If you want to take the responsibility to maintain it please be my guest.

[![Coverage Status](https://coveralls.io/repos/github//Ducasse/OSC/badge.svg?branch=master)](https://coveralls.io/github//Ducasse/OSC?branch=master)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)]()
[![Pharo version](https://img.shields.io/badge/Pharo-6.1-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-7.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-8.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-9.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-10.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-11.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-12.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-13.0-%23aac9ff.svg)](https://pharo.org/download)
[![Pharo version](https://img.shields.io/badge/Pharo-14.0-%23aac9ff.svg)](https://pharo.org/download)
<!-- [![Build status](https://ci.appveyor.com/api/projects/status/1wdnjvmlxfbml8qo?svg=true)](https://ci.appveyor.com/project/olekscode/dataframe)  -->

## Installation
The following script installs OSC in Pharo

```smalltalk
Metacello new
  baseline: 'OSC';
  repository: 'github://Ducasse/OSC/src';
  load.
```

## OSCJ: a JUCE-style API

OSCJ is a second API, modelled on the [JUCE `juce_osc` module](https://juce.com/tutorials/tutorial_osc_sender_receiver/). Its classes (`OSCJSender`, `OSCJReceiver`, `OSCJMessage`, `OSCJBundle`, ...) live in `OSC-JUCEStyle` and carry an `OSCJ` prefix, so they never clash with the legacy classes. The default group loads only the legacy packages.

```smalltalk
Metacello new
  baseline: 'OSC';
  repository: 'github://Ducasse/OSC/src';
  load: #('JUCEStyle').

sender := OSCJSender new.
sender connectTo: '127.0.0.1' port: 9001.
sender send: '/rotaryknob' with: 0.5.

receiver := OSCJReceiver new.
receiver connectToPort: 9001.
receiver onAddress: '/rotaryknob' do: [ :m | (m at: 1) float32 traceCr ].
```

- Why OSCJ exists: [doc/Why-OSCJ.md](doc/Why-OSCJ.md)
- Full tutorial and JUCE-to-Pharo mapping: [doc/Tutorial-OSC-Sender-Receiver.md](doc/Tutorial-OSC-Sender-Receiver.md)


