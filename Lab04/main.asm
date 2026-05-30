org 0000h
LJMP main 

STATE EQU 30H

F_OPERAND EQU 31H
OPERATOR EQU 32H
S_OPERAND EQU 33H

main:
	; thiet lap cach thanh ghi 
	MOV TMOD, #21h ; su dung timer 1 mode 2 => tao baurate 2400
	MOV TH1, #0F3H	
	MOV SCON, #50H	; Mac dinh thi thanh ghi smod = 0 khi cap dien
	MOV STATE, #0
	MOV R7, #30
	LCALL delay
	
	SETB TR1
	
	read:
	ck_is_reset:
	MOV R1, STATE
	LCALL read_keypad
	CJNE A, #'R', ck_first_operand
	MOV STATE, #0 
	MOV A, #0FEH  ; bao hieu cho lcd chuan bi gui lenh
	LCALL truyen
	MOV A, #01H
	LCALL truyen
	MOV R7, #2
	LCALL delay
	jmp read
	
	ck_first_operand:
	CJNE R1, #0, ck_operater
	CLR C
	SUBB A, #'0'
	JC J_erorr
	
	CJNE A, #10, ck
	ck:
	JNC J_erorr
	MOV F_OPERAND, A
	ADD A, #'0'
	LCALL truyen
	INC STATE
	JMP read
	
	J_erorr:
	LJMP error
	
	ck_operater:
	CJNE R1, #1, ck_second_operand
	; kiem tra neu no la 1 trong 4 toán tu thi thi luu lai vao toan tu
	; nguoc lai kt co phai toan hang ko nua khong
	ck_add:
	CJNE A, #'+', ck_subb
	JMP end_ck_op
	
	ck_subb:
	CJNE A, #'-', ck_mul
	JMP end_ck_op
	
	ck_mul:
	CJNE A, #'x', ck_div
	JMP end_ck_op
	
	ck_div:
	CJNE A, #'/', ck_is_digit
	JMP end_ck_op
	
	end_ck_op:
	LCALL truyen
	MOV OPERATOR, A
	INC STATE
	JMP read
	
	ck_is_digit:
	CLR C
	SUBB A, #'0'
	JC J_error2
	
	CJNE A, #10, ck1
	ck1:
	JNC J_error2
	MOV R0, A
	MOV A, F_OPERAND
	MOV B, #10
	MUL AB
	ADD A, R0
	MOV F_OPERAND, A
	MOV A, R0
	ADD A, #'0'
	LCALL truyen
	JMP read
	
	ck_second_operand:
	CJNE R1, #2, ck_equal_sign
	CLR C
	SUBB A, #'0'
	JC J_error2
	
	CJNE A, #10, ck2
	ck2:
	JNC J_error2
	MOV S_OPERAND, A
	ADD A, #'0'
	LCALL truyen
	INC STATE
	JMP read
	
	J_error2: 
	LJMP error
	ck_equal_sign:
	CJNE A, #'=', ck_is_digit_2
	; tinh toan + hien thi 
	LCALL truyen
	; tinh ket qua
	MOV A, OPERATOR
	is_Add:
	CJNE A, #'+', is_Sub
	MOV A, F_OPERAND
	ADD A, S_OPERAND
	LCALL display
	LJMP done
	
	is_Sub:
	CJNE A, #'-', is_Mul
	MOV A, F_OPERAND
	CLR C
	SUBB A, S_OPERAND
	JNC noBorrow
	MOV B, A
	MOV A, #'-'
	LCALL truyen
	MOV A, B
	CPL A
	INC A
	LCALL display
	LJMP done
	
	noBorrow:
	LCALL display
	LJMP done
	
	is_Mul:
	CJNE A, #'x', is_Div
	MOV A, F_OPERAND
	MOV B, S_OPERAND
	MUL AB
	LCALL display
	LJMP done
	
	is_Div:
	CJNE A, #'/', done
	MOV A, S_OPERAND
	JZ error
	MOV A, F_OPERAND
	MOV B, S_OPERAND
	DIV AB
	LCALL display
	MOV A, B
	JZ done
	MOV R1, A
	
	MOV A, #'.'
	LCALL truyen
	
	MOV A, R1
	MOV B, #10
	MUL AB
	MOV R0, #12
	cal_frac:
	MOV B, S_OPERAND
	DIV AB
	LCALL display
	MOV A, B
	JZ done
	MOV B, #10
	MUL AB
	DJNZ R0, cal_frac
	JMP done
	
	
	
	done:
	INC STATE
	JMP read
	
	ck_is_digit_2:
	CLR C
	SUBB A, #'0'
	JC error
	
	CJNE A, #10, ck3
	ck3:
	JNC error
	MOV R0, A
	MOV A, S_OPERAND
	MOV B, #10
	MUL AB
	ADD A, R0
	MOV S_OPERAND, A
	MOV A, R0
	ADD A, #'0'
	LCALL truyen
	JMP read
	
	error:
	MOV A, #0FEH  ; bao hieu cho lcd chuan bi gui lenh
	LCALL truyen
	MOV A, #01H  ; lenh xoa man hinh 
	LCALL truyen
	MOV R7, #2
	LCALL delay
	
	MOV R2, #0
	MOV DPTR, #msg_error
	loop_print:
	MOV A, R2
	MOVC A, @A+DPTR
	JZ done_print
	LCALL truyen
	INC R2
	JMP loop_print
	done_print:
	INC A
	
	JMP read
	
