.Model Small

.Stack 100

.Data       
   msg_in1 db 'Enter first operand: $'
   msg_in2 db 'Enter second operand: $'
   msg_in3 db 'Enter operator: $'
   msg_out db 'Result: $' 
   msg_error db 'Error!$'
   newline db 0Dh, 0Ah, '$'   
   buffer db 11, ?, 11 dup('$')
   msg_operator db ?
   operand1_h dw 0
   operand1_l dw 0 
   operand2_h dw 0
   operand2_l dw 0
   operator db ?
   tmp_h dw 0
   tmp_l dw 0

.Code
MAIN Proc 
   mov ax, @Data
   mov ds, ax
   
   ; nhap du lieu
   ; Nhap toan hang thu nhat
   mov ah, 09h
   lea dx, msg_in1
   int 21h
   
   mov ah, 0ah
   lea dx, buffer
   int 21h
   
   ; Ky tu -> so
   call convert_to_digit
   mov operand1_h, dx
   mov operand1_l, ax
   
   mov ah, 09h
   lea dx, newline
   int 21h 
   
   ; Nhap toan tu + / -  
   mov ah, 09h
   lea dx, msg_in3
   int 21h
   
   mov ah, 01h
   int 21h
   mov operator, al
   
   mov ah, 09h
   lea dx, newline
   int 21h
   
   ; Nhap toan hang thu hai
   mov ah, 09h
   lea dx, msg_in2
   int 21h
   
   mov ah, 0ah
   lea dx, buffer
   int 21h 
   ; Ky tu -> so
   call convert_to_digit
   mov operand2_h, dx
   mov operand2_l, ax        
   
   mov ah, 09h
   lea dx, newline
   int 21h
   
   mov ah, 09h
   lea dx, msg_out
   int 21h
   
   mov al, operator
   cmp al, '+'
   jne ck_sub
   jmp Addition
   ck_sub:
   cmp al, '-'
   jne error
   jmp Subtraction
   Addition:
   mov ax, operand2_l
   add operand1_l, ax
   
   mov ax, operand2_h
   adc operand1_h, ax 
   jmp display
   
   
   Subtraction: 
   mov ax, operand2_l
   sub operand1_l, ax
   
   mov ax, operand2_h
   sbb operand1_h, ax 
   
   display:
   mov bx, operand1_h
   mov cx, 16
   print_h: 
        mov ah, 2
        mov dl, '0'
        test bx, 8000h
        jz zero
        mov dl, '1'
   zero:
        int 21h
        shl bx, 1
   
   loop print_h
   
   mov bx, operand1_l
   mov cx, 16
   print_l: 
        mov ah, 2
        mov dl, '0'
        test bx, 8000h
        jz zero2 
        mov dl, '1'
   zero2:
        int 21h
        shl bx, 1
   
   loop print_l
   
   mov ah, 09h
   lea dx, newline
   int 21h
   
   mov ah, 02h
   mov dl, '('
   int 21h
   
   call print_decimal
   
   mov ah, 02h
   mov dl, ')'
   int 21h     
   
   
   jmp done
   
   error:
   mov ah, 09h
   lea dx, msg_error        
   int 21h 
   
   done:
   mov ah, 4ch
   int 21h

MAIN Endp  

convert_to_digit proc
    lea si, buffer + 2  
    mov cl, [buffer + 1]
    mov ch, 0 
    mov tmp_h, 0
    mov tmp_l, 0 
    
    ; result = result * 10 + digit = result * (2 + 8) + digit
    convert:
       mov dx, tmp_h
       mov ax, tmp_l
       
       ; x 2
       shl ax, 1
       rcl dx, 1
       
       push dx
       push ax
       
       mov dx, tmp_h
       mov ax, tmp_l
       
       ; x 8
       shl ax, 1
       rcl dx, 1
       
       shl ax, 1
       rcl dx, 1
       
       shl ax, 1
       rcl dx, 1
       
       pop bx
       add ax, bx  
       
       pop bx
       adc dx, bx
       
       mov bl, [si]
       xor bh, bh
       sub bl, '0'
       add ax, bx
       adc dx, 0
       
       mov tmp_l, ax
       mov tmp_h, dx
       inc si
       
       loop convert
       mov ax, tmp_l
       mov dx, tmp_h
    ret
    convert_to_digit Endp

print_decimal proc
    push ax
    push bx
    push si
    push cx
    push dx
    
    mov ax, operand1_h
    mov tmp_h, ax
    mov ax, operand1_l
    mov tmp_l, ax
    
    mov si, 0
    
    test tmp_h, 8000h
    jz skip_print_minus
    mov ah, 02h
    mov dl, '-'
    int 21h
    
    not tmp_h
    not tmp_l
    clc
    add tmp_l, 1
    adc tmp_h, 0  
    
    skip_print_minus:
    division_ten:
    xor dx, dx
    mov ax, tmp_h
    mov bx, 10
    div bx 
    
    mov tmp_h, ax
    
    mov ax, tmp_l
    mov bx, 10
    div bx 
    
    mov tmp_l, ax
    
    push dx
    inc si
    
    cmp tmp_h, 0
    je ck_nibble_l
    jmp division_ten
    
    ck_nibble_l:
    cmp tmp_l, 0
    je div_done
    jmp division_ten
    
    div_done:
    mov cx, si
    mov ah, 02h
    print_loop:
    pop dx
    add dl, '0'
    int 21h 
    
    loop print_loop
    
    pop dx
    pop cx
    pop si
    pop bx
    pop ax
    ret
    print_decimal endp
    

    END MAIN
    