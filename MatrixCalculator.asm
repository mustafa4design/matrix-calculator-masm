; ==========================================================
;  3x3 MATRIX CALCULATOR  (MASM x86, 32-bit, Irvine32)
;  Group: Unaiza Danish, Mustafa Ghauri, Muhammad Hammad
;
;  Matrices are row-major DWORD arrays (9 numbers in a row).
;  Element [row][col] is at:  start + (row*3 + col) * 4
;  All values are passed to procedures on the STACK.
; ==========================================================

INCLUDE Irvine32.inc

.data
matA        DWORD 9 DUP(0)
matB        DWORD 9 DUP(0)
matC        DWORD 9 DUP(0)          ; result
kValue      DWORD 0                 ; scalar
rowCount    DWORD 0                 ; outer loop counter for multiply

txtBanner   BYTE 0Dh,0Ah
            BYTE "  ==============================================", 0Dh,0Ah
            BYTE "             3 x 3  MATRIX CALCULATOR", 0Dh,0Ah
            BYTE "          MASM x86 Assembly  |  Irvine32", 0Dh,0Ah
            BYTE "  ==============================================", 0Dh,0Ah, 0

txtMenu     BYTE 0Dh,0Ah
            BYTE "  +------------------------------------+", 0Dh,0Ah
            BYTE "  |  [1]  Addition          C = A + B  |", 0Dh,0Ah
            BYTE "  |  [2]  Subtraction       C = A - B  |", 0Dh,0Ah
            BYTE "  |  [3]  Multiplication    C = A x B  |", 0Dh,0Ah
            BYTE "  |  [4]  Scalar Multiply   C = k x A  |", 0Dh,0Ah
            BYTE "  |  [5]  Enter new matrices           |", 0Dh,0Ah
            BYTE "  |  [0]  Exit                         |", 0Dh,0Ah
            BYTE "  +------------------------------------+", 0Dh,0Ah, 0

txtChoice   BYTE 0Dh,0Ah, "  Your choice: ", 0
txtWrong    BYTE "  Wrong choice. Pick 0 to 5.", 0Dh,0Ah, 0
txtEnter    BYTE 0Dh,0Ah, "  Enter matrix ", 0
txtRange    BYTE "  (whole numbers, -999 to 999)", 0Dh,0Ah, 0
txtBad      BYTE "  Type a number from -999 to 999: ", 0
txtAskK     BYTE 0Dh,0Ah, "  Enter scalar k: ", 0
txtBye      BYTE 0Dh,0Ah, "  Thank you for using the calculator!", 0Dh,0Ah, 0

txtAdd      BYTE 0Dh,0Ah, "  ADDITION:  C = A + B", 0Dh,0Ah,0Dh,0Ah, 0
txtSub      BYTE 0Dh,0Ah, "  SUBTRACTION:  C = A - B", 0Dh,0Ah,0Dh,0Ah, 0
txtMul      BYTE 0Dh,0Ah, "  MULTIPLICATION:  C = A x B", 0Dh,0Ah,0Dh,0Ah, 0
txtScale    BYTE 0Dh,0Ah, "  SCALAR MULTIPLICATION:  C = k x A", 0Dh,0Ah,0Dh,0Ah, 0

headTwo     BYTE "           A                      B                         RESULT", 0Dh,0Ah, 0
headScale   BYTE "      k            A                         RESULT", 0Dh,0Ah, 0

txtLeft     BYTE "| ", 0
txtRight    BYTE " |", 0
txtIndent   BYTE "  ", 0
txtGap      BYTE "    ", 0
txtEquals   BYTE "  = ", 0
txtTimes    BYTE " x ", 0
txtBlank8   BYTE "        ", 0

.code

; ----------------------------------------------------------
main PROC
    call Clrscr
    call ShowBanner

    push 'A'
    push OFFSET matA
    call ReadMatrix

    push 'B'
    push OFFSET matB
    call ReadMatrix