display:
	CJNE A, #10, ck_next
	ck_next:
	JNC split_display
	ADD A, #'0'
	LCALL truyen
	RET
	
	split_display:
	CJNE A, #100, ck_hunder
	ck_hunder:
	JC tens
	MOV B, #100
	DIV AB
	ADD A, #'0'
	LCALL truyen
	MOV A, B
	tens:
	MOV B, #10
	DIV AB
	ADD A, #'0'
	LCALL truyen
	units:
	MOV A, B
	ADD A, #'0'
	LCALL truyen
	RET
	
	
	
delay:
	CLR TF0
	CLR TR0
	
	loop_delay:
	MOV TH0, #0FCH
	MOV TL0, #18H
	SETB TR0
	JNB TF0, $
	CLR TF0
	CLR TR0
	DJNZ R7, loop_delay
	RET
	
truyen:
	MOV SBUF, A
	HERE:
		JNB TI, HERE
		CLR TI
		RET
		
read_keypad:
	; hang p1.0, p1.1, p1.2, p1.3 (byte thap)
	; cot p1.4, p1.5, p1.6, p1.7 (byte cao)
	wait_key:
	MOV P1, #0F0H ; cho tat ca hang = 0 va cot = 1 de doc xem co cot nao = 0 thi cot do dang duoc nhan nut
	MOV A, P1
	ANL A, #0F0H ; kiem tra xem co cot nao duoc nhan khong
	CJNE A, #0F0H, debounce ;  co thi tien hanh chong rung nut nhan
	JMP wait_key ; khong thi tiep tuc doi 
	
	debounce:
	MOV R7, #20
	LCALL delay
	MOV A, P1
	ANL A, #0F0H
	CJNE A, #0F0H, scan_matrix
	JMP wait_key
	
	; Da biet duoc co mot cot nao do duoc nhan => quet hang xem hang nao duoc nhan => biet duoc vi tri chinh xac
	scan_matrix:
	MOV R3, #0 ; thu tu hang 
	MOV R4, #0FEH ; cho hang 1 = 0, cac hang con lai = 1, kiem tra o hang 1 truoc
	
	row_loop:
		MOV P1, R4
		MOV A, P1 
		ANL A, #0F0H
		CJNE A, #0F0H, find_col ; tim vi tri chinh xac cua cot
		
		INC R3
		MOV A, R4
		RL A
		MOV R4, A
		CJNE R3, #4, row_loop ; neu chua quet het 4 hang thi quet hang tiep theo
		JMP wait_key ; quet xog roi thi cho nhan phim tiep theo
		
	find_col:
		; cot nut nhan dang duoc nhan nam trong byte cao thanh ghi A
		SWAP A ; chuyen xuong byte THAP
		MOV R5, #0 ; thu tu cot
		col_loop:
		CLR C
		RRC A
		JNC wait_release ; neu cot nao do = 0 tuc la da tim thay => cho nha phim
		INC R5
		JMP col_loop
	
	wait_release:
		MOV P1, #0F0H
		MOV A, P1
		ANL A, #0F0H
		CJNE A, #0F0H, wait_release
		
	cal_index:
		MOV A, R3
		MOV B, #4
		MUL AB
		ADD A, R5
		MOV DPTR, #key_table
		MOVC A, @A+DPTR
		
	RET
		
	
	key_table:
		DB '7', '8', '9', '/'
		DB '4', '5', '6', 'x'
		DB '1', '2', '3', '-'
		DB 'R', '0', '=', '+'
	msg_error: DB 'Error', 0
	dot: DB '.', 0
	end
	