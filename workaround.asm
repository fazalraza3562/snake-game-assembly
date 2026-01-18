#Required for linking assembly entry point with C library

.section .data
.globl __progname
.globl environ

__progname:
    .asciz "snake"

environ:
    .quad 0
