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
PerformDynaCall_epilog
    mov     sp, x29
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret
PerformDynaCall_end
    ENDP

    EXPORT  DynaCall
DynaCall PROC
    ; ARM64 MdFunc entry point. Arguments use the AAPCS64 register-bank layout:
    ; x0=stack bytes, x1=stack args, x2=integer args, x3=FP args, x4=target.
    b       PerformDynaCall
    ENDP

    EXPORT  GetFloatRetval
GetFloatRetval PROC
    ret
    ENDP
    EXPORT  GetDoubleRetval
GetDoubleRetval PROC
    ret
    ENDP

    AREA    |.pdata|, ALIGN=2, READONLY
    DCD     PerformDynaCall
    RELOC   2
    DCD     |$unwind$PerformDynaCall|
    RELOC   2

    AREA    |.xdata|, ALIGN=2, READONLY
|$unwind$PerformDynaCall|
    DCD     (((|$xdata_end$PerformDynaCall| - |$xdata_prolog$PerformDynaCall|)/4) :SHL: 27) :OR: (1 :SHL: 22) :OR: ((PerformDynaCall_end - PerformDynaCall)/4)
    DCD     (((|$xdata_epilog$PerformDynaCall| - |$xdata_prolog$PerformDynaCall|) :SHL: 22) :OR: ((PerformDynaCall_epilog - PerformDynaCall)/4))
|$xdata_prolog$PerformDynaCall|
    DCB     0xE1, 0xC8, 0x02, 0x83, 0xE4
|$xdata_epilog$PerformDynaCall|
    DCB     0xE1, 0xC8, 0x02, 0x83, 0xE4
    ALIGN   4
|$xdata_end$PerformDynaCall|
    END
