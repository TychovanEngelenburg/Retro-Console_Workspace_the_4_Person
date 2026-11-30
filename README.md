# World's Hardest Game

## Credits:

- Georgi Georgiev
- Aslan Poturak
- Tim Strobbe
- Tycho Van Engelenburg

### Project
- 

### Setup and build process


## Introduction


## Setup

- Make sure to have "Mesen-x" ([Mesen.exe](https://github.com/NovaSquirrel/Mesen-X/releases/tag/1.0.2)) in your C: folder
- Make sure to have the latest snapshot of "cc65" ([cc65-snapshot-win32](https://sourceforge.net/projects/cc65/files/cc65-snapshot-win32.zip/download)) in your C: folder

## how to build

- Press F5 while in main.s

- Or via terminal
    - ca65 source\main.s -t nes -o build\main.o
    - ld65 build\main.o -C source\memory.cfg -0 build\game.nes


## how to use
