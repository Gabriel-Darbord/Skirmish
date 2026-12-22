"
I am a team as the team builder edits it: a name, three to five SkCharacterDrafts and a coach. I know nothing of views. The draft of a match is something else: SkMatchDraft.

I answer the SkTeam I make now (team), what keeps it from fighting (problems), and the source of the method that declares it (source), which is the code a player would write. save compiles that method: back in the method of the team I edit, else in a new class-side method of the class for new teams, made in its package when needed. From then on I edit the team of that method.

	(SkTeamDraft newIn: #MyTeams package: 'MyAIs') name: 'Night watch'; save.
	SkTeamDraft editing: (SkTeam all detect: [ :each | each name = 'Night watch' ])
"
Class {
	#name : 'SkTeamDraft',
	#superclass : 'Object',
	#instVars : [
		'name',
		'characters',
		'home',
		'selector',
		'newClassName',
		'newPackageName',
		'takenNames',
		'rewritesCode',
		'coach',
		'knownSource'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'testing' }
SkTeamDraft class >> canEdit: aTeam [
	"Whether a draft can edit aTeam: it was found by its method, which answers a team, though maybe one that cannot fight."

	^ aTeam method isNotNil and: [ aTeam hasFailed not ]
]

{ #category : 'accessing' }
SkTeamDraft class >> defaultCharacters [
	"The characters of a new team: one of each of the first kits."

	^ self possibleCharacters first: SkTeam fightersPerTeam
]

{ #category : 'instance creation' }
SkTeamDraft class >> editing: aTeam [
	"A draft of aTeam, to be saved back in its method (see canEdit:). Its characters are those its method answers now: the first ones, as many as a team may have, and new ones if they are too few to fight. Whether save would rewrite the method otherwise than it is written, rewritesCode says."

	| team drafts |
	team := SkTeam fromMethod: aTeam method.
	drafts := (team characters first: (team characters size min: SkTeam maxCharacters))
		          collect: [ :each | SkCharacterDraft of: each ]
		          as: Array.
	^ self new
		  setName: team name characters: drafts , (self defaultCharacters allButFirst: (drafts size min: SkTeam fightersPerTeam));
		  coach: team coach;
		  setHome: aTeam method methodClass selector: aTeam method selector;
		  noteTheCodeOf: aTeam method;
		  yourself
]

{ #category : 'accessing' }
SkTeamDraft class >> freeNameAmong: someTeams [
	"'My team', or 'My team 2' and so on if a team of someTeams has that name."

	| names candidate index |
	names := someTeams collect: [ :each | each name ] as: Set.
	candidate := 'My team'.
	index := 1.
	[ names includes: candidate ] whileTrue: [
			index := index + 1.
			candidate := 'My team ' , index printString ].
	^ candidate
]

{ #category : 'instance creation' }
SkTeamDraft class >> newIn: aClassName package: aPackageName [
	"A new team, named so that no team of the image has its name, to be saved in a new method of the class named aClassName, made in the package named aPackageName when needed."

	^ self new
		  setName: (self freeNameAmong: SkTeam all) characters: self defaultCharacters;
		  setNewClassName: aClassName package: aPackageName;
		  yourself
]

{ #category : 'private' }
SkTeamDraft class >> newTeamsClassNamed: aClassName in: aPackageName [

	| teamsClass |
	teamsClass := (Object << aClassName)
		              package: aPackageName;
		              install.
	teamsClass comment:
		'My class-side methods declare the teams made in the team builder of the game: each answers a team, and its pragma <skirmishTeam> tells SkTeam all to find it. A method can be changed by hand, or in the builder.'.
	^ teamsClass
]

{ #category : 'accessing' }
SkTeamDraft class >> possibleCharacters [
	"A character for each place of a team, its reserves included."

	^ {
		  (#Kara -> SkKit warrior).
		  (#Sol -> SkKit mage).
		  (#Mira -> SkKit cleric).
		  (#Finn -> SkKit ranger).
		  (#Nyx -> SkKit rogue) } collect: [ :each |
		  SkCharacterDraft named: each key asString kit: each value ai: SkCharacterDraft defaultAI ]
]

{ #category : 'accessing' }
SkTeamDraft class >> selectorFor: aName [
	"A unary selector made from aName: 'Night watch' gives #nightWatch. Only ASCII letters and digits count; a name without one, or one that starts with a digit or is a reserved word, starts with 'team'."

	| words selector |
	words := (aName collect: [ :each |
			          (each isAlphaNumeric and: [ each asInteger < 128 ])
				          ifTrue: [ each ]
				          ifFalse: [ $  ] ]) substrings.
	selector := String streamContents: [ :stream | words do: [ :each | stream nextPutAll: each capitalized ] ].
	(selector isEmpty or: [ selector first isDigit or: [ #( 'Self' 'Super' 'True' 'False' 'Nil' 'ThisContext' ) includes: selector ] ])
		ifTrue: [ selector := 'team' , selector ].
	^ (selector first asLowercase asString , selector allButFirst) asSymbol
]

{ #category : 'editing' }
SkTeamDraft >> addReserve [
	"Add a character that has none of the names of the others. Answer it."

	| names new |
	self canAddReserve ifFalse: [ ^ self error: 'The team is full' ].
	names := characters collect: [ :each | each name ] as: Set.
	new := self class possibleCharacters detect: [ :each | (names includes: each name) not ].
	characters := characters copyWith: new.
	^ new
]

{ #category : 'testing' }
SkTeamDraft >> canAddReserve [

	^ characters size < SkTeam maxCharacters
]

{ #category : 'testing' }
SkTeamDraft >> canRemoveCharacter [
	"Whether I have more characters than fight a match."

	^ characters size > SkTeam fightersPerTeam
]

{ #category : 'accessing' }
SkTeamDraft >> characters [
	"My SkCharacterDrafts."

	^ characters
]

{ #category : 'accessing' }
SkTeamDraft >> coach [
	"The class of the coach who will play the team's drafts."

	^ coach
]

{ #category : 'editing' }
SkTeamDraft >> coach: aCoachClass [

	coach := aCoachClass
]

{ #category : 'testing' }
SkTeamDraft >> declares: aTeam [
	"Whether aTeam is the team of my method."

	home ifNil: [ ^ false ].
	^ home compiledMethodAt: selector ifPresent: [ :each | each == aTeam method ] ifAbsent: [ false ]
]

{ #category : 'testing' }
SkTeamDraft >> hasCoach [
	"Whether my coach is one of the image, not removed since I took it."

	^ SkCoach all includes: coach
]

{ #category : 'initialization' }
SkTeamDraft >> initialize [

	super initialize.
	coach := SkCoach
]

{ #category : 'testing' }
SkTeamDraft >> isChangedElsewhere [
	"Whether my method is no longer as I read it or last wrote it: someone changed it in a browser, say. save would lose that change."

	^ self isSaved and: [ home compiledMethodAt: selector ifPresent: [ :each | each sourceCode ~= knownSource ] ifAbsent: [ false ] ]
]

{ #category : 'testing' }
SkTeamDraft >> isSaved [
	"Whether I have a method: that of the team I edit, or the one save made."

	^ home isNotNil
]

{ #category : 'accessing' }
SkTeamDraft >> methodName [
	"Where save puts my method, such as 'MyTeams class>>nightWatch'."

	^ (self isSaved
		   ifTrue: [ home name ]
		   ifFalse: [ newClassName , ' class' ]) , '>>' , self selector
]

{ #category : 'accessing' }
SkTeamDraft >> name [

	^ name
]

{ #category : 'editing' }
SkTeamDraft >> name: aString [

	name := aString
]

{ #category : 'private' }
SkTeamDraft >> newTeamsClass [
	"The class for new teams, made in its package if it does not exist yet."

	^ self class environment
		  at: newClassName
		  ifPresent: [ :each |
				  each isClass
					  ifTrue: [ each ]
					  ifFalse: [ self error: newClassName , ' is no class' ] ]
		  ifAbsent: [ self class newTeamsClassNamed: newClassName in: newPackageName ]
]

{ #category : 'editing' }
SkTeamDraft >> nextCoach [
	"Take the coach that comes after mine among those of the image."

	| all |
	all := SkCoach all.
	coach := all at: (all indexOf: coach) \\ all size + 1
]

{ #category : 'initialization' }
SkTeamDraft >> noteTheCodeOf: aMethod [
	"Keep the source of aMethod, which declares my team, and note whether save would write it otherwise than it is written now."

	knownSource := aMethod sourceCode.
	rewritesCode := (OCParser parseMethod: knownSource) formattedCode ~= self source
]

{ #category : 'printing' }
SkTeamDraft >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' of ';
		print: name
]

{ #category : 'accessing' }
SkTeamDraft >> problems [
	"What keeps save from writing my method, then what else keeps the team I make now from fighting, for a person to read."

	| saving |
	saving := self saveProblems.
	self hasCoach ifFalse: [ ^ saving ].
	^ saving , (self team problems copyWithoutAll: saving)
]

{ #category : 'editing' }
SkTeamDraft >> remove: aCharacterDraft [

	self canRemoveCharacter ifFalse: [ ^ self error: 'The team would have too few characters' ].
	characters := characters copyWithout: aCharacterDraft
]

{ #category : 'testing' }
SkTeamDraft >> rewritesCode [
	"Whether save would rewrite a method that the builder did not write as it is: its comments, and what the builder cannot show, such as a sixth character or a kit or an AI the game does not know, would be lost."

	^ rewritesCode
]

{ #category : 'saving' }
SkTeamDraft >> save [
	"Compile my method, in the protocol it had if it had one, and answer it. From then on, I edit the team it declares. Signal an error if one of my saveProblems stops it."

	| classSide newSelector protocol |
	self saveProblems ifNotEmpty: [ :problems | ^ self error: problems first ].
	newSelector := self selector.
	classSide := self isSaved
		             ifTrue: [ home ]
		             ifFalse: [ self newTeamsClass class ].
	protocol := classSide compiledMethodAt: newSelector ifPresent: [ :each | each protocolName ] ifAbsent: [ 'teams' ].
	classSide compile: self source classified: protocol.
	self setHome: classSide selector: newSelector.
	self noteTheCodeOf: home >> selector.
	^ home >> selector
]

{ #category : 'accessing' }
SkTeamDraft >> saveProblems [
	"What keeps save from writing my method. A team with no name, or with the name of another team, would fail, and leave the teams of the arena with the other; a removed class would hide the team, or leave its method without an AI or a coach; and a change made elsewhere would be lost."

	^ Array streamContents: [ :stream |
			  name trimBoth ifEmpty: [ stream nextPut: 'The team has no name' ].
			  (self takenNames includes: name) ifTrue: [ stream nextPut: ('Another team is named {1}' format: { name }) ].
			  (self isSaved and: [ home isObsolete ]) ifTrue: [
				  stream nextPut: ('The class of {1} was removed' format: { self methodName }) ].
			  self isChangedElsewhere ifTrue: [
				  stream nextPut: ('{1} was changed elsewhere since: edit the team again from the menu' format: { self methodName }) ].
			  self hasCoach ifFalse: [ stream nextPut: 'The coach was removed: choose another' ].
			  characters do: [ :each | each character hasAI ifFalse: [ stream nextPut: each character noAIProblem ] ] ]
]

{ #category : 'accessing' }
SkTeamDraft >> selector [
	"The selector of my method: that of the team I edit, else one made from my name that the class for new teams does not answer yet."

	| classSide base candidate index |
	self isSaved ifTrue: [ ^ selector ].
	classSide := self class environment at: newClassName ifPresent: [ :each | each class ] ifAbsent: [ Object class ].
	base := self class selectorFor: name.
	candidate := base.
	index := 1.
	[ classSide canUnderstand: candidate ] whileTrue: [
			index := index + 1.
			candidate := (base , index printString) asSymbol ].
	^ candidate
]

{ #category : 'initialization' }
SkTeamDraft >> setHome: aClassSide selector: aSelector [

	home := aClassSide.
	selector := aSelector
]

{ #category : 'initialization' }
SkTeamDraft >> setName: aName characters: someDrafts [

	name := aName.
	characters := someDrafts asArray.
	rewritesCode := false
]

{ #category : 'initialization' }
SkTeamDraft >> setNewClassName: aClassName package: aPackageName [

	newClassName := aClassName.
	newPackageName := aPackageName
]

{ #category : 'accessing' }
SkTeamDraft >> source [
	"The source of my method, as a player would write it."

	^ (OCParser parseMethod: ('{1}
	<skirmishTeam>
	^ SkTeam named: {2} characters: \{ {3} \}{4}' format: {
				    self selector.
				    name printString.
				    ('. ' join: (characters collect: [ :each | each source ])).
				    (coach == SkCoach
					     ifTrue: [ '' ]
					     ifFalse: [ ' coach: ' , coach name ]) })) formattedCode
]

{ #category : 'accessing' }
SkTeamDraft >> takenNames [
	"The names of the other teams of the image, as they were when I first needed them: running every team's method at each key would be slow."

	^ takenNames ifNil: [ takenNames := (SkTeam all reject: [ :each | self declares: each ]) collect: [ :each | each name ] as: Set ]
]

{ #category : 'accessing' }
SkTeamDraft >> team [
	"The team I make now. It has no name while I have none."

	^ SkTeam named: (name ifEmpty: [ '?' ]) characters: (characters collect: [ :each | each character ]) coach: coach
]
