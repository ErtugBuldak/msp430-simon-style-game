;-------------------------------------------------------------------------------
; MSP430 Assembler Code Template for use with TI Code Composer Studio
;
;
;-------------------------------------------------------------------------------
            .cdecls C,LIST,"msp430.h"       ; Include device header file
            
;-------------------------------------------------------------------------------
            .def    RESET                   ; Export program entry-point to
                                            ; make it known to linker.
;-------------------------------------------------------------------------------
            .data
            ; Memory reserved for pattern keeping
			; 16 bytes so that it would fit the hardest difficulty pattern length which is 8 steps
pattern:	.space 16
			; Memory reserved for the easter egg message
egg:		.byte 3, 2, 1, 1, 2, 3, 1, 2, 3, 1, 3, 3, 2, 1, 3, 1, 3, 1, 3, 2, 3, 1, 3, 1, 2, 3, 1, 3, 1, 2, 3, 1, 1, 3, 1, 2, 1, 1, 2, 1, 1, 3, 2, 3, 3, 3, 1, 1, 2, 1, 3, 3, 2, 3, 3, 3, 3, 3, 2, 3, 3, 3, 3, 3, 2, 1, 3, 3, 3, 3, 0
            .text                           ; Assemble into program memory.
            .retain                         ; Override ELF conditional linking
                                            ; and retain current section.
            .retainrefs                     ; And retain any sections that have
                                            ; references to current section.

;-------------------------------------------------------------------------------
RESET       mov.w   #__STACK_END,SP         ; Initialize stackpointer
StopWDT     mov.w   #WDTPW|WDTHOLD,&WDTCTL  ; Stop watchdog timer


;-------------------------------------------------------------------------------
; Main loop here
;-------------------------------------------------------------------------------
			bis.b   #LFXT1S_2, &BCSCTL3     ; ACLK = VLO

			; P1.0, P1.6, P2.1 are LED1 (GREEN), LED2 (RED) and LED3 (RGB) (default LEDs on the card)
			; P1.1, P1.2, P1.4, P1.5 are YELLOW, RED, GREEN, ORANGE in order (External LEDs in the breadboard)
			; P1.7 is the external green LED indicating WIN state
			; P2.0, P2.2, P2.4, P2.6 are the corresponding buttons for the external LEDs in order

			bic.b	#11110111b, &P1SEL
			bic.b	#11110111b, &P1SEL2
			bic.b	#01010111b, &P2SEL
			bic.b	#01010111b, &P2SEL2

			bis.b	#11110111b, &P1DIR
			bic.b	#11110111b, &P1OUT

			bis.b	#00000010b, &P2DIR
			bic.b	#00000010b, &P2OUT

			; Pull-up resistor mode (when idle input is 1, when pressed input is 0)

			bic.b	#01010101b, &P2DIR
			bis.b	#01010101b, &P2REN
			bis.b	#01010101b, &P2OUT


			bic.b	#01010101b, &P2IES ; The interrupt for the buttons get triggered in rising edge (when the user releases the pressed button)
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags for safety




mainLoop:
			call	#idleSequence
			bic.b	#10000000b, &P1OUT ; Turn off the win indicator LED
			mov.w	#2, r4 ; Set the pattern length for level 1
			mov.w	#24000, r5 ; Set the timer interrupt period for LED speed in level 1
			mov.w	#4, r6 ; Level count
gameLoop:
			call	#generatePattern
			call	#displayPattern
			call	#checkInput

			cmp.w	#0, r15 ; Check if the level got cleared or failed
			jeq		mainLoop

			incd.w	r4 ; Extend the pattern length by 2 for the next level
			rra.w	r5 ; Halve the LED speed for the next level
			dec.w	r6 ; Decrease the remaining level count
			jnz		gameLoop ; Jump back to the game loop if there are still levels remaining
			bis.b	#10000000b, &P1OUT ; Turn on the win indicator LED if all the levels got cleared
			jmp		mainLoop ; restart the game

