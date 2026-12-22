"
I test where Skirmish finds the Tactics toolkit it is built on.
"
Class {
	#name : 'SkBaselineTest',
	#superclass : 'TestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkBaselineTest >> testACheckoutOfTacticsNextToSkirmishIsUsed [

	| directory |
	directory := FileLocator temp asFileReference / UUID new asString36.
	(directory / 'Tactics' / 'src') ensureCreateDirectory.
	[
		#( 'tonel://' 'gitlocal://' ) do: [ :scheme |
				self
					assert: (BaselineOfSkirmish new tacticsRepositoryNextTo: scheme , (directory / 'Skirmish' / 'src') fullName)
					equals: scheme , (directory / 'Tactics' / 'src') fullName ] ] ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
SkBaselineTest >> testTacticsComesFromGitHub [

	#( 'github://Gabriel-Darbord/Skirmish:main/src' 'tonel:///nowhere/Skirmish/src' ) do: [ :each |
			self assert: (BaselineOfSkirmish new tacticsRepositoryNextTo: each) equals: 'github://Gabriel-Darbord/Tactics:main/src' ]
]
