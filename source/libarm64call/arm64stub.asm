; Windows ARM64 callback bridge. The generated thunk supplies its address in x17.
    AREA    |.text|, CODE, READONLY, ALIGN=2
    IMPORT  RegisterCallbackCStub
    EXPORT  RegisterCallbackAsmStub
RegisterCallbackAsmStub PROC
    mov     x9, sp
    stp     x29, x30, [sp, #-48]!
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x29, sp
    mov     x19, x9
    mov     x20, x17
    ldrb    w9, [x20, #24]
    mov     x10, #8
    cmp     x9, x10
    csel    x10, x9, x10, hi
    lsl     x10, x10, #3
    add     x10, x10, #15
    and     x10, x10, #0xFFFFFFFFFFFFFFF0
    sub     sp, sp, x10
    mov     x21, sp
    stp     x0, x1, [x21]
    stp     x2, x3, [x21, #16]
    stp     x4, x5, [x21, #32]
    stp     x6, x7, [x21, #48]
    subs    x9, x9, #8
    b.le    cb_call
    add     x10, x21, #64
cb_copy_stack
    ldr     x11, [x19], #8
    str     x11, [x10], #8
    subs    x9, x9, #1
    b.ne    cb_copy_stack
cb_call
    mov     x0, x21
    mov     x1, x20
    bl      RegisterCallbackCStub
RegisterCallbackAsmStub_epilog
    mov     sp, x29
    ldp     x19, x20, [sp, #16]
    ldp     x21, x22, [sp, #32]
    ldp     x29, x30, [sp], #48
    ret
RegisterCallbackAsmStub_end
    ENDP

    AREA    |.pdata|, ALIGN=2, READONLY
    DCD     RegisterCallbackAsmStub
    RELOC   2
    DCD     |$unwind$RegisterCallbackAsmStub|
    RELOC   2

    AREA    |.xdata|, ALIGN=2, READONLY
|$unwind$RegisterCallbackAsmStub|
    DCD     (((|$xdata_end$RegisterCallbackAsmStub| - |$xdata_prolog$RegisterCallbackAsmStub|)/4) :SHL: 27) :OR: (1 :SHL: 22) :OR: ((RegisterCallbackAsmStub_end - RegisterCallbackAsmStub)/4)
    DCD     (((|$xdata_epilog$RegisterCallbackAsmStub| - |$xdata_prolog$RegisterCallbackAsmStub|) :SHL: 22) :OR: ((RegisterCallbackAsmStub_epilog - RegisterCallbackAsmStub)/4))
|$xdata_prolog$RegisterCallbackAsmStub|
    DCB     0xE1, 0xC8, 0x84, 0xC8, 0x02, 0x85, 0xE3, 0xE4
|$xdata_epilog$RegisterCallbackAsmStub|
    DCB     0xE1, 0xC8, 0x02, 0xC8, 0x84, 0x85, 0xE4
    ALIGN   4
|$xdata_end$RegisterCallbackAsmStub|
    END
