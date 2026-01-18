# DV1457 Assignment 1330
# Group members: Abdul Hannaan Salik, Muhammad Fazal Raza, Muhammad Ahsan

# Data
.section .data
    # Playfield (inside the drawn border)
    board_width:        .quad 68
    board_height:       .quad 18

    # Snake state (max 50 segments)
    snake_x:            .space 800
    snake_y:            .space 800
    snake_length:       .quad 0
    max_length:         .quad 100

    # Head pos & direction (0=up, 1=right, 2=down, 3=left)
    head_x:             .quad 34
    head_y:             .quad 9
    direction:          .quad 1

    # Apples (max 15)
    apple_x:        .space 256
    apple_y:        .space 256
    num_apples:     .quad 0
    max_apples:     .quad 32

    # Game state
    score:              .quad 0
    game_over:          .quad 0
    speed:              .quad 100000

    # Timer
    game_iterations:    .quad 0
    max_iterations:     .quad 1000
    timer_enabled:      .quad 1

    # Collision mode: 0=die on wall, 1=wrap
    wall_wrap:          .quad 0

    # For clearing tail cell
    prev_tail_x:        .quad 0
    prev_tail_y:        .quad 0

    # Characters
    snake_head_char:    .byte 'O'
    snake_body_char:    .byte '*'
    apple_char:         .byte '@'
    space_char:         .byte ' '
    border_h_char:      .byte '-'
    border_v_char:      .byte '|'
    border_c_char:      .byte '+'

    # UI strings
    score_format:       .asciz "Score:%d Len:%d Time:%d Apples:%d"
    timer_format:       .asciz "Time: %d"
    score_buffer:       .space 100
    game_over_str:      .asciz "GAME OVER! Final Score: %d"
    timeout_str:        .asciz "TIME'S UP! Final Score: %d"
    game_over_buf:      .space 100
    title_str:          .asciz "SNAKE GAME: Use Arrow Keys and Q to Quit"

    # Draw border one cell around playfield
    border_offset:      .quad 1

# TEXT
.section .text

# Export everything the C/other objects call
.globl start_game
.globl draw_borders
.globl initialize_game
.globl generate_random_apple_position
.globl game_loop
.globl check_timer
.globl process_input
.globl move_snake
.globl check_collisions
.globl handle_apple_eaten
.globl draw_game
.globl display_game_over
.globl draw_timer

# External C helpers
.extern board_init
.extern board_get_key
.extern board_put_char
.extern board_put_str
.extern game_exit
.extern rand
.extern usleep
.extern sprintf

# start_game
start_game:
    pushq %rbp
    movq  %rsp, %rbp

    # validate args (1..50 len, 1..15 apples)
    cmpq  $1, %rdi
    jl    .use_defaults
    cmpq  $50, %rdi
    jg    .use_defaults

    cmpq  $1, %rsi
    jl    .use_defaults
    cmpq  $15, %rsi
    jg    .use_defaults

    movq  %rdi, snake_length
    movq  %rsi, num_apples
    jmp   .args_ok

.use_defaults:
    movq  $5, snake_length
    movq  $2, num_apples

.args_ok:
    call  board_init
    call  draw_borders
    call  initialize_game
    call  game_loop
    call  game_exit

    movq  %rbp, %rsp
    popq  %rbp
    ret

# draw_borders()
draw_borders:
    pushq %rbp
    movq  %rsp, %rbp
    pushq %rbx
    pushq %r12

    # title
    movq  $1, %rdi
    movq  $0, %rsi
    leaq  title_str(%rip), %rdx
    call  board_put_str

    # top
    movq  $0, %rbx
.top_loop:
    cmpq  board_width(%rip), %rbx
    jg    .top_done

    movq  %rbx, %rdi
    addq  border_offset(%rip), %rdi
    movq  border_offset(%rip), %rsi

    cmpq  $0, %rbx
    je    .top_corner
    movq  board_width(%rip), %rax
    cmpq  %rax, %rbx
    je    .top_corner
    movzbl border_h_char(%rip), %edx
    jmp   .top_put
.top_corner:
    movzbl border_c_char(%rip), %edx
.top_put:
    call  board_put_char
    incq  %rbx
    jmp   .top_loop
.top_done:

    # bottom
    movq  $0, %rbx
.bot_loop:
    cmpq  board_width(%rip), %rbx
    jg    .sides

    movq  %rbx, %rdi
    addq  border_offset(%rip), %rdi
    movq  board_height(%rip), %rsi
    addq  border_offset(%rip), %rsi

    cmpq  $0, %rbx
    je    .bot_corner
    movq  board_width(%rip), %rax
    cmpq  %rax, %rbx
    je    .bot_corner
    movzbl border_h_char(%rip), %edx
    jmp   .bot_put
