org 100h
.data
; sbox for SubBytes
sbox    db 063h,07Ch,077h,07Bh,0F2h,06Bh,06Fh,0C5h,030h,001h,067h,02Bh,0FEh,0D7h,0ABh,076h      
        db 0CAh,082h,0C9h,07Dh,0FAh,059h,047h,0F0h,0ADh,0D4h,0A2h,0AFh,09Ch,0A4h,072h,0C0h
        db 0B7h,0FDh,093h,026h,036h,03Fh,0F7h,0CCh,034h,0A5h,0E5h,0F1h,071h,0D8h,031h,015h
        db 004h,0C7h,023h,0C3h,018h,096h,005h,09Ah,007h,012h,080h,0E2h,0EBh,027h,0B2h,075h
        db 009h,083h,02Ch,01Ah,01Bh,06Eh,05Ah,0A0h,052h,03Bh,0D6h,0B3h,029h,0E3h,02Fh,084h
        db 053h,0D1h,000h,0EDh,020h,0FCh,0B1h,05Bh,06Ah,0CBh,0BEh,039h,04Ah,04Ch,058h,0CFh
        db 0D0h,0EFh,0AAh,0FBh,043h,04Dh,033h,085h,045h,0F9h,002h,07Fh,050h,03Ch,09Fh,0A8h
        db 051h,0A3h,040h,08Fh,092h,09Dh,038h,0F5h,0BCh,0B6h,0DAh,021h,010h,0FFh,0F3h,0D2h
        db 0CDh,00Ch,013h,0ECh,05Fh,097h,044h,017h,0C4h,0A7h,07Eh,03Dh,064h,05Dh,019h,073h
        db 060h,081h,04Fh,0DCh,022h,02Ah,090h,088h,046h,0EEh,0B8h,014h,0DEh,05Eh,00Bh,0DBh
        db 0E0h,032h,03Ah,00Ah,049h,006h,024h,05Ch,0C2h,0D3h,0ACh,062h,091h,095h,0E4h,079h
        db 0E7h,0C8h,037h,06Dh,08Dh,0D5h,04Eh,0A9h,06Ch,056h,0F4h,0EAh,065h,07Ah,0AEh,008h
        db 0BAh,078h,025h,02Eh,01Ch,0A6h,0B4h,0C6h,0E8h,0DDh,074h,01Fh,04Bh,0BDh,08Bh,08Ah
        db 070h,03Eh,0B5h,066h,048h,003h,0F6h,00Eh,061h,035h,057h,0B9h,086h,0C1h,01Dh,09Eh
        db 0E1h,0F8h,098h,011h,069h,0D9h,08Eh,094h,09Bh,01Eh,087h,0E9h,0CEh,055h,028h,0DFh
        db 08Ch,0A1h,089h,00Dh,0BFh,0E6h,042h,068h,041h,099h,02Dh,00Fh,0B0h,054h,0BBh,016h

; temporary array used for MixColumns and ShiftRows      
temp    db  000h, 000h, 000h, 000h,
        db  000h, 000h, 000h, 000h,
        db  000h, 000h, 000h, 000h,
        db  000h, 000h, 000h, 000h   
                                 
; matrix multiplied by state in MixColumns                                 
matrix  db 02h, 03h, 01h, 01h
        db 01h, 02h, 03h, 01h
        db 01h, 01h, 02h, 03h
        db 03h, 01h, 01h, 02h

; input buffer       
buffer  db 48                                                   ; total length
        db 0                                                    ; actual length
        db 48 dup(?)                                            ; input string
        db '$'                                                  ; end of string

; represnets carrige return + new line    
nl      db 0dh, 0ah, '$'                         

; state array
state   db 16 dup(?)                            

; output character buffer       
char    db ?, '$'  

