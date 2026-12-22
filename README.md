# Skirmish

Skirmish is a tactics arena game in Pharo. You build a team, write the AI of
each fighter in Pharo, and pit your team against others. You can also play by
hand, follow a short story, and solve puzzles.

## Install

You need [Pharo 14](https://pharo.org/download). Skirmish is built on
[Tactics](https://github.com/Gabriel-Darbord/Tactics): clone both, side by
side.

```
git clone https://github.com/Gabriel-Darbord/Tactics.git
git clone https://github.com/Gabriel-Darbord/Skirmish.git
```

In a Pharo Playground, with your own path:

```smalltalk
Metacello new
	baseline: 'Skirmish';
	repository: 'tonel:///path/to/Skirmish/src';
	load.
```

## Play

```smalltalk
SkGameView open
```

## Learn more

- [Playing](docs/playing.md): the menu, a fight, saving, updating.
- [Writing an AI](docs/writing-an-ai.md): your first AI, your first team.
