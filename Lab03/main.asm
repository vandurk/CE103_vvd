ORG 0000H
LJMP MAIN

ORG 0003H
	LJMP INT0_SERVICE
ORG 000BH
	LJMP TIMER0_SERVICE
ORG 0013H
	LJMP INT1_SERVICE
	
	COUNT_CS 	EQU R4	 ; counter to create 10ms (1 centisecond) from 250us
	COUNT_DSL 	EQU R5 ; counter for led scanning (2.5ms)
	CS_VAL 		EQU R6	; Centiseconds (0-99)
	SECOND_VAL 	EQU R7 ; Seconds (0-99)
	SELECT_LED 	EQU R3 ; Index for which led is currently on (0-3)
		
	SECOND_TENS 	EQU 30H
	SECOND_UNITS 	EQU 31H
	CS_TENS			EQU 32H
	CS_UNITS 		EQU 33H
		
	PLAY 			BIT 00H	; 0: stopped, 1: running
	STATUS_BUTTON_C BIT 01H	; edge detection flag for p3.4 (INC)
	STATUS_BUTTON_D BIT 02H	; edge detection flag for p3.5 (DEC)	
	
ORG 0100H
MAIN:
	MOV P2, #0
	MOV P1, #0
	MOV R2, #10
	MOV CS_VAL, #0
	MOV SECOND_VAL, #0
	MOV SECOND_TENS, #0
	MOV SECOND_UNITS, #0
	MOV CS_TENS, #0
	MOV CS_UNITS, #0
	MOV COUNT_CS, #40	; 250X40 = 10 000uS = 1cs
	MOV COUNT_DSL, #10	; 250X10 = 2.5 ms (scanning rate)
	MOV SELECT_LED, #0
	
	CLR PLAY
	CLR STATUS_BUTTON_C ;Default to High (Released)
	CLR STATUS_BUTTON_D 
	CLR F0		; F0 acts as the "Centisecond Tick" flag
	
	MOV IE, #8FH ; EA = 1, EX1 = 1, ET1 = 1, EX0 = 1
	SETB IT0	; Falling edge trigger for INT0
	SETB IT1 	; Falling edge trigger for INT1
	MOV TMOD, #22H ; Timer 0 in Mode 2 (8-bit Auto-Reload)
	MOV TH0, #06H	
	SETB TR0
	LOOP:
	; split seconds and centiseconds into Tens and Units
	MOV A, SECOND_VAL
	MOV B, #10
	DIV AB
	MOV SECOND_TENS, A
	MOV SECOND_UNITS, B
	
	MOV A, CS_VAL
	MOV B, #10
	DIV AB
	MOV CS_TENS, A
	MOV CS_UNITS, B
	
	JNB F0, LOOP ; wait for Timer ISR to set the centisecond flag
	CLR F0		; Clear flag for next cycle
	
	INC CS_VAL ; Increment 1/100th second
	CJNE CS_VAL, #100, LOOP
	MOV CS_VAL, #0
	
	INC SECOND_VAL ; Increment whole second
	CJNE SECOND_VAL, #100, LOOP
	MOV SECOND_VAL, #0
	
	JMP LOOP
	
INT0_SERVICE:
	CPL PLAY
	RETI

INT1_SERVICE:
	; Reset 
	MOV CS_VAL, #0
	MOV SECOND_VAL, #0
	MOV SECOND_TENS, #0
	MOV SECOND_UNITS, #0
	MOV CS_TENS, #0
	MOV CS_UNITS, #0
	MOV COUNT_CS, #40
	RETI
	
TIMER0_SERVICE:
	CPL P3.7
	JNB PLAY, SCAN_LED ; if paused, don't increment time
	DJNZ COUNT_CS, SCAN_LED
	MOV COUNT_CS, #40
	SETB F0	; Signal Main loop to increment time
	
	SCAN_LED:
	; display refresh (every 2.5 ms)
	DJNZ COUNT_DSL, SCAN_BUTTON
	MOV COUNT_DSL, #10
	
	MOV P1, #0
	MOV A, #30H ; Base address of BCD digits
	ADD A, SELECT_LED
	MOV R0, A ; pointer to digit value
	MOV P2, @R0 ; send BCD value to 74247 decoder
	SETB P2.4
	
	; Select the specific digit
	MOV DPTR, #D_SELECT
	MOV A, SELECT_LED
	MOVC A, @A+DPTR
	MOV P1, A
	
	; Increment Lex index ( 0 -> 1 -> 2 -> 3 -> 0 ...)
	INC SELECT_LED
	MOV A, SELECT_LED
	ANL A, #03H
	MOV SELECT_LED, A
	
	SCAN_BUTTON:
	; button polling with edge detection
	DJNZ R2, DONE ; polling happens roughly every 2.5ms
	MOV R2, #10			
	
	; Check buttn C (Increment)
	JB P3.4, RESET_C
	JNB STATUS_BUTTON_C, NEXT_BUTTON ; skip if button is held down
	INC SECOND_VAL
	MOV A, SECOND_VAL
	CJNE A, #100, CONTINUE_C
	MOV SECOND_VAL, #0
	MOV CS_VAL, #0 
	CONTINUE_C:
	CLR STATUS_BUTTON_C ; Mark as processed
	SJMP NEXT_BUTTON
	
	RESET_C:
	SETB STATUS_BUTTON_C ; Unlock button
	
	NEXT_BUTTON:
	; Check button D (Decrement)
	JB P3.5, RESET_D
	JNB STATUS_BUTTON_D, DONE
	MOV A, SECOND_VAL
	JZ SECOND_TO_0 	; reset cs_val if already 0
	DEC SECOND_VAL
	SJMP CONTINUE_D
	
	SECOND_TO_0:
	MOV CS_VAL, #0
	
	CONTINUE_D:
	CLR STATUS_BUTTON_D ; Mark as processed
	SJMP DONE
	
	RESET_D:
	SETB STATUS_BUTTON_D ; unlock button
		
	DONE:
	RETI
	D_SELECT: DB 01H, 02H, 04H, 08H
END
