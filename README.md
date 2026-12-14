# World's Hardest Game
### By The4Person

### Credits:
- Georgi Georgiev
- Aslan Poturak
- Tim Strobbe
- Tycho Van Engelenburg

### GitHub
[Repository](https://github.com/TychovanEngelenburg/Retro-Console_Workspace_the_4_Person)

## Project

### Introduction
- This is a recreation of the classic flash game "World's Hardest Game", famous from flash sites like coolmathsgames.com.

### Game setup
- Download or pull the latest version from git.
- Navigate to root/build.
- Launch main.nes in an emulator of choice.

### Project setup
- Make sure to have "Mesen-x" ([Mesen.exe](https://github.com/NovaSquirrel/Mesen-X/releases/tag/1.0.2)) in your C: folder
- Make sure to have the latest snapshot of "cc65" ([cc65-snapshot-win32](https://sourceforge.net/projects/cc65/files/cc65-snapshot-win32.zip/download)) in your C: folder

### How to build
- Press F5 while in main.s, this automatically launches the game in mesen.

- Or via terminal
    - ca65 source\main.s -t nes -o build\main.o
    - ld65 build\main.o -C source\memory.cfg -0 build\game.nes


## How to play

### Controls
- Use the d-pad to navigate menus and move the player.
- Start activates the selected button in menus.
- Start also pauses the game when in a level.

### Gameplay
- You win by moving the player (red) from the green area it appears in, to the other green area.
- The player dies upon touching an enemy (blue).
- The second green area (finish) only activates when the player has touched all yellow pickups (if any).

## Credits

### Build process and project setup
- Yannick Ruijter
- Arno Buyckx
- Ismail Akçekaya
- Dan Runiskovs

### Original game/inspiration
- [Stephen "Snubby" Critoph](https://www.coolmathgames.com/0-worlds-hardest-game?variant=next)

### NES Research
- [NesHacker](https://www.youtube.com/@NesHacker)
- [NesDev.org](https://www.nesdev.org/)
- [Masswerk](https://www.masswerk.at/6502/6502_instruction_set.html)

### Tools
- [deepbluembedded](https://deepbluembedded.com/sine-lookup-table-generator-calculator/)
- [FamiStudio](https://famistudio.org/)
- [NexxtStudio](https://frankengraphics.itch.io/nexxt)

