# Forever Data: the datasets

World of Warcraft: Forever's game data from the LibForever* libraries, as plain JSON files, always their newest
release. The same data is served as a JSON API and an MCP server at **https://foreverdata.danpiel.net**.

| File | Library | What |
|---|---|---|
| [loot.json](loot.json) | [LibForeverLoot](https://github.com/Danpiel/LibForeverLoot) | Dungeons and raids, their bosses, rares and chests, and what each drops with the chances players saw |
| [factions.json](factions.json) | [LibForeverFactions](https://github.com/Danpiel/LibForeverFactions) | Factions, where each race starts, the reputation each quest gives, what each standing lets you buy |
| [professions.json](professions.json) | [LibForeverProfessions](https://github.com/Danpiel/LibForeverProfessions) | Professions and recipes: reagents, skill colours, trainers, the vendors, drops and quests that teach them |
| [quests.json](quests.json) | [LibForeverQuests](https://github.com/Danpiel/LibForeverQuests) | Quests: who gives and takes each and where, the quests before and after it, objectives, rewards, money and experience |
| [versions.json](versions.json) | | Each dataset's version, game client build, SHA-256, size and the release it comes from |
| `NOTICE-*.md` | | Each dataset's sources and the credit they need |

## Using them

```
curl -O https://raw.githubusercontent.com/Danpiel/foreverdata/main/loot.json
git clone https://github.com/Danpiel/foreverdata.git     # and git pull for the newest data
```

- **Format.** The files are the libraries' own datasets, byte for byte. Each library's AGENTS.md documents its
  fields ("The data without the game"):
  [loot](https://github.com/Danpiel/LibForeverLoot/blob/main/AGENTS.md),
  [factions](https://github.com/Danpiel/LibForeverFactions/blob/main/AGENTS.md),
  [professions](https://github.com/Danpiel/LibForeverProfessions/blob/main/AGENTS.md),
  [quests](https://github.com/Danpiel/LibForeverQuests/blob/main/AGENTS.md). IDs are the game's own;
  `names` are the other game languages where they differ from English; a drop `chance` of 0 is not known yet.
- **History.** Each data change is one commit, `Data: <dataset> <version>, ...`, so `git log` and `git diff` show what
  changed between releases. For a fixed version, take the files at a commit
  (`https://raw.githubusercontent.com/Danpiel/foreverdata/<commit>/loot.json`).
- **Searching, single records, other languages.** The API at https://foreverdata.danpiel.net does that: search in
  every game language, a boss with its loot, an item across the datasets, a quest's chain, a profession's recipes for a skill, and an
  MCP server for AI assistants (`claude mcp add --transport http forever-data https://foreverdata.danpiel.net/mcp`).

## Updates

[A workflow](.github/workflows/sync.yml) looks at the libraries' newest release tags every hour and commits the files
when they changed ([.github/sync.sh](.github/sync.sh)). The libraries rebuild their data from the game's client
tables and hotfixes, EG Link and AllTheThings up to three times a day, and check it against the game's own tables
before they release it.

## Licence

Free to use by anyone, for anything, commercial use included. The libraries and their data are MIT
([LICENSE](LICENSE)). One of their sources, EG Link by Efficient Games, is CC BY 4.0: when you publish a copy of the
data, or something made from it, keep this credit line (or the `NOTICE-*.md` files) with it:

> Data: Danpiel's LibForeverLoot, LibForeverFactions, LibForeverProfessions and LibForeverQuests (MIT), built from World
> of Warcraft: Forever's game data (names and game content (c) Blizzard Entertainment), EG Link data by Efficient Games
> (https://efficient.games, CC BY 4.0, changed: combined, filtered, rounded) and AllTheThings (MIT).

World of Warcraft, Warcraft and Blizzard Entertainment are trademarks or registered trademarks of Blizzard
Entertainment, Inc. Names and game content are Blizzard Entertainment's, included for reference. This repository is
not affiliated with or endorsed by Blizzard Entertainment.