idleSequence:
			clr		r12 ; Set the game state as idle sequence
			clr		r13 ; Set the start button pressed flag as false
			mov.w	#1500, r15 ; Set the delay duration as 0.125 seconds
			bis.b	#00010000b, &P2IE ; Enable start button interrupt
			bic.b	#01010101b, &P2IFG ; Clear interrupt flags for safety
			eint ; Enable global interrupts for idle sequence exit
idleLoop: ; Sequentially turn on the LED's to create an idle sequence animation
			bic.b	#00100000b, &P1OUT
			bis.b	#00000010b, &P1OUT
			call	#delay
			cmp.w	#1, r13 ; Check whether the start button got pressed or not
			jeq		idleExit ; Exit the idle sequence if so
			xor.b	#00000110b, &P1OUT
			call	#delay
			cmp.w	#1, r13
			jeq		idleExit
			xor.b	#00010100b, &P1OUT
			call	#delay
			cmp.w	#1, r13
			jeq		idleExit
			xor.b	#00110000b, &P1OUT
			call	#delay
			cmp.w	#1, r13
			jeq		idleExit
			jmp		idleLoop
idleExit:
			bic.b	#00010000b, &P2IE ; Disable start button interrupt
			bic.b	#00110110b, &P1OUT ; Turn off the LEDs for safety
			bit.b	#01000101b, &P2IN ; Check the other 3 buttons to see if all four of them are pressed
			jz		easterEgg ; Trigger the easter egg if so
			mov.w	#12000, r15 ; Adjust the delay as 1 seconds
			call	#delay ; For padding between idle sequence and level 1
			ret
easterEgg: ; Morse code of a shortened link for the rickroll youtube video
			mov.w	#egg, r12
eggLoop:
			mov.b	@r12+, r13
			cmp.b	#1, r13
			jeq		dot
			cmp.b	#3, r13
			jeq		line
			cmp.b	#2, r13
			jeq		letterEnd
			jmp		idleSequence
dot:
			bis.b	#10000000b, &P1OUT
			mov.w	#6000, r15 ; Set the timer delay as 0.5 seconds
			call	#delay
			bic.b	#10000000b, &P1OUT
			call	#delay
			jmp		eggLoop
line:
			bis.b	#10000000b, &P1OUT
			mov.w	#18000, r15 ; Set the timer delay as 1.5 seconds
			call	#delay
			bic.b	#10000000b, &P1OUT
			mov.w	#6000, r15 ; Set the timer delay as 0.5 seconds
			call	#delay
			jmp		eggLoop
letterEnd: ; Delay padding between letters for better readability
			mov.w	#12000, r15 ; Set the timer delay as 1 second
			call	#delay
			jmp		eggLoop


generatePattern:
			call	#getRandInt ; Generates an 16 bit random sequence of 1s and 0s and returns it in r12
			mov.w	#pattern, r13
			mov.w	#8, r14
genLoop: ; Write the randomly generated word in r12 to the pattern array as pairs of 2 bits
			mov.w	r12, r15
			and.w	#0x0003, r15
			mov.w	r15, 0(r13)
			incd.w	r13
			rra.w	r12
			rra.w	r12
			dec.w	r14
			jnz		genLoop
			ret


displayPattern: ; Sequentially turn on the LEDs from the randomly generated pattern in the memory
			mov.w	r4, r14 ; Get the level sequence length from the gameLoop
			mov.w	#pattern, r12
			mov.w	r5, r15 ; Get the timer delay from the gameLoop
displayLoop:
			dec.w	r14
			jn		displayLoopEnd
			mov.w	@r12+, r13
			cmp.w	#0, r13
			jeq		turnYellow
			cmp.w	#1, r13
			jeq		turnRed
			cmp.w	#2, r13
			jeq		turnGreen
			bis.b	#00100000b, &P1OUT
			call	#delay
			bic.b	#00100000b, &P1OUT
			call	#delay
			jmp		displayLoop
