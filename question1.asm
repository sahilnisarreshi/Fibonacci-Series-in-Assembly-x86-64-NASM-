section .data                       ; stores initialized variables
    a dq 0                          ; stores first Fibonacci term (a = 0)
    b dq 1                          ; stores second Fibonacci term (b = 1)
    count dq 0                      ; stores number of terms remaining to print
    buffer db '        ', 10        ; Defines a small byte array for converting numbers to ASCII for printing. 
                                    ; It has 8 spaces (' ') and one newline (10 in ASCII)

section .text
    global fibonacci                ; make function visible to C code


; %macro convert value
; Converts integer (%1) in RAX into ASCII string at [rsi]

%macro convert 1                    ; 1-> one argument
    mov     rax, %1                 ;Copy number into RAX
    mov     rsi, buffer + 9         ; rsi reg to point memory ,here points to end of buffer (newline)
    mov     byte [rsi], 10          ; newline
    dec     rsi                     ; now rsi points to rsi-1
%%loop:                             ;here the number (in RAX) is converted into ASCII digits one by one.
    ;%% means local to this micro
    xor     rdx, rdx                ;clears rdx sets it to 0 as it stores remainder
    mov     rbx, 10                 ; rbx =10;
    div     rbx                     ; performs division value of rax and rdx will change now
    add     dl, '0'                 ; dl-> low bit of rdx ,adds ascii of 0 to it to get ascii of rdx value
    mov     [rsi], dl               ;store value of dl to rsi
    dec     rsi                     ; decrement rsi
    cmp     rax, 0                  ; compare qoutient with 0 if non zero go back else end loop
    jne     %%loop
    inc     rsi                     ; point to first character
%endmacro                           ; end of convert

; %macro display value
; Displays integer followed by newline

%macro display 1                    ; macro for display (display function)
    convert %1                      ;calls convert 
    mov     rax, 1                  ; syscall: write
    mov     rdi, 1                  ; stdoutput file discriptor =1 maens standard output
    mov     rdx, buffer + 10        ; end of buffer
    sub     rdx, rsi                ; length = end - start(buffer + 10-rsi)
    syscall                         ; executes the system call write(1, rsi, rdx);
%endmacro

; void fibonacci(long n)
; Receives n in RDI

fibonacci:
    mov     [count], rdi            ; no of terms n into variable count
    cmp     qword [count], 0        ;checks is n<=0 if yes no terms to print, jump to .done and return
    jle     .done

    display [a]                     ;print first term that is 0
    dec     qword [count]           ; count=count-1
    jz      .done                   ; if count = 0 jump to done

    display [b]                     ; print second term that is 1
    dec     qword [count]           ;count=count-1
    jz      .done                   ;if count = 0 jump to done

.next:
    mov     rcx, [b]                ; store b in rcx
    add     rcx, [a]                ; add a to rcx(b)
    mov     rax, [b]                ; b in rax
    mov     [a], rax                ; a now is equal to old value of b , a=b
    mov     [b], rcx                ; and b = a+b
    display rcx                     ; now display 3rd term and so on similary
    dec     qword [count]           ;count--
    jnz     .next                   ; jump to next until count not

.done:
    ret

; these are commands to run this code on wsl
;nasm -f elf64 question1.asm -o question1.o
;gcc -no-pie question1.c question1.o -o question1
;./question1
