"
I am a mission of the story: a small company against more enemies, on a large and uneven map. My briefing is the text before the fight, my closing the one after it is won. A person plays me by hand, or has AIs play me.

SkMission all gives the missions in the order of the story, by their <mission: n> pragma.
"
Class {
	#name : 'SkMission',
	#superclass : 'SkScenario',
	#category : 'Skirmish-Engine-Scenarios',
	#package : 'Skirmish-Engine',
	#tag : 'Scenarios'
}

{ #category : 'finding' }
SkMission class >> declaration [

	^ #mission:
]

{ #category : 'building' }
SkMission class >> foe: aName kit: aKit hp: aNumber at: aCell ai: anAIClass [
	"An enemy with the standard build of aKit, and aNumber HP at most: less than its kit's for the many, more for a captain."

	^ ((aKit fighterNamed: aName team: #blue at: aCell)
		   maxHp: aNumber;
		   yourself) -> anAIClass
]

{ #category : 'company' }
SkMission class >> islaAt: aCell [

	^ (SkKit mage fighterNamed: 'Isla' team: #red at: aCell) -> SkMageAI
]

{ #category : 'instance creation' }
SkMission class >> named: aString rows: someRows grounds: someGroundRows biome: aBiome beacons: someCells cast: aCastBlock [

	^ self
		  named: aString
		  terrain: [
				  (SkTerrain rows: someRows grounds: someGroundRows)
					  biome: aBiome;
					  beacons: someCells sight: nil;
					  yourself ]
		  cast: aCastBlock
]

{ #category : 'instance creation' }
SkMission class >> named: aString rows: someRows grounds: someGroundRows biome: aBiome cast: aCastBlock [

	^ self
		  named: aString
		  rows: someRows
		  grounds: someGroundRows
		  biome: aBiome
		  beacons: #(  )
		  cast: aCastBlock
]

{ #category : 'company' }
SkMission class >> nessaAt: aCell [

	^ (SkKit cleric fighterNamed: 'Nessa' team: #red at: aCell) -> SkHealerAI
]

{ #category : 'company' }
SkMission class >> odoAt: aCell [

	^ (SkKit warrior fighterNamed: 'Odo' team: #red at: aCell) -> SkBruteAI
]

{ #category : 'company' }
SkMission class >> piaAt: aCell [

	^ (SkKit rogue fighterNamed: 'Pia' team: #red at: aCell) -> SkBruteAI
]

{ #category : 'missions' }
SkMission class >> theCinderGate [

	<mission: 6>
	^ (self
		   named: 'The cinder gate'
		   rows:
			   #( '00000000000000000' '00000012100000000' '00000000000001000' '00000000000022222' '00000000000023332' '00000000000123432'
			      '00000000000023332' '00000000000022222' '00000000000001000' '00000012100000000' '00000000000000000' )
		   grounds:
			   #( '....k.......l....' '..........k......' '.........ll......' '....l.....l.k....' '...ll.....l......' '.................'
			      '...ll.....l......' '....l.....l.k....' '.........ll......' '..........k......' '....k.......l....' )
		   biome: #volcano
		   cast: [
				   {
					   (self odoAt: 2 @ 6).
					   (self wynAt: 1 @ 5).
					   (self islaAt: 1 @ 7).
					   (self nessaAt: 1 @ 6).
					   (self piaAt: 2 @ 4).
					   (self
						    foe: 'Vesk'
						    kit: SkKit guardian
						    hp: 28
						    at: 15 @ 6
						    ai: SkSentryAI).
					   (self
						    foe: 'Grim'
						    kit: SkKit warrior
						    hp: 14
						    at: 9 @ 6
						    ai: SkSentryAI).
					   (self
						    foe: 'Hob'
						    kit: SkKit rogue
						    hp: 10
						    at: 8 @ 2
						    ai: SkSentryAI).
					   (self
						    foe: 'Tam'
						    kit: SkKit ranger
						    hp: 10
						    at: 8 @ 10
						    ai: SkSentryAI).
					   (self
						    foe: 'Murk'
						    kit: SkKit mage
						    hp: 10
						    at: 13 @ 5
						    ai: SkSentryAI).
					   (self
						    foe: 'Dob'
						    kit: SkKit sapper
						    hp: 10
						    at: 13 @ 7
						    ai: SkSentryAI).
					   (self
						    foe: 'Fay'
						    kit: SkKit cleric
						    hp: 12
						    at: 16 @ 6
						    ai: SkSentryAI) } ])
		  aims: {
				  (SkFallAim team: #red fighter: 'Vesk').
				  (SkHoldOutAim team: #blue round: 12) };
		  briefing:
			  'Vesk''s forge lies behind the lava. He wants the road dark so that nobody sees what he brings through at night. After round 12 his carts are gone, and he with them.';
		  closing: 'Vesk''s carts stand in the light of every lamp of the road. The company goes home, one beacon at a time.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new.
				  (SkWinByRoundGoal round: 7) };
		  yourself
]

{ #category : 'missions' }
SkMission class >> theFord [

	<mission: 1>
	^ (self
		   named: 'The ford'
		   rows: #( '00000~~0000' '000000~0000' '00000000000' '000000~0010' '00000~~0110' '00000~00000' '00000000000' '00000~~0000' )
		   grounds: #( '..b.....b..' '...........' '...........' '..b........' '........k..' '...........' '...........' '..b.....b..' )
		   biome: #meadow
		   cast: [
				   {
					   (self odoAt: 1 @ 3).
					   (self wynAt: 1 @ 6).
					   (self
						    foe: 'Grim'
						    kit: SkKit warrior
						    hp: 16
						    at: 9 @ 3
						    ai: SkSentryAI).
					   (self
						    foe: 'Hob'
						    kit: SkKit rogue
						    hp: 11
						    at: 9 @ 7
						    ai: SkSentryAI).
					   (self
						    foe: 'Rusk'
						    kit: SkKit ranger
						    hp: 10
						    at: 10 @ 5
						    ai: SkSentryAI) } ])
		  briefing:
			  'The beacons of the high road have gone out, one after the other. Odo and Wyn of the Lamp Company set out to light them again. At the first river, three men guard the crossings, and they do not say for whom.';
		  closing:
			  'One of the three talks: a man named Vesk pays them for every lamp they put out. Beyond the river, smoke rises from the mill.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new };
		  yourself
]

{ #category : 'missions' }
SkMission class >> theMillHill [

	<mission: 2>
	^ (self
		   named: 'The mill hill'
		   rows:
			   #( '0000000000000' '0000000000000' '0000222220000' '0000233320000' '0001233321000' '0000233320000' '0000222220000'
			      '0000000000000' '0000000000000' )
		   grounds:
			   #( '.............' '.............' '.....k.k.....' '.............' '.............' '.............' '.....k.k.....'
			      '.............' '.............' )
		   biome: #meadow
		   cast: [
				   {
					   (self odoAt: 6 @ 5).
					   (self wynAt: 7 @ 4).
					   (self nessaAt: 7 @ 5).
					   (self
						    foe: 'Grim'
						    kit: SkKit warrior
						    hp: 13
						    at: 1 @ 3
						    ai: SkTacticianAI).
					   (self
						    foe: 'Hob'
						    kit: SkKit rogue
						    hp: 10
						    at: 1 @ 7
						    ai: SkTacticianAI).
					   (self
						    foe: 'Rusk'
						    kit: SkKit warrior
						    hp: 13
						    at: 13 @ 3
						    ai: SkTacticianAI).
					   (self
						    foe: 'Murk'
						    kit: SkKit ranger
						    hp: 9
						    at: 7 @ 1
						    ai: SkTacticianAI).
					   (self
						    foe: 'Dob'
						    kit: SkKit ranger
						    hp: 9
						    at: 7 @ 9
						    ai: SkTacticianAI) } ])
		  aims: { (SkHoldOutAim team: #red round: 5) };
		  briefing:
			  'Nessa, the lamp keeper of the mill, is alone on her hill, and Vesk''s men come from every side. The village will send help, but not before round 5 ends. Two paths lead up, and the rest is cliff. Keep the hill until then.';
		  closing:
			  'The men of the village come up the hill with forks and torches, and Vesk''s men run. Nessa has kept a flame from the last beacon alive in a lantern. It must reach the gate of the marsh.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new };
		  yourself
]

{ #category : 'missions' }
SkMission class >> theReedRoad [

	<mission: 3>
	^ (self
		   named: 'The reed road'
		   rows:
			   #( '00000~~0000000000' '0000~~000000~~000' '00000000~~0000000' '000~~000~~000~000' '000~~0000000~~000' '00000000~0000~000'
			      '0000~~00~~0000000' '00000~00000~~0000' '0000000000000~000' )
		   grounds:
			   #( '..r......r.....r.' '..............r..' '.....r......r....' '..........r......' '......g..g.......' '..r.........r....'
			      '..........r....r.' '.......r.........' '..r......g....r..' )
		   biome: #marsh
		   cast: [
				   {
					   (self odoAt: 2 @ 4).
					   (self wynAt: 1 @ 3).
					   (self islaAt: 1 @ 7).
					   (self nessaAt: 1 @ 5).
					   (self
						    foe: 'Grim'
						    kit: SkKit warrior
						    hp: 15
						    at: 8 @ 5
						    ai: SkSentryAI).
					   (self
						    foe: 'Hob'
						    kit: SkKit rogue
						    hp: 11
						    at: 10 @ 2
						    ai: SkSentryAI).
					   (self
						    foe: 'Murk'
						    kit: SkKit sapper
						    hp: 11
						    at: 10 @ 9
						    ai: SkSentryAI).
					   (self
						    foe: 'Tam'
						    kit: SkKit ranger
						    hp: 11
						    at: 15 @ 3
						    ai: SkSentryAI).
					   (self
						    foe: 'Dob'
						    kit: SkKit warrior
						    hp: 15
						    at: 15 @ 7
						    ai: SkSentryAI) } ])
		  aims: {
				  (SkReachAim
					   team: #red
					   fighter: 'Nessa'
					   cells: {
							   (17 @ 4).
							   (17 @ 5).
							   (17 @ 6) }
					   place: 'the gate').
				  (SkFallAim team: #blue fighter: 'Nessa') };
		  briefing:
			  'Three ways lead through the marsh, and Vesk''s men watch them all. Isla, who studies the reeds, joins the company. Nessa carries the lantern: if she falls, the flame dies with her.';
		  closing:
			  'The gate closes behind Nessa, and the flame still burns. From the wall, she sees the toll tower. Its lamp is dark, and someone walks on its roof.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new.
				  (SkWinByRoundGoal round: 8) };
		  yourself
]

{ #category : 'missions' }
SkMission class >> theTollTower [

	<mission: 4>
	^ (self
		   named: 'The toll tower'
		   rows:
			   #( '0000000000000' '0000000000100' '0000000222222' '0000000223332' '0000001223432' '0000000223332' '0000000222222'
			      '0000000000100' '0000000000000' )
		   grounds:
			   #( '...b.........' '.......k...k.' '....p........' '.............' '.b...........' '.............' '....p........'
			      '.......k...k.' '...b.........' )
		   biome: #ruins
		   cast: [
				   {
					   (self odoAt: 2 @ 4).
					   (self wynAt: 1 @ 3).
					   (self islaAt: 1 @ 7).
					   (self nessaAt: 1 @ 5).
					   (self
						    foe: 'Captain Rusk'
						    kit: SkKit guardian
						    hp: 26
						    at: 11 @ 5
						    ai: SkSentryAI).
					   (self
						    foe: 'Grim'
						    kit: SkKit warrior
						    hp: 14
						    at: 7 @ 5
						    ai: SkSentryAI).
					   (self
						    foe: 'Hob'
						    kit: SkKit rogue
						    hp: 10
						    at: 8 @ 3
						    ai: SkSentryAI).
					   (self
						    foe: 'Murk'
						    kit: SkKit ranger
						    hp: 9
						    at: 10 @ 4
						    ai: SkSentryAI).
					   (self
						    foe: 'Dob'
						    kit: SkKit ranger
						    hp: 9
						    at: 10 @ 6
						    ai: SkSentryAI).
					   (self
						    foe: 'Fay'
						    kit: SkKit cleric
						    hp: 10
						    at: 12 @ 5
						    ai: SkSentryAI) } ])
		  aims: { (SkFallAim team: #red fighter: 'Captain Rusk') };
		  briefing:
			  'Captain Rusk holds the toll tower for Vesk. It has a gate, a stair on each side, and walls nobody climbs. His men have the height, and a healer. But they are paid by the day: without their captain, they will not fight.';
		  closing: 'Rusk''s men lay down their bows. In his room lies a map of the three fires of the pass, with a cross on each.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new.
				  (SkWinByRoundGoal round: 7) };
		  yourself
]

{ #category : 'missions' }
SkMission class >> threeFires [

	<mission: 5>
	^ (self
		   named: 'Three fires'
		   rows:
			   #( '000000000000000' '000000000000000' '000012100121000' '000000000000000' '0000000~0000000' '000000~~~000000'
			      '0000000~0000000' '000000000000000' '000000121000000' '000000000000000' '000000000000000' )
		   grounds:
			   #( '..b.........b..' '...............' '...............' '...k.......k...' '.......k.......' '...............'
			      '.......k.......' '...k.......k...' '...............' '...............' '..b.........b..' )
		   biome: #ruins
		   beacons: {
				   (6 @ 3).
				   (11 @ 3).
				   (8 @ 9) }
		   cast: [
				   {
					   (self odoAt: 1 @ 7).
					   (self wynAt: 1 @ 5).
					   (self islaAt: 1 @ 8).
					   (self nessaAt: 1 @ 6).
					   (self
						    foe: 'Grim'
						    kit: SkKit warrior
						    hp: 17
						    at: 15 @ 7
						    ai: SkTacticianAI).
					   (self
						    foe: 'Hob'
						    kit: SkKit rogue
						    hp: 10
						    at: 15 @ 4
						    ai: SkTacticianAI).
					   (self
						    foe: 'Murk'
						    kit: SkKit druid
						    hp: 10
						    at: 15 @ 6
						    ai: SkTacticianAI).
					   (self
						    foe: 'Tam'
						    kit: SkKit ranger
						    hp: 10
						    at: 15 @ 5
						    ai: SkTacticianAI).
					   (self
						    foe: 'Dob'
						    kit: SkKit sapper
						    hp: 10
						    at: 15 @ 8
						    ai: SkTacticianAI) } ])
		  briefing:
			  'Three fires mark the pass. Whoever stands by one at the end of a turn takes it, and each fire held counts at the end of every round. Ten points, and the whole road sees the light. Or the dark.';
		  closing:
			  'The road is lit from the river to the pass. In the crowd, a thief named Pia says she knows the way into Vesk''s forge.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new };
		  yourself
]

{ #category : 'company' }
SkMission class >> wynAt: aCell [

	^ (SkKit ranger fighterNamed: 'Wyn' team: #red at: aCell) -> SkBruteAI
]