;state db  019h, 0a0h, 09ah, 0e9h,             
;      db  03dh, 0f4h, 0c6h, 0f8h, 
;      db  0e3h, 0e2h, 08dh, 048h,
;      db  0beh, 02bh, 02ah, 008h    
; state db 00h, 01h, 02h, 03h, 04h, 05h, 06h, 07h, 08h, 09h, 0ah, 0bh, 0ch, 0dh, 0eh, 0fh
; state db 0aah, 0bbh, 0cch, 0ddh, 0eeh, 0ffh, 000h, 011h, 022h, 033h, 044h, 055h, 066h, 077h, 088h, 099h
      
SubBytes MACRO state
Local loop
                push    cx
                mov     ax, 00                                  ; reset ax 
                lea     bx, [state]                             ; move address of our state array to bx
                mov     si, 00                                  ; si will be our counter variable
    
loop:           mov     al, [bx+si]                             ; index into the state array using si and store in al
                mov     di, ax                                  ; move the value to di
                lea     bx, [sbox]                              ; set our base as the sbox address
                mov     al, [bx+di]                             ; move the value to al
                lea     bx, [state]                             ; set our base to the state table
                mov     [bx+si], al                             ; move the value back to memory
        
        
                inc     si                                      ; increnemtn si
                cmp     si, 010h                                ; compare with 16 (the size of our state table)
                jne     loop                                    ; loop if si != 16
        
                pop     cx 
ENDM                             

ShiftRows MACRO state
Local SR_Copy 
                push    cx
                ; ----- Row 0: no shift -----
                mov     al, state[0]                   
                mov     temp[0], al
                mov     al, state[1]
                mov     temp[1], al
                mov     al, state[2]
                mov     temp[2], al
                mov     al, state[3]
                mov     temp[3], al
                
                ; ----- Row 1: shift left by 1 -----
                ; (s1,0 s1,1 s1,2 s1,3) -> (s1,1 s1,2 s1,3 s1,0)
                mov     al, state[5]                            ; get fifth element in the state
                mov     temp[4], al                             ; place in a shifted position in temp
                mov     al, state[6]                            ; repeat for the rest of the row
                mov     temp[5], al
                mov     al, state[7]
                mov     temp[6], al
                mov     al, state[4]                            ; loop back because we reached the end of the row
                mov     temp[7], al                             ; place in circularly shifted position
                
                ; ----- Row 2: shift left by 2 -----
                ; (s2,0 s2,1 s2,2 s2,3) -> (s2,2 s2,3 s2,0 s2,1)
                mov     al, state[10]                           ; same as before
                mov     temp[8], al
                mov     al, state[11]
                mov     temp[9], al
                mov     al, state[8]
                mov     temp[10], al
                mov     al, state[9]
                mov     temp[11], al
                
                ; ----- Row 3: shift left by 3 (right by 1) -----
                ; (s3,0 s3,1 s3,2 s3,3) -> (s3,3 s3,0 s3,1 s3,2)
                mov     al, state[15]                           ; same as before
                mov     temp[12], al
                mov     al, state[12]
                mov     temp[13], al
                mov     al, state[13]
                mov     temp[14], al
                mov     al, state[14]
                mov     temp[15], al
                
                ; ----- Copy temp back to state -----
                mov     cx, 16                                  ; size of state table
                mov     si, OFFSET temp                         ; set source address
                mov     di, OFFSET state                        ; set destination address
                
SR_copy:        mov     al, [si]                                ; replace each element in state with correponding element in temp
                mov     [di], al
                inc     si
                inc     di
                loop    SR_copy                                 ; loop over state table    
                pop     cx
            
ENDM  

MixColumns MACRO state
Local outer
Local inner
Local l1
Local multByTwo
Local multByThree
Local next
Local MC_copy
                push    cx
                mov     bp, 0                                   ; points to the first element in the row in matrix
       
outer:          mov     bx, 0                                   ; points to the first element in the colmun in state
       
