# Space Attack: a Space Invaders style game on FPGA

A two-level arcade game written in SystemVerilog for a Cyclone V FPGA (DE10-Standard), with VGA output, keyboard input and sound.
Built with a partner as the final project of the Technion's Electrical Engineering Lab 1A, on top of the course framework.

![Opening, level 2, win and lose screens](docs/screens.png)

*The four game screens, rendered from the project's image files.*

## Features

- 4 x 11 alien matrix with walking animation; aliens speed up on level 2
- Aliens shoot back, from the lowest alien in a random column
- Three destructible shields
- 4 lives, shown as hearts
- Score depends on how high the aliens are when hit, and is doubled on level 2
- Music and sound effects
- Gifts: extra life, strong shot, shield repair, alien freeze
- Opening, level transition, win and game over screens

## How it works

```mermaid
flowchart LR
    KBD[PS/2 keyboard] --> MOVE[Movement units<br/>player, aliens, shots, gifts]
    MOVE --> DRAW[Drawing units<br/>one per object]
    DRAW --> COL[Collision detection<br/>game_controller]
    COL --> STATE[Game state<br/>lives, shields, aliens, score, gifts]
    STATE --> DRAW
    STATE --> MOVE
    DRAW --> MUX[Priority MUX]
    MUX --> VGA[VGA controller] --> SCR[Screen]
    COL --> SND[Sound selector<br/>key_sound] --> AUD[Audio]
    FSM[Game FSM<br/>game_screen] --> MOVE
    FSM --> MUX
```

Each object on screen has its own unit that tracks its position and says, pixel by pixel, whether it wants to draw.
A collision is two units asking to draw the same pixel. The priority MUX picks which colour reaches the screen.

### Game states

```mermaid
stateDiagram-v2
    [*] --> Opening
    Opening --> Level1 : Enter
    Level1 --> StageClear : all aliens destroyed
    StageClear --> Level2 : Enter
    Level2 --> Win : all aliens destroyed
    Level1 --> GameOver : lose
    Level2 --> GameOver : lose
    Win --> Opening : Reset
    GameOver --> Opening : Reset
```

You lose when no lives are left, or when the aliens reach the player, the shields or the bottom of the screen.

## Controls (PS/2 keyboard, numeric keypad)

| Key | Action |
|---|---|
| Enter | Start / continue to level 2 |
| 4 / 6 | Move left / right |
| 8 | Shoot |

## Main modules

| File | Role |
|---|---|
| `RTL/VGA/TOP_VGA_DEMO.bdf` | Top level |
| `output_files/game_screen.sv` | Game state machine and full-screen images |
| `RTL/VGA/game_controller.sv` | Collision detection |
| `Allien_movment.sv`, `RTL/VGA/AllienMatrixBitMap.sv` | Alien movement and matrix |
| `player_shot_move.sv`, `alien_shot_move.sv` | Shot state machines |
| `gifts_move.sv`, `giftsBitMap.sv` | Gifts |
| `ShieldMatrixBitMap.sv` | Shields |
| `obects_mux_space_invaders.sv` | Drawing priority |

## Build

Open `Lab1Demo.qpf` in Intel Quartus Prime, compile, and program the board.

## Credits

Parts of the infrastructure (VGA, keyboard, audio and templates) come from the Technion EE Lab 1A course material and keep their original copyright headers.
