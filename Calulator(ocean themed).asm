; Simple Calculator (+ - * /) with Blue Ocean Theme
org 100h

.model small
.stack 100h

.data
m1 db 0Dh,0Ah,'Enter first number: $'
m2 db 0Dh,0Ah,'Enter second number: $'
m3 db 0Dh,0Ah,'Choose (+,-,*,/): $'
m4 db 0Dh,0Ah,'Result: $'
m5 db 0Dh,0Ah,'Remainder: $'
m6 db 0Dh,0Ah,'Error: Division by zero!$'

a dw ? 
b dw ? 
r dw ? 
rem dw ? 
op db ?

.code
start:
    mov ax,@data
    mov ds,ax
    
    ; Set blue background theme
    call set_blue_theme
    
    ; Display ocean theme header
    call display_header

    lea dx,m1       ; input a
    mov ah,9
    int 21h
    call read_num
    mov a,ax

    lea dx,m2       ; input b
    mov ah,9
    int 21h
    call read_num
    mov b,ax

    lea dx,m3       ; input op
    mov ah,9
    int 21h
    mov ah,1
    int 21h
    mov op,al

    mov ax,a        ; calc
    mov bx,b
    cmp op,'+'
    je LADD
    cmp op,'-'
    je LSUB
    cmp op,'*'
    je LMUL
    cmp op,'/'
    je LDIV
    jmp DONE

LADD: 
    add ax,bx
    jmp STORE
LSUB: 
    sub ax,bx
    jmp STORE
LMUL: 
    imul bx
    jmp STORE
LDIV: 
    cmp bx,0
    je DIVZERO
    cwd
    idiv bx
    mov rem,dx
    jmp STORE

DIVZERO:
    lea dx,m6
    mov ah,9
    int 21h
    jmp DONE

STORE:
    mov r,ax
    lea dx,m4       ; print result
    mov ah,9
    int 21h
    mov ax,r
    call print_num

    cmp op,'/'      ; print remainder
    jne DONE
    lea dx,m5
    mov ah,9
    int 21h
    mov ax,rem
    call print_num

DONE:
    ; Wait for key press before exit
    mov ah,1
    int 21h
    
    mov ah,4Ch
    int 21h

; ----- Set Blue Ocean Theme -----
set_blue_theme proc
    ; Set blue background with white text
    mov ax, 0600h   ; Scroll entire screen
    mov bh, 1Fh     ; Blue background (1), White text (F)
    mov cx, 0000h   ; Upper left corner
    mov dx, 184Fh   ; Lower right corner
    int 10h
    
    ; Set cursor position to top
    mov ah, 02h
    mov bh, 0
    mov dx, 0000h
    int 10h
    ret
set_blue_theme endp

; ----- Display Ocean Theme Header -----
display_header proc
    ; Display ocean theme ASCII art
    mov ah, 9
    
    lea dx, ocean1
    int 21h
    
    lea dx, ocean2
    int 21h
    
    lea dx, ocean3
    int 21h
    
    lea dx, ocean4
    int 21h
    
    lea dx, ocean5
    int 21h
    
    ret
    
ocean1 db 0Dh,0Ah,'  _____________________________________________',0Dh,0Ah,'$'
ocean2 db ' |          BLUE OCEAN CALCULATOR           |',0Dh,0Ah,'$'
ocean3 db ' |    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~    |',0Dh,0Ah,'$'
ocean4 db ' |     ~~~  Simple Math Calculator  ~~~     |',0Dh,0Ah,'$'
ocean5 db ' |___________________________________________|',0Dh,0Ah,0Dh,0Ah,'$'
display_header endp

; ----- read_num -----
read_num proc
    push bx
    push cx
    push si
    mov bx,0
.read:
    mov ah,1
    int 21h
    cmp al,13
    je .end
    cmp al,'0'
    jb .read
    cmp al,'9'
    ja .read
    sub al,'0'
    mov ah,0
    mov si,ax
    mov ax,bx
    mov cx,10
    mul cx
    add ax,si
    mov bx,ax
    jmp .read
.end:
    mov ax,bx
    pop si
    pop cx
    pop bx
    ret
read_num endp

; ----- print_num -----
print_num proc
    push ax
    push bx
    push cx
    push dx
    cmp ax,0
    jne .nz
    mov dl,'0'
    mov ah,2
    int 21h
    jmp .done
.nz:
    mov cx,0
    mov bx,10
    cmp ax,0
    jge .loop1
    push ax
    mov dl,'-'
    mov ah,2
    int 21h
    pop ax
    neg ax
.loop1:
    xor dx,dx
    div bx
    push dx
    inc cx
    cmp ax,0
    jne .loop1
.loop2:
    pop dx
    add dl,'0'
    mov ah,2
    int 21h
    loop .loop2

    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_num endp

end start