.bot_corner:
    movzbl border_c_char(%rip), %edx
.bot_put:
    call  board_put_char
    incq  %rbx
    jmp   .bot_loop

.sides:
    movq  $1, %rbx
.sides_loop:
    movq  board_height(%rip), %rax
    cmpq  %rax, %rbx
    jge   .b_done

    # left
    movq  border_offset(%rip), %rdi
    movq  %rbx, %rsi
    addq  border_offset(%rip), %rsi
    movzbl border_v_char(%rip), %edx
    call  board_put_char

    # right
    movq  board_width(%rip), %rdi
    addq  border_offset(%rip), %rdi
    movq  %rbx, %rsi
    addq  border_offset(%rip), %rsi
    movzbl border_v_char(%rip), %edx
    call  board_put_char

    incq  %rbx
    jmp   .sides_loop

.b_done:
    popq  %r12
    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

# initialize_game()
initialize_game:
    pushq %rbp
    movq  %rsp, %rbp
    pushq %rbx
    pushq %r12
    pushq %r13

    movq  snake_length(%rip), %r12
    movq  num_apples(%rip),   %r13

    # center head
    movq  board_width(%rip), %rax
    shrq  $1, %rax
    movq  %rax, head_x(%rip)
    movq  board_height(%rip), %rax
    shrq  $1, %rax
    movq  %rax, head_y(%rip)

    movq  $1, direction(%rip)

    # initial segments (horizontal to the left)
    movq  $0, %rbx
.init_snake:
    cmpq  %r12, %rbx
    jge   .snake_done

    movq  head_x(%rip), %rax
    subq  %rbx, %rax
    cmpq  $1, %rax
    jge   .okx
    movq  $1, %rax
.okx:
    leaq  snake_x(%rip), %rcx
    movq  %rax, (%rcx,%rbx,8)

    movq  head_y(%rip), %rax
    leaq  snake_y(%rip), %rcx
    movq  %rax, (%rcx,%rbx,8)

    incq  %rbx
    jmp   .init_snake
.snake_done:

    movq  $0, score(%rip)
    movq  $0, game_over(%rip)
    movq  $0, game_iterations(%rip)

    # apples
    movq  $0, %rbx
.init_apples:
    cmpq  %r13, %rbx
    jge   .apples_done
    pushq %rbx
    call  generate_random_apple_position
    popq  %rbx
    leaq  apple_x(%rip), %rcx
    movq  %rax, (%rcx,%rbx,8)
    leaq  apple_y(%rip), %rcx
    movq  %rdx, (%rcx,%rbx,8)
    incq  %rbx
    jmp   .init_apples
.apples_done:
    popq  %r13
    popq  %r12
    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

# generate_random_apple_position()
generate_random_apple_position:
    pushq %rbp
    movq %rsp, %rbp
    pushq %rbx
    pushq %r12
    pushq %r13
    pushq %r14
    pushq %r15

.safe_loop:
    # Generate random X
    call rand
    movq board_width, %rcx
    subq $2, %rcx
    cqo
    idivq %rcx
    addq $1, %rdx
    movq %rdx, %r12

    # Generate random Y
    call rand
    movq board_height, %rcx
    subq $2, %rcx
    cqo
    idivq %rcx
    addq $1, %rdx
    movq %rdx, %r13

    # Check collision with snake
    movq $0, %r14
check_snake:
    movq snake_length, %r15
    cmpq %r15, %r14
    jge check_apples
    leaq snake_x, %r8
    movq (%r8,%r14,8), %rax
    cmpq %r12, %rax
    jne next_snake
    leaq snake_y, %r8
    movq (%r8,%r14,8), %rax
    cmpq %r13, %rax
    je .safe_loop
next_snake:
    incq %r14
    jmp check_snake

check_apples:
    movq $0, %r14
check_apple_loop:
    movq num_apples, %r15
    cmpq %r15, %r14
    jge found_ok
    leaq apple_x, %r8
    movq (%r8,%r14,8), %rax
    cmpq %r12, %rax
    jne next_apple
    leaq apple_y, %r8
    movq (%r8,%r14,8), %rax
    cmpq %r13, %rax
    je .safe_loop
next_apple:
    incq %r14
    jmp check_apple_loop