inner:          mov     di, bp                                  ; index in current row in matrix
                mov     si, bx                                  ; index in current column in state 
                mov     dx, 0                                   ; used to sum up the answer of the multiplication
       
                mov     cx, 4                                   ; loop over the row and column while multiplying each element   
l1:             mov     al, matrix[di]
                cmp     al, 02h                                 ; if current element in matrix is 2...
                je      multByTwo                               ; ... jump to TimesTwo 
                cmp     al, 03h                                 ; if it is 3...
                je      multByThree                             ; ... jump to TimesThree
                
                mov al, state[si]                               ; if not 2 or 3, load the value directly into al (multiplication by 1)
                jmp     next
       
multByTwo:      TimesTwo state[si] 
                jmp     next
           
multByThree:    TimesThree state[si] 
       
       
next:           XOR     dl,al                                   ; add the reult of multiplicatin to dl
                inc     di                                      ; next element in matrix row
                add     si, 4                                   ; next element in state column
                loop    l1                                      
                mov     si, bx                                  ; calculate the index to place the result of the row x column multiplication...
                add     si, bp                                  ; ... and store it in si, so si could be used as the index
                mov     temp[si], dl                            ; store in temp array so we don't overwrite the state values
                inc     bx                                      ; next column in state
                cmp     bx, 4                                   ; if bx == 4...
                jne     inner                                   ; ... move on to next row in matrix 
                add     bp, 4                                   ; next row in matrix
                cmp     bp, 16                                  ; if bp == 16...
                jne     outer                                   ; exit the loop
                
                
                mov     cx, 16                                  ; size of state table
                mov     si, OFFSET temp                         ; set source address
                mov     di, OFFSET state                        ; set destination address
        
MC_copy:        mov     al, [si]                                ; replace each element in state with correponding element in temp
                mov     [di], al
                inc     si
                inc     di
                loop    MC_copy                                 ; loop over state table
       
                pop     cx
    
ENDM 

TimesTwo MACRO b 
Local endtt
                mov     al, b
                shl     al, 1                                   ; shift value left by 1 to multiply by two    
    
                jnc     endtt                                   ; if the carry flag is set, the original value had a one in the MSB...
    
                xor     al, 1bh                                 ; ... so xor the value with 1B
endtt:     
ENDM 
    
TimesThree MACRO b
                TimesTwo b                                      ; multiply the value by 2
    
                xor     al, b                                   ; xor the result with itself (as if we are doing (2b + b))
ENDM
 
AddRoundKey MACRO state                                   
Local RK_loop
                push    cx
                mov     si, 0                                   ; index in state
                mov     cx, 16                                  ; counter variable
RK_loop:        xor     state[si], 0ffh                         ; xor each element in state with FF
                inc     si
                loop    RK_loop
            
                pop     cx 
ENDM


.code
main proc 
   
                MOV     AX, @data                               ; set up data segment
                MOV     DS, AX
                
                call    input                                   ; get input
                
                AddRoundKey state                               ; add the key once at the beginning
                
                mov     cx, 9                                   ; loop 9 times, doing the 4 operations on the state
mainloop:       SubBytes state
                ShiftRows state
                MixColumns state
                AddRoundKey state  
                loop    mainloop 
            
                SubBytes state                                  ; last iteration without MixColumns
                ShiftRows state
                AddRoundKey state
        
                call    output                                  ; output the state

                ret
main endp

isnumber proc
                mov     dx, 1                                   ; used as a flag, 1 if number, 0 if not number    
                cmp     al, '0'                                 ; if al < '0'...
                jl      endnn                                   ; ... then it is not a number
                cmp     al, '9'                                 ; if al > '9'...
                jg      endnn                                   ; ... then it is not a number
                jmp     endn                                    ; return if it is a number without setting dx to 0
        
endnn:          mov     dx, 0                                   ; set flag (dx) to 0 if al is not a number

endn:           ret
isnumber endp 
        
