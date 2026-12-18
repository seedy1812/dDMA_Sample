MY_BREAK	macro
        db $fd,00
		endm

border macro   
    ld a, \0
    out ($fe),a 
endm

    DMA_PORT    equ $6b ;//: zxnDMA

    OPT Z80
    OPT ZXNEXTREG   

SAMPLE_SEG_PAGE: equ $30

    seg     CODE_SEG, 4:$0000,$8000
    seg     SAMPLE_SEG, SAMPLE_SEG_PAGE:$0000,$0000 
    

    seg     CODE_SEG

	include "irq.s"


    org $8200                    ; Start of application
StackEnd:
	ds	128
StackStart:
    ds  2

start:
    ld sp , StackStart
    border 0
    nextreg 7,%1_11

    call init_vbl

    call dma_play_sample
;    call ctc_play_sample

frame_loop:
    ld a,0
bord: equ *-1
    inc a
    and 7
    ld (bord),a
    border a

   call wait_vbl

;    call do_stuff
    jr frame_loop

include "ddma.s"

    savenex "ddma_sample.nex",start

