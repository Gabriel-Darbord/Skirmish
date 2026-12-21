"
I load Skirmish, a tactics arena game, built on the Tactics toolkit.

Groups:
- Core: the engine. It loads Tactics' Core and no Bloc, for fights without a window.
- Tests: the engine's tests.
- View: the IsoTiles view; it loads Tactics' View, IsoTiles and Bloc.
- ViewTests: the view's tests. They use Bloc's BlSpaceTestCase and the engine tests' SkBlockAI.
- default: all four.

Until Tactics has a remote, check it out next to Skirmish (see tacticsRepositoryFor:), then:

	Metacello new
		baseline: 'Skirmish';
		repository: 'tonel:///path/to/Skirmish/src';
		load.

Then play:

	SkGameView open
"
Class {
	#name : 'BaselineOfSkirmish',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfSkirmish',
	#package : 'BaselineOfSkirmish'
}

{ #category : 'baselines' }
BaselineOfSkirmish >> baseline: spec [
	"Skirmish is the game, built on the Tactics toolkit. The engine needs the toolkit's Core only, so a fight without a window loads no Bloc."

	<baseline>
	| tactics |
	tactics := self tacticsRepositoryFor: spec.
	spec for: #common do: [
			spec postLoadDoIt: #stopZincLoggingToTranscript.
			spec
				baseline: 'Tactics' with: [ spec loads: #( 'Core' ) from: tactics ];
				project: 'TacticsView' copyFrom: 'Tactics' with: [ spec loads: #( 'View' ) ];
				baseline: 'IsoTiles' with: [
						spec
							repository: 'github://Ducasse/IsoTiles:master/src';
							loads: #( 'Core' ) ];
				baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:v3.2.0/src' ].
			spec
				package: 'Skirmish-Engine' with: [ spec requires: #( 'Tactics' ) ];
				package: 'Skirmish-Engine-Tests' with: [ spec requires: #( 'Skirmish-Engine' ) ];
				package: 'Skirmish-View' with: [ spec requires: #( 'Skirmish-Engine' 'TacticsView' 'IsoTiles' ) ];
				package: 'Skirmish-View-Tests' with: [ spec requires: #( 'Skirmish-View' 'Skirmish-Engine-Tests' 'Bloc' ) ].
			spec
				group: 'Core' with: #( 'Skirmish-Engine' );
				group: 'Tests' with: #( 'Skirmish-Engine-Tests' );
				group: 'View' with: #( 'Skirmish-View' );
				group: 'ViewTests' with: #( 'Skirmish-View-Tests' );
				group: 'default' with: #( 'Core' 'Tests' 'View' 'ViewTests' ) ]
]

{ #category : 'actions' }
BaselineOfSkirmish >> stopZincLoggingToTranscript [
	"Loading Bloc downloads fonts with ZnClient>>logToTranscript, which turns Zinc's logging to the Transcript on for the whole image, and never off. A headless image saved while it serves an HTTP request then dies at its next start: printing a ZnServerConnectionClosedEvent whose address is nil fails, and a headless image quits on an unhandled error."

	ZnLogEvent stopLoggingToTranscript
]

{ #category : 'baselines' }
BaselineOfSkirmish >> tacticsRepositoryFor: spec [
	"Tactics has no remote yet: it loads from its checkout next to Skirmish's. Loaded from tonel:///a/b/Skirmish/src, I answer tonel:///a/b/Tactics/src, and the same for gitlocal://, as Iceberg loads. From anywhere else, I cannot tell where Tactics is."

	| url scheme skirmish |
	url := self packageRepositoryURLForSpec: spec.
	scheme := #( 'tonel://' 'gitlocal://' ) detect: [ :each | url beginsWith: each ] ifNone: [
			          self error: 'Skirmish was loaded from "' , url
				          ,
				          '": Tactics has no remote yet, so check it out next to Skirmish and load Skirmish from its checkout, with tonel:// or gitlocal://' ].
	skirmish := (url allButFirst: scheme size) asFileReference.
	^ scheme , (skirmish parent parent / 'Tactics' / 'src') fullName
]