MenuLoop:
    call Clrscr
    call ShowBanner

    mov eax, yellow
    call SetTextColor
    mov edx, OFFSET txtMenu
    call WriteString
    mov eax, white
    call SetTextColor
    mov edx, OFFSET txtChoice
    call WriteString

    call ReadInt                    ; choice comes back in EAX
    jo  WrongChoice                 ; OF = 1 means not a number

    cmp eax, 1
    je  DoAdd
    cmp eax, 2
    je  DoSub
    cmp eax, 3
    je  DoMul
    cmp eax, 4
    je  DoScale
    cmp eax, 5
    je  DoInput
    cmp eax, 0
    je  Quit

WrongChoice:
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET txtWrong
    call WriteString
    jmp Pause1

DoAdd:
    push OFFSET matC                ; 3rd parameter
    push OFFSET matB                ; 2nd parameter
    push OFFSET matA                ; 1st parameter
    call AddMatrix

    mov edx, OFFSET txtAdd
    call ShowTitle
    push '+'
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call ShowEquation
    jmp Pause1

DoSub:
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call SubMatrix

    mov edx, OFFSET txtSub
    call ShowTitle
    push '-'
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call ShowEquation
    jmp Pause1

DoMul:
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call MulMatrix

    mov edx, OFFSET txtMul
    call ShowTitle
    push 'x'
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call ShowEquation
    jmp Pause1

DoScale:
    mov edx, OFFSET txtAskK
    call WriteString
    call ReadNumber
    mov kValue, eax

    push OFFSET matC
    push kValue
    push OFFSET matA
    call ScaleMatrix

    mov edx, OFFSET txtScale
    call ShowTitle
    push OFFSET matC
    push OFFSET matA
    push kValue
    call ShowScalar
    jmp Pause1

DoInput:
    call Clrscr
    call ShowBanner
    push 'A'
    push OFFSET matA
    call ReadMatrix
    push 'B'
    push OFFSET matB
    call ReadMatrix
    jmp MenuLoop

Pause1:
    mov eax, white
    call SetTextColor
    call Crlf
    call WaitMsg                    ; "Press any key..."
    jmp MenuLoop

Quit:
    mov eax, lightGreen
    call SetTextColor
    mov edx, OFFSET txtBye
    call WriteString
    mov eax, white
    call SetTextColor
    call WaitMsg
    exit
main ENDP

; ----------------------------------------------------------
; Prints the program banner in cyan
ShowBanner PROC
    mov eax, lightCyan
    call SetTextColor
    mov edx, OFFSET txtBanner
    call WriteString
    mov eax, white
    call SetTextColor
    ret
ShowBanner ENDP

; ----------------------------------------------------------
; Clears screen, prints banner and operation title (EDX)
ShowTitle PROC
    call Clrscr
    push edx
    call ShowBanner
    mov eax, yellow
    call SetTextColor
    pop edx
    call WriteString
    mov eax, white
    call SetTextColor
    ret
ShowTitle ENDP

; ----------------------------------------------------------
; ReadNumber: returns a number from -999 to 999 in EAX
ReadNumber PROC
    push edx
TryAgain:
    call ReadInt
    jo  BadInput
    cmp eax, -999
    jl  BadInput
    cmp eax, 999
    jg  BadInput
    pop edx
    ret
BadInput:
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET txtBad
    call WriteString
    mov eax, white
    call SetTextColor
    jmp TryAgain
ReadNumber ENDP

; ----------------------------------------------------------
; ReadMatrix(matrix address, letter)
;   [ebp+8]  = matrix address
;   [ebp+12] = letter 'A' or 'B'
ReadMatrix PROC
    push ebp
    mov  ebp, esp
    pushad

    mov edx, OFFSET txtEnter
    call WriteString
    mov al, BYTE PTR [ebp+12]
    call WriteChar
    mov edx, OFFSET txtRange
    call WriteString

    mov esi, [ebp+8]
    mov ebx, 0                      ; row
RowLoop:
    mov ecx, 0                      ; column
ColLoop:
    mov edx, OFFSET txtIndent
    call WriteString
    mov al, BYTE PTR [ebp+12]       ; print  A[1][1] =
    call WriteChar
    mov al, '['
    call WriteChar
    mov eax, ebx
    inc eax
    call WriteDec
    mov al, ']'
    call WriteChar
    mov al, '['
    call WriteChar
    mov eax, ecx
    inc eax
    call WriteDec
    mov al, ']'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov al, '='
    call WriteChar
    mov al, ' '
    call WriteChar

    call ReadNumber
    mov [esi], eax                  ; store in the array
    add esi, 4                      ; next DWORD

    inc ecx
    cmp ecx, 3
    jl  ColLoop
    inc ebx
    cmp ebx, 3
    jl  RowLoop

    popad
    pop ebp
    ret 8                           ; remove 2 parameters