found_ok:
    movq %r12, %rax
    movq %r13, %rdx

    popq %r15
    popq %r14
    popq %r13
    popq %r12
    popq %rbx
    movq %rbp, %rsp
    popq %rbp
    ret

# game_loop()
game_loop:
    pushq %rbp
    movq  %rsp, %rbp

.loop:
    movq  game_over(%rip), %rax
    cmpq  $0, %rax
    jne   .end

    call  check_timer
    movq  game_over(%rip), %rax
    cmpq  $0, %rax
    jne   .end

    # ++iterations
    movq  game_iterations(%rip), %rax
    incq  %rax
    movq  %rax, game_iterations(%rip)

    call  process_input
    call  move_snake
    call  check_collisions
    call  draw_game
    call  draw_timer

    movq  speed(%rip), %rdi
    call  usleep
    jmp   .loop

.end:
    call  display_game_over
    movq  %rbp, %rsp
    popq  %rbp
    ret

# check_timer()
check_timer:
    pushq %rbp
    movq  %rsp, %rbp

    movq  timer_enabled(%rip), %rax
    cmpq  $0, %rax
    je    .done

    movq  game_iterations(%rip), %rax
    movq  max_iterations(%rip), %rbx
    cmpq  %rbx, %rax
    jl    .done

    movq  $2, game_over(%rip)

.done:
    movq  %rbp, %rsp
    popq  %rbp
    ret

# process_input()
process_input:
    pushq %rbp
    movq  %rsp, %rbp

    call  board_get_key
    cmpq  $-1, %rax
    je    .out

    cmpq  $'q', %rax
    je    .quit
    cmpq  $'Q', %rax
    je    .quit

    # arrows: 259=UP 258=DOWN 260=LEFT 261=RIGHT
    cmpq  $259, %rax
    je    .up
    cmpq  $258, %rax
    je    .down
    cmpq  $260, %rax
    je    .left
    cmpq  $261, %rax
    je    .right
    jmp   .out

.up:
    movq  direction(%rip), %rdx
    cmpq  $2, %rdx
    je    .out
    movq  $0, direction(%rip)
    jmp   .out
.down:
    movq  direction(%rip), %rdx
    cmpq  $0, %rdx
    je    .out
    movq  $2, direction(%rip)
    jmp   .out
.left:
    movq  direction(%rip), %rdx
    cmpq  $1, %rdx
    je    .out
    movq  $3, direction(%rip)
    jmp   .out
.right:
    movq  direction(%rip), %rdx
    cmpq  $3, %rdx
    je    .out
    movq  $1, direction(%rip)
    jmp   .out

.quit:
    movq  $1, game_over(%rip)

.out:
    movq  %rbp, %rsp
    popq  %rbp
    ret

# move_snake()
move_snake:
    pushq %rbp
    movq  %rsp, %rbp
    pushq %rbx
    pushq %r12

    # save tail for clearing
    movq  snake_length(%rip), %rax
    decq  %rax
    leaq  snake_x(%rip), %rcx
    movq  (%rcx,%rax,8), %rbx
    movq  %rbx, prev_tail_x(%rip)
    leaq  snake_y(%rip), %rcx
    movq  (%rcx,%rax,8), %rbx
    movq  %rbx, prev_tail_y(%rip)

    # head pos
    leaq  snake_x(%rip), %rcx
    movq  (%rcx), %rax
    leaq  snake_y(%rip), %rcx
    movq  (%rcx), %rdx

    movq  direction(%rip), %rbx
    cmpq  $0, %rbx
    je    .mv_up
    cmpq  $1, %rbx
    je    .mv_right
    cmpq  $2, %rbx
    je    .mv_down
    cmpq  $3, %rbx
    je    .mv_left
    jmp   .apply

.mv_up:    decq %rdx ; jmp .apply
.mv_down:  incq %rdx ; jmp .apply
.mv_left:  decq %rax ; jmp .apply
.mv_right: incq %rax ; jmp .apply

.apply:
    movq  %rax, head_x(%rip)
    movq  %rdx, head_y(%rip)

    # shift body from tail to head
    movq  snake_length(%rip), %rcx
    decq  %rcx
.shift:
    cmpq  $0, %rcx
    jle   .set_head

    movq  %rcx, %rbx
    decq  %rbx

    leaq  snake_x(%rip), %r8
    movq  (%r8,%rbx,8), %rax
    movq  %rax, (%r8,%rcx,8)

    leaq  snake_y(%rip), %r8
    movq  (%r8,%rbx,8), %rax
    movq  %rax, (%r8,%rcx,8)

    decq  %rcx
    jmp   .shift

