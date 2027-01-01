---
name: board-game-playtest
description: Use when someone wants a digital board, card or tabletop game played or playtested by agents, alone or with several players in one room. Triggers include "playtest my game", "play the game and tell me what is wrong", "test the game with 2 players", "test the room or join link", "is the game fun, clear or balanced", and requests to check rules, turn flow, UI or multiplayer of a board game from a player's side.
---

# Board game playtest

You are the **director**. You never play. You start blind players, each one a separate agent with its own browser, and turn what they lived through into a report.

**Core principle:** a player knows only what the game shows. A tester who has read the code or the design knows what the screen meant to say, and will not notice that it does not say it.

## Needs

- A game that runs in a browser: an address, or a project you can start. With only a rulebook or an idea there is nothing to play: use `board-game-designer` instead.
- The `claude` command and [gstack](https://github.com/garrytan/gstack)'s browser (`~/.claude/skills/gstack/browse/dist/browse`, or the path in `BROWSE_BIN`). If one is missing, say so and stop.

## 1. Get the game running

Take the address you were given. For a project, look for a server that already runs, or start one with the command from its README or scripts. Use a build that nobody edits during the match, because a dev server reloads the page on each change. Open the address once to see that it answers.

Learn three facts and no more: how many players it takes, whether it has solo or bots, whether it has private rooms.

If the address is not on this computer, ask the user once before creating rooms there.

## 2. Choose the tables

Play the tables the user names. If they name none:

| Table | Seats | What it shows |
|---|---|---|
| `solo` | 1 seat, bots or solo mode | Learning the game, rules, pace |
| `two` | host + 1 guest | Room, joining, turns, waiting, interaction |
| `full` | host + guests, the most the game takes | Crowding, waiting time, screen space |

Play `solo` and `two` first, at the same time. Play `full` when they got through a match without a blocker. If the game has no solo mode or no rooms, skip that table and put it in the report. Keep at most 6 browsers open at once.

Play whole matches. For a very long game, let one table finish and stop the others after a number of rounds that you name.

Tell the user in one line how many agents you start.

## 3. Start the players

```bash
SKILL=<the folder that holds this SKILL.md>      # full path, without spaces
RUN=~/board-game-playtests/<game>-$(date +%Y-%m-%d-%H%M)     # outside any project
bash $SKILL/scripts/seat.sh $RUN/two p1 "<assignment>"
```

Start each seat as its own background command, all seats of one table in the same message. The command returns when that player is done. Shell variables do not survive between commands: write the full run path in each.

**An assignment has these parts and nothing else:**

```
Game: <address>
Rules: in the game | rulebook file ./<file>   (copy the file into the seat folder first)
Role: Alone | Host | Guest
At the table: p1 (host), p2
Name to use: <a first name>
Play style: <see below>
Screen: 1280x800 | device "iPhone 14"
Extra: reload test | none
Stop: at the end of the match | after round <n>
```

Exactly one seat is the host. Every other seat is a guest and joins the host's room.

- **Play styles**, a different one for each seat: follows the most obvious path; plays one strategy to the extreme; gets in the way of others; saves up for the end; tries everything once.
- **Screens:** at least one phone and one desktop in each run.
- **Reload test:** one guest at each table with a room.

Do not add hints, known bugs, what changed lately, or what to look at. When you are tempted to explain something, the game should have explained it: note it for the report.

## 4. Watch, do not help

Read `table.txt`, `diary.md` and `findings.md` in the run folder now and then. Do not talk to the players.

- `errors.log` has text, or a seat ends without `rules.md`: the setup failed, not the game. Fix it and start that table again in a new folder, with new players.
- `rules.md` is newer than the first turn in the diary: that player did not learn first. Do not count their confusion about rules.
- One seat is stuck and the others wait: let them write it down. If nothing in the folder changes for 15 minutes, stop the seats that you started.

## 5. Check the findings

Before a blocker or major finding goes in the report, look at its screenshot, then do its steps yourself in a seat folder of your own (`mkdir -p $RUN/check/d1 && touch $RUN/check/d1/.seat`, then `cd` there and use `play.sh`). Mark each one: **seen again**, **seen by several seats**, or **seen once**. Drop what the screenshot contradicts, and say how many you dropped.

Headless browsers draw 3D slowly and play no sound. Never report frame rate, stutter or sound from a run.

## 6. Judge with board-game-designer

Invoke the `board-game-designer` skill now, after the play, and use it only as a measure:

- its design principles (3), for decisions, trade-offs, agency and clear rules
- its balance questions (Stage 4), for dominant actions, runaway leaders, first player advantage and lock-outs
- its prototype must-haves and UX principles (Stage 5), for UI and flow
- its rulebook standard (5), for the rules

Leave out its default project, its stages, its project files, and its own ways to review and change a game (10 and 11): you are reviewing a game that exists, not designing one. Do not redesign the game or change its code. Each suggestion is the smallest change that would fix the finding.

A few matches between agents show where the game confuses or breaks. They do not prove that it is balanced or fun. Say "in these 2 matches", never "the game is balanced".

## 7. Report

Save `report.md` in the run folder. If the project says where its documents go, put the report there instead and link to the run folder.

```
# Playtest: <game>, <date>
Verdict: 2 or 3 sentences. Can a new player learn it, finish it, and want another match?
## What was played      table, seats, styles, screens, rounds, finished?, scores, hand count matched?
## Fix first            at most 5, worst first
## Findings             by area: rules, flow, gameplay and balance, visual UI, rooms and multiplayer
                        each: severity, what happened, steps, screenshot, how sure, smallest fix
## Open questions       what the players asked in rules.md and never found out
## Keep                 what several players liked
## Not tested           tables skipped, rounds not reached, sound, speed, real phones, real people
```

Every area gets a line, even when it says "nothing found". Then tell the user the verdict, the "Fix first" list and the path. Stop the server only if you started it.

## Common mistakes

| Mistake | Instead |
|---|---|
| Using a subagent or a fork as a player | `seat.sh`. Subagents receive the project's instructions, and forks know everything you know |
| Playing one seat yourself to save an agent | Start another seat. You are not blind |
| One browser with two tabs for two players | One seat folder for each player. Tabs share the login and the seat |
| Using a player again for the next table | New folder, new player. They know the game now |
| Reporting what players said as fact | Step 5 first |