turnYellow:
			bis.b	#00000010b, &P1OUT
			call	#delay
			bic.b	#00000010b, &P1OUT
			call	#delay
			jmp		displayLoop
turnRed:
			bis.b	#00000100b, &P1OUT
			call	#delay
			bic.b	#00000100b, &P1OUT
			call	#delay
			jmp		displayLoop
turnGreen:
			bis.b	#00010000b, &P1OUT
			call	#delay
			bic.b	#00010000b, &P1OUT
			call	#delay
			jmp		displayLoop
displayLoopEnd:
			ret


checkInput:
			push	r11
			mov.w	#1, r12 ; Set the game state as ingame
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags for safety
			bis.b	#01010101b, &P2IE ; Enable interrupts for all the buttons
			mov.w	#pattern, r13
			mov.w	r4, r14 ; Get the level sequence length from gameLoop
inputLoop:
			dec.w	r14 ; Decrease the level sequence length
			jn		levelCleared ; Set the level as cleared if the sequence is completed
			bis.w	#GIE + CPUOFF + SCG0 + SCG1, SR; CPU goes to sleep using low power mode 3 (everything is off other than ACLK)
			mov.w	@r13+, r11 ; Get the correct input from memory
			cmp.w	r11, r15 ; Compare with the user generated input
			jne		levelFailed ; If not equal, set the level as failed
			jmp		inputLoop ; If equal, return back to the inputLoop to check further inputs in the sequence (if any remains)
levelFailed:
			bis.b	#01000000b, &P1OUT ; Turn on the onboard red LED as a failure indicator
			mov.w	#3000, r15 ; Set the delay time as 0.25 seconds
			mov.w	#8, r14 ; Set the LED blinking count as 8 (LEDs stay on and off for 0.25 seconds for 2 seconds, 2/0.25 = 8)
failLoop:
			bis.b	#00110110b, &P1OUT ; Turn on all the LEDs
			call	#delay
			bic.b	#00110110b, &P1OUT ; Turn off all the LEDs
			call	#delay
			dec.w	r14 ; Decrease the LED blinking count
			jnz		failLoop ; Do the blinking again if the count is not zero
			bic.b	#01000000b, &P1OUT ; Turn off the onboard red LED since the failure animation is finished
			clr		r15 ; Return the level as a failure to the gameLoop
			pop		r11
			ret
levelCleared:
			mov.w	#24000, r15 ; Set the delay time as 2 seconds
			bis.b	#00000001b, &P1OUT ; Turn on the onboard green LED as a victory indicator
			call	#delay
			bic.b	#00000001b, &P1OUT ; Turn off the onboard green LED since the victory animation is finished
			mov.w	#1, r15 ; Return the level as a success to the gameLoop
			pop		r11
			ret

getRandInt:
            push    r11
            bis.w	#TACLR, &TA0CTL ; Reset the timer for proper setup
            mov.w	#CM_1 + CCIS_1 + CAP, &TA0CCTL0 ; Enable capture/compare interrupt for the timer, comparing the main clock with ACLK
            mov.w	#TASSEL_2 + MC_2, &TA0CTL ; Set the timer to use SMCLK as clock source in continuous mode
            mov.w	#16, r11 ; Set the generated bit counter as 16
            clr		r12 ; Return value
            clr		r14 ; ACLK divider
randmainLoop:
			mov.w	#5, r15
            clr		r13 ; Set the 1 bit counter
randcapture:
			bit.w	#CCIFG, &TA0CCTL0 ; Check if there are capture interrupts or not
            jz		randcapture
            bic.w	#CCIFG, &TA0CCTL0 ; Clear the interrupt flag
            bit.w	#0x01,	&TA0CCR0 ; Check the last bit of the captured time
            jz		zeroLSB
            inc.w	r13
zeroLSB:
			dec.w	r15
            jnz		randcapture
            rra.w	r12
            cmp.w	#0x03, r13
            jge		oneLSB
            bic.w	#0x8000, r12
            jmp		cont