ReadMatrix ENDP

; ----------------------------------------------------------
; AddMatrix(A, B, C)     C = A + B
AddMatrix PROC
    push ebp
    mov  ebp, esp
    pushad
    mov esi, [ebp+8]                ; A
    mov ebx, [ebp+12]               ; B
    mov edi, [ebp+16]               ; C
    mov ecx, 9                      ; 9 elements
AddLoop:
    mov eax, [esi]
    add eax, [ebx]
    mov [edi], eax
    add esi, 4
    add ebx, 4
    add edi, 4
    loop AddLoop
    popad
    pop ebp
    ret 12
AddMatrix ENDP

; ----------------------------------------------------------
; SubMatrix(A, B, C)     C = A - B
SubMatrix PROC
    push ebp
    mov  ebp, esp
    pushad
    mov esi, [ebp+8]
    mov ebx, [ebp+12]
    mov edi, [ebp+16]
    mov ecx, 9
SubLoop:
    mov eax, [esi]
    sub eax, [ebx]
    mov [edi], eax
    add esi, 4
    add ebx, 4
    add edi, 4
    loop SubLoop
    popad
    pop ebp
    ret 12
SubMatrix ENDP

; ----------------------------------------------------------
; MulMatrix(A, B, C)     C = A x B   (triple nested loop)
;   ESI = current row of A        EDI = current cell of C
;   EBX = current column of B     EDX = column counter
;   ECX = k counter
MulMatrix PROC
    push ebp
    mov  ebp, esp
    pushad
    mov esi, [ebp+8]                ; A
    mov edi, [ebp+16]               ; C
    mov rowCount, 0
RowLoop:                            ; LOOP 1: rows of A
    mov edx, 0
ColLoop:                            ; LOOP 2: columns of B
    mov ebx, [ebp+12]               ; B
    mov eax, edx
    imul eax, 4
    add ebx, eax                    ; top of column j
    mov DWORD PTR [edi], 0          ; sum = 0
    mov ecx, 0
KLoop:                              ; LOOP 3: row times column
    mov eax, [esi+ecx*4]            ; A[i][k]
    imul eax, [ebx]                 ; x B[k][j]
    add [edi], eax                  ; sum = sum + product
    add ebx, 12                     ; go DOWN one row in B
    inc ecx
    cmp ecx, 3
    jl  KLoop

    add edi, 4                      ; next cell of C
    inc edx
    cmp edx, 3
    jl  ColLoop

    add esi, 12                     ; next row of A
    inc rowCount
    cmp rowCount, 3
    jl  RowLoop

    popad
    pop ebp
    ret 12
MulMatrix ENDP

; ----------------------------------------------------------
; ScaleMatrix(A, k, C)   C = k x A
ScaleMatrix PROC
    push ebp
    mov  ebp, esp
    pushad
    mov esi, [ebp+8]                ; A
    mov ebx, [ebp+12]               ; k (a value)
    mov edi, [ebp+16]               ; C
    mov ecx, 9
ScaleLoop:
    mov eax, [esi]
    imul eax, ebx
    mov [edi], eax
    add esi, 4
    add edi, 4
    loop ScaleLoop
    popad
    pop ebp
    ret 12
ScaleMatrix ENDP

; ----------------------------------------------------------
; PrintNumber(value, width)   right-aligned number
PrintNumber PROC
    push ebp
    mov  ebp, esp
    pushad

    mov ebx, [ebp+8]                ; value
    mov ecx, 1                      ; characters needed
    cmp ebx, 0
    jge CountDigits
    neg ebx
    inc ecx                         ; one more for '-'
CountDigits:
    mov edx, 10
NextDigit:
    cmp ebx, edx
    jl  AddSpaces
    inc ecx
    imul edx, 10
    jmp NextDigit

