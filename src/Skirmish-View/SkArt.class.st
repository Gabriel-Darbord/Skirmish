"
I hold the pictures of Skirmish, drawn in one style: the figure of each class, the decorations and marks of the maps, and the icons of statuses.

Each picture is an SVG file in the checkout's art/ directory, and a copy of it in a class-side method of mine, marked <art: kind named: name>, so that the pictures travel with the code. After an artist changes the files:

	SkArt importFrom: '/path/to/checkout/art' asFileReference.

The pictures are read once into TacVectorArt, which draws them with Bloc:

	SkArt figureOf: 'Warrior'.
	SkArt art: #mark named: 'lava' ifNone: [ nil ].

SkArt reset forgets them, as after an import.
"
Class {
	#name : 'SkArt',
	#superclass : 'Object',
	#classInstVars : [
		'arts'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkArt class >> art: aKind named: aName ifNone: aBlock [

	^ self arts at: aKind -> aName ifAbsent: aBlock
]

{ #category : 'accessing' }
SkArt class >> arts [
	"Each picture, read, by its kind and its name."

	^ arts ifNil: [
			  arts := Dictionary new.
			  self svgs keysAndValuesDo: [ :key :svg | arts at: key put: (TacVectorArt fromSvg: svg) ].
			  arts ]
]

{ #category : 'marks' }
SkArt class >> bogMark [
	<art: #mark named: 'bog'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 64">
<path d="M11.66 30.47Q21 23 36.15 23Q37 23 36.73 22.19Q35 17 50.16 15.11Q51 15 51.6 14.4Q63 3 78.32 14.49Q79 15 79.85 15.04Q98 16 93.49 22.31Q93 23 93.85 23Q113 23 115.76 32.19Q116 33 115.4 33.6Q109 40 95.85 39.06Q95 39 95.3 39.8Q98 47 76.85 47.96Q76 48 75.51 48.7Q69 58 51 51L44.69 46.49Q44 46 43.15 45.92Q23 44 28.4 38.6Q29 38 28.15 38.06Q15 39 11.38 31.76Q11 31 11.66 30.47Z" fill="#6e4a28" stroke="#2b2118" stroke-width="2"/>
<path d="M13 31Q23 24 40 24Q36 18 53 16Q63 5 78 16Q94 17 91 23L77 28L46 34L31 35Q20 38 13 31Z" fill="#a0703f"/>
<path d="M22.79 30.69Q35 26 48.15 26Q49 26 48.51 25.31Q44 19 63 18Q82 16 84.73 24.19Q85 25 85.85 25Q105 25 105.86 30.16Q106 31 105.56 31.73Q103 36 83.85 36Q83 36 83.64 36.56Q91 43 73 44Q59 50 46.7 41.48Q46 41 45.15 41.07Q34 42 36.62 36.76Q37 36 36.19 35.73L22.81 31.27Q22 31 22.79 30.69Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M26 31L52 28Q45 21 65 19Q76 18 82 24Q61 20 60 31L48 34Z" fill="#6e4a28"/>
<path d="M41 37Q64 41 74 34L84 31Q81 39 70 40Q54 46 41 37Z" fill="#6fa04a"/>
<circle cx="40" cy="30" r="4" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<circle cx="39" cy="29" r="2.24" fill="#6fa04a"/>
<circle cx="70" cy="26" r="6" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<circle cx="69" cy="25" r="3.3600000000000003" fill="#6fa04a"/>
<circle cx="84" cy="33" r="3" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<circle cx="83" cy="32" r="1.6800000000000002" fill="#6fa04a"/>
<circle cx="57" cy="39" r="3" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<circle cx="56" cy="38" r="1.6800000000000002" fill="#6fa04a"/>
</svg>
'
]

{ #category : 'decorations' }
SkArt class >> brambleDecoration [
	<art: #decoration named: 'bramble'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<path d="M19.29 110.54Q3 100 20.36 84.56Q21 84 20.56 83.27L15.44 74.73Q15 74 15.79 74.31L27.21 78.69Q28 79 28.68 78.49Q36 73 46.23 77.65Q47 78 47.52 77.33L56.48 65.67Q57 65 56.94 65.85L56.06 79.15Q56 80 56.78 80.33Q80 90 73.26 111.19Q73 112 72.17 112.18L64.83 113.82Q64 114 64.17 113.17Q70 84 39 85Q16 85 28.6 108.25Q29 109 28.17 109.18L20.83 110.82Q20 111 19.29 110.54Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M22 110Q8 99 24 87Q42 76 60 88Q77 98 68 112L65 113Q70 84 39 84Q16 85 28 108Z" fill="#6e4a28"/>
<path d="M27.74 114.19Q21 93 47 92Q76 92 77.93 67.85Q78 67 78.44 67.73L83.56 76.27Q84 77 84.65 76.45L90.35 71.55Q91 71 90.71 71.8L86.29 84.2Q86 85 85.35 85.54L74.65 94.46Q74 95 74.55 95.65L79.45 101.35Q80 102 79.18 101.78L65.82 98.22Q65 98 64.17 98.18L42.83 102.82Q42 103 41.64 103.77L36.36 115.23Q36 116 35.16 115.89L28.84 115.11Q28 115 27.74 114.19Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M31 114L36 101L62 95L82 81L85 84L71 95L76 100L65 97L41 102L35 115Z" fill="#6e4a28"/>
<path d="M13.6 69.6L26.4 82.4Q27 83 27.21 82.18L29.79 71.82Q30 71 30.23 71.82L35 89Q45 111 74 107L84.25 101.41Q85 101 84.62 101.76L78.38 114.24Q78 115 77.16 115.1L61.84 116.9Q61 117 60.62 117.76L58.38 122.24Q58 123 57.51 122.31L53.49 116.69Q53 116 52.23 115.64L36.77 108.36Q36 108 35.18 108.22L25.82 110.78Q25 111 25.27 110.19L27.73 102.81Q28 102 27.59 101.25L22.41 91.75Q22 91 21.16 90.87L9.84 89.13Q9 89 9.76 88.62L18.24 84.38Q19 84 18.68 83.21L13.32 69.79Q13 69 13.6 69.6Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M16 74L29 89Q42 115 73 111L82 105L77 114L60 116L58 121L54 115L36 107L27 110L29 102L23 90L12 89L21 85Z" fill="#6e4a28"/>
<path d="M43.17 78.8Q31.92 76.04 35.75 63.81Q36 63 36.8 63.28Q48.88 67.56 44.33 78.22Q44 79 43.17 78.8Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M44 79L36 63Q33.2768 75.3616 44 79Z" fill="#4a7434"/>
<path d="M70.2 85.73Q60.8 82.54 63.77 71.82Q64 71 64.77 71.35Q74.9 75.96 71.31 85.21Q71 86 70.2 85.73Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M71 86L64 71Q61.928 82.0136 71 86Z" fill="#4a7434"/>
<path d="M45.74 110.19Q42.74 100.78 53.19 97.27Q54 97 54.18 97.83Q56.46 108.62 46.83 110.81Q46 111 45.74 110.19Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M46 111L54 97Q55.3624 107.9928 46 111Z" fill="#4a7434"/>
<path d="M24.23 106.36Q14.32 111.04 7.47 100.71Q7 100 7.8 99.72Q19.48 95.56 24.6 105.25Q25 106 24.23 106.36Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M25 106L7 100Q14.7328 109.8016 25 106Z" fill="#4a7434"/>
</svg>
'
]

{ #category : 'decorations' }
SkArt class >> bushDecoration [
	<art: #decoration named: 'bush'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<path d="M20.16 108.87Q8 107 11.71 96.8Q12 96 11.45 95.35Q1 83 15.25 75.4Q16 75 15.71 74.2Q11 61 23.15 61Q24 61 24.17 60.17Q27 46 39.21 50.69Q40 51 40.58 50.38Q53 37 65.48 53.32Q66 54 66.83 53.82Q84 50 81.11 71.16Q81 72 81.82 72.23Q95 76 85.47 90.29Q85 91 85.27 91.81Q90 106 75.85 106.94Q75 107 74.55 107.72Q67 120 51.81 115.25Q51 115 50.3 115.48Q38 124 30.53 114.66Q30 114 29.19 114.25Q17 118 20.65 109.78Q21 109 20.16 108.87Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M13 95Q3 83 18 76Q12 62 26 62Q28 48 41 52Q55 39 65 56Q81 51 80 70Q74 66 67 72Q73 83 61 89Q60 102 44 99Q39 110 24 101Q13 105 13 95Z" fill="#6fa04a"/>
<path d="M16 76Q22 75 24.56 79.27Q25 80 25.36 79.23Q31 67 43 75M46 63Q60 55 64.71 68.2Q65 69 65.78 68.67Q79 63 81 73M23 104Q23 92 36.17 94.82Q37 95 37.33 94.22Q42 83 54.3 91.52Q55 92 55.67 91.48Q64 85 74 94" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M35.17 67.17Q27.13 68.79 25.18 59.83Q25 59 25.85 58.92Q34.97 58.01 35.9 66.16Q36 67 35.17 67.17Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M36 67L25 59Q27.7572 67.9276 36 67Z" fill="#4a7434"/>
<path d="M35.67 66.22Q32.33 58.21 41.22 54.34Q42 54 42.25 54.81Q45.07 64.09 36.81 66.74Q36 67 35.67 66.22Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M36 67L42 54Q44.0508 63.6196 36 67Z" fill="#4a7434"/>
<path d="M57.18 81.22Q49.62 83.24 47.23 74.82Q47 74 47.84 73.86Q56.48 72.46 57.85 80.16Q58 81 57.18 81.22Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M58 81L47 74Q50.1688 82.3776 58 81Z" fill="#4a7434"/>
<path d="M57.64 80.23Q54.37 73.15 62.23 69.37Q63 69 63.28 69.8Q66.13 78.05 58.8 80.71Q58 81 57.64 80.23Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M58 81L63 69Q65.1892 77.658 58 81Z" fill="#4a7434"/>
<path d="M32.18 90.24Q25.56 92.2 23.25 84.81Q23 84 23.84 83.84Q31.44 82.4 32.83 89.17Q33 90 32.18 90.24Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M33 90L23 84Q26.0304 91.416 33 90Z" fill="#4a7434"/>
<path d="M32.63 89.23Q29.9 83.54 36.24 80.38Q37 80 37.29 80.8Q39.7 87.46 33.79 89.7Q33 90 32.63 89.23Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M33 90L37 80Q38.916 87.1464 33 90Z" fill="#4a7434"/>
<path d="M72.96 87.15Q72.6 78.6 82.15 78.05Q83 78 82.95 78.85Q82.4 88.4 73.85 88.04Q73 88 72.96 87.15Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M73 88L83 78Q81.616 87.616 73 88Z" fill="#4a7434"/>
<path d="M45.18 109.77Q37.42 107.54 39.78 98.82Q40 98 40.79 98.31Q49.18 101.66 46.3 109.21Q46 110 45.18 109.77Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M46 110L40 98Q38.3608 107.0696 46 110Z" fill="#4a7434"/>
<path d="M46.07 109.15Q46.95 99.13 58.15 99.94Q59 100 58.84 100.84Q56.75 111.87 46.84 110.15Q46 110 46.07 109.15Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M46 110L59 100Q55.966 110.85079999999999 46 110Z" fill="#4a7434"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> clericFigure [
	<art: #figure named: 'cleric'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#8a5a36"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#8a5a36"/>
<path d="M33.82 58.79Q53 54 62.43 64.37Q63 65 63.18 65.83L68 88L77.57 104.27Q78 105 77.25 105.4Q54 118 16.8 105.28Q16 105 16.33 104.22L25 84L32.74 59.81Q33 59 33.82 58.79Z" fill="#cbb994" stroke="#2b2118" stroke-width="2"/>
<path d="M34 60L53 61L46 90L51 109Q37 110 18 104L27 84Z" fill="#efe3c6"/>
<path d="M27 107L35 88L33 108Z" fill="#cbb994"/>
<path d="M56 92L68 107L60 108Z" fill="#efe3c6"/>
<path d="M19.81 99.26Q47 108 73.19 99.27Q74 99 74.47 99.71L77.53 104.29Q78 105 77.25 105.4Q54 118 16.8 105.28Q16 105 16.38 104.24L18.62 99.76Q19 99 19.81 99.26Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M28.17 60.18Q15 63 12.13 81.16Q12 82 12.72 82.46L22.28 88.54Q23 89 23.43 88.27L32.57 72.73Q33 72 32.73 71.19L29.27 60.81Q29 60 28.17 60.18Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M28.85 59.08L38.15 59.92Q39 60 38.89 60.84L34.11 97.16Q34 98 33.17 97.81L21.83 95.19Q21 95 21.16 94.17L27.84 59.83Q28 59 28.85 59.08Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M46.77 60.65L56.23 56.35Q57 56 56.94 56.85L54.06 100.15Q54 101 53.15 101.08L44.85 101.92Q44 102 44.04 101.15L45.96 61.85Q46 61 46.77 60.65Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M53 63L56 60L53 100L46 101Z" class="team-shade"/>
<path d="M23 90L34 93M45 96L55 95" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M21.96 37.15Q21 14 46 17Q70 17 70 48L75.73 65.19Q76 66 75.16 66.15L59.84 68.85Q59 69 58.6 68.25L51.4 54.75Q51 54 50.26 53.59L22.74 38.41Q22 38 21.96 37.15Z" fill="#a87a2a" stroke="#2b2118" stroke-width="2"/>
<path d="M22 40Q22 25 43 26Q65 27 63.08 46.15Q63 47 63.6 46.4L65.4 44.6Q66 44 66.85 44Q72 44 68 53Q66 57 60.84 56.14Q60 56 59.53 56.71Q54 65 39 64Q19 63 22 40Z" fill="#d9a27a" stroke="#2b2118" stroke-width="2"/>
<path d="M23 40Q23 28 41 28L55 38L53 52Q50 63 35 62Q21 60 23 40Z" fill="#f2c9a0"/>
<ellipse cx="32" cy="49" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="47" cy="50" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M20.78 46.18Q13 17 41 15Q69 12 69.97 43.15Q70 44 69.18 43.79L66.82 43.21Q66 43 65.83 43.83L63.17 57.17Q63 58 62.51 58.69L58.49 64.31Q58 65 57.82 64.17L54.18 47.83Q54 47 53.42 46.38L42.58 34.62Q42 34 41.44 34.64Q34 43 21.81 46.75Q21 47 20.78 46.18Z" fill="#d9a441" stroke="#2b2118" stroke-width="2"/>
<path d="M41 33Q59 26 63 42L59 56L55 46Z" fill="#a87a2a"/>
<path d="M20.82 30.21L35.18 33.79Q36 34 36.45 33.28L40.55 26.72Q41 26 41.55 26.65L46.45 32.35Q47 33 47.82 32.79L66.18 28.21Q67 28 67.14 28.84L67.86 33.16Q68 34 67.18 34.21L48.82 38.79Q48 39 47.35 39.55L41.65 44.45Q41 45 40.4 44.4L35.6 39.6Q35 39 34.17 38.83L20.83 36.17Q20 36 20 35.15L20 30.85Q20 30 20.82 30.21Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M21 31L36 35L41 28L42 37L21 34Z" fill="#fbe49a"/>
<path d="M37.53 35.34L40.47 31.66Q41 31 41.53 31.66L44.47 35.34Q45 36 44.47 36.66L41.53 40.34Q41 41 40.47 40.34L37.53 36.66Q37 36 37.53 35.34Z" fill="#fff1a8" stroke="#2b2118" stroke-width="2"/>
<circle cx="40" cy="66" r="4" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<circle cx="39" cy="65" r="1.5" fill="#fbe49a"/>
<path d="M59.74 65.59Q79 55 80.95 85.15Q81 86 80.37 86.57L70.63 95.43Q70 96 69.22 95.67L56.78 90.33Q56 90 56.11 89.16L58.89 66.84Q59 66 59.74 65.59Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M9.81 46.73L14.19 45.27Q15 45 15.16 45.83L22.84 85.17Q23 86 22.21 86.32L18.79 87.68Q18 88 17.82 87.17L9.18 47.83Q9 47 9.81 46.73Z" fill="#6e4a28" stroke="#2b2118" stroke-width="2"/>
<path d="M12.67 33.52L20.33 39.48Q21 40 21.18 40.83L22.82 48.17Q23 49 22.28 49.45L15.72 53.55Q15 54 14.17 53.83L5.83 52.17Q5 52 4.82 51.17L3.18 43.83Q3 43 3.57 42.37L11.43 33.63Q12 33 12.67 33.52Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M13 34L20 41L22 49L15 53L11 45Z" fill="#8d96a3"/>
<path d="M8.38 39.24L11.62 32.76Q12 32 12.42 32.74L15.58 38.26Q16 39 16.06 39.85L16.94 53.15Q17 54 16.17 54.17L12.83 54.83Q12 55 11.78 54.18L8.22 40.82Q8 40 8.38 39.24Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="17" cy="74" rx="6" ry="7" fill="#d9a27a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="16" cy="72" rx="4" ry="4" fill="#f2c9a0"/>
<path d="M48.82 68.77L76.18 61.23Q77 61 77.3 61.8L85.7 84.2Q86 85 85.19 85.27L56.81 94.73Q56 95 55.75 94.19L48.25 69.81Q48 69 48.82 68.77Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M48.82 67.77L75.18 60.23Q76 60 76.26 60.81L82.74 81.19Q83 82 82.19 82.26L55.81 90.74Q55 91 54.75 90.19L48.25 68.81Q48 68 48.82 67.77Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M45.81 65.73L71.19 57.27Q72 57 72.3 57.8L80.7 80.2Q81 81 80.19 81.26L53.81 89.74Q53 90 52.73 89.19L45.27 66.81Q45 66 45.81 65.73Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M47 67L51 65L58 87L54 89Z" fill="#643f25"/>
<path d="M56 71L61 69L60 65L64 64L65 68L71 66L72 70L66 72L69 80L65 81L62 73L57 75Z" fill="#e8b84a"/>
<ellipse cx="75" cy="86" rx="6" ry="7" fill="#d9a27a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="74" cy="84" rx="4" ry="4" fill="#f2c9a0"/>
</svg>
'
]

{ #category : 'importing' }
SkArt class >> compileSvg: aString kind: aKind named: aName [
	"Compile a method answering aString, the picture of aKind named aName, and answer its selector."

	| selector |
	selector := aName , aKind capitalized.
	self class
		compile: (String streamContents: [ :stream |
					 stream
						 nextPutAll: selector;
						 cr;
						 tab;
						 nextPutAll: '<art: #';
						 nextPutAll: aKind;
						 nextPutAll: ' named: ';
						 print: aName;
						 nextPut: $>;
						 cr;
						 cr;
						 tab;
						 nextPutAll: '^ ';
						 print: aString ])
		classified: aKind , 's'.
	^ selector asSymbol
]

{ #category : 'accessing' }
SkArt class >> decorationFoot [
	"The point of a decoration's canvas that stands on the middle of its cell."

	^ 48 @ 116
]

{ #category : 'figures' }
SkArt class >> druidFigure [
	<art: #figure named: 'druid'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#8a5a36"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#8a5a36"/>
<path d="M33.82 58.79Q53 54 62.43 64.37Q63 65 63.18 65.83L68 88L77.57 104.27Q78 105 77.25 105.4Q54 118 16.8 105.28Q16 105 16.33 104.22L25 84L32.74 59.81Q33 59 33.82 58.79Z" fill="#6e4a28" stroke="#2b2118" stroke-width="2"/>
<path d="M34 60L53 61L46 90L51 109Q37 110 18 104L27 84Z" fill="#a0703f"/>
<path d="M27 107L35 88L33 108Z" fill="#6e4a28"/>
<path d="M56 92L68 107L60 108Z" fill="#a0703f"/>
<path d="M19.81 99.26Q47 108 73.19 99.27Q74 99 74.47 99.71L77.53 104.29Q78 105 77.25 105.4Q54 118 16.8 105.28Q16 105 16.38 104.24L18.62 99.76Q19 99 19.81 99.26Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M28.84 65.85L60.16 60.15Q61 60 61.23 60.82L70.77 95.18Q71 96 70.26 95.58L55.74 87.42Q55 87 54.73 87.81L50.27 101.19Q50 102 49.4 101.4L39.6 91.6Q39 91 38.3 91.48L26.7 99.52Q26 100 26.18 99.17L29.82 82.83Q30 82 29.22 82.33L18.78 86.67Q18 87 18.37 86.23L27.63 66.77Q28 66 28.84 65.85Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M45 71L60 63L69 94L54 85L50 99L40 90Z" fill="#4a7434"/>
<path d="M26.85 76.05L58.15 77.95Q59 78 59.12 78.84L59.88 84.16Q60 85 59.15 84.95L25.85 83.05Q25 83 25.12 82.16L25.88 76.84Q26 76 26.85 76.05Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M27 77L44 79L43 83L26 82Z" fill="#8a5a36"/>
<path d="M32.85 76.08L41.15 76.92Q42 77 42 77.85L42 84.15Q42 85 41.15 84.92L32.85 84.08Q32 84 32 83.15L32 76.85Q32 76 32.85 76.08Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M58.85 62.08Q78 64 77.04 85.15Q77 86 76.17 86.19L60.83 89.81Q60 90 59.62 89.24L53.38 76.76Q53 76 53.29 75.2L57.71 62.8Q58 62 58.85 62.08Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="67" cy="89" rx="6" ry="7" fill="#d9a27a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="66" cy="87" rx="4" ry="4" fill="#f2c9a0"/>
<path d="M22.81 47.17Q17 22 45 24Q74 21 72.06 49.15Q72 50 72.43 50.73L81.57 66.27Q82 67 81.17 66.82L63.83 63.18Q63 63 62.46 63.66L54.54 73.34Q54 74 53.35 73.45L23.65 48.55Q23 48 22.81 47.17Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<path d="M22 40Q22 25 43 26Q65 27 63.08 46.15Q63 47 63.6 46.4L65.4 44.6Q66 44 66.85 44Q72 44 68 53Q66 57 60.84 56.14Q60 56 59.53 56.71Q54 65 39 64Q19 63 22 40Z" fill="#d9a27a" stroke="#2b2118" stroke-width="2"/>
<path d="M23 40Q23 28 41 28L55 38L53 52Q50 63 35 62Q21 60 23 40Z" fill="#f2c9a0"/>
<ellipse cx="32" cy="49" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="47" cy="50" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M23.68 53.51L30.32 58.49Q31 59 31.85 58.93L42.15 58.07Q43 58 43.71 57.53L54.29 50.47Q55 50 55.24 50.81L57.76 59.19Q58 60 57.34 60.53L48.66 67.47Q48 68 47.15 68.07L35.85 68.93Q35 69 34.25 68.59L24.75 63.41Q24 63 23.92 62.15L23.08 53.85Q23 53 23.68 53.51Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<path d="M29 63L56 54L55 60L48 67L35 68Z" fill="#3d2a1e"/>
<path d="M27.57 58.63Q38 70 60.29 55.46Q61 55 61.85 54.94Q75 54 79.79 73.18Q80 74 79.19 73.75L67.81 70.25Q67 70 66.49 70.68L61.51 77.32Q61 78 60.19 77.74L42.81 72.26Q42 72 41.19 72.27L27.81 76.73Q27 77 26.4 76.4L18.6 68.6Q18 68 18.57 67.37L26.43 58.63Q27 58 27.57 58.63Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M31 70L53 64L65 58L78 72L67 69L61 77L42 71L29 75Z" class="team-shade"/>
<circle cx="40" cy="70" r="4" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<circle cx="39" cy="69" r="1.5" fill="#fbe49a"/>
<path d="M19.77 44.18Q14 24 40 22Q64 18 67.88 44.16Q68 45 67.43 45.63L58.57 55.37Q58 56 57.72 55.2L52.28 39.8Q52 39 51.16 38.89L37.84 37.11Q37 37 36.23 37.36L20.77 44.64Q20 45 19.77 44.18Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<path d="M34.29 32.53L23.71 25.47Q23 25 22.64 24.23L16.36 10.77Q16 10 16.69 10.49L23 15L26.53 20.29Q27 21 27.82 21.21L30.18 21.79Q31 22 30.95 21.15L30.05 6.85Q30 6 30.51 6.68L35.49 13.32Q36 14 36.08 14.85L36.92 23.15Q37 24 37.6 24.6L43.4 30.4Q44 31 43.17 31.18L35.83 32.82Q35 33 34.29 32.53Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M49.5 31.31L56.5 21.69Q57 21 57.07 20.15L57.93 8.85Q58 8 58.49 8.69L62.51 14.31Q63 15 63 15.85L63 20.15Q63 21 63.69 20.51L69.31 16.49Q70 16 70.29 15.2L73.71 5.8Q74 5 74.21 5.82L76.79 16.18Q77 17 76.44 17.64L70.56 24.36Q70 25 70.82 24.78L84.18 21.22Q85 21 84.4 21.6L78.6 27.4Q78 28 77.17 28.17L63.83 30.83Q63 31 62.45 31.65L57.55 37.35Q57 38 56.32 37.49L49.68 32.51Q49 32 49.5 31.31Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M51 31L63 24L74 17L68 27L80 24L77 27L62 30L57 37Z" fill="#6e4a28"/>
<path d="M35.18 36.21Q23.19 39.21 20.19 25.83Q20 25 20.84 24.88Q34.41 22.89 35.9 35.16Q36 36 35.18 36.21Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M36 36L20 25Q24.087600000000002 37.9044 36 36Z" fill="#4a7434"/>
<path d="M42.46 34.34Q35.17 25.37 45.33 17.52Q46 17 46.47 17.71Q53.53 28.43 43.72 34.55Q43 35 42.46 34.34Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M43 35L46 17Q52.0612 28.1852 43 35Z" fill="#4a7434"/>
<path d="M49.24 35.18Q52.96 22.26 67.19 26.74Q68 27 67.68 27.79Q62.14 41.64 49.78 36.34Q49 36 49.24 35.18Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M49 36L68 27Q61.4056 40.0896 49 36Z" fill="#4a7434"/>
<path d="M55.73 37.56Q66.61 31.01 73.58 43.26Q74 44 73.23 44.36Q60.49 50.39 55.34 38.78Q55 38 55.73 37.56Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M55 38L74 44Q60.9796 48.839600000000004 55 38Z" fill="#4a7434"/>
<path d="M20.82 34.79Q40 30 59.19 35.76Q60 36 59.83 36.83L59.17 40.17Q59 41 58.18 40.78Q40 36 21.82 40.78Q21 41 20.86 40.16L20.14 35.84Q20 35 20.82 34.79Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M14.93 109.15L12 75L14.84 59.84Q15 59 14.4 58.4L5.6 49.6Q5 49 5.13 48.16L6.87 36.84Q7 36 7.52 36.67L13.48 44.33Q14 45 14.78 44.65L22.22 41.35Q23 41 23.27 41.81L24.73 46.19Q25 47 24.65 47.77L20 58L19 75L19.96 97.15Q20 98 19.67 98.78L15.33 109.22Q15 110 14.93 109.15Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M16 106L16 71L18 55L11 47L23 43L24 47L19 58Z" fill="#6e4a28"/>
<path d="M13.25 45.59Q1.39 39.11 6.7 24.8Q7 24 7.7 24.48Q20.31 33.09 14.37 45.24Q14 46 13.25 45.59Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M14 46L7 24Q2.903600000000001 38.6284 14 46Z" fill="#4a7434"/>
<path d="M14 43.15Q14 32.3 26.15 31.08Q27 31 26.92 31.85Q25.7 44 14.85 44Q14 44 14 43.15Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M14 44L27 31Q24.764000000000003 43.064 14 44Z" fill="#4a7434"/>
<ellipse cx="16" cy="75" rx="6" ry="7" fill="#d9a27a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="15" cy="73" rx="4" ry="4" fill="#f2c9a0"/>
</svg>
'
]

{ #category : 'accessing' }
SkArt class >> figureFoot [
	"The point of a figure's canvas that stands on the middle of its cell: the middle of its base."

	^ 48 @ 112
]

{ #category : 'accessing' }
SkArt class >> figureOf: aKitName [
	"The figure of the class named aKitName, or a plain pawn for a fighter of no class."

	^ self
		  art: #figure
		  named: aKitName asLowercase
		  ifNone: [ self art: #figure named: 'pawn' ifNone: [ self error: 'The pawn figure is missing' ] ]
]

{ #category : 'accessing' }
SkArt class >> figureOf: aKitName team: aColor [

	^ (self figureOf: aKitName) withTeam: aColor
]

{ #category : 'marks' }
SkArt class >> fireMark [
	<art: #mark named: 'fire'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 64">
<path d="M12.8 31.72L38 23L59.18 17.22Q60 17 60.83 17.17L89 23L114.2 31.72Q115 32 114.2 32.29L90 41L67.8 48.72Q67 49 66.16 48.85L40 44L12.78 32.33Q12 32 12.8 31.72Z" fill="#332e31" stroke="#2b2118" stroke-width="2"/>
<path d="M18 32L62 22L108 32L67 46Z" fill="#a8321e"/>
<path d="M24.83 34.83Q34 33 31.22 22.82Q31 22 31.72 22.46L44.28 30.54Q45 31 45.6 30.4Q55 21 68 23L81.15 23Q82 23 82.67 23.52Q95 33 97.79 21.82Q98 21 98.6 21.6Q105 28 99 35Q90 44 64 46Q40 44 24.74 35.42Q24 35 24.83 34.83Z" fill="#c0582a" stroke="#2b2118" stroke-width="2"/>
<path d="M33.8 34.71Q44 31 40.27 19.81Q40 19 40.81 19.24Q50 22 51.82 30.17Q52 31 51.75 30.19C48 18 66 18 64.14 6.84Q64 6 64.73 6.44C82 17 66 22 75.37 30.43Q76 31 76.11 30.16Q77 23 88.16 21.14Q89 21 88.35 21.54Q83 26 90 34C99 47 41 59 33.27 35.81Q33 35 33.8 34.71Z" fill="#f08a3c" stroke="#2b2118" stroke-width="2"/>
<path d="M44 38Q54 41 50 32L58 37Q57 29 66 22Q64 32 72 36L82 30Q78 38 83 40Q64 54 44 38Z" fill="#ffd27a"/>
<path d="M48 18Q44 17 46.56 12.73Q47 12 47.78 12.33Q54 15 50.35 18.65Q50 19 49.56 18.78L48 18Z" fill="#f08a3c" stroke="#2b2118" stroke-width="2"/>
<path d="M78.4 18.4Q76 16 80.27 13.44Q81 13 81.6 13.6Q85 17 79.81 18.73Q79 19 78.4 18.4Z" fill="#f08a3c" stroke="#2b2118" stroke-width="2"/>
</svg>
'
]

{ #category : 'accessing' }
SkArt class >> groundOf: aGroundName ifUpright: uprightBlock ifFlat: flatBlock [
	"Give the picture of the ground named aGroundName to uprightBlock when it stands on its cell (a decoration), or to flatBlock when it lies on it (a mark)."

	self arts at: #decoration -> aGroundName ifPresent: [ :art | ^ uprightBlock value: art ].
	^ flatBlock value: (self art: #mark named: aGroundName ifNone: [ self error: 'No picture for the ground ' , aGroundName ])
]

{ #category : 'figures' }
SkArt class >> guardianFigure [
	<art: #figure named: 'guardian'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#c9ced6"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#c9ced6"/>
<path d="M20.84 68.89L63.16 63.11Q64 63 64.25 63.81L74.75 97.19Q75 98 74.16 98.15L53.84 101.85Q53 102 52.46 101.34L44.54 91.66Q44 91 43.48 91.67L37.52 99.33Q37 100 36.16 99.85L15.84 96.15Q15 96 15.15 95.16L19.85 69.84Q20 69 20.84 68.89Z" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<path d="M19.82 72.21L42.18 77.79Q43 78 42.76 78.81L37.24 97.19Q37 98 36.16 97.89L14.84 95.11Q14 95 14.18 94.17L18.82 72.83Q19 72 19.82 72.21Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M36 78L42 79L36 97L16 94L30 92Z" fill="#8d96a3"/>
<path d="M17 86L39 89" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M17.85 50.95L65.15 48.05Q66 48 66.32 48.79L77.68 77.21Q78 78 77.17 78.2L41.83 86.8Q41 87 40.23 86.63L18.77 76.37Q18 76 17.97 75.15L17.03 51.85Q17 51 17.85 50.95Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M41 60L71 58L77 77L41 86L23 77L45 80Z" fill="#8d96a3"/>
<path d="M6 68.15Q6 48 23.15 48Q24 48 24.45 48.72L33.55 63.28Q34 64 33.59 64.75L28.41 74.25Q28 75 27.18 74.78L6.82 69.22Q6 69 6 68.15Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M8 65L27 57L33 64L27 74L7 68Z" fill="#8d96a3"/>
<path d="M9.83 69.18L27.17 72.82Q28 73 27.85 73.84L25.15 89.16Q25 90 24.17 89.82L11.83 87.18Q11 87 10.91 86.16L9.09 69.84Q9 69 9.83 69.18Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M8.83 77.18L25.17 80.82Q26 81 25.87 81.84L24.13 93.16Q24 94 23.17 93.82L10.83 91.18Q10 91 9.88 90.16L8.12 77.84Q8 77 8.83 77.18Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M19 81L25 82L23 93L11 90L11 87L18 88Z" fill="#8d96a3"/>
<path d="M9 84L25 88" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M33.7 25.2Q25 2 52 3Q77 3 80.86 26.16Q81 27 80.26 26.59L72.74 22.41Q72 22 72.14 22.84L73.86 33.16Q74 34 73.29 33.53L56.71 22.47Q56 22 55.31 22.49L42.69 31.51Q42 32 41.32 31.49L34.68 26.51Q34 26 33.7 25.2Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M33 16Q33 4 54 4Q68 5 74 15Q48 4 38 22Z" fill="#8d96a3"/>
<path d="M43 6L46 14M57 5L54 13M69 10L63 16" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M31.18 23.17L32.82 15.83Q33 15 33.85 14.93L45.15 14.07Q46 14 46.42 14.74L49.58 20.26Q50 21 49.16 21.13L31.84 23.87Q31 24 31.18 23.17Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M16 48Q13 19 41 18Q71 16 70 48L63.31 65.21Q63 66 62.19 66.27L39.81 73.73Q39 74 38.28 73.54L17.72 60.46Q17 60 16.93 59.15L16 48Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M46 19Q71 20 69 48L62 65L40 73L37 49L57 43Q57 28 46 19Z" fill="#8d96a3"/>
<path d="M21 36Q24 24 37 22L29 34Z" fill="#eef1f5"/>
<path d="M15.83 37.18L34 41L57.16 37.14Q58 37 58.17 37.83L59.83 46.17Q60 47 59.17 47.2L35.83 52.8Q35 53 34.19 52.74L16.81 47.26Q16 47 15.92 46.15L15.08 37.85Q15 37 15.83 37.18Z" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<path d="M19 42L30 45L30 48L19 45ZM39 45L54 42L52 46L39 49Z" fill="#fff1a8"/>
<path d="M14.83 48.17L33.17 51.83Q34 52 34.83 51.82L60.17 46.18Q61 46 60.9 46.84L59.1 62.16Q59 63 58.21 63.32L34.79 72.68Q34 73 33.29 72.53L16.71 61.47Q16 61 15.87 60.16L14.13 48.84Q14 48 14.83 48.17Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M35 53L60 47L58 62L35 72Z" fill="#8d96a3"/>
<path d="M21 53L22 60M27 55L28 64M41 56L41 66M48 54L47 63M54 52L53 60" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M30.6 27.4L34.4 23.6Q35 23 35.6 23.6L39.4 27.4Q40 28 39.89 28.84L37.11 51.16Q37 52 36.18 52.21L33.82 52.79Q33 53 32.9 52.16L30.1 28.84Q30 28 30.6 27.4Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M24.82 67.23L44.18 72.77Q45 73 45.6 72.4L50.4 67.6Q51 67 51.27 67.81L55.73 81.19Q56 82 55.15 82.05L39.85 82.95Q39 83 38.26 82.58L25.74 75.42Q25 75 24.89 74.16L24.11 67.84Q24 67 24.82 67.23Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M27 73L48 76L47 81L39 82Z" class="team-shade"/>
<path d="M59.06 59.15Q60 45 77 48Q89 49 90.89 64.16Q91 65 90.2 65.28L74.8 70.72Q74 71 73.31 70.5L59.69 60.5Q59 60 59.06 59.15Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M61 60L80 57L80 50Q89 54 90 64L74 70Z" fill="#8d96a3"/>
<path d="M44.81 55.75L69.19 48.25Q70 48 70.8 48.29L91.2 55.71Q92 56 91.9 56.84L87.1 98.16Q87 99 86.29 99.47L63.71 114.53Q63 115 62.26 114.58L42.74 103.42Q42 103 42.04 102.15L43.96 56.85Q44 56 44.81 55.75Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M39.81 53.73L65.19 45.27Q66 45 66.8 45.29L87.2 52.71Q88 53 87.92 53.85L84.08 97.15Q84 98 83.3 98.48L62.7 112.52Q62 113 61.25 112.59L40.75 101.41Q40 101 39.98 100.15L39.02 54.85Q39 54 39.81 53.73Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M66 46L87 54L83 97L63 111Z" fill="#8d96a3"/>
<path d="M44.81 57.74L65.19 51.26Q66 51 66.8 51.3L81.2 56.7Q82 57 81.93 57.85L79.07 94.15Q79 95 78.29 95.46L62.71 105.54Q62 106 61.25 105.6L45.75 97.4Q45 97 44.98 96.15L44.02 58.85Q44 58 44.81 57.74Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M66 52L81 58L78 94L63 104Z" class="team-shade"/>
<path d="M48.81 68.24L57.19 70.76Q58 71 58.46 70.28L64.54 60.72Q65 60 65.35 60.77L69.65 70.23Q70 71 70.74 70.59L78.26 66.41Q79 66 78.79 66.82L76.21 77.18Q76 78 75.22 78.33L69.78 80.67Q69 81 68.64 81.77L63.36 93.23Q63 94 62.62 93.24L57.38 82.76Q57 82 56.2 81.7L49.8 79.3Q49 79 48.92 78.15L48.08 68.85Q48 68 48.81 68.24Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M63 92L65 62L69 72L77 68L75 77L68 80Z" fill="#b8862e"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> hasteIcon [
	<art: #icon named: 'haste'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M2.85 8L10.15 8Q11 8 11 7.15L11 2.85Q11 2 11.65 2.54L22.35 11.46Q23 12 22.35 12.54L11.65 21.46Q11 22 11 21.15L11 16.85Q11 16 10.15 16L5.85 16Q5 16 5.51 15.32L7.49 12.68Q8 12 7.29 11.53L2.71 8.47Q2 8 2.85 8Z" fill="#8fd3e8" stroke="#2b2118" stroke-width="1.5"/>
<path d="M9 12L22 12L12 20L12 15L7 15Z" fill="#5aa5c4"/>
<path d="M1 12L5 12M2 19L8 19" fill="none" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]

{ #category : 'accessing' }
SkArt class >> iconOf: aStatusKind [

	^ self art: #icon named: aStatusKind asString ifNone: [ self error: 'No icon for the status ' , aStatusKind ]
]

{ #category : 'importing' }
SkArt class >> importFrom: aDirectory [
	"Copy every SVG file of the figures, decorations, marks and icons of aDirectory into a method of mine. Answer the selectors."

	| selectors |
	selectors := OrderedCollection new.
	self kinds do: [ :kind |
			(aDirectory / (kind , 's') filesMatching: '*.svg') do: [ :file |
				selectors add: (self compileSvg: file contents withInternalLineEndings kind: kind named: file basenameWithoutExtension) ] ].
	self reset.
	^ selectors asArray
]

{ #category : 'importing' }
SkArt class >> kinds [
	"The kinds of pictures, each in the art/ directory of its plural."

	^ #( #figure #decoration #mark #icon )
]

{ #category : 'marks' }
SkArt class >> lavaMark [
	<art: #mark named: 'lava'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 64">
<path d="M8.75 31.61L28.25 21.39Q29 21 29.85 20.93L41.15 20.07Q42 20 42.54 19.35L46.46 14.65Q47 14 47.77 13.64L63.23 6.36Q64 6 64.8 6.3L79.2 11.7Q80 12 80.6 12.6L83.4 15.4Q84 16 84.82 16.22L99 20L118.27 31.56Q119 32 118.25 32.39L98 43L85.84 44.87Q85 45 84.46 45.65L80.54 50.35Q80 51 79.21 51.32L63.79 57.68Q63 58 62.22 57.65L43 49L36 45L21 40L8.72 32.45Q8 32 8.75 31.61Z" fill="#332e31" stroke="#2b2118" stroke-width="2"/>
<path d="M10 32L30 22L43 21L48 15L64 7L80 13L84 17L99 21L117 32L94 36L64 52L22 38Z" fill="#4a4448"/>
<path d="M24.8 31.72L41 26L55.31 15.5Q56 15 56.85 14.94L70.15 14.06Q71 14 71.74 14.42L84.26 21.58Q85 22 85.85 22.08L94.15 22.92Q95 23 95.69 23.5L105.31 30.5Q106 31 105.25 31.4L93 38L76 43L68.68 48.49Q68 49 67.17 48.82L54 46L41.75 39.4Q41 39 40.15 39L31.85 39Q31 39 30.4 38.4L24.6 32.6Q24 32 24.8 31.72Z" fill="#a8321e" stroke="#2b2118" stroke-width="2"/>
<path d="M27 33L46 29L57 20L75 18L86 24L94 25L104 31L92 37L74 42L67 48L55 45L42 38L32 38Z" fill="#e8552e"/>
<path d="M29 33L48 31L59 24L75 22L66 28L79 32L93 28L97 31L80 36L72 42L63 45L68 37L58 34L42 36Z" fill="#ffb04a"/>
<path d="M46.82 26.78L56.18 24.22Q57 24 57.74 24.42L63.26 27.58Q64 28 63.24 28.38L56.76 31.62Q56 32 55.16 31.91L47.84 31.09Q47 31 46.79 30.18L46.21 27.82Q46 27 46.82 26.78Z" fill="#4a4448" stroke="#2b2118" stroke-width="2"/>
<path d="M73.8 32.7L80.2 30.3Q81 30 81.66 30.53L85.34 33.47Q86 34 85.27 34.44L81.73 36.56Q81 37 80.24 36.62L73.76 33.38Q73 33 73.8 32.7Z" fill="#332e31" stroke="#2b2118" stroke-width="2"/>
<path d="M16 28L26 30M29 21L41 26M47 14L56 15M64 7L67 14M84 16L82 21M100 21L95 24M106 31L118 32M93 38L98 43M76 43L80 51M63 58L68 49M43 49L48 43M22 40L31 39" fill="none" stroke="#2b2118" stroke-width="2"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> mageFigure [
	<art: #figure named: 'mage'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#8a5a36"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#8a5a36"/>
<path d="M33.82 58.79Q53 54 62.43 64.37Q63 65 63.18 65.83L68 88L77.57 104.27Q78 105 77.25 105.4Q54 118 16.8 105.28Q16 105 16.33 104.22L25 84L32.74 59.81Q33 59 33.82 58.79Z" fill="#5f45a0" stroke="#2b2118" stroke-width="2"/>
<path d="M34 60L53 61L46 90L51 109Q37 110 18 104L27 84Z" fill="#8e6bd1"/>
<path d="M27 107L35 88L33 108Z" fill="#5f45a0"/>
<path d="M56 92L68 107L60 108Z" fill="#8e6bd1"/>
<path d="M19.81 99.26Q47 108 73.19 99.27Q74 99 74.47 99.71L77.53 104.29Q78 105 77.25 105.4Q54 118 16.8 105.28Q16 105 16.38 104.24L18.62 99.76Q19 99 19.81 99.26Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M32.15 61L22.85 61Q22 61 21.62 61.76L11.38 82.24Q11 83 11.79 83.32L25.21 88.68Q26 89 26.38 88.24L33.62 73.76Q34 73 33.93 72.15L33.07 61.85Q33 61 32.15 61Z" fill="#5f45a0" stroke="#2b2118" stroke-width="2"/>
<path d="M17.72 69.45L29.28 76.55Q30 77 29.67 77.78L27.33 83.22Q27 84 26.28 83.54L13.72 75.46Q13 75 13.47 74.29L16.53 69.71Q17 69 17.72 69.45Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M35.85 64L45.15 64Q46 64 45.72 64.8L39.28 83.2Q39 84 39.21 84.82L44.79 107.18Q45 108 44.15 107.93L32.85 107.07Q32 107 32.11 106.16L35 84L35 64.85Q35 64 35.85 64Z" fill="#5f45a0" stroke="#2b2118" stroke-width="2"/>
<path d="M26.85 76.05L58.15 77.95Q59 78 59.12 78.84L59.88 84.16Q60 85 59.15 84.95L25.85 83.05Q25 83 25.12 82.16L25.88 76.84Q26 76 26.85 76.05Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M27 77L44 79L43 83L26 82Z" fill="#8a5a36"/>
<path d="M32.85 76.08L41.15 76.92Q42 77 42 77.85L42 84.15Q42 85 41.15 84.92L32.85 84.08Q32 84 32 83.15L32 76.85Q32 76 32.85 76.08Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M22 40Q22 25 43 26Q65 27 63.08 46.15Q63 47 63.6 46.4L65.4 44.6Q66 44 66.85 44Q72 44 68 53Q66 57 60.84 56.14Q60 56 59.53 56.71Q54 65 39 64Q19 63 22 40Z" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<path d="M23 40Q23 28 41 28L55 38L53 52Q50 63 35 62Q21 60 23 40Z" fill="#a86f4c"/>
<ellipse cx="32" cy="49" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="47" cy="50" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M23.65 51.55L29.35 56.45Q30 57 30.81 56.73L38.19 54.27Q39 54 39.82 54.22L49.18 56.78Q50 57 50.6 56.4L58.4 48.6Q59 48 58.81 48.83L56.19 60.17Q56 61 55.44 61.64L43.56 75.36Q43 76 43.12 75.16L43.88 69.84Q44 69 43.19 69.27L32.81 72.73Q32 73 31.59 72.26L27 64L23.25 51.81Q23 51 23.65 51.55Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<path d="M30 64L50 58L57 52L55 60L45 72L46 66L33 71L36 66Z" fill="#3d2a1e"/>
<path d="M15.5 38.31L31 17Q35 11 46 10L77.16 5.13Q78 5 77.38 5.58L64.62 17.42Q64 18 64.11 18.84L65.89 33.16Q66 34 66.84 34.16Q82 37 85.68 46.21Q86 47 85.4 47.6Q78 55 61.82 50.24Q61 50 60.45 49.35L55.55 43.65Q55 43 54.21 42.68Q38 36 15.79 44.69Q15 45 15 44.15L15 39.85Q15 39 15.5 38.31Z" fill="#8e6bd1" stroke="#2b2118" stroke-width="2"/>
<path d="M46 11L76 6L63 18L65 34Q80 39 85 47Q74 53 62 49L53 36L50 19L60 12Z" fill="#5f45a0"/>
<path d="M20.81 30.75Q43 24 64.18 29.78Q65 30 65.18 30.83L66.82 38.17Q67 39 66.15 39L16.85 39Q16 39 16.38 38.24L19.62 31.76Q20 31 20.81 30.75Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M51 29L64 31L66 38L51 36Z" class="team-shade"/>
<path d="M9.72 41.54Q37 24 73 39Q84 43 85.62 46.24Q86 47 85.58 47.74Q82 54 70 50Q47 36 11.82 45.77Q11 46 10.62 45.24L9.38 42.76Q9 42 9.72 41.54Z" fill="#8e6bd1" stroke="#2b2118" stroke-width="2"/>
<path d="M49 38L72 40L84 47Q81 52 71 49Z" fill="#5f45a0"/>
<path d="M47.55 30.35L52.45 24.65Q53 24 53.56 24.64L59.44 31.36Q60 32 59.49 32.68L54.51 39.32Q54 40 53.48 39.33L47.52 31.67Q47 31 47.55 30.35Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M57.73 63.57Q69 57 73 74L78.7 89.2Q79 90 78.33 90.52Q70 97 55.82 93.22Q55 93 54.85 92.16L52.15 76.84Q52 76 52.33 75.22L56.67 64.78Q57 64 57.73 63.57Z" fill="#8e6bd1" stroke="#2b2118" stroke-width="2"/>
<path d="M67 65Q71 69 72 75L78 89L69 92L63 80Z" fill="#5f45a0"/>
<path d="M53.83 79.84L73.17 76.16Q74 76 74.27 76.81L75.73 81.19Q76 82 75.16 82.15L54.84 85.85Q54 86 53.86 85.16L53.14 80.84Q53 80 53.83 79.84Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="60" cy="88" rx="6" ry="7" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="59" cy="86" rx="4" ry="4" fill="#a86f4c"/>
<path d="M12.85 48L18.15 48Q19 48 19.01 48.85L19.99 104.15Q20 105 19.47 105.66L16.53 109.34Q16 110 15.77 109.18L14 103L12.03 48.85Q12 48 12.85 48Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M16 49L18 49L19 104L17 107Z" fill="#6e4a28"/>
<path d="M11.4 52.4L5.6 46.6Q5 46 5 45.15L5 38.85Q5 38 5.82 38.21L16.18 40.79Q17 41 17.76 40.62L26.24 36.38Q27 36 26.83 36.83L25.17 45.17Q25 46 24.4 46.6L18.6 52.4Q18 53 17.15 53L12.85 53Q12 53 11.4 52.4Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<circle cx="15" cy="36" r="11" fill="#8e6bd1" stroke="#2b2118" stroke-width="2"/>
<path d="M6 39Q20 45 21 29Q30 41 18 45Q10 48 6 39Z" fill="#5f45a0"/>
<circle cx="12" cy="33" r="5" fill="#c9b6f2"/>
<path d="M11 27L13 32L18 33L13 35L12 40L10 35L6 34L10 32Z" fill="#e2f6fb"/>
<path d="M5 18L7 22L10 23L7 24L6 27L4 24L1 23L4 22Z" fill="#c9b6f2"/>
<ellipse cx="17" cy="74" rx="6" ry="7" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="16" cy="72" rx="4" ry="4" fill="#a86f4c"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> mightIcon [
	<art: #icon named: 'might'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M12.54 1.65L16.46 6.35Q17 7 16.83 7.83L15.17 16.17Q15 17 14.15 17L9.85 17Q9 17 8.83 16.17L7.17 7.83Q7 7 7.54 6.35L11.46 1.65Q12 1 12.54 1.65Z" fill="#f08a3c" stroke="#2b2118" stroke-width="1.5"/>
<path d="M12 2L12 16L10 16L8 7Z" fill="#ffd27a"/>
<path d="M10.85 15L13.15 15Q14 15 14 15.85L14 22.15Q14 23 13.15 23L10.85 23Q10 23 10 22.15L10 15.85Q10 15 10.85 15Z" fill="#c0582a" stroke="#2b2118" stroke-width="1.5"/>
<path d="M3.83 13.18L11.17 14.82Q12 15 12.83 14.82L20.17 13.18Q21 13 20.83 13.83L20.17 17.17Q20 18 19.15 18L4.85 18Q4 18 3.83 17.17L3.17 13.83Q3 13 3.83 13.18Z" fill="#e8b84a" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> pawnFigure [
	<art: #figure named: 'pawn'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M30 108L34 78Q36 70 48 70Q60 70 62 78L66 108Q48 114 30 108Z" fill="#7d7f86" stroke="#2b2118" stroke-width="2"/>
<path d="M50 71Q60 71 62 78L66 108Q58 111 52 111Z" fill="#5a5c63"/>
<path d="M33 86Q48 92 63 86L64 94Q48 100 32 94Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M52 91Q58 90 63 86L64 94Q58 97 52 98Z" class="team-shade"/>
<circle cx="48" cy="54" r="17" fill="#f2c9a0" stroke="#2b2118" stroke-width="2"/>
<path d="M52 38Q65 42 65 54Q65 66 52 70Q60 62 60 54Q60 45 52 38Z" fill="#d9a27a"/>
<path d="M31 50Q32 36 48 36Q63 36 65 50Q56 44 48 46Q38 44 31 50Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<circle cx="42" cy="56" r="2" fill="#2b2118"/>
<circle cx="53" cy="56" r="2" fill="#2b2118"/>
</svg>
'
]

{ #category : 'decorations' }
SkArt class >> pillarDecoration [
	<art: #decoration named: 'pillar'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<path d="M19.79 96.7L47.21 86.3Q48 86 48.79 86.32L77.21 97.68Q78 98 78 98.85L78 108.15Q78 109 77.22 109.34L48.78 121.66Q48 122 47.22 121.66L18.78 109.34Q18 109 18.07 108.15L18.93 97.85Q19 97 19.79 96.7Z" fill="#7d776b" stroke="#2b2118" stroke-width="2"/>
<path d="M19 99L48 110L47 121L19 108Z" fill="#a8a294"/>
<path d="M19.79 96.68L47.21 85.32Q48 85 48.78 85.34L77.22 97.66Q78 98 77.22 98.34L48.78 110.66Q48 111 47.23 110.63L19.77 97.37Q19 97 19.79 96.68Z" fill="#a8a294" stroke="#2b2118" stroke-width="2"/>
<path d="M24.85 90L71.15 90Q72 90 72.08 90.85L72.92 99.15Q73 100 72.28 100.46Q51 114 23.75 99.4Q23 99 23.09 98.16L23.91 90.84Q24 90 24.85 90Z" fill="#7d776b" stroke="#2b2118" stroke-width="2"/>
<path d="M25 92L51 95L49 105Q33 104 24 98Z" fill="#a8a294"/>
<path d="M29.46 35.29L39.54 19.71Q40 19 40.82 19.21L51.18 21.79Q52 22 52.33 22.78L56.67 33.22Q57 34 57.76 33.62L66.24 29.38Q67 29 67 29.85L67 73.15Q67 74 66.4 74.6L62.6 78.4Q62 79 62.73 79.44L66.27 81.56Q67 82 67 82.85L67 93.15Q67 94 66.28 94.45Q48 106 29.72 94.45Q29 94 29 93.15L29 36.85Q29 36 29.46 35.29Z" fill="#a8a294" stroke="#2b2118" stroke-width="2"/>
<path d="M54 43L66 32L66 73L60 79L66 83L66 93L52 98Z" fill="#7d776b"/>
<path d="M29.46 35.29L39.54 19.71Q40 19 40.82 19.21L51.18 21.79Q52 22 52.33 22.78L56.67 33.22Q57 34 57.76 33.62L66.24 29.38Q67 29 66.44 29.64L53.56 44.36Q53 45 52.19 44.75L40.81 41.25Q40 41 39.67 41.78L37.33 47.22Q37 48 36.53 47.29L29.47 36.71Q29 36 29.46 35.29Z" fill="#7d776b" stroke="#2b2118" stroke-width="2"/>
<path d="M31 36L41 21L50 23L45 31L38 44Z" fill="#a8a294"/>
<path d="M34 50L39 55L39 91L34 89ZM44 52L50 53L49 94L44 94Z" fill="#7d776b"/>
<path d="M29 66L40.24 71.62Q41 72 41.27 72.81L42.73 77.19Q43 78 43.82 78.22L53.18 80.78Q54 81 54.82 80.79L62 79M41 72L47 67M48 111L48 121" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M26.15 103.03Q14.91 103.39 14.06 90.85Q14 90 14.85 90.06Q27.39 90.91 27.03 102.15Q27 103 26.15 103.03Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M27 103L14 90Q15.908399999999999 102.39160000000001 27 103Z" fill="#4a7434"/>
<path d="M26.72 102.2Q23.71 93.48 33.22 89.34Q34 89 34.2 89.83Q36.59 99.92 27.81 102.74Q27 103 26.72 102.2Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M27 103L34 89Q35.559599999999996 99.40480000000001 27 103Z" fill="#4a7434"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> poisonIcon [
	<art: #icon named: 'poison'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M11.83 1.83C11 6 3 10 4 16C5 25 20 25 20 15Q20 11 12.53 1.66Q12 1 11.83 1.83Z" fill="#9bd14a" stroke="#2b2118" stroke-width="1.5"/>
<path d="M14 5Q22 18 6 18Q9 23 16 21Q24 16 14 5Z" fill="#5f8f2a"/>
<path d="M8 15L10 11" fill="none" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]

{ #category : 'decorations' }
SkArt class >> rampartDecoration [
	<art: #decoration named: 'rampart'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<path d="M17.77 63.64L46.23 50.36Q47 50 47.78 50.33L59 55L62.4 58.4Q63 59 63.76 58.62L66.24 57.38Q67 57 67.73 57.43L78.27 63.57Q79 64 79 64.85L79 108.15Q79 109 78.22 109.33L48.78 121.67Q48 122 47.22 121.67L17.78 109.33Q17 109 17 108.15L17 93.85Q17 93 17.51 92.32L19.49 89.68Q20 89 19.49 88.32L17.51 85.68Q17 85 17 84.15L17 64.85Q17 64 17.77 63.64Z" fill="#a8a294" stroke="#2b2118" stroke-width="2"/>
<path d="M48 77L78 64L78 108L48 121Z" fill="#7d776b"/>
<path d="M17 64L30.22 69.67Q31 70 31.82 69.79L34.18 69.21Q35 69 35.51 69.68L37.49 72.32Q38 73 38.79 73.32L47.21 76.68Q48 77 48.78 76.67L79 64M48 77L48 122M17 79L47.22 91.67Q48 92 48.78 91.67L79 79M19 94L47.22 106.65Q48 107 48.78 106.67L79 94M32 71L32 85M63 71L63 86M40 89L40 104M56 89L56 103M29 99L29 114M67 99L67 114" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M18 75L26 82L18 78ZM34 85L39 85L47 87L47 90ZM18 105L28 112L18 108ZM41 104L47 101L47 106Z" fill="#7d776b"/>
<path d="M59 55L53.55 61.35Q53 62 52.16 62.09L44.84 62.91Q44 63 43.49 63.68L41 67M53 62L57 66M72 83L69.38 88.24Q69 89 69.6 89.6L73 93" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M17.54 108.35L21.46 103.65Q22 103 22.76 103.38L29.24 106.62Q30 107 30.12 107.84L30.88 113.16Q31 114 30.22 114.33L24.78 116.67Q24 117 23.44 116.36L17.56 109.64Q17 109 17.54 108.35Z" fill="#7d776b" stroke="#2b2118" stroke-width="2"/>
<path d="M19 109L22 104L29 107L24 110Z" fill="#a8a294"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> rangerFigure [
	<art: #figure named: 'ranger'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#8a5a36"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#8a5a36"/>
<path d="M33.84 55.86L62.16 51.14Q63 51 63.12 51.84Q67 80 84.4 97.4Q85 98 84.16 97.89L69.84 96.11Q69 96 68.76 96.81L66.24 105.19Q66 106 65.26 105.59L39.74 91.41Q39 91 38.29 91.46L19.71 103.54Q19 104 19.24 103.18L32.76 56.82Q33 56 33.84 55.86Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M51.28 72.2L64.72 33.8Q65 33 65.8 33.28L81.2 38.72Q82 39 81.71 39.8L66.29 82.2Q66 83 65.29 82.53L51.71 73.47Q51 73 51.28 72.2Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M69 45L78 17M75 48L88 26" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M72.6 21.4L78.4 15.6Q79 15 79.27 15.81L81.73 23.19Q82 24 81.49 24.68L76.51 31.32Q76 32 75.68 31.21L72.32 22.79Q72 22 72.6 21.4Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M82.68 27.49L89.32 22.51Q90 22 90.09 22.84L90.91 30.16Q91 31 90.32 31.51L83.68 36.49Q83 37 82.91 36.16L82.09 28.84Q82 28 82.68 27.49Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M64.81 34.24L83.19 39.76Q84 40 83.67 40.78L81.33 46.22Q81 47 80.19 46.74L62.81 41.26Q62 41 62.23 40.18L63.77 34.82Q64 34 64.81 34.24Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M29.85 58L57.15 58Q58 58 58.2 58.83L66.8 94.17Q67 95 66.18 95.21L51.82 98.79Q51 99 50.34 98.47L41.66 91.53Q41 91 40.32 91.51L33.68 96.49Q33 97 32.23 96.65L22.77 92.35Q22 92 22.17 91.17L28.83 58.83Q29 58 29.85 58Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M46 60L57 60L65 94L52 98L41 90Z" fill="#643f25"/>
<path d="M26.76 61.38L32 64L50.38 81.42Q51 82 51.66 81.47L55.34 78.53Q56 78 55.37 77.43L34.63 58.57Q34 58 33.2 58.3L26.8 60.7Q26 61 26.76 61.38Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M26.85 76.05L58.15 77.95Q59 78 59.12 78.84L59.88 84.16Q60 85 59.15 84.95L25.85 83.05Q25 83 25.12 82.16L25.88 76.84Q26 76 26.85 76.05Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M27 77L44 79L43 83L26 82Z" fill="#8a5a36"/>
<path d="M32.85 76.08L41.15 76.92Q42 77 42 77.85L42 84.15Q42 85 41.15 84.92L32.85 84.08Q32 84 32 83.15L32 76.85Q32 76 32.85 76.08Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M27.15 60.08L17.85 60.92Q17 61 16.73 61.81L12.27 75.19Q12 76 12.83 76.18L25.17 78.82Q26 79 26.46 78.28L32.54 68.72Q33 68 32.55 67.28L28.45 60.72Q28 60 27.15 60.08Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M17.83 44.17Q13 20 39 16L73.16 12.1Q74 12 73.52 12.7L65.48 24.3Q65 25 65.37 25.77Q77 50 61.64 63.44Q61 64 60.15 63.91L33.85 61.09Q33 61 32.42 60.38L18.58 45.62Q18 45 17.83 44.17Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M47 18L71 14L64 25Q74 47 61 62L42 55L57 36Z" fill="#4a7434"/>
<path d="M22 40Q22 25 43 26Q65 27 63.08 46.15Q63 47 63.6 46.4L65.4 44.6Q66 44 66.85 44Q72 44 68 53Q66 57 60.84 56.14Q60 56 59.53 56.71Q54 65 39 64Q19 63 22 40Z" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<path d="M23 40Q23 28 41 28L55 38L53 52Q50 63 35 62Q21 60 23 40Z" fill="#a86f4c"/>
<ellipse cx="32" cy="49" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="47" cy="50" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M16.88 50.16Q13 22 39 21Q66 21 64.05 54.15Q64 55 63.4 55.6L58.6 60.4Q58 61 57.82 60.17L54.18 43.83Q54 43 53.24 42.62L36.76 34.38Q36 34 35.37 34.57L17.63 50.43Q17 51 16.88 50.16Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M36 33L45 30L57 38L61 56L58 59L55 42Z" fill="#4a7434"/>
<path d="M55.84 59.89L85.16 56.11Q86 56 85.48 56.67L79.52 64.33Q79 65 79.74 65.41L87.26 69.59Q88 70 87.15 70.03L61.85 70.97Q61 71 60.59 70.25L55.41 60.75Q55 60 55.84 59.89Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<path d="M26.75 58.4Q39 65 60.23 55.35Q61 55 61.35 55.78L64.65 63.22Q65 64 64.21 64.32L40.79 73.68Q40 74 39.25 73.6L25.75 66.4Q25 66 25.11 65.16L25.89 58.84Q26 58 26.75 58.4Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M29 66L61 59L64 63L40 73Z" class="team-shade"/>
<path d="M59.84 65.87Q72 64 72.96 84.15Q73 85 72.18 85.21L57.82 88.79Q57 89 56.73 88.19L52.27 74.81Q52 74 52.56 73.36L58.44 66.64Q59 66 59.84 65.87Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M67 70L72 84L58 88L56 82Z" fill="#4a7434"/>
<path d="M55.84 79.85L71.16 77.15Q72 77 72.11 77.84L72.89 84.16Q73 85 72.16 85.15L56.84 87.85Q56 88 55.89 87.16L55.11 80.84Q55 80 55.84 79.85Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="61" cy="90" rx="6" ry="7" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="60" cy="88" rx="4" ry="4" fill="#a86f4c"/>
<path d="M15 29L17 103" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M16.4 25.6Q4 38 4 66Q4 92 18.38 105.42Q19 106 18.62 105.24L16 100Q10 85 10 66Q10 44 16 33L16.89 25.84Q17 25 16.4 25.6Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M6 68L9 68Q8 85 16 100Q7 89 6 68Z" fill="#6e4a28"/>
<path d="M4.85 63L11.15 63Q12 63 12.06 63.85L12.94 77.15Q13 78 12.15 78L4.85 78Q4 78 4 77.15L4 63.85Q4 63 4.85 63Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="12" cy="71" rx="6" ry="7" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="11" cy="69" rx="4" ry="4" fill="#a86f4c"/>
</svg>
'
]

{ #category : 'decorations' }
SkArt class >> reedsDecoration [
	<art: #decoration named: 'reeds'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<ellipse cx="47" cy="110" rx="19" ry="7" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M32.9 111.16Q28 69 12.7 58.48Q12 58 12.34 58.78Q23 83 23 104.15Q23 105 23.7 105.49L32.3 111.51Q33 112 32.9 111.16Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M51.19 110.17Q62 63 79.21 56.31Q80 56 79.52 56.7Q65 78 65 107.15Q65 108 64.17 108.18L51.83 110.82Q51 111 51.19 110.17Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M41.77 109.18Q27 56 40.48 38.67Q41 38 40.87 38.84Q38 57 52.77 109.18Q53 110 52.15 110L42.85 110Q42 110 41.77 109.18Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M57.34 114.22Q72 81 88.16 79.1Q89 79 88.4 79.6Q74 94 69.24 110.18Q69 111 68.19 111.27L57.81 114.73Q57 115 57.34 114.22Z" fill="#4a7434" stroke="#2b2118" stroke-width="2"/>
<path d="M26 42L35 111" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M22 49Q22 43 28 46Q31 48 30.05 64.15Q30 65 29.58 65.74Q26 72 22.47 66.71Q22 66 22 65.15L22 49Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M27 47L29 50L29 65Q26 70 23 65L26 63Z" fill="#6e4a28"/>
<path d="M68 49L58 111" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M64 56Q64 50 70 53Q73 55 72.05 71.15Q72 72 71.58 72.74Q68 79 64.47 73.71Q64 73 64 72.15L64 56Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M69 54L71 57L71 72Q68 77 65 72L68 70Z" fill="#6e4a28"/>
<path d="M51 29L49 111" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M47 36Q47 30 53 33Q56 35 55.05 51.15Q55 52 54.58 52.74Q51 59 47.47 53.71Q47 53 47 52.15L47 36Z" fill="#a0703f" stroke="#2b2118" stroke-width="2"/>
<path d="M52 34L54 37L54 52Q51 57 48 52L51 50Z" fill="#6e4a28"/>
<path d="M33.85 114.16Q29 88 8.78 79.33Q8 79 8.54 79.66Q22 96 23.89 110.16Q24 111 24.79 111.32L33.21 114.68Q34 115 33.85 114.16Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M32 113L14 84Q24 99 25 110Z" fill="#4a7434"/>
<path d="M41.62 117.24Q23 80 32.62 60.76Q33 60 33.07 60.85Q35 83 50.57 109.27Q51 110 50.36 110.56L42.64 117.44Q42 118 41.62 117.24Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M42 116Q33 90 33 72Q32 86 49 110Z" fill="#4a7434"/>
<path d="M46.07 114.15Q49 80 63.25 72.4Q64 72 63.68 72.79Q56 92 56.97 116.15Q57 117 56.16 116.85L46.84 115.15Q46 115 46.07 114.15Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M51 115L61 77Q55 99 56 116Z" fill="#4a7434"/>
<path d="M49.41 116.26Q59 99 79.17 94.2Q80 94 79.55 94.72L68.45 112.28Q68 113 67.17 113.18L49.83 116.82Q49 117 49.41 116.26Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M52 116L77 96L67 112Z" fill="#4a7434"/>
<path d="M44.71 118.2Q38 100 19.83 96.18Q19 96 19.5 96.68L32.5 114.32Q33 115 33.81 115.27L44.19 118.73Q45 119 44.71 118.2Z" fill="#6fa04a" stroke="#2b2118" stroke-width="2"/>
<path d="M43 117L23 98L34 114Z" fill="#4a7434"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> regenIcon [
	<art: #icon named: 'regen'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M10.73 15.19Q6 1 21.15 1.95Q22 2 22.06 2.85Q23 16 11.85 16Q11 16 10.73 15.19Z" fill="#6fa04a" stroke="#2b2118" stroke-width="1.5"/>
<path d="M12 15L21 3Q22 15 12 15Z" fill="#4a7434"/>
<path d="M10.15 18.08Q1 19 1 9.85Q1 9 1.85 8.93Q13 8 11.17 17.17Q11 18 10.15 18.08Z" fill="#6fa04a" stroke="#2b2118" stroke-width="1.5"/>
<path d="M2 10L11 17Q3 18 2 10Z" fill="#4a7434"/>
<path d="M11 23Q10 15 17 8M11 18L6 13" fill="none" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]

{ #category : 'class initialization' }
SkArt class >> reset [
	"Forget the pictures read, as after an import."

	arts := nil
]

{ #category : 'decorations' }
SkArt class >> rockDecoration [
	<art: #decoration named: 'rock'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<path d="M16.79 106.18L12.21 87.82Q12 87 12.58 86.38L28.42 69.62Q29 69 29.22 68.18L31.78 58.82Q32 58 32.84 57.85L53.16 54.15Q54 54 54.54 54.66L67.46 70.34Q68 71 68.82 71.22L78.18 73.78Q79 74 79.24 74.82L85.76 97.18Q86 98 85.42 98.62L73.58 111.38Q73 112 72.19 112.24L53.81 117.76Q53 118 52.16 117.89L31 115L17.74 107.42Q17 107 16.79 106.18Z" fill="#4a4448" stroke="#2b2118" stroke-width="2"/>
<path d="M54 55L67 72L59 89L70 79L79 75L85 98L72 111L53 117L38 115L46 105L49 76Z" fill="#332e31"/>
<path d="M13 87L35.15 86.04Q36 86 36.67 85.48L48.33 76.52Q49 76 48.42 75.38L32 58M36 86L41.76 105.19Q42 106 41.34 106.54L31 115M46 105L59 89L70 79L79 74M53 118L63.56 100.73Q64 100 64.85 100.04L83 101M64 100L60 89" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M12.54 106.35L21.46 95.65Q22 95 22.83 95.19L34.17 97.81Q35 98 35.27 98.81L39.73 112.19Q40 113 39.22 113.33L28.78 117.67Q28 118 27.19 117.75L15.81 114.25Q15 114 14.67 113.22L12.33 107.78Q12 107 12.54 106.35Z" fill="#4a4448" stroke="#2b2118" stroke-width="2"/>
<path d="M35 99L39 112L28 117L25 106Z" fill="#332e31"/>
<path d="M13 107L24.15 106.07Q25 106 25.66 105.47L35 98" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M60.49 114.31L64.51 108.69Q65 108 65.83 107.83L74.17 106.17Q75 106 75.6 106.6L80.4 111.4Q81 112 80.28 112.45L73.72 116.55Q73 117 72.16 116.87L60.84 115.13Q60 115 60.49 114.31Z" fill="#4a4448" stroke="#2b2118" stroke-width="2"/>
<path d="M61 115L74 112L75 107L80 112L73 116Z" fill="#332e31"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> rogueFigure [
	<art: #figure named: 'rogue'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M40.67 57.53Q59 72 86.23 59.36Q87 59 86.67 59.78L81.33 72.22Q81 73 81.82 73.22L91.18 75.78Q92 76 91.4 76.6L77.6 90.4Q77 91 76.17 91.19L55.83 95.81Q55 96 54.44 95.36L41.56 80.64Q41 80 40.96 79.15L40.04 57.85Q40 57 40.67 57.53Z" fill="#26222b" stroke="#2b2118" stroke-width="2"/>
<path d="M47 65Q76 73 85 62L74 77L60 82Z" fill="#3a3440"/>
<path d="M30.85 77L54.15 77Q55 77 55.55 77.65L76.45 102.35Q77 103 76.28 103.45L69.72 107.55Q69 108 68.26 107.58L43.74 93.42Q43 93 42.38 93.58L29.62 105.42Q29 106 28.18 105.78L18.82 103.22Q18 103 18.06 102.15L18.94 89.85Q19 89 19.57 88.37L29.43 77.63Q30 77 30.85 77Z" fill="#3a3440" stroke="#2b2118" stroke-width="2"/>
<path d="M21 97L30 90L54 85L75 103L69 107L43 92L29 104L19 102Z" fill="#26222b"/>
<path d="M17.84 96.11L32.16 97.89Q33 98 32.83 98.83L31.17 107.17Q31 108 30.35 108.54Q25 113 12.79 108.31Q12 108 12 107.15Q12 103 17.16 102.14Q18 102 17.86 101.16L17.14 96.84Q17 96 17.84 96.11Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M59.79 96.69L71.21 92.31Q72 92 72.38 92.76L79.62 107.24Q80 108 79.34 108.53L75.66 111.47Q75 112 74.15 112L58.85 112Q58 112 57.56 111.27Q55 107 63.22 103.35Q64 103 63.46 102.35L59.54 97.65Q59 97 59.79 96.69Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M19 98L29 99L24 106L14 107L19 103ZM61 98L69 96L73 106L59 110L66 104Z" fill="#8a5a36"/>
<path d="M31.83 57.81L52.17 53.19Q53 53 53.35 53.78L65.65 81.22Q66 82 65.16 82.11L34 86L18.84 84.11Q18 84 17.62 83.24L13.38 74.76Q13 74 13.64 73.44L30.36 58.56Q31 58 31.83 57.81Z" fill="#3a3440" stroke="#2b2118" stroke-width="2"/>
<path d="M50.85 78.05L81.15 79.95Q82 80 81.31 80.49L75.69 84.51Q75 85 75.64 85.56L83.36 92.44Q84 93 83.16 92.87L52.84 88.13Q52 88 51.83 87.17L50.17 78.83Q50 78 50.85 78.05Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<path d="M28.83 76.81L57.17 70.19Q58 70 58.44 70.73L63.56 79.27Q64 80 63.18 80.21L32.82 87.79Q32 88 31.71 87.2L28.29 77.8Q28 77 28.83 76.81Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M31 83L60 76L63 79L33 87Z" class="team-shade"/>
<path d="M11.92 59.15Q9 28 34 24Q57 19 69.48 35.32Q70 36 69.17 36.17L65.83 36.83Q65 37 65.24 37.82L69.76 53.18Q70 54 69.44 54.64L56.56 69.36Q56 70 55.15 70.08L23.85 72.92Q23 73 22.45 72.35L12.55 60.65Q12 60 11.92 59.15Z" fill="#3a3440" stroke="#2b2118" stroke-width="2"/>
<path d="M42 25Q58 26 68 35L63 37L69 54L56 69L30 72L40 50L55 42Z" fill="#26222b"/>
<path d="M16.06 57.15Q17 44 34 44Q51 44 50.05 59.15Q50 60 49.28 60.46L36.72 68.54Q36 69 35.17 68.83L21.83 66.17Q21 66 20.55 65.28L16.45 58.72Q16 58 16.06 57.15Z" fill="#f2c9a0" stroke="#2b2118" stroke-width="2"/>
<path d="M18 54L32 45L49 51L49 59L41 55L34 50Z" fill="#d9a27a"/>
<ellipse cx="24" cy="55" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="39" cy="56" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M15.84 60.89L30 59L50.15 58.04Q51 58 50.49 58.68L42.51 69.32Q42 70 41.18 70.23L28.82 73.77Q28 74 27.25 73.59L17.75 68.41Q17 68 16.77 67.18L15.23 61.82Q15 61 15.84 60.89Z" fill="#26222b" stroke="#2b2118" stroke-width="2"/>
<path d="M16 62L31 60L47 59L28 66L18 65Z" fill="#3a3440"/>
<path d="M13.1 57.16Q16 33 34 33Q49 32 55.72 51.2Q56 52 55.59 52.74L51.41 60.26Q51 61 50.75 60.19Q47 48 31.82 44.21Q31 44 30.33 44.52L13.67 57.48Q13 58 13.1 57.16Z" fill="#3a3440" stroke="#2b2118" stroke-width="2"/>
<path d="M52.83 61.82Q71 58 71.96 76.15Q72 77 71.46 77.66L63.54 87.34Q63 88 62.21 87.68L48.79 82.32Q48 82 48.27 81.19L51 73L51.92 62.85Q52 62 52.83 61.82Z" fill="#3a3440" stroke="#2b2118" stroke-width="2"/>
<path d="M66 66L71 77L63 87L50 82L61 79Z" fill="#26222b"/>
<path d="M51.74 74.42L66.26 82.58Q67 83 66.53 83.71L61.47 91.29Q61 92 60.26 91.58L45.74 83.42Q45 83 45.47 82.29L50.53 74.71Q51 74 51.74 74.42Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M13.63 82.23L3.37 60.77Q3 60 3 60.85L3 74.15Q3 75 3.35 75.77L7.65 85.23Q8 86 8.76 85.62L13.24 83.38Q14 83 13.63 82.23Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M4 66L13 82L9 84Z" fill="#8d96a3"/>
<path d="M5.76 82.62L16.24 77.38Q17 77 17.38 77.76L18.62 80.24Q19 81 18.24 81.38L7.76 86.62Q7 87 6.62 86.24L5.38 83.76Q5 83 5.76 82.62Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="15" cy="87" rx="6" ry="7" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="14" cy="85" rx="4" ry="4" fill="#8a5a36"/>
<path d="M43.21 85.68L17.79 75.32Q17 75 17.55 75.65L27.45 87.35Q28 88 28.78 88.33L41.22 93.67Q42 94 42.21 93.18L43.79 86.82Q44 86 43.21 85.68Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M21 78L43 90L42 93L29 87Z" fill="#8d96a3"/>
<path d="M43.79 81.32L47.21 82.68Q48 83 47.75 83.81L43.25 98.19Q43 99 42.21 98.68L38.79 97.32Q38 97 38.25 96.19L42.75 81.81Q43 81 43.79 81.32Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="51" cy="92" rx="6" ry="7" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="50" cy="90" rx="4" ry="4" fill="#8a5a36"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> rootedIcon [
	<art: #icon named: 'rooted'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M8.85 2L15.15 2Q16 2 15.89 2.84L15.11 9.16Q15 10 15.76 10.38L20.24 12.62Q21 13 21.23 13.82L22.77 19.18Q23 20 22.29 19.53L17.55 16.37Q17 16 16.34 16L14.66 16Q14 16 14.21 16.63L15.73 21.19Q16 22 15.27 21.56L11.73 19.44Q11 19 10.62 18.24L9.38 15.76Q9 15 8.56 15.73L6.44 19.27Q6 20 5.17 20.17L1.83 20.83Q1 21 1.44 20.27L3.64 16.6Q4 16 3.78 15.34L3.22 13.66Q3 13 3.62 12.69L8.24 10.38Q9 10 8.89 9.16L8.11 2.84Q8 2 8.85 2Z" fill="#a0703f" stroke="#2b2118" stroke-width="1.5"/>
<path d="M13 3L15 3L14 11L20 14L21 18L17 15L13 15L15 20L11 18L11 12Z" fill="#6e4a28"/>
<path d="M1 10L7 10M17 10L23 10" fill="none" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> sapperFigure [
	<art: #figure named: 'sapper'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#8a5a36"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#8a5a36"/>
<path d="M19.15 71.16Q23 50 54 55Q79 55 76.1 80.16Q76 81 75.4 81.6L63.6 93.4Q63 94 62.16 93.85L24.84 87.15Q24 87 23.73 86.19L19.27 72.81Q19 72 19.15 71.16Z" fill="#efe3c6" stroke="#2b2118" stroke-width="2"/>
<path d="M29.85 56L34.15 56Q35 56 35.08 56.85L35.92 65.15Q36 66 36.85 66L49.15 66Q50 66 50.38 65.24L55.62 54.76Q56 54 56.81 54.27L61.19 55.73Q62 56 61.81 56.83L58.19 72.17Q58 73 58.36 73.77L69.64 98.23Q70 99 69.17 99.18L47.83 103.82Q47 104 46.18 103.79L24.82 98.21Q24 98 24.1 97.16L28.9 56.84Q29 56 29.85 56Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M56 59L61 57L57 73L68 98L48 103L43 94L51 75Z" fill="#643f25"/>
<path d="M33.84 84.09L50.16 85.91Q51 86 50.85 86.84L49.15 96.16Q49 97 48.16 96.9L32.84 95.1Q32 95 32.08 94.15L32.92 84.85Q33 84 33.84 84.09Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M32 89L50 91" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M58.84 75.85L74.16 73.15Q75 73 75.06 73.85L75.94 86.15Q76 87 75.21 87.31L63.79 91.69Q63 92 62.75 91.19L58.25 76.81Q58 76 58.84 75.85Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="65" cy="91" rx="6" ry="7" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="64" cy="89" rx="4" ry="4" fill="#a86f4c"/>
<path d="M18.73 44.19L14.27 30.81Q14 30 14.83 30.18L22.17 31.82Q23 32 22.67 31.22L18.33 20.78Q18 20 18.82 20.21L29.18 22.79Q30 23 30.08 22.15L30.92 12.85Q31 12 31.73 12.43L42.27 18.57Q43 19 43.7 18.52L55.3 10.48Q56 10 56 10.85L56 17.15Q56 18 56.85 18Q73 18 73 37.15Q73 38 73.78 37.67L79.22 35.33Q80 35 79.59 35.74L69.41 54.26Q69 55 68.19 55.25L56.81 58.75Q56 59 55.21 58.7L19.79 45.3Q19 45 18.73 44.19Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<path d="M56 19Q72 20 72 40L78 37L69 54L50 58L61 33Z" fill="#3d2a1e"/>
<path d="M22 40Q22 25 43 26Q65 27 63.08 46.15Q63 47 63.6 46.4L65.4 44.6Q66 44 66.85 44Q72 44 68 53Q66 57 60.84 56.14Q60 56 59.53 56.71Q54 65 39 64Q19 63 22 40Z" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<path d="M23 40Q23 28 41 28L55 38L53 52Q50 63 35 62Q21 60 23 40Z" fill="#a86f4c"/>
<ellipse cx="32" cy="49" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="47" cy="50" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M19 39.15L19 28.85Q19 28 19.85 27.92L51.15 25.08Q52 25 52.81 25.27L66.19 29.73Q67 30 66.79 30.82L62.21 49.18Q62 50 61.18 50.23L55.82 51.77Q55 52 54.93 51.15L54.07 39.85Q54 39 53.2 38.71L43.8 35.29Q43 35 42.51 35.69L38.49 41.31Q38 42 37.4 41.4L34.6 38.6Q34 38 33.16 38.11L19.84 39.89Q19 40 19 39.15Z" fill="#6b4226" stroke="#2b2118" stroke-width="2"/>
<path d="M18.85 28.98L66.15 28.02Q67 28 67.27 28.81L69.73 36.19Q70 37 69.15 37.03L19.85 38.97Q19 39 18.92 38.15L18.08 29.85Q18 29 18.85 28.98Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<circle cx="27" cy="32" r="11" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<circle cx="27" cy="32" r="7" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M21 32Q22 26 28 26L23 36Z" fill="#8fd3e8"/>
<circle cx="21" cy="26" r="1.6" fill="#fbe49a"/>
<circle cx="48" cy="31" r="11" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<circle cx="48" cy="31" r="7" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M42 31Q43 25 49 25L44 35Z" fill="#8fd3e8"/>
<circle cx="42" cy="25" r="1.6" fill="#fbe49a"/>
<path d="M58.78 59.65L77.22 51.35Q78 51 77.73 51.81L75.27 59.19Q75 60 75.68 60.51L82.32 65.49Q83 66 82.15 66.08L63.85 67.92Q63 68 62.55 67.28L58.45 60.72Q58 60 58.78 59.65Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<path d="M26.75 58.4Q39 65 60.23 55.35Q61 55 61.35 55.78L64.65 63.22Q65 64 64.21 64.32L40.79 73.68Q40 74 39.25 73.6L25.75 66.4Q25 66 25.11 65.16L25.89 58.84Q26 58 26.75 58.4Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M29 66L61 59L64 63L40 73Z" class="team-shade"/>
<path d="M23.72 69.55L30.28 65.45Q31 65 31.76 65.37L67.24 82.63Q68 83 67.46 83.66L59.54 93.34Q59 94 58.29 93.53L23.71 70.47Q23 70 23.72 69.55Z" fill="#643f25" stroke="#2b2118" stroke-width="2"/>
<path d="M52.79 80.18L52.21 77.82Q52 77 52.83 76.83L56.17 76.17Q57 76 57.17 76.83L57.83 80.17Q58 81 57.15 81L53.85 81Q53 81 52.79 80.18Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<circle cx="57" cy="86" r="6" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<circle cx="55.8" cy="84.8" r="3.9000000000000004" fill="#5c6470"/>
<ellipse cx="55.2" cy="83.3" rx="1.3800000000000001" ry="0.8400000000000001" fill="#c9ced6"/>
<path d="M39.79 74.18L39.21 71.82Q39 71 39.83 70.83L43.17 70.17Q44 70 44.17 70.83L44.83 74.17Q45 75 44.15 75L40.85 75Q40 75 39.79 74.18Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<circle cx="44" cy="80" r="6" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<circle cx="42.8" cy="78.8" r="3.9000000000000004" fill="#5c6470"/>
<ellipse cx="42.2" cy="77.3" rx="1.3800000000000001" ry="0.8400000000000001" fill="#c9ced6"/>
<path d="M26.79 68.18L26.21 65.82Q26 65 26.83 64.83L30.17 64.17Q31 64 31.17 64.83L31.83 68.17Q32 69 31.15 69L27.85 69Q27 69 26.79 68.18Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<circle cx="31" cy="74" r="6" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<circle cx="29.8" cy="72.8" r="3.9000000000000004" fill="#5c6470"/>
<ellipse cx="29.2" cy="71.3" rx="1.3800000000000001" ry="0.8400000000000001" fill="#c9ced6"/>
<ellipse cx="20" cy="83" rx="6" ry="7" fill="#85533a" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="19" cy="81" rx="4" ry="4" fill="#a86f4c"/>
<path d="M14 60Q20 51 9 44" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M9.18 50.79Q2 49 3.82 40.83Q4 40 4.6 40.6L6.4 42.4Q7 43 7.15 42.16L8.85 32.84Q9 32 9.45 32.72L13.55 39.28Q14 40 14.6 39.4L16.4 37.6Q17 37 17.32 37.79Q21 47 10.8 50.71Q10 51 9.18 50.79Z" fill="#f08a3c" stroke="#2b2118" stroke-width="2"/>
<path d="M10 50Q6 47 10 41L12 45L15 43Q16 49 10 50Z" fill="#ffd27a"/>
<path d="M11.79 58.18L11.21 55.82Q11 55 11.83 54.83L15.17 54.17Q16 54 16.17 54.83L16.83 58.17Q17 59 16.15 59L12.85 59Q12 59 11.79 58.18Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<circle cx="16" cy="71" r="13" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<circle cx="13.4" cy="68.4" r="8.450000000000001" fill="#5c6470"/>
<ellipse cx="12.1" cy="65.15" rx="2.99" ry="1.8200000000000003" fill="#c9ced6"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> shieldIcon [
	<art: #icon named: 'shield'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M2.79 4.68L11.21 1.32Q12 1 12.79 1.32L21.21 4.68Q22 5 21.91 5.84L21 14Q20 19 12.76 22.62Q12 23 11.24 22.62Q4 19 3 14L2.09 5.84Q2 5 2.79 4.68Z" fill="#c9ced6" stroke="#2b2118" stroke-width="1.5"/>
<path d="M12 2L21 6L20 14Q19 19 12 22Z" fill="#8d96a3"/>
<path d="M6.76 7.62L11.24 5.38Q12 5 12.76 5.38L17.24 7.62Q18 8 17.86 8.84L17.14 13.16Q17 14 16.4 14.6L12.6 18.4Q12 19 11.4 18.4L7.6 14.6Q7 14 6.86 13.16L6.14 8.84Q6 8 6.76 7.62Z" fill="#8fd3e8" stroke="#2b2118" stroke-width="1.5"/>
<path d="M12 6L17 8L16 14L12 18Z" fill="#5aa5c4"/>
</svg>
'
]

{ #category : 'marks' }
SkArt class >> shrineMark [
	<art: #mark named: 'shrine'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 64">
<ellipse cx="64" cy="34" rx="41" ry="20" fill="#7d776b" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="64" cy="31" rx="42" ry="19" fill="#a8a294" stroke="#2b2118" stroke-width="2"/>
<path d="M31 43L31 46M48 49L48 52M80 49L80 52M97 43L97 46" fill="none" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="64" cy="31" rx="36" ry="16" fill="#7d776b" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="64" cy="31" rx="21" ry="9" fill="#a8a294" stroke="#2b2118" stroke-width="2"/>
<path d="M87 28.7L97 28.7L97 33.3L91 33.3L91 31.92L94 31.92L94 30.08L87 30.08Z" fill="#fff1a8"/>
<path d="M85.55 35.36L93.64 38.06L87.76 41.78L82.9 40.16L84.67 39.04L87.09 39.86L89.45 38.37L83.78 36.47Z" fill="#fff1a8"/>
<path d="M75.86 40.35L78.95 44.73L69.44 46.15L67.59 43.52L70.44 43.1L71.37 44.41L75.17 43.84L73.01 40.78Z" fill="#fff1a8"/>
<path d="M61.65 41.77L58.56 46.15L49.05 44.73L50.9 42.1L53.75 42.53L52.83 43.84L56.63 44.41L58.79 41.35Z" fill="#fff1a8"/>
<path d="M48.33 39.08L40.24 41.78L34.36 38.06L39.22 36.44L40.98 37.56L38.55 38.37L40.91 39.86L46.57 37.96Z" fill="#fff1a8"/>
<path d="M41 33.3L31 33.3L31 28.7L37 28.7L37 30.08L34 30.08L34 31.92L41 31.92Z" fill="#fff1a8"/>
<path d="M42.45 26.64L34.36 23.94L40.24 20.22L45.1 21.84L43.33 22.96L40.91 22.14L38.55 23.63L44.22 25.53Z" fill="#fff1a8"/>
<path d="M52.14 21.65L49.05 17.27L58.56 15.85L60.41 18.48L57.56 18.9L56.63 17.59L52.83 18.16L54.99 21.22Z" fill="#fff1a8"/>
<path d="M66.35 20.23L69.44 15.85L78.95 17.27L77.1 19.9L74.25 19.47L75.17 18.16L71.37 17.59L69.21 20.65Z" fill="#fff1a8"/>
<path d="M79.67 22.92L87.76 20.22L93.64 23.94L88.78 25.56L87.02 24.44L89.45 23.63L87.09 22.14L81.43 24.04Z" fill="#fff1a8"/>
<path d="M64.44 17.73L69.56 26.27Q70 27 70.82 27.23L83.18 30.77Q84 31 83.18 31.23L70.82 34.77Q70 35 69.56 35.73L64.44 44.27Q64 45 63.56 44.27L58.44 35.73Q58 35 57.18 34.77L44.82 31.23Q44 31 44.82 30.77L57.18 27.23Q58 27 58.44 26.27L63.56 17.73Q64 17 64.44 17.73Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M64 19L65 31L81 31L69 34L64 43L63 31L47 31L59 28Z" fill="#fff1a8"/>
<circle cx="64" cy="31" r="4" fill="#fbe49a" stroke="#2b2118" stroke-width="2"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> slowIcon [
	<art: #icon named: 'slow'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M5.85 4L18.15 4Q19 4 19 4.85Q19 10 14.79 11.68Q14 12 14.73 12.44Q19 15 19 19.15Q19 20 18.15 20L5.85 20Q5 20 5 19.15Q5 15 9.27 12.44Q10 12 9.21 11.68Q5 10 5 4.85Q5 4 5.85 4Z" fill="#efe3c6" stroke="#2b2118" stroke-width="1.5"/>
<path d="M8 8L16 8L12 12L17 19L7 19L12 12Z" fill="#d9a441"/>
<path d="M3.85 1L20.15 1Q21 1 21 1.85L21 4.15Q21 5 20.15 5L3.85 5Q3 5 3 4.15L3 1.85Q3 1 3.85 1ZM3.85 19L20.15 19Q21 19 21 19.85L21 22.15Q21 23 20.15 23L3.85 23Q3 23 3 22.15L3 19.85Q3 19 3.85 19Z" fill="#a0703f" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]

{ #category : 'marks' }
SkArt class >> springMark [
	<art: #mark named: 'spring'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 64">
<path d="M12.57 31.37Q22 21 43.15 20.04Q44 20 44.17 19.17Q46 10 66 10Q85 12 85.91 20.16Q86 21 86.85 20.96Q105 20 115.43 31.37Q116 32 115.44 32.64Q108 41 84.85 41.96Q84 42 83.83 42.83Q82 52 63 54Q46 53 41.41 44.74Q41 44 40.16 43.87Q21 41 12.6 32.6Q12 32 12.57 31.37Z" fill="#5aa5c4" stroke="#2b2118" stroke-width="2"/>
<path d="M15 32Q28 22 49 23Q50 17 67 16Q79 17 82 25Q100 23 111 32Q100 37 80 38Q75 49 60 49Q47 47 46 40Q27 39 15 32Z" fill="#8fd3e8"/>
<path d="M24 31L40 27L52 28L34 32ZM56 43Q71 43 76 36Q77 46 56 43ZM78 31L93 28L101 31L88 32Z" fill="#e2f6fb"/>
<path d="M59.12 12.84L60.88 25.16Q61 26 61.83 26.17L70.17 27.83Q71 28 70.17 28.17L61.83 29.83Q61 30 60.88 30.84L59.12 43.16Q59 44 58.88 43.16L57.12 30.84Q57 30 56.17 29.83L47.83 28.17Q47 28 47.83 27.83L56.17 26.17Q57 26 57.12 25.16L58.88 12.84Q59 12 59.12 12.84Z" fill="#e2f6fb" stroke="#2b2118" stroke-width="2"/>
<path d="M79.27 12.81L80.73 17.19Q81 18 81.76 18.38L84.24 19.62Q85 20 84.24 20.38L81.76 21.62Q81 22 80.73 22.81L79.27 27.19Q79 28 78.73 27.19L77.27 22.81Q77 22 76.24 21.62L73.76 20.38Q73 20 73.76 19.62L76.24 18.38Q77 18 77.27 17.19L78.73 12.81Q79 12 79.27 12.81Z" fill="#fff1a8" stroke="#2b2118" stroke-width="2"/>
<path d="M43.32 29.79L44.71 33.26Q45 34 45.66 34.44L47.34 35.56Q48 36 47.34 36.44L45.66 37.56Q45 38 44.71 38.74L43.32 42.21Q43 43 42.68 42.21L41.29 38.74Q41 38 40.34 37.56L38.66 36.44Q38 36 38.66 35.56L40.34 34.44Q41 34 41.29 33.26L42.68 29.79Q43 29 43.32 29.79Z" fill="#e2f6fb" stroke="#2b2118" stroke-width="2"/>
</svg>
'
]

{ #category : 'accessing' }
SkArt class >> svgs [
	"Each picture's SVG, by its kind and its name."

	| svgs |
	svgs := Dictionary new.
	(Pragma allNamed: #art:named: in: self class) do: [ :each |
		svgs at: each arguments first -> each arguments second put: (each method valueWithReceiver: self) ].
	^ svgs
]

{ #category : 'marks' }
SkArt class >> trapMark [
	<art: #mark named: 'trap'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 64">
<path d="M17.76 32.63L56 14L67.15 13.07Q68 13 68.78 13.34L110.22 31.66Q111 32 110.68 32.79L109.32 36.21Q109 37 108.21 37.32L65.79 54.68Q65 55 64.18 54.79L53 52L17.78 37.33Q17 37 17 36.15L17 33.85Q17 33 17.76 32.63Z" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<path d="M17.77 32.64L57.23 14.36Q58 14 58.85 14L68.15 14Q69 14 69.78 14.33L110.22 31.67Q111 32 110.21 32.31L63.79 50.69Q63 51 62.21 50.69L17.79 33.31Q17 33 17.77 32.64Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M22.14 29.16L22.86 24.84Q23 24 23.83 24.18L31.17 25.82Q32 26 32.42 25.26L35.58 19.74Q36 19 36.83 19.17L45.17 20.83Q46 21 46.52 20.33L52.48 12.67Q53 12 53.74 12.41L61.26 16.59Q62 17 62.73 16.56L71.27 11.44Q72 11 72.47 11.71L77.53 19.29Q78 20 78.84 19.85L88.16 18.15Q89 18 89.45 18.72L93.55 25.28Q94 26 94.84 25.89L101.16 25.11Q102 25 102.38 25.76L105.62 32.24Q106 33 105.16 33.09L97.84 33.91Q97 34 96.19 33.74L66.81 24.26Q66 24 65.2 24.29L36.8 34.71Q36 35 35.2 34.71L22.8 30.29Q22 30 22.14 29.16Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M24 26L33 28L37 21L47 23L54 14L62 19L72 13L78 22L88 20L93 28L66 21L33 31Z" fill="#c9ced6"/>
<ellipse cx="64" cy="34" rx="16" ry="8" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="64" cy="31" rx="14" ry="7" fill="#b8862e" stroke="#2b2118" stroke-width="2"/>
<path d="M51 31Q53 25 64 25Q74 25 76 29Q66 35 51 31Z" fill="#e8b84a"/>
<path d="M20.83 33.18L33.17 35.82Q34 36 34.45 35.28L38.55 28.72Q39 28 39.46 28.72L45.54 38.28Q46 39 46.6 38.4L52.4 32.6Q53 32 53.5 32.69L60.5 42.31Q61 43 61.66 42.46L71.34 34.54Q72 34 72.38 34.76L75.62 41.24Q76 42 76.58 41.38L87.42 29.62Q88 29 88.38 29.76L91.62 36.24Q92 37 92.78 36.67L105.22 31.33Q106 31 105.62 31.76L102.38 38.24Q102 39 101.22 39.33L66.78 53.67Q66 54 65.15 53.92L56 53L25.78 40.33Q25 40 24.51 39.31L20.49 33.69Q20 33 20.83 33.18Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M23 35L35 38L39 30L46 41L53 34L61 45L72 36L76 44L88 31L91 39L103 34L77 46L58 49Z" fill="#c9ced6"/>
<circle cx="22" cy="33" r="5" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<circle cx="106" cy="33" r="5" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
</svg>
'
]

{ #category : 'figures' }
SkArt class >> warriorFigure [
	<art: #figure named: 'warrior'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 128">
<style>.team{fill:#3b78d8}.team-shade{fill:#28539a}</style>
<path d="M18 110Q18 101 48 101Q78 101 78 110L78 114C78 127 18 127 18 114L18 110Z" class="team-shade" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="30" ry="9" class="team" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="48" cy="110" rx="22" ry="6" class="team-shade"/>
<path d="M28.85 88L43.15 88Q44 88 43.91 88.84L42 106Q41 112 22.84 109.13Q22 109 21.62 108.24Q19 103 26.2 100.3Q27 100 27.07 99.15L27.93 88.85Q28 88 28.85 88Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M29 97L37 99L35 105L22 106Q23 102 28 101Z" fill="#c9ced6"/>
<path d="M50.85 90.94L64.15 90.06Q65 90 65.14 90.84L67.86 107.16Q68 108 67.62 108.76Q65 114 46.85 112.09Q46 112 45.58 111.26Q42 105 50.19 102.27Q51 102 50.92 101.15L50.08 91.85Q50 91 50.85 90.94Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M52 99L61 100L60 108L47 109Q47 105 52 103Z" fill="#c9ced6"/>
<path d="M28.85 72.02L61.15 72.98Q62 73 62.25 73.81L68.75 95.19Q69 96 68.16 96.14L51.84 98.86Q51 99 50.36 98.44L43.64 92.56Q43 92 42.31 92.49L36.69 96.51Q36 97 35.17 96.83L21.83 94.17Q21 94 21.26 93.19L27.74 72.81Q28 72 28.85 72.02Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M28 75L48 76L39 91L23 92Z" fill="#c9ced6"/>
<path d="M25 86L38 89M52 91L65 88" fill="none" stroke="#2b2118" stroke-width="2"/>
<path d="M21.76 61.62Q41 52 62.2 59.71Q63 60 63.32 60.79L70.68 79.21Q71 80 70.22 80.34L55.78 86.66Q55 87 54.17 86.83L31 82L17.82 78.23Q17 78 17.21 77.18L20.79 62.82Q21 62 21.76 61.62Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M26.83 60.83L50.17 56.17Q51 56 51.64 56.56L65.36 68.44Q66 69 65.55 69.72L58.45 81.28Q58 82 57.15 82L34.85 82Q34 82 33.7 81.21L26.3 61.79Q26 61 26.83 60.83Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M43 69L57 61L65 69L57 81L38 80Z" fill="#8d96a3"/>
<path d="M30.85 61.04L50.15 61.96Q51 62 50.76 62.82L46.24 78.18Q46 79 46.17 79.83L49.83 98.17Q50 99 49.22 99.33L38.78 103.67Q38 104 37.27 103.56L28.73 98.44Q28 98 28.24 97.19L33.76 78.81Q34 78 33.81 77.17L30.19 61.83Q30 61 30.85 61.04Z" class="team" stroke="#2b2118" stroke-width="2"/>
<path d="M42 67L49 64L45 79L49 98L38 103L39 87Z" class="team-shade"/>
<path d="M29.84 76.1L54.16 78.9Q55 79 54.88 79.84L54.12 85.16Q54 86 53.16 85.87L28.84 82.13Q28 82 28.14 81.16L28.86 76.84Q29 76 29.84 76.1Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M34.84 76.09L42.16 76.91Q43 77 42.89 77.84L42.11 84.16Q42 85 41.16 84.91L33.84 84.09Q33 84 33.11 83.16L33.89 76.84Q34 76 34.84 76.09Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M13.21 67.18Q17 52 31.19 56.73Q32 57 32.35 57.78L35.65 65.22Q36 66 35.44 66.64L28.56 74.36Q28 75 27.23 74.64L13.77 68.36Q13 68 13.21 67.18Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M15 68L29 66L33 60L35 66L28 74Z" fill="#8d96a3"/>
<path d="M18 65Q21 59 29 59L26 62Z" fill="#eef1f5"/>
<path d="M13.7 68.2L2.3 37.8Q2 37 2.14 36.16L3.86 25.84Q4 25 4.6 25.6L12.4 33.4Q13 34 13.22 34.82L21.78 66.18Q22 67 21.18 67.21L14.82 68.79Q14 69 13.7 68.2Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M5 30L12 35L21 66L18 67Z" fill="#8d96a3"/>
<path d="M4 37L5 31L14 61Z" fill="#eef1f5"/>
<path d="M15.81 65.73L20.19 64.27Q21 64 21.23 64.82L26.77 84.18Q27 85 26.19 85.27L21.81 86.73Q21 87 20.77 86.18L15.23 66.82Q15 66 15.81 65.73Z" fill="#8a5a36" stroke="#2b2118" stroke-width="2"/>
<path d="M8.82 65.78L26.18 61.22Q27 61 27.17 61.83L27.83 65.17Q28 66 27.18 66.22L9.82 70.78Q9 71 8.83 70.17L8.17 66.83Q8 66 8.82 65.78Z" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M13 74Q12 69 21 69Q25 70 24.21 73.18Q24 74 24.6 74.6L26.4 76.4Q27 77 26.86 77.84Q26 83 16.85 82.08Q16 82 15.7 81.2L13 74Z" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M14 74Q15 70 21 70L22 74L15 77Z" fill="#8d96a3"/>
<circle cx="24" cy="86" r="3" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M21.84 41.9L63.16 37.1Q64 37 64.11 37.84L66.89 58.16Q67 59 66.25 59.41L56.75 64.59Q56 65 55.3 64.51L46.7 58.49Q46 58 45.17 58.18L27.83 61.82Q27 62 26.35 61.45L20.65 56.55Q20 56 20.06 55.15L20.94 42.85Q21 42 21.84 41.9Z" fill="#3e4550" stroke="#2b2118" stroke-width="2"/>
<path d="M23.85 40L54.15 40Q55 40 54.89 40.84L53.11 54.16Q53 55 52.34 55.53Q43 63 29 57Q22 55 22.94 40.85Q23 40 23.85 40Z" fill="#f2c9a0" stroke="#2b2118" stroke-width="2"/>
<path d="M24 42L54 42L52 55L47 57L50 47L24 45Z" fill="#d9a27a"/>
<ellipse cx="29" cy="49" rx="2.4" ry="4" fill="#2b2118"/>
<ellipse cx="44" cy="50" rx="2.4" ry="4" fill="#2b2118"/>
<path d="M20.93 40.15Q19 15 42 14Q67 11 69 43L68.05 59.15Q68 60 67.19 60.25L52.81 64.75Q52 65 52.16 64.17L55.84 44.83Q56 44 55.15 43.93L21.85 41.07Q21 41 20.93 40.15Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M47 15Q66 16 68 42L67 59L54 63L57 43Q60 22 47 15Z" fill="#8d96a3"/>
<path d="M25 33Q26 22 37 19L32 31Z" fill="#eef1f5"/>
<path d="M35.84 14.91L43.16 14.09Q44 14 43.62 14.76Q38 26 39.85 36.16Q40 37 39.16 36.89L32.84 36.11Q32 36 31.93 35.15Q31 24 34.65 15.78Q35 15 35.84 14.91Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M19.82 35.79Q39 31 69.18 38.79Q70 39 70 39.85L70 45.15Q70 46 69.16 45.88L41.84 42.12Q41 42 40.88 42.84L39.12 55.16Q39 56 38.21 56.32L34.79 57.68Q34 58 33.89 57.16L32.11 42.84Q32 42 31.15 42.07L19.85 42.93Q19 43 19 42.15L19 36.85Q19 36 19.82 35.79Z" fill="#8d96a3" stroke="#2b2118" stroke-width="2"/>
<path d="M20 37Q37 33 55 37L53 41L39 40L37 55L35 56L33 40L20 41Z" fill="#c9ced6"/>
<circle cx="61" cy="41" r="2.6" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M56.06 68.15Q57 54 74 59Q82 62 82 72.15Q82 73 81.18 73.24L65.82 77.76Q65 78 64.4 77.4L56.6 69.6Q56 69 56.06 68.15Z" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<path d="M58 69L75 66L75 61Q80 65 81 72L66 77Z" fill="#8d96a3"/>
<ellipse cx="70" cy="84" rx="20" ry="22" fill="#c9ced6" stroke="#2b2118" stroke-width="2"/>
<ellipse cx="70" cy="84" rx="15" ry="17" fill="#5c6470" stroke="#2b2118" stroke-width="2"/>
<path d="M81 74Q89 90 75 99Q65 103 58 92Q77 93 81 74Z" fill="#3e4550"/>
<ellipse cx="68" cy="83" rx="7" ry="8" fill="#e8b84a" stroke="#2b2118" stroke-width="2"/>
<path d="M63 87Q72 87 73 79Q77 85 71 89Q66 92 63 87Z" fill="#b8862e"/>
<circle cx="66" cy="80" r="2" fill="#fbe49a"/>
<path d="M53 80Q55 67 68 65L64 67Q57 70 53 80Z" fill="#eef1f5"/>
</svg>
'
]

{ #category : 'icons' }
SkArt class >> weakIcon [
	<art: #icon named: 'weak'>

	^ '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
<path d="M15.84 1.89L22.16 1.11Q23 1 22.89 1.84L22.1 8.21Q22 9 21.34 8.56L19.66 7.44Q19 7 18.34 7.44L16.66 8.56Q16 9 16.19 8.23L16.79 5.82Q17 5 16.17 5.17L12.83 5.83Q12 6 12.51 5.32L14.49 2.68Q15 2 15.84 1.89Z" fill="#c9ced6" stroke="#2b2118" stroke-width="1.5"/>
<path d="M5.73 12.56L9.27 10.44Q10 10 9.79 10.82L9.21 13.18Q9 14 9.79 13.68L13.21 12.32Q14 12 13.67 12.78L11.33 18.22Q11 19 10.4 18.4L5.6 13.6Q5 13 5.73 12.56Z" fill="#8d96a3" stroke="#2b2118" stroke-width="1.5"/>
<path d="M2.6 19.4L7.44 14.56Q8 14 8.44 14.66L9.56 16.34Q10 17 9.49 17.61L5.54 22.35Q5 23 4.4 22.4L2.6 20.6Q2 20 2.6 19.4Z" fill="#5c6470" stroke="#2b2118" stroke-width="1.5"/>
<path d="M2.66 11.56L4.34 10.44Q5 10 5.56 10.56L14.44 19.44Q15 20 14.34 20.44L12.66 21.56Q12 22 11.44 21.44L2.56 12.56Q2 12 2.66 11.56Z" fill="#c9ced6" stroke="#2b2118" stroke-width="1.5"/>
</svg>
'
]
