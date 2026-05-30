.model small
.stack 100h
.data 
    msg_in db 'Enter a 2-digit number N: $'
    msg_out db 'Fibonacci sequence: $'
    buffer db 3, ?, 3 dup('$')
    newline db 0Dh, 0Ah, '$'   
    n db ?  
    F1 db '000000000000000000000', '$'
    F2 db '000000000000000000001', '$'
    F3 db '000000000000000000000', '$'
    
.code
main proc
    mov ax, @data
    mov ds, ax  
    
    mov ah, 09h
    lea dx, msg_in
    int 21h
    
    mov ah, 0ah
    lea dx, buffer 
    int 21h
    
    mov ah, 09h
    lea dx, newline
    int 21h
             
    ;ky tu -> so 
    lea si, buffer + 2    ; first character
    mov cl, buffer + 1
    mov ch, 0
    
    mov ax, 0
    mov bx, 10
    
    convert:
        mov dx, 0
        mul bx 
        
        mov dl, [si]
        sub dl, '0'
        mov dh, 0
        
        add ax, dx
        
        inc si
        loop convert 
        
    mov n, al 
    cmp n, 0
    jbe done
    
    mov ah, 09h
    lea dx,  msg_out
    int 21h 
    
    mov ah, 02h
    mov dl, '0'
    int 21h
    dec n
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    
    cmp n, 0
    jbe done
    mov ah, 02h
    mov dl, '1'
    int 21h
    dec n 
    
    mov ah, 02h
    mov dl, ' '
    int 21h
    
    cmp n, 0
    jbe done
    mov cl, n
    mov ch, 0
    calculate_print:
    push cx
    
    mov cx, 21
    lea si, F1 + 20
    lea di, F2 + 20
    lea bx, F3 + 20  
    
    mov dh, 0 ; bien nho carry
    calculate: 
        mov al, [si]
        sub al, '0' ; ascii -> so thuc
        
        mov dl, [di]
        sub dl, '0'
        
        add al, dl  ; al = F1[i] + F2[i]
        add al, dh  ; al += dh (carry)
        mov dh, 0
        
        cmp al, 9
        jbe luu
        sub al, 10
        mov dh, 1
        
        luu:
        add al, '0'
        mov [bx], al 
        
        ; cap nhat lai F1[i] = F2[i]
        mov al, [di]
        mov [si], al
        
        mov al, [bx]   ;F2[i] = F3[i]
        mov [di], al
        
        
        
        dec si
        dec di
        dec bx
        loop calculate
     
        
    lea si, F3
    print:
        mov al, [si]
        cmp al, '0'
        jne print_string
        
        mov al, [si+1]
        cmp al, '$'
        je print_string
        
        inc si
        jmp print
        
        print_string:
            mov ah, 09h
            mov dx, si
            int 21h 
            
            mov ah, 02h
            mov dl, ' '
            int 21h
    pop cx    
    loop calculate_print 
    
    done:                           
    
main endp
    