AddSpaces:
    mov esi, [ebp+12]
    sub esi, ecx                    ; spaces = width - length
SpaceLoop:
    cmp esi, 0
    jle ShowValue
    mov al, ' '
    call WriteChar
    dec esi
    jmp SpaceLoop

ShowValue:
    cmp DWORD PTR [ebp+8], 0
    jge IsPositive
    mov al, '-'
    call WriteChar
IsPositive:
    mov eax, ebx                    ; value without sign
    call WriteDec

    popad
    pop ebp
    ret 8
PrintNumber ENDP

; ----------------------------------------------------------
; PrintRow(row address, width)    prints  | a b c |
PrintRow PROC
    push ebp
    mov  ebp, esp
    pushad
    mov edx, OFFSET txtLeft
    call WriteString
    mov esi, [ebp+8]
    mov ecx, 3
NumLoop:
    push DWORD PTR [ebp+12]         ; width
    push DWORD PTR [esi]            ; value
    call PrintNumber
    add esi, 4
    loop NumLoop
    mov edx, OFFSET txtRight
    call WriteString
    popad
    pop ebp
    ret 8
PrintRow ENDP

; ----------------------------------------------------------
; ShowEquation(A, B, C, sign)    A  sign  B  =  C
;   [ebp+8]=A  [ebp+12]=B  [ebp+16]=C  [ebp+20]=sign
ShowEquation PROC
    push ebp
    mov  ebp, esp
    pushad
    mov edx, OFFSET headTwo
    call WriteString
    mov ebx, 0                      ; row offset: 0, 12, 24
EqLoop:
    mov edx, OFFSET txtIndent
    call WriteString

    mov eax, [ebp+8]
    add eax, ebx
    push 5
    push eax
    call PrintRow

    cmp ebx, 12                     ; middle row gets the signs
    jne NoSigns

    mov al, ' '
    call WriteChar
    call WriteChar
    mov al, BYTE PTR [ebp+20]
    call WriteChar
    mov al, ' '
    call WriteChar
    mov eax, [ebp+12]
    add eax, ebx
    push 5
    push eax
    call PrintRow
    mov edx, OFFSET txtEquals
    call WriteString
    jmp ShowResult

NoSigns:
    mov edx, OFFSET txtGap
    call WriteString
    mov eax, [ebp+12]
    add eax, ebx
    push 5
    push eax
    call PrintRow
    mov edx, OFFSET txtGap
    call WriteString

ShowResult:
    mov eax, lightGreen
    call SetTextColor
    mov eax, [ebp+16]
    add eax, ebx
    push 9
    push eax
    call PrintRow
    mov eax, white
    call SetTextColor
    call Crlf

    add ebx, 12
    cmp ebx, 36
    jl  EqLoop

    popad
    pop ebp
    ret 16
ShowEquation ENDP

; ----------------------------------------------------------
; ShowScalar(k, A, C)            k  x  A  =  C
;   [ebp+8]=k  [ebp+12]=A  [ebp+16]=C
ShowScalar PROC
    push ebp
    mov  ebp, esp
    pushad
    mov edx, OFFSET headScale
    call WriteString
    mov ebx, 0
ScLoop:
    mov edx, OFFSET txtIndent
    call WriteString

    cmp ebx, 12
    jne NoK
    push 5
    push DWORD PTR [ebp+8]
    call PrintNumber
    mov edx, OFFSET txtTimes
    call WriteString
    jmp LeftDone
NoK:
    mov edx, OFFSET txtBlank8
    call WriteString
LeftDone:
    mov eax, [ebp+12]
    add eax, ebx
    push 5
    push eax
    call PrintRow

    mov edx, OFFSET txtGap
    cmp ebx, 12
    jne PrintGap
    mov edx, OFFSET txtEquals
PrintGap:
    call WriteString

    mov eax, lightGreen
    call SetTextColor
    mov eax, [ebp+16]
    add eax, ebx
    push 9
    push eax
    call PrintRow
    mov eax, white
    call SetTextColor
    call Crlf

    add ebx, 12
    cmp ebx, 36
    jl  ScLoop

    popad
    pop ebp
    ret 12
ShowScalar ENDP

END main