.set_head:
    movq  head_x(%rip), %rax
    leaq  snake_x(%rip), %rcx
    movq  %rax, (%rcx)
    movq  head_y(%rip), %rax
    leaq  snake_y(%rip), %rcx
    movq  %rax, (%rcx)

    popq  %r12
    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

# check_collisions()
check_collisions:
    pushq %rbp
    movq  %rsp, %rbp
    pushq %rbx
    pushq %r12
    pushq %r13

    # wall
    movq  wall_wrap(%rip), %rax
    cmpq  $1, %rax
    je    .wrap_mode

    # death on wall
    movq  head_x(%rip), %rax
    cmpq  $1, %rax
    jl    .dead
    movq  board_width(%rip), %rbx
    cmpq  %rbx, %rax
    jge   .dead

    movq  head_y(%rip), %rax
    cmpq  $1, %rax
    jl    .dead
    movq  board_height(%rip), %rbx
    cmpq  %rbx, %rax
    jge   .dead
    jmp   .self

movq  head_y(%rip), %rax
cmpq  $1, %rax
jl    .dead
movq  board_height(%rip), %rbx
decq  %rbx
cmpq  %rbx, %rax
jg    .dead
jmp   .self

movq  head_y(%rip), %rax
cmpq  $1, %rax
jle   .dead
movq  board_height(%rip), %rbx
decq  %rbx
cmpq  %rbx, %rax
jge   .dead
jmp   .self

.wrap_mode:
    movq  head_x(%rip), %rax
    cmpq  $0, %rax
    jl    .wrap_left
    movq  board_width(%rip), %rbx
    decq  %rbx
    cmpq  %rbx, %rax
    jg    .wrap_right
    jmp   .wrap_y
.wrap_left:
    movq  board_width(%rip), %rax
    subq  $2, %rax
    movq  %rax, head_x(%rip)
    jmp   .wrap_y
.wrap_right:
    movq  $1, head_x(%rip)
.wrap_y:
    movq  head_y(%rip), %rax
    cmpq  $0, %rax
    jl    .wrap_up
    movq  board_height(%rip), %rbx
    decq  %rbx
    cmpq  %rbx, %rax
    jg    .wrap_down
    jmp   .self
.wrap_up:
    movq  board_height(%rip), %rax
    subq  $2, %rax
    movq  %rax, head_y(%rip)
    jmp   .self
.wrap_down:
    movq  $1, head_y(%rip)

.self:
    # self collision
    movq  $1, %rbx
.self_loop:
    movq  snake_length(%rip), %rcx
    cmpq  %rcx, %rbx
    jge   .apples

    leaq  snake_x(%rip), %r8
    movq  (%r8), %rax
    movq  (%r8,%rbx,8), %rdx
    cmpq  %rdx, %rax
    jne   .next_seg
    leaq  snake_y(%rip), %r8
    movq  (%r8), %rax
    movq  (%r8,%rbx,8), %rdx
    cmpq  %rdx, %rax
    je    .dead
.next_seg:
    incq  %rbx
    jmp   .self_loop

.apples:
    movq  $0, %rbx
.apple_loop:
    movq  num_apples(%rip), %rcx
    cmpq  %rcx, %rbx
    jge   .ok

    leaq  apple_x(%rip), %r8
    movq  (%r8,%rbx,8), %rax
    leaq  apple_y(%rip), %r8
    movq  (%r8,%rbx,8), %rdx
    cmpq  head_x(%rip), %rax
    jne   .next_apple
    cmpq  head_y(%rip), %rdx
    jne   .next_apple

    pushq %rbx
    call  handle_apple_eaten
    popq  %rbx

.next_apple:
    incq  %rbx
    jmp   .apple_loop

.ok:
    popq  %r13
    popq  %r12
    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

.dead:
    movq  $1, game_over(%rip)
    popq  %r13
    popq  %r12
    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

# handle_apple_eaten(int index in RBX)
handle_apple_eaten:
    pushq %rbp
    movq  %rsp, %rbp
    pushq %rbx

    movq  score(%rip), %rax
    incq  %rax
    movq  %rax, score(%rip)

    movq  $0, game_iterations(%rip)

    movq  snake_length(%rip), %rax
    incq  %rax
    movq  max_length(%rip), %rcx
    cmpq  %rcx, %rax
    jge   .nogrow
    movq  %rax, snake_length(%rip)
.nogrow:

    movq  speed(%rip), %rax
    cmpq  $20000, %rax
    jle   .nospeed
    subq  $5000, %rax
    movq  %rax, speed(%rip)
