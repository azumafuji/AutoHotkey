; Windows ARM64 dynamic function calls.
    AREA    |.text|, CODE, READONLY, ALIGN=2

    EXPORT  PerformDynaCall
PerformDynaCall PROC
    ; x0=stack bytes, x1=stack args, x2=integer args, x3=FP args, x4=target
    stp     x29, x30, [sp, #-32]!
    stp     x19, x20, [sp, #16]
    mov     x29, sp
    mov     x19, x4
    mov     x20, x2
    add     x5, x0, #15
    and     x5, x5, #0xFFFFFFFFFFFFFFF0
    sub     sp, sp, x5
    mov     x6, sp
    mov     x7, x0
copy_stack
    cbz     x7, stack_done
    sub     x7, x7, #8
    ldr     x8, [x1, x7]
    str     x8, [x6, x7]
    b       copy_stack
stack_done
    ldp     d0, d1, [x3]
    ldp     d2, d3, [x3, #16]
    ldp     d4, d5, [x3, #32]
    ldp     d6, d7, [x3, #48]
    ldp     x0, x1, [x20]
    ldp     x2, x3, [x20, #16]
    ldp     x4, x5, [x20, #32]
    ldp     x6, x7, [x20, #48]
    blr     x19
    mov     sp, x29
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret
    ENDP

    EXPORT  DynaCall
DynaCall PROC
    ; x0=count, x1=args, x2=target. Raw slots are mirrored to both banks.
    stp     x29, x30, [sp, #-32]!
    stp     x19, x20, [sp, #16]
    mov     x29, sp
    mov     x19, x2
    mov     x20, x1
    subs    x3, x0, #8
    csel    x3, x3, xzr, hi
    lsl     x3, x3, #3
    add     x3, x3, #15
    and     x3, x3, #0xFFFFFFFFFFFFFFF0
    sub     sp, sp, x3
    subs    x4, x0, #8
    b.le    dc_ready
    mov     x5, sp
    add     x6, x20, #64
dc_copy
    cbz     x4, dc_ready
    sub     x4, x4, #1
    ldr     x7, [x6, x4, lsl #3]
    str     x7, [x5, x4, lsl #3]
    b       dc_copy
dc_ready
    ldp     d0, d1, [x20]
    ldp     d2, d3, [x20, #16]
    ldp     d4, d5, [x20, #32]
    ldp     d6, d7, [x20, #48]
    ldp     x0, x1, [x20]
    ldp     x2, x3, [x20, #16]
    ldp     x4, x5, [x20, #32]
    ldp     x6, x7, [x20, #48]
    blr     x19
    mov     sp, x29
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret
    ENDP

    EXPORT  GetFloatRetval
GetFloatRetval PROC
    ret
    ENDP
    EXPORT  GetDoubleRetval
GetDoubleRetval PROC
    ret
    ENDP
    END