isletter proc
                or      al, 00100000b                           ; convert letter in al to lowercase by setting bit number 5 to 1
                mov     dx, 1                                   ; used as a flag, 1 if letter, 0 if not letter 
                cmp     al, 'a'                                 ; if al < 'a'...
                jl      endnl                                   ; ... then it is not a letter
                cmp     al, 'f'                                 ; if al > 'f'...
                jg      endnl                                   ; ... then it is not a valid hexadecimal digit
                jmp     endl                                    ; return if it is a number without setting dx to 0
        
endnl:          mov     dx, 0                                   ; set flag (dx) to 0 if al is not a letter
endl:           ret 
isletter endp 

input proc
    
                mov     ah, 0ah                                 ; take the input
                mov     dx, offset buffer
                int     21h
                
                
                mov     si, 2                                   ; pointer in buffer (start from 2 to skip the bytes of the size)
                mov     di, 0                                   ; pointer in state
                mov     cx, 16
iloop:          mov     al, buffer[si]
                call    isnumber 
                cmp     dx, 1                                   ; if dx == 1, then it is a number
                je      num1
                
                call    isletter
                cmp     dx, 1                                   ; if dx == 1, then it is a letter
                je      let1
                jmp     end1
        
num1:           sub     al, '0'                                 ; if its a number, subtract '0' from it to get the actual value
                shl     al, 4                                   ; shift left by 4 to set it as the higher 4 bits if the byte
                mov     state[di], al                           ; move it to state
                jmp     end1

let1:           sub     al, 'a'                                 ; if it's a letter, subtract 'a' from it
                add     al, 0ah                                 ; add A to it to get the actual value  
                shl     al, 4                                   ; shift left by 4 to set it as the higher 4 bits if the byte
                mov     state[di], al                           ; move it to state 
        
end1:           inc     si                                      ; move on to second digit
        
        
                mov     al, buffer[si]
                call    isnumber 
                cmp     dx, 1                                   ; same check
                je      num2
                
                call    isletter
                cmp     dx, 1                                   ; same check
                je      let2
                jmp     end1
        
num2:           sub     al, '0'                         
                add     state[di], al                           ; add the value directly to state, since it is the lower 4 bits
                jmp     end2

let2:           sub     al, 'a'
                add     al, 0ah
                add     state[di], al                           ; add the value to state 
        
end2:           add     si, 2                                   ; add 2 to si to skip the comma or space and move on to the next digit
                inc     di                                      ; point to next byte in state
     
                loop    iloop
                ret    
    
input endp

output  proc
        
                mov     ah, 09h
                mov     dx, offset nl                           ; output a new line
                int     21h
                
                mov     si, 0                                   ; pointer in state
                mov     cx, 16
oloop:          mov     al, state[si]
                shr     al, 4                                   ; shift al by 4 to get the higher 4 bits
                call    hextoascii                              ; convert it to its ascii value
                mov     char, al                                ; move it to the character buffer
                mov     ah, 09h
                mov     dx, offset char                         ; output the character
                int     21h
                
                mov     al, state[si]                           ; move same byte to al
                and     al, 0fh                                 ; and with 00001111 to get lower 4 bits                                
                call    hextoascii                              ; convert it to its ascii value
                mov     char, al                                ; move it to char buffer
                mov     ah, 09h
                mov     dx, offset char                         ; output it 
                int     21h
                
                mov     char, ' '                               ; move space to character buffer
                mov     ah, 09h
                mov     dx, offset char                         ; output it
                int     21h
                
                inc     si                                      ; next byte in state
                loop    oloop
                ret    
output endp 

hextoascii  proc
                cmp     al, 9                                   ; if al < 9...
                jle     num                                     ; ... then it is a number
                sub     al, 0ah                                 ; else, subtract A...  
                add     al, 'A'                                 ; ... then add 'A' to get the ascii letter
                ret
num:            add     al, '0'                                 ; if its a number, then add '0' to get the ascii digit      
                ret
hextoascii  endp  
end main