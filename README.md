# Board game skills

Two skills for [Claude Code](https://claude.com/claude-code) that help you make a board game: one designs it with you, the other has AI players playtest it.

| Skill | What it does | Use it when |
|---|---|---|
| [`board-game-designer`](skills/board-game-designer/SKILL.md) | Takes a game from an idea to rules, an economy model, a browser prototype, simulations and playtests, in stages that you approve | You have an idea, or a design that needs work |
| [`board-game-playtest`](skills/board-game-playtest/SKILL.md) | Seats AI players who have never seen your game in real browsers, lets them learn and play it, and writes a report of what confused them or broke | Your game runs in a browser |

## Install

### As a plugin

In Claude Code, run these one at a time:

```
/plugin marketplace add ryanpradnya/board-game-skills
/plugin install board-game-skills@board-game-skills
```

This installs both skills. If they do not show up, start a new session.

### With the skills CLI

```bash
npx skills add ryanpradnya/board-game-skills
```

It asks which skills you want and where to put them.

### By hand

```bash
git clone https://github.com/ryanpradnya/board-game-skills.git
mkdir -p ~/.claude/skills
cp -R board-game-skills/skills/* ~/.claude/skills/
```

This replaces files of skills with the same names. To use the skills in one project only, copy them to `.claude/skills/` in that project instead.

## What you need

`board-game-designer` needs only Claude Code.

`board-game-playtest` also needs:

- macOS or Linux, with `bash`
- the `claude` command, logged in
- the browser from [gstack](https://github.com/garrytan/gstack), at `~/.claude/skills/gstack/browse/dist/browse`. If yours is somewhere else, set `BROWSE_BIN` to its path.
- a game that runs in a browser, on your computer or online
- an install path without spaces

## Use

Ask for what you want in your own words, and Claude picks the skill:

```
I want to make a 2-player card game about rival lighthouse keepers. Help me design it.
```

```
Playtest my game at http://localhost:5173, alone and with 2 players.
```

You can also name a skill: `/board-game-designer`, or `/board-game-skills:board-game-designer` if you installed the plugin.

## How a playtest works

1. Claude is the director. It gets your game running and chooses the tables: one player with bots, two players in a room, then a full table.
2. Each player is a separate Claude process with its own browser and folder. It does not get your code, your project instructions or any hints, only the address and a play style.
3. Players read the rules, play to win, and keep a diary, screenshots and a list of findings.
4. The director repeats the serious findings itself, drops the ones that do not hold up, and writes `report.md`.

Runs are saved in `~/board-game-playtests/`, outside your project.

**Usage:** every seat is its own Claude session that plays a whole match, so a run with several tables uses a lot of tokens. Start with one table. Players use Sonnet by default; set `PLAYTEST_MODEL` to change that.

**Limits:** a few matches between AI players show where a game confuses people or breaks. They do not prove that it is fun or balanced, and they do not test sound, speed or real phones. You still need to play it with people.

## Update and remove

| Installed with | Update | Remove |
|---|---|---|
| Plugin | `/plugin marketplace update board-game-skills`, then `/plugin update board-game-skills@board-game-skills` | `/plugin uninstall board-game-skills@board-game-skills` |
| Skills CLI | `npx skills update` | `npx skills remove` |
| By hand | `git pull`, then copy again | Delete the two folders from `~/.claude/skills/` |

## Contributing

Issues and pull requests are welcome. For a problem with a playtest, include the text of `errors.log` from the seat's folder. Check it for private information first.

## License

[MIT](LICENSE)
