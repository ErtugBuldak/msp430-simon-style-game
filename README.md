
# MSP430 Simon Memory Game

An implementation of a Simon-style random pattern memory game on the MSP430 microcontroller, written entirely in low-level assembly language.

##  Overview

This project features a fully interactive memory game where the system displays a randomly generated sequence of LEDs, and the user must replicate the pattern by pressing the corresponding buttons. The game logic, random pattern generation, user input control, and level management were built to reflect real embedded system design practices.

**Video Demonstration:**  [Watch the gameplay on YouTube](https://youtu.be/6PcFAmB9taA)

##  Features

-   **Random Pattern Generation:** Generates a 16-bit random sequence using a custom `getRandInt` function to ensure the pattern is as unpredictable as possible.
    
-   **Progressive Difficulty:** The game advances through levels upon correct inputs, displaying an increasingly complex pattern.
    
-   **Visual Feedback:** Uses distinct LED colors (Yellow, Red, Green) for gameplay. A flashing red light indicates failure , and a large green LED indicates successfully finishing the game.
    
-   **Low-Power Optimization:** Utilizes the MSP430's Low-Power Mode 3 (LPM3) to put the CPU to sleep while waiting for inputs, relying entirely on button interrupts for wake-up.
    
-   **Easter Egg:** Pressing all four buttons simultaneously during the idle sequence triggers a hidden Morse code animation.
    

##  Hardware Requirements

To replicate this project's physical setup, you will need the following components:

-   1x MSP430 Microcontroller
    
-   4x Push Buttons
    
-   5x LEDs (Various colors, including one large green LED for the win state)
    
-   5x Resistors
    
-   1x Breadboard
    
-   10x Jumper Wires
    

##  Software Architecture

The software is structured using modular subroutines to handle different operational stages:

-   `idleSequence`: The starting idle loop that creates a waiting animation and listens for the start command.
    
-   `generatePattern`: Writes a randomly generated 16-bit sequence to memory in two-bit pairs.
    
-   `displayPattern`: Reads the generated sequence from memory and sequentially illuminates the corresponding LEDs using conditional branching and timer-based delays.
    
-   `checkInput`: Compares the user's button presses against the correct sequence stored in memory, handling success and failure states.
    
-   `getRandInt`: Implements the 16-bit random number generation logic.
    
-   `delay`: A timer-based interrupt service routine for handling visual pacing.
    

##  How to Play

1.  Wait for the `idleSequence` animation to begin playing on the board.
    
2.  Press the second button from the beginning to start the game.
    
3.  Watch the pattern displayed by the system via the LEDs.
    
4.  Press the corresponding buttons in the exact order shown.
    
5.  **Success:** If you input the correct sequence, you will advance to the next level. Complete the final level to illuminate the large green LED on the breadboard and win.
    
6.  **Failure:** If you make an incorrect input at any point, the onboard red LED illuminates, a warning animation flashes, and the game resets to the beginning.