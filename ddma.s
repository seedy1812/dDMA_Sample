
 convert_page_to_physical:
	ld d,a 
	ld e,$20
	mul

	ld a,$04
	add a,d
	ld h,e
	ld l,0
	ret

	
dma_play_sample:

    ld a, SAMPLE_SEG_PAGE
    ld hl, the_sample
    call convert_page_to_physical
    ld (DDMA_A_PHYSICAL_2),a
    ld (DDMA_A_PHYSICAL_10),hl

	ld      hl,DDMA_Start
	ld      bc,DMA_PORT+(DDMA_End - DDMA_Start)*256
	otir
	ret


; $DF mode flags
_DMA_PHYSICAL    equ %00000001       ; 24-bit physical addresses, no paging
_DMA_TWO_D       equ %00000010       ; rows, with a stride on each side
_DMA_TRANSPARENT equ %00000100       ; don't write the transparent byte ($F3)
_DMA_FILL        equ %00001000       ; write the fill value ($F7), read nothing
_DMA_XY          equ %00010000       ; Layer 2 X,Y destination follows
_DMA_HIDDEN      equ %00100000       ; with XY: the screen in NextReg $13


SPECDRUM         equ $FFDF
PRESCALER        equ 58          ; ~16kHz (875kHz / 55)

DDMA_Start:
    db $C3                 ; Reset

    ; Physical + 2D stride
    db $DF
    db _DMA_PHYSICAL+_DMA_TWO_D ; 24-bit physical addresses, no paging


    ; 2D params: 2061 bytes/row, 256 rows = 527616 bytes
    db $E3
    dw the_sample_end-the_sample

    ; num rows
    db $E7
    dw 1

    db $EB                 ; Port A stride = row_len (linear data)
    dw the_sample_end-the_sample



    ; R0: A->B, Port A start = 0x0000 (low 16 of 0x0E0000)
    db %00011101
DDMA_A_PHYSICAL_10:
    dw $00

    ; Source: physical 0x0E0000 (bank $28)
    db $D7
DDMA_A_PHYSICAL_2:
    db $0E                 ; Port A extended = 0x0E


    ; R1: memory, increment, variable timing
    db %01010100           ; memory, inc, timing byte follows
    db %00000010           ; 2-cycle timing

    ; R2: I/O, fixed address, variable timing + prescaler
    db %01101000           ; I/O, fixed, timing byte follows
    db %00100010           ; 2-cycle + prescaler follows
    db PRESCALER           ; prescaler value

    ; R4: BURST mode, Port B address follows
    ;     Burst releases the bus during prescaler waits - CPU keeps running!
    db $CD                 ; burst mode (bit 7=1, bits 6:5=10)
    dw SPECDRUM

;    db $82                 ; R5: stop on end of block
     db $B2                 ; R5: loop at end of block

    ; Load + enable
    db $CF                 ; Load (initializes all counters)

    db $87                 ; Enable DMA - playback starts

DDMA_END:

    seg     SAMPLE_SEG
the_sample:
    incbin "samples/tempest tune 12.raw"
the_sample_end:
    seg     CODE_SEG


