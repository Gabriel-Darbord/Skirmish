# Skirmish

Skirmish is a tactics arena game in Pharo. You build a team, write the AI of
each fighter in Pharo, and pit your team against others. You can also play by
hand, follow a short story, and solve puzzles. It is built on
[Tactics](https://github.com/Gabriel-Darbord/Tactics), a toolkit for such
games.

## Install

In a [Pharo 14](https://pharo.org/download) Playground:

```smalltalk
Metacello new
	baseline: 'Skirmish';
	repository: 'github://Gabriel-Darbord/Skirmish:main/src';
	load.
```

## Play

```smalltalk
SkGameView open
```

## Learn more

- [Playing](docs/playing.md): the menu, a fight, saving, updating.
- [Writing an AI](docs/writing-an-ai.md): your first AI, your first team.

## License

[MIT](LICENSE)
