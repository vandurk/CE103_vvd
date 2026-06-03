.model small
.stack 100h
.data
    msg_in db 'Enter a 2-digit number N: $'
    msg_out db 'Fibonacci sequence: $'
    newline db 0Dh, 0Ah, '$'
    buffer db 3, ?, 3 dup ('$')
    n db ?  
    F1 db 11 dup(0), '$'
    F2 db 10 dup(0), 1, '$'
    F3 db 11 dup(0), '$'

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
    
    lea si, buffer + 2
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
    lea dx, newline
    int 21h
    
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
        
        mov cx, 11
        lea si, F1 + 10
        lea di , F2 + 10
        lea bx, F3 + 10
        clc 
        mov dh, 0
        calculate: 
        push cx
        
        mov al, [si]
        mov ah, [di]
        
        mov cl, al
        and cl, 0fh
        mov ch, ah
        and ch, 0fh
        
        add cl, ch
        add cl, dh
        mov dh, 0
        
        mov dl, 0
        cmp cl, 09h
        jbe calc_high
        
        add cl, 06h
        mov dl, 1
        
        calc_high:
        and cl, 0fh     ; byte thap
        
        shr al, 4
        shr ah, 4
        add al, ah
        add al, dl      ; byte cao
        
        cmp al, 09h
        jbe merge
        add al, 06h
        mov dh, 1
        
        merge:
        and al, 0fh
        shl al, 4
        or al, cl
        
        store:
        mov [bx], al  
        
        mov al, [di]
        mov [si], al 
        mov al, [bx]
        mov [di], al
        
        dec si
        dec di
        dec bx 
        
        pop cx
        loop calculate
    
    lea si, F3 
    mov di, 11   
    print:
        cmp di, 1
        je print_first_byte
        
        mov al, [si]
        cmp al, 0
        jne print_first_byte
        
        inc si
        dec di
        jmp print
        
        print_first_byte:
        mov al, [si]
        mov cl, 4
        shr al, cl
        cmp al, 0
        je skip_first_byte_l
        mov dl, al
        add dl, '0'
        mov ah, 02h
        int 21h
        
        
        skip_first_byte_l:
        mov al, [si]
        and al, 0fh
        mov dl, al
        add dl, '0'
        mov ah, 02h
        int 21h
        inc si
        dec di
        
        print_next: 
        cmp di, 0
        je print_space
        mov al, [si]   
        mov cl, 4
        shr al, cl
        mov dl, al
        add dl, '0'
        mov ah, 02h
        int 21h
        
        mov al, [si]
        and al, 0fh
        mov dl, al
        add dl, '0'
        mov ah, 02h
        int 21h
         
        inc si
        dec di
        
        jmp print_next
       
    print_space:
        mov ah, 02h
        mov dl, ' '
        int 21h  
    pop cx
    loop calculate_print
     
    done: 
        mov ah, 4ch
        int 21h
    
main endp