.nospeed:

    call  generate_random_apple_position
    leaq  apple_x(%rip), %rcx
    movq  %rax, (%rcx,%rbx,8)
    leaq  apple_y(%rip), %rcx
    movq  %rdx, (%rcx,%rbx,8)

    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

# draw_game()
draw_game:
    pushq %rbp
    movq  %rsp, %rbp
    pushq %rbx
    pushq %r12

    # clear prev tail (with border offset)
    movq  prev_tail_x(%rip), %rdi
    addq  border_offset(%rip), %rdi
    movq  prev_tail_y(%rip), %rsi
    addq  border_offset(%rip), %rsi
    movzbl space_char(%rip), %edx
    call  board_put_char

    # apples
    movq  $0, %rbx
.a_loop:
    movq  num_apples(%rip), %rcx
    cmpq  %rcx, %rbx
    jge   .snake

    leaq  apple_x(%rip), %r8
    movq  (%r8,%rbx,8), %rdi
    addq  border_offset(%rip), %rdi
    leaq  apple_y(%rip), %r8
    movq  (%r8,%rbx,8), %rsi
    addq  border_offset(%rip), %rsi
    movzbl apple_char(%rip), %edx
    call  board_put_char

    incq  %rbx
    jmp   .a_loop

.snake:
    # head
    movq  head_x(%rip), %rdi
    addq  border_offset(%rip), %rdi
    movq  head_y(%rip), %rsi
    addq  border_offset(%rip), %rsi
    movzbl snake_head_char(%rip), %edx
    call  board_put_char

    # body
    movq  $1, %rbx
.body_loop:
    movq  snake_length(%rip), %rcx
    cmpq  %rcx, %rbx
    jge   .score

    leaq  snake_x(%rip), %r8
    movq  (%r8,%rbx,8), %rdi
    addq  border_offset(%rip), %rdi
    leaq  snake_y(%rip), %r8
    movq  (%r8,%rbx,8), %rsi
    addq  border_offset(%rip), %rsi
    movzbl snake_body_char(%rip), %edx
    call  board_put_char

    incq  %rbx
    jmp   .body_loop

.score:
    # remaining time = max - current
    movq  max_iterations(%rip), %rax
    movq  game_iterations(%rip), %rbx
    subq  %rbx, %rax

    leaq  score_buffer(%rip), %rdi
    leaq  score_format(%rip), %rsi
    movq  score(%rip), %rdx
    movq  snake_length(%rip), %rcx
    movq  %rax, %r8
    movq  num_apples(%rip), %r9
    xorq  %rax, %rax
    call  sprintf

    movq  $1, %rdi
    movq  board_height(%rip), %rsi
    addq  $3, %rsi
    leaq  score_buffer(%rip), %rdx
    call  board_put_str

    popq  %r12
    popq  %rbx
    movq  %rbp, %rsp
    popq  %rbp
    ret

# display_game_over()
display_game_over:
    pushq %rbp
    movq  %rsp, %rbp

    movq  game_over(%rip), %rax
    cmpq  $2, %rax
    je    .timeout

    leaq  game_over_buf(%rip), %rdi
    leaq  game_over_str(%rip), %rsi
    movq  score(%rip), %rdx
    xorq  %rax, %rax
    call  sprintf
    jmp   .show

.timeout:
    leaq  game_over_buf(%rip), %rdi
    leaq  timeout_str(%rip), %rsi
    movq  score(%rip), %rdx
    xorq  %rax, %rax
    call  sprintf

.show:
    movq  board_height(%rip), %rax
    shrq  $1, %rax
    movq  $15, %rdi
    movq  %rax, %rsi
    leaq  game_over_buf(%rip), %rdx
    call  board_put_str

    movq  $3000000, %rdi         # 3s
    call  usleep

    movq  %rbp, %rsp
    popq  %rbp
    ret

# draw_timer()
draw_timer:
    pushq %rbp
    movq  %rsp, %rbp

    movq  max_iterations(%rip), %rax
    movq  game_iterations(%rip), %rbx
    subq  %rbx, %rax

    leaq  score_buffer(%rip), %rdi
    leaq  timer_format(%rip), %rsi
    movq  %rax, %rdx
    xorq  %rax, %rax
    call  sprintf

    movq  $50, %rdi
    movq  $0,  %rsi
    leaq  score_buffer(%rip), %rdx
    call  board_put_str

    movq  %rbp, %rsp
    popq  %rbp
    ret