oneLSB:
			bis.w	#0x8000, r12
cont:
            mov.w	r12, r14
            swpb	r14
            rra.w	r14
            rra.w	r14
            rra.w	r14
            and.w	#0x30,	r14
            xor.b	r14, &BCSCTL1 ; Xor the ACLK divider bits for randomization
            add.b	#0x05, &BCSCTL1 ; Add to the range selection bits to change DCO speed for randomization
            and.b	#0x3F, &BCSCTL1
            xor.b	#0x1F, &DCOCTL ; Xor DCO frequency selection bits to change DCO frequency for randomization
            dec.w	r11
            jnz		randmainLoop
            mov.b	#10000111b, &BCSCTL1 ; Reset the Basic Clock System Control Register 1 back for proper continuation
            mov.b	#01100000b, &DCOCTL ; Reset the Digitally Controlled Oscillator Control Register back for proper continuation
            pop     r11
            ret


delay:
			bis.w	#TACLR, &TA0CTL ; Reset the timer for proper setup
			mov.w	r15, &TA0CCR0; Set the timer interrupt period for delay time
			mov.w	#CCIE, &TA0CCTL0 ; Enable timer interrupt
			mov.w	#TASSEL_1 + MC_1, &TA0CTL ; Set the timer to use ACLK as clock source in up mode
			bis.w	#GIE + CPUOFF + SCG0 + SCG1, SR ; CPU goes to sleep using low power mode 3
			bic.w	#CCIE, &TA0CCTL0 ; Disable timer interrupt
			ret

;-------------------------------------------------------------------------------
; Interrupt functions
;-------------------------------------------------------------------------------

timer_ISR:
			bic.w	#MC_3, &TA0CTL ; Stop the timer for power efficiency
			bic.w	#CPUOFF + SCG0 + SCG1, 0(SP) ; Wake up the CPU by clearing LPM3 bits
			reti

input_ISR:
			cmp.w	#1, r12 ; Check whether the game state is ingame or not
			jeq		input ; Jump to the ingame input check part if so
			mov.w	#1, r13 ; Set the start button as pressed
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags
			reti
input:
			mov.w	&P2IFG, r15 ; Save the interrupt flags in a register to efficiently check for individual buttons
			bit.b	#01000000b, r15
			jnz		returnOrange
			bit.b	#00010000b, r15
			jnz		returnGreen
			bit.b	#00000100b, r15
			jnz		returnRed
			mov.w	#0, r15 ; return the input as yellow LED button
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags
			bic.w	#CPUOFF + SCG0 + SCG1, 0(SP) ; Wake up the CPU by clearing LPM3 bits
			reti
returnOrange:
			mov.w	#3, r15 ; return the input as orange LED button
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags
			bic.w	#CPUOFF + SCG0 + SCG1, 0(SP) ; Wake up the CPU by clearing LPM3 bits
			reti
returnGreen:
			mov.w	#2, r15 ; return the input as green LED button
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags
			bic.w	#CPUOFF + SCG0 + SCG1, 0(SP) ; Wake up the CPU by clearing LPM3 bits
			reti
returnRed:
			mov.w	#1, r15 ; return the input as red LED button
			bic.b	#01010101b, &P2IFG ; Clear the interrupt flags
			bic.w	#CPUOFF + SCG0 + SCG1, 0(SP) ; Wake up the CPU by clearing LPM3 bits
			reti
;-------------------------------------------------------------------------------
; Stack Pointer definition
;-------------------------------------------------------------------------------
            .global __STACK_END
            .sect   .stack
            
;-------------------------------------------------------------------------------
; Interrupt Vectors
;-------------------------------------------------------------------------------
            .sect	".int03"
            .short	input_ISR
            .sect	".int09"
            .short	timer_ISR
            .sect   ".reset"                ; MSP430 RESET Vector
            .short  RESET
            
