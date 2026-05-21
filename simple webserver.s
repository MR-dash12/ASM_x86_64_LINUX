.intel_syntax noprefix
.global _start

.section .rodata
        OK:
                .string "HTTP/1.0 200 OK\r\n\r\n"
        BIND_INFO:
                .word 2
                .word 0x5000
                .long 0x00000000
                .quad 0

.section .bss

        FILE_PATH:
                .space 1024
        REQ_DATA:
                .space 1024
        CONT_LENGTH:
                .space 1024
        GET_FILE_CONTENTS:
                .space 1024
        BODY:
                .space 1024

.section .text
_start:

        mov rdi, 2
        mov rsi, 1
        mov rdx, 0

        mov rax, 41
        syscall

        mov r15, rax

        mov rdi, r15
        lea rsi, [rip + BIND_INFO]
        mov rdx, 16

        mov rax, 49
        syscall

        mov rdi, r15
        mov rsi, 0

        mov rax, 50
        syscall

PARENT:
        mov rdi, r15
        mov rsi, 0
        mov rdx, 0

        mov rax, 43
        syscall

        mov r14, rax

        mov rax, 57
        syscall

        cmp rax, 0
        je CHILD

        mov rdi, r14
        mov rax, 3
        syscall

        jmp PARENT

CHILD:
        mov rdi, r15
        mov rax, 3
        syscall

        mov rdi, r14
        lea rsi, [rip + REQ_DATA]
        mov rdx, 1024

        mov rax, 0
        syscall

        lea rbx, [rip+REQ_DATA]

G_OR_P:
        cmp BYTE PTR [rbx], 'G'
        jne c_POST

        cmp BYTE PTR [rbx+1], 'E'
        jne c_POST

        cmp BYTE PTR [rbx+2], 'T'
        jne c_POST

        jmp GET

c_POST:
        cmp BYTE PTR [rbx], 'P'
        jne NOT_GET_OR_POST

        cmp BYTE PTR [rbx+1], 'O'
        jne NOT_GET_OR_POST

        cmp BYTE PTR [rbx+2], 'S'
        jne NOT_GET_OR_POST

        cmp BYTE PTR [rbx+3], 'T'
        jne NOT_GET_OR_POST

        jmp POST

NOT_GET_OR_POST:
        mov rax, 60
        mov rdi, 1
        syscall

GET:
        call extract_path_FUNCTION


        lea rdi, [FILE_PATH + rip]
        mov rsi, 0

        mov rax, 2
        syscall

        mov r8, rax

        mov rdi, r8
        lea rsi, [GET_FILE_CONTENTS + rip]
        mov rdx, 1024

        mov rax, 0
        syscall

        mov r9, rax

        mov rdi, r8
        mov rax, 3
        syscall

        mov rdi, r14
        lea rsi, [OK + rip]
        mov rdx, 19

        mov rax, 1
        syscall

        mov rdi, r14
        lea rsi, [GET_FILE_CONTENTS + rip]
        mov rdx, r9

        mov rax, 1
        syscall

        mov rdi, 0
        mov rax, 60
        syscall

POST:
        call extract_path_FUNCTION


        lea rdi, [FILE_PATH + rip]
        mov rsi, 65
        mov rdx, 0777

        mov rax, 2
        syscall

        mov r9, rax


        call extract_content_length_FUNCTION

        mov r8, rax

        lea rcx, [REQ_DATA + rip]
BODY_START:
        mov r11d, [rcx+r13]
        cmp r11d, 0x0A0D0A0D
        je FINISH
        inc r13
        jmp BODY_START

FINISH:
        add r13, 4

        mov rdi, r9
        lea rsi, [rcx+r13]
        mov rdx, r8

        mov rax, 1
        syscall

        mov rdi, r9
        mov rax, 3
        syscall

        mov rdi, r14
        lea rsi, [OK + rip]
        mov rdx, 19

        mov rax, 1
        syscall

        mov rdi, 0
        mov rax, 60
        syscall



extract_path_FUNCTION:
        push r8
        push r9
        push r10
        push rcx
        push rbx

        mov r8, 0
        mov rcx, 0
        lea rcx, [FILE_PATH + rip]
        mov r9, 0
        mov r10, 0
        lea rbx, [REQ_DATA + rip]

        LOOP:
                cmp BYTE PTR [rbx+r8], ' '
                je F
                inc r8
                jmp LOOP

        F:
                inc r8
                jmp F1
        F1:
                mov r9b, [rbx+r8]
                cmp r9b, ' '
                je FIN
                mov [rcx+r10], r9b
                inc r10
                inc r8
                jmp F1

        FIN:
                mov BYTE PTR [rcx+r10], 0x00
                pop rbx
                pop rcx
                pop r10
                pop r9
                pop r8
                ret

extract_content_length_FUNCTION:
        push r8
        push r9
        push r10
        push rcx
        push rbx

        mov r8, 0
        mov r9, 0
        mov r10, 0
        mov rcx, 0
        lea rbx, [REQ_DATA + rip]
        lea rcx, [CONT_LENGTH + rip]


        LOOOP:
                cmp BYTE PTR [rbx+r8], 'C'
                jne NOC

                cmp BYTE PTR [rbx+r8+1], 'o'
                jne NOC

                cmp BYTE PTR [rbx+r8+2], 'n'
                jne NOC

                cmp BYTE PTR [rbx+r8+3], 't'
                jne NOC

                cmp BYTE PTR [rbx+r8+4], 'e'
                jne NOC

                cmp BYTE PTR [rbx+r8+5], 'n'
                jne NOC

                cmp BYTE PTR [rbx+r8+6], 't'
                jne NOC

                cmp BYTE PTR [rbx+r8+7], '-'
                jne NOC

                cmp BYTE PTR [rbx+r8+8], 'L'
                jne NOC

                cmp BYTE PTR [rbx+r8+9], 'e'
                jne NOC

                cmp BYTE PTR [rbx+r8+10], 'n'
                jne NOC

                cmp BYTE PTR [rbx+r8+11], 'g'
                jne NOC

                cmp BYTE PTR [rbx+r8+12], 't'
                jne NOC

                cmp BYTE PTR [rbx+r8+13], 'h'
                jne NOC

                cmp BYTE PTR [rbx+r8+14], ':'
                jne NOC

                add r8, 14
                jmp SP_CHECK

        NOC:
                inc r8
                jmp LOOOP

        SP_CHECK:
                inc r8
                cmp BYTE PTR [rbx+r8], ' '
                jne LENG
                inc r8
                jmp LENG

        LENG:
                mov r9b, [rbx+r8]
                cmp r9b, 0x0D
                je FIND

                sub r9, '0'
                imul r10, r10, 10
                add r10, r9

                inc r8
                jmp LENG

        FIND:
                mov rax, r10
                pop rbx
                pop rcx
                pop r10
                pop r9
                pop r8
                ret