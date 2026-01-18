# DV1457 Assignment 1330
# Group members: Abdul Hannaan Salik, Muhammad Fazal Raza, Muhammad Ahsan

    .section .text
    .globl _start
    .extern start_game

_start:
    mov    %rsp, %rbp              # saves stack base
    mov    (%rbp), %rax            # argc
    cmp    $3, %rax                # expect program name + 2 args
    jl     .use_defaults           # if not enough, use defaults

    mov    16(%rbp), %rdi          # argv[1]
    call   atoi                    # convert to int
    mov    %eax, %ebx              # store as length

    mov    24(%rbp), %rdi          # argv[2]
    call   atoi                    # convert to int
    mov    %eax, %ecx              # store as apples

    mov    %ebx, %edi              # len → first param
    mov    %ecx, %esi              # apples → second param
    jmp    .call_game

.use_defaults:
    mov    $5, %edi                # default length
    mov    $2, %esi                # default apples

.call_game:
    andq   $-16, %rsp              # align stack
    call   start_game              # call main game

    mov    $60, %rax               # syscall: exit
    xor    %rdi, %rdi
    syscall

# atoi – converts string (in RDI) to integer (returns in RAX)
# stops at first non-digit, returns 0 for invalid or NULL input.
    .globl atoi
atoi:
    push   %rbp
    mov    %rsp, %rbp
    test   %rdi, %rdi
    je     .atoi_zero
    xor    %rax, %rax
    mov    %rdi, %rsi

.atoi_loop:
    movzbq (%rsi), %rcx
    test   %cl, %cl
    jz     .atoi_done
    sub    $'0', %cl
    cmp    $9, %cl
    ja     .atoi_done
    imulq  $10, %rax, %rax
    add    %rcx, %rax
    inc    %rsi
    jmp    .atoi_loop

.atoi_done:
    pop    %rbp
    ret

.atoi_zero:
    xor    %eax, %eax
    pop    %rbp
    ret