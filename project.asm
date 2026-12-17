.MODEL SMALL
.STACK 1024

.CODE
    START:
        JMP INSTALL_PHASE

    OldInt9_Off DW 0
    OldInt9_Seg DW 0
    
    Msg1        DB ' System Hooked! ' 
    Msg2        DB 'Press Esc to End'

    NEW_INT9 PROC FAR
        PUSHF
        
        PUSH AX
        IN AL, 60h
        CMP AL, 23h
        JNE NOT_MY_KEY

        PUSH ES
        MOV AX, 40h
        MOV ES, AX
        MOV AL, ES:[17h]
        POP ES

        TEST AL, 00001000b
        JZ NOT_MY_KEY
        TEST AL, 00000011b
        JZ NOT_MY_KEY

        POP AX
        POPF
        
        PUSH AX
        IN AL, 61h
        MOV AH, AL
        OR AL, 80h
        OUT 61h, AL
        MOV AL, AH
        OUT 61h, AL
        MOV AL, 20h
        OUT 20h, AL
        POP AX
        
        CALL SHOW_WINDOW
        IRET

    NOT_MY_KEY:
        POP AX
        POPF
        JMP DWORD PTR CS:[OldInt9_Off]
    NEW_INT9 ENDP

    SHOW_WINDOW PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH DI
        PUSH DS
        PUSH ES

        MOV AX, 0B800h
        MOV DS, AX
        XOR SI, SI
        
        PUSH CS
        POP ES
        MOV DI, OFFSET SaveBuffer
        
        MOV CX, 2000
        CLD
        REP MOVSW

        MOV AX, 0B800h
        MOV ES, AX
        
        MOV CX, 5
        MOV DH, 10
    DRAW_LOOP:
        PUSH CX
        MOV DL, 30
        MOV CX, 20
        
        MOV AL, 160
        MUL DH
        MOV DI, AX
        MOV BL, DL
        XOR BH, BH
        SHL BX, 1
        ADD DI, BX
        
        MOV AX, 1F20h
    DRAW_PIXEL:
        MOV ES:[DI], AX
        ADD DI, 2
        LOOP DRAW_PIXEL
        
        INC DH
        POP CX
        LOOP DRAW_LOOP

        PUSH CS
        POP DS
        
        MOV AX, 0B800h
        MOV ES, AX
        MOV DI, (11 * 160) + (32 * 2)
        LEA SI, Msg1
        MOV CX, 16
        CALL PRINT_STR

        MOV DI, (13 * 160) + (32 * 2)
        LEA SI, Msg2
        MOV CX, 16
        CALL PRINT_STR

    WAIT_ESC:
        IN AL, 60h
        CMP AL, 1
        JNE WAIT_ESC
        
    WAIT_REL:
        IN AL, 60h
        TEST AL, 80h
        JZ WAIT_REL

        PUSH CS
        POP DS
        MOV SI, OFFSET SaveBuffer
        
        MOV AX, 0B800h
        MOV ES, AX
        XOR DI, DI
        
        MOV CX, 2000
        CLD
        REP MOVSW

        POP ES
        POP DS
        POP DI
        POP SI
        POP DX
        POP CX
        POP BX
        POP AX
        RET
    SHOW_WINDOW ENDP

    PRINT_STR PROC NEAR
    PL:
        LODSB
        MOV AH, 1Fh
        MOV ES:[DI], AX
        ADD DI, 2
        LOOP PL
        RET
    PRINT_STR ENDP

    INSTALL_PHASE:
        MOV AX, @DATA
        MOV DS, AX

        MOV AH, 35h
        MOV AL, 09h
        INT 21h
        MOV CS:OldInt9_Off, BX
        MOV CS:OldInt9_Seg, ES

        MOV AH, 25h
        MOV AL, 09h
        MOV DX, OFFSET NEW_INT9
        PUSH CS
        POP DS
        INT 21h

        MOV DX, OFFSET DoneMsg
        MOV AH, 09h
        INT 21h

        MOV DX, OFFSET EndOfCode
        ADD DX, 4100
        MOV CL, 4
        SHR DX, CL
        INC DX
        ADD DX, 10h
        MOV AH, 31h
        INT 21h

    DoneMsg DB 'TSR Ready. Press Alt+Shift+H.$'
    
    SaveBuffer LABEL BYTE
    
    EndOfCode LABEL BYTE

END START