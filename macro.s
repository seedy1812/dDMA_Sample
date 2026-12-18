MY_BREAK	macro
        db $fd,00
		endm

border macro   
    ld a, \0
    out ($fe),a 
endm
