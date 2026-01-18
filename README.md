DV1457 – Assignment 3
Snake Game (x86-64 Assembly + C)

Group Members:
Abdul Hannaan Salik
Muhammad Fazal Raza
Muhammad Ahsan

Description:
This is a simple Snake Game written in x86-64 assembly, with some display and input handled in C through ncurses. The snake moves around the bordered area, eats apples, grows longer, and the game ends either on collision or when the timer runs out.

How to build and run:
make clean
make
./snake-c 5 2

Optional runs:
./snake           (defaults)
./snake-c 50 15   (maximum)
./snake-c 1 1     (minimum)
./snake-c 100 20  (will show error - out of range)

Controls:
Arrow keys  - Move the snake
Q           - Quit the game

Notes:
- Works in Ubuntu/WSL2 with ncurses installed
- Snake length: 1–50, Apples: 1–15
- Timer resets each time an apple is eaten
- Speed increases gradually
- Proper cleanup on exit (no terminal glitches)

