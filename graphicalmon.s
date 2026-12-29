PCL =  $3a
PCH =  $3b
LENGTH = $2f
FORMAT = $2e
LMNEM = $2c
RMNEM = $2d
LASTIN = $2f
LCDL = $10
LCDH = $11

STRING = $30
RND_SEED = $32

NUM_COLUMNS = $E0
NUM_ROWS = $E1
BYTES_PER_ROW = $E2

SCRATCH = $EE ; and $EF
CURSOR_TICK = $F0 ; and $F1
CURSOR_ON_OR_OFF = $F2
HPOS=$F4
VPOS=$F5
CHAR_ADDR=$F6 ; and $F7
PLOT_X = $F8 ; and $F9
PLOT_Y = $FA
PLOT_ADDR = $FB ; and $FC

;E =  %10000000
;RW = %01000000
;RS = %00100000

ACIA_DATA =   $5000
ACIA_STATUS = $5001
ACIA_CMD =    $5002
ACIA_CTRL =   $5003

PORTA = $6001
DDRA =  $6003
PORTB = $6000
DDRB = $6002

; --- 65C22 VIA Registers (Standard Ben Eater Base = $6000) ---
VIA_PORTB = $6000
VIA_PORTA = $6001
VIA_DDRB  = $6002
VIA_DDRA  = $6003
VIA_PCR   = $600C
VIA_IFR   = $600D
VIA_IER   = $600E


   .org $8000


   .org $A000
  JMP MENU      ; make this four bytes to align the tables
  NOP

MENU:
  lda #<MENU_WORDS
  sta STRING
  lda #>MENU_WORDS
  sta STRING+1
  jsr printstring
MENU_LOOP:
  jsr KBD_GETCH
;seed the rng
  pha
  lda CURSOR_TICK
  ora #7
  sta RND_SEED
  lda CURSOR_TICK+1
  sta RND_SEED+1
  pla
;
  cmp #'a'
  beq GO_MANDELBROT
  cmp #'b'
  beq GO_LINES
  cmp #'c'
  beq GO_TEST_APPLEII
  cmp #'d'
  beq GO_SIERPINSKI
  cmp #'e'
  beq GO_BOUNCING_DOTS
  cmp #'f'
  beq GO_BOUNCING_LINES
  cmp #'g'
  beq MENU_DONE
  jmp MENU
MENU_DONE:
  jmp WOZMON
GO_MANDELBROT:
  jsr INIT_MANDELBROT
  jsr DRAW_MANDELBROT
  bra PRESS_ANY_KEY
 GO_LINES:
  jsr DRAW_MOIRE
  bra PRESS_ANY_KEY
GO_TEST_APPLEII:
  jsr TEST_APPLEII
  bra PRESS_ANY_KEY
GO_SIERPINSKI:
  jsr DRAW_SIERPINSKI
  bra PRESS_ANY_KEY
GO_BOUNCING_DOTS:
  jsr BOUNCING_DOTS
  bra PRESS_ANY_KEY
GO_BOUNCING_LINES:
  jsr BOUNCING_LINES
  bra PRESS_ANY_KEY

PRESS_ANY_KEY:
  lda #<PRESS_ANY_KEY_WORDS
  sta STRING
  lda #>PRESS_ANY_KEY_WORDS
  sta STRING+1
  jsr printstring
  jsr KBD_GETCH
  jmp MENU

MENU_WORDS:
  .db 'A) Mandelbrot', 0xd
  .db 'B) Line Moire', 0xd
  .db 'C) Test 5x7 Font', 0xd
  .db 'D) Random Walk Sierpinski', 0xd
  .db 'E) Bouncing Dots', 0xd
  .db 'F) Bouncing Lines', 0xd
  .db 'G) Exit to wozmon', 0xd
  .db 0xd, '? ', 0x0
PRESS_ANY_KEY_WORDS:
  .db 'Press any key', 0xd, 0x0

; prints a string that ends with $00
; wipes out A and STRING and STRING+1
printstring:
  phy
  phx
  ldy #0
printstringkeepgoing:
  lda (STRING),y
  beq printstringdone
  jsr DRAW_CHARACTER
  iny
  bne printstringkeepgoing
  inc STRING+1
  bra printstringkeepgoing
printstringdone:
  plx
  ply
  rts

INIT_MANDELBROT:
  ldx #INIT_T3 - INIT_WIDTH + 4
IM_LOOP:
  lda INIT_WIDTH,x
  sta WIDTH,x
  dex
  bpl IM_LOOP
  rts

WIDTH =    $400
HEIGHT =   $402
MAX_ITER = $404
ITER =     $406
PX =       $408
PY =       $40A
FLOATS =   $40C
WF =       $40C
HF =       $410
MINX =     $414
MINY =     $418
MAXX =     $41C
MAXY =     $420
DX =       $424
DY =       $428
SX =       $42C
SY =       $430
X =        $434
Y =        $438
WX =       $43C
WY =       $440
T1 =       $444
T2 =       $448
T3 =       $44C

INIT_WIDTH    .dw 160      ; width
INIT_HEIGHT   .dw 200    ; height
INIT_MAX_ITER .dw 35     ; max iteration
INIT_ITER     .dw 0      ; current iteration
INIT_PX      .dw 0       ; current pixel x
INIT_PY      .dw 0       ; current pixel y
INIT_FLOATS:
INIT_WF      .db 00,00,00,00  ; width in float    #0
INIT_HF      .db 00,00,00,00  ; height in float   #1
INIT_MINX    .db $81,$C0,$00,$00  ; minimum x value  #2  -2.0
INIT_MINY    .db $80,$A0,$00,$00  ; minimum y value  #3  -1.5
INIT_MAXX    .db $80,$40,$00,$00  ; max x value      #4   1.0
INIT_MAXY    .db $80,$60,$00,$00  ; max y value      #5   1.5
INIT_DX      .db 00,00,00,00  ; MAXX - MINX      #6
INIT_DY      .db 00,00,00,00  ; MAXY - MINY      #7
INIT_SX      .db 00,00,00,00  ; X step value DX / WIDTH       #8
INIT_SY      .db 00,00,00,00  ; Y step value DY / HEIGHT      #9
INIT_X       .db 00,00,00,00  ; X                #10
INIT_Y       .db 00,00,00,00  ; Y                #11
INIT_WX      .db 00,00,00,00  ; working X        #12
INIT_WY      .db 00,00,00,00  ; working Y        #13
INIT_T1      .db 00,00,00,00  ; temp 1           #14
INIT_T2      .db 00,00,00,00  ; temp 2           #15
INIT_T3      .db 00,00,00,00  ; temp 3           #16

DRAW_MANDELBROT:
; wf = width -> float
  lda WIDTH    ; 6502 is natively little endian
  sta M1+1     ; WOZ float is most significant to least significant, "big endian"
  lda WIDTH+1
  sta M1
  jsr FLOAT
  ldx #(WF-FLOATS)
  jsr COPY_FROM_M1
; hf = height -> float
  lda HEIGHT
  sta M1+1
  lda HEIGHT+1
  sta M1
  jsr FLOAT
  ldx #(HF-FLOATS)
  jsr COPY_FROM_M1
; dx = maxx - minx
  ldx #(MAXX-FLOATS)
  jsr COPY_TO_M2
  ldx #(MINX-FLOATS)
  jsr COPY_TO_M1
  jsr FSUB
  ldx #(DX-FLOATS)
  jsr COPY_FROM_M1
; dy = maxy - miny
  ldx #(MAXY-FLOATS)
  jsr COPY_TO_M2
  ldx #(MINY-FLOATS)
  jsr COPY_TO_M1
  jsr FSUB
  ldx #(DY-FLOATS)
  jsr COPY_FROM_M1
; sx = dx / wf
  ldx #(DX-FLOATS)
  jsr COPY_TO_M2
  ldx #(WF-FLOATS)
  jsr COPY_TO_M1
  jsr FDIV
  ldx #(SX-FLOATS)
  jsr COPY_FROM_M1
; sy = dy / hf
  ldx #(DY-FLOATS)
  jsr COPY_TO_M2
  ldx #(HF-FLOATS)
  jsr COPY_TO_M1
  jsr FDIV
  ldx #(SY-FLOATS)
  jsr COPY_FROM_M1
; py = 0
  stz PY
  stz PY+1
; y = miny
  ldx #(MINY-FLOATS)
  ldy #(Y-FLOATS)
  jsr COPY_X_TO_Y
y_loop:
; py = 0
  stz PX
  stz PX+1
; x = minx
  ldx #(MINX-FLOATS)
  ldy #(X-FLOATS)
  jsr COPY_X_TO_Y
x_loop:
; iter = 0
  stz ITER
  stz ITER+1
; wx = 0.0
  stz WX
  stz WX+1
  stz WX+2
  stz WX+3
; wy = 0.0
  stz WY
  stz WY+1
  stz WY+2
  stz WY+3
iter_loop:
; t1 = wx * wx
  ldx #(WX-FLOATS)
  jsr COPY_TO_M1
  jsr COPY_TO_M2
  jsr FMUL
  ldx #(T1-FLOATS)
  jsr COPY_FROM_M1
; t2 = wy * wy
  ldx #(WY-FLOATS)
  jsr COPY_TO_M1
  jsr COPY_TO_M2
  jsr FMUL
  ldx #(T2-FLOATS)
  jsr COPY_FROM_M1
; t3 = t1 + t2
  ldx #(T1-FLOATS)
  jsr COPY_TO_M2
  jsr FADD
; if t3 >= 4.0 goto pix_out - just check exponent
  lda X1
  cmp #$82
  bcs pix_out
; t1 = t1 - t2
  ldx #(T2-FLOATS)
  jsr COPY_TO_M1
  ldx #(T1-FLOATS)
  jsr COPY_TO_M2
  jsr FSUB
  ldx #(T1-FLOATS)
;  jsr COPY_FROM_M1
; t1 = t1 + x
  ldx #(X-FLOATS)
  jsr COPY_TO_M2
  jsr FADD
  ldx #(T1-FLOATS)
  jsr COPY_FROM_M1
; wy = wy * 2.0
  ldx #(WY-FLOATS)
  jsr COPY_TO_M1
  inc X1             ; * 2.0
; wy = wy * wx
  ldx #(WX-FLOATS)
  jsr COPY_TO_M2
  jsr FMUL
; wy = wy + y
  ldx #(Y-FLOATS)
  jsr COPY_TO_M2
  jsr FADD
  ldx #(WY-FLOATS)
  jsr COPY_FROM_M1
; wx = t1
  ldx #(T1-FLOATS)
  ldy #(WX-FLOATS)
  jsr COPY_X_TO_Y
; iter++
  inc ITER
  bne L1
  inc ITER+1
L1:
; if iter != MAX_ITER goto iter_loop
  lda MAX_ITER+1
  cmp ITER+1
  beq ITER_LOW_BYTE  ; same, compare low byte
  jmp iter_loop      ; ITER+1 < MAX_ITER, back to the top
ITER_LOW_BYTE:
  lda MAX_ITER
  cmp ITER
  beq no_plot
  jmp iter_loop

pix_out:
; iter = iter & 0x3
; plot px, py, itre
  lda PX
  sta PLOT_X
  lda PX+1
  sta PLOT_X+1
  lda PY
  sta PLOT_Y
  lda ITER
  and #$03
  jsr PLOT2BPP
  bra L4
no_plot:
  lda PX
  sta PLOT_X
  lda PX+1
  sta PLOT_X+1
  lda PY
  sta PLOT_Y
  lda #0
  jsr PLOT2BPP
L4:
; x = x + sx
  ldx #(X-FLOATS)
  jsr COPY_TO_M1
  ldx #(SX-FLOATS)
  jsr COPY_TO_M2
  jsr FADD
  ldx #(X-FLOATS)
  jsr COPY_FROM_M1
; px++
  inc PX
  bne L2
  inc PX+1
L2:
; if px != width goto x_loop
  lda PX+1
  cmp WIDTH+1
  bne PX_NOT_WIDTH
  lda PX
  cmp WIDTH
  beq PX_IS_WIDTH
PX_NOT_WIDTH:
  jmp x_loop
PX_IS_WIDTH:
; y = y + sy
  ldx #(Y-FLOATS)
  jsr COPY_TO_M1
  ldx #(SY-FLOATS)
  jsr COPY_TO_M2
  jsr FADD
  ldx #(Y-FLOATS)
  jsr COPY_FROM_M1
; py++
  inc PY
  bne L3
  inc PY+1
L3:
; if py != height goto y_loop
  lda PY+1
  cmp HEIGHT+1
  bne PY_NOT_HEIGHT
  lda PY
  cmp HEIGHT
  beq PY_IS_HEIGHT
PY_NOT_HEIGHT:
  jmp y_loop
PY_IS_HEIGHT:
  rts

; pass which 4 bytes offset from WF to copy to M1
COPY_TO_M1:
  pha
  lda FLOATS, X
  sta X1
  lda FLOATS+1, X
  sta M1
  lda FLOATS+2, X
  sta M1+1
  lda FLOATS+3, X
  sta M1+2
  pla
  rts
COPY_TO_M2:
  pha
  lda FLOATS, X
  sta X2
  lda FLOATS+1, X
  sta M2
  lda FLOATS+2, X
  sta M2+1
  lda FLOATS+3, X
  sta M2+2
  pla
  rts
COPY_FROM_M1:
  pha
  lda X1
  sta FLOATS, X
  lda M1
  sta FLOATS+1, X
  lda M1+1
  sta FLOATS+2, X
  lda M1+2
  sta FLOATS+3, X
  pla
  rts
COPY_X_TO_Y:
  pha
  lda FLOATS, X
  sta FLOATS, Y
  lda FLOATS+1, X
  sta FLOATS+1, Y
  lda FLOATS+2, X
  sta FLOATS+2, Y
  lda FLOATS+3, X
  sta FLOATS+3, Y
  pla
  rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;x0    .dw 0
;y0    .dw 0
;x1    .dw 0
;y1    .dw 0
;dx    .dw 0
;dy    .dw 0
;sx    .dw 0
;sy    .dw 0
;x     .dw 0
;y     .dw 0
;err   .dw 0
;e2    .dw 0
;TEMP  .dw 0
;color .db 0

x0 = $400
y0 = $402
x1 = $404
y1 = $406
dx = $408
dy = $40A
sx = $40C
sy = $40E
x  = $410
y  = $412
err = $414
e2 = $416
TEMP = $418
color = $41A

DRAW_MOIRE:
  pha
  jsr CLEAR_SCREEN

  lda #79
  sta x0
  stz x0+1
  lda #100
  sta y0
  stz y0+1
  lda #0
  sta x1
  sta x1+1
  sta y1
  sta y1+1
still_going:
  lda x1
  beq draw_white    ; skip x1 - 1 when x1 == 0
  dea
  sta x1
  stz color
  jsr BRESENHAM_LINE
  lda #199
  sta y1
  jsr BRESENHAM_LINE
  stz y1
  inc x1
draw_white:
  lda #3
  sta color
  jsr BRESENHAM_LINE
  lda #199
  sta y1
  jsr BRESENHAM_LINE
  stz y1
  lda x1
  ina
  ina
  cmp #159
  bcs am_done
  sta x1
  bra still_going
am_done:
  pla
  rts

BRESENHAM_LINE:
; x0, y0
; x1, y1
; color
  pha
  sec
  lda x1
  sbc x0
  sta dx
  lda x1+1
  sbc x0+1
  sta dx+1
;if (dx < 0) dx = -dx
  bpl x_not_negative
  lda dx
  eor #$ff
  sta dx
  lda dx+1
  eor #$ff
  sta dx+1
  inc dx
  bne x_not_negative
  inc dx+1
x_not_negative:
;dy = y1 - y0
  sec
  lda y1
  sbc y0
  sta dy
  lda y1+1
  sbc y0+1
  sta dy+1
;if (dy < 0) dy = -dy
;dy = -dy
  bmi y_not_positive
  lda dy
  eor #$ff
  sta dy
  lda dy+1
  eor #$ff
  sta dy+1
  inc dy
  bne y_not_positive
  inc dy+1
y_not_positive:
;if (x0 < x1) sx = 1 else sx = -1
  lda x0+1
  cmp x1+1
  bcc sx_positive
  bne sx_negative

  lda x0
  cmp x1
  bcc sx_positive

sx_negative:
  lda #$ff
  sta sx
  sta sx+1
  bra y_test

sx_positive:
  lda #$01
  sta sx
  stz sx+1
y_test:
;if (y0 < y1) sy = 1 else sy = -1
  lda y0+1
  cmp y1+1
  bcc sy_positive
  bne sy_negative

  lda y0
  cmp y1
  bcc sy_positive

sy_negative:
  lda #$ff
  sta sy
  sta sy+1
  bra ongoing
sy_positive:
  lda #$01
  sta sy
  stz sy+1
ongoing:
;err = dx + dy
  clc
  lda dx
  adc dy
  sta err
  lda dx+1
  adc dy+1
  sta err+1
; x = x0, y = y0
  lda x0
  sta x
  lda x0+1
  sta x+1
  lda y0
  sta y
  lda y0+1
  sta y+1
loop:
;loop:
;  plot x, y
  lda x
  sta PLOT_X
  lda x+1
  sta PLOT_X+1
  lda y
  sta PLOT_Y
  lda color
  jsr PLOT2BPP  ;;;;; kao
; if x0 == x1 and y0 == y1 done
  lda x+1
  cmp x1+1
  bne definitely_not_equal
  lda x
  cmp x1
  bne definitely_not_equal
  lda y+1
  cmp y1+1
  bne definitely_not_equal
  lda y
  cmp y1
  bne definitely_not_equal
  bra its_done
definitely_not_equal:
;  e2 = 2 * err
  lda err
  asl
  sta e2
  lda err+1
  rol
  sta e2+1
;  if (e2 >= dy) { err += dy; x += sx }
  sec
  lda e2
  sbc dy
  lda e2+1
  sbc dy+1
  bmi e2_not_greater_dy
e2_greater_dy:
  clc
  lda err
  adc dy
  sta err
  lda err+1
  adc dy+1
  sta err+1
  clc
  lda x
  adc sx
  sta x
  lda x+1
  adc sx+1
  sta x+1
;  if (e2 <= dx) { err += dx; y += sy }
; do this the other way around (dx < e2) which is the inverted result
e2_not_greater_dy:
  sec
  lda dx
  sbc e2
  lda dx+1
  sbc e2+1
  bmi e2_not_less_than_dx
e2_less_than_dx:  ; equale or less
  clc
  lda err
  adc dx
  sta err
  lda err+1
  adc dx+1
  sta err+1
  clc
  lda y
  adc sy
  sta y
  lda y+1
  adc sy+1
  sta y+1
e2_not_less_than_dx:
;  goto loop
  jmp loop

its_done:
  pla
  rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Zero-page or RAM state (MUST NOT be $0000!)
;rng_seed: .word $ACE1      ; Non-zero static seed (or load from 6522 T1C-L)

; Returns a new 16-bit pseudo-random number in RND_SEED (and low byte in A)
RAND16:
  lsr RND_SEED+1           ; Shift 16-bit seed right by 1
  ror RND_SEED
  bcc rand_done            ; If shifted-out LSB was 0, skip XOR taps
  lda RND_SEED+1
  eor #$B4                 ; Maximal-length 16-bit tap mask ($B400)
  sta RND_SEED+1
rand_done:
  lda RND_SEED
  rts


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

PLOT:
; call in with x at $90,$91 and y in $92 and a = color
; a and $91 are changed.
; scan base is managed by the resolution setting code
  phx
  phy
  pha
  ldy PLOT_Y
;  lda (scanbasel), y
  lda LOW_BYTE, y
  sta PLOT_ADDR
;  lda (scanbaseh), y
  lda HIGH_BYTE, y
  sta PLOT_ADDR+1
  lda PLOT_X
  and #$07
  tax
  ; only need 10 bits for 640x200 at 1 bpp
  lda PLOT_X
  lsr PLOT_X+1
  ror
  lsr PLOT_X+1
  ror
  lsr
  tay
  pla
  beq black
white:
  lda add_index, x
  ora (PLOT_ADDR),y
  sta (PLOT_ADDR),y
  bra done
black:
  lda mask_index, x
  and (PLOT_ADDR),y
  sta (PLOT_ADDR),y
done:
  ply
  plx
  rts

add_index .db 0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01
mask_index .db 0x7f, 0xbf, 0xdf, 0xef, 0xf7, 0xfb, 0xfd, 0xfe

PLOT2BPP:
  phx
  phy
  and #$03          ; color = 0..3
  asl
  asl               ; A = color * 4
  pha               ; push (color * 4)

  ldy PLOT_Y
;  lda (scanbasel), y
  lda LOW_BYTE, y
  sta PLOT_ADDR
;  lda (scanbaseh), y
  lda HIGH_BYTE, y
  sta PLOT_ADDR+1

  lda PLOT_X        ; original X low byte
  lsr PLOT_X+1
  ror
  lsr PLOT_X+1
  ror               ; A = X >> 2 (0..39 or 0..79)
  tay               ; Y = byte offset on row

  lda PLOT_X        ; original X low byte
  and #$03          ; A = pixel slot (0..3)
  tax               ; X = pixel slot (0..3)
  stx PLOT_X        ; stash slot in PLOT_X for ADC

  pla               ; A = color * 4
  clc
  adc PLOT_X        ; A = color * 4 + slot (0..15)
  sta PLOT_X        ; stash combined table index

  lda (PLOT_ADDR), y
  and m2bppinv, x   ; clear old 2 bits ($3F, $CF, $F3, $FC)
  ldx PLOT_X        ; X = color * 4 + slot
  ora m2bppbits, x  ; insert new 2 bits
  sta (PLOT_ADDR), y

  ply
  plx
  rts

; mask out the 2 bits of a pixel in 2bpp mode
m2bppinv:
  .db $3f, $cf, $f3, $fc

; preshifted colors for 2bpp mode
m2bppbits:
  .db $00, $00, $00, $00
  .db $40, $10, $04, $01
  .db $80, $20, $08, $02
  .db $c0, $30, $0c, $03

; scan line base table for a frame buffer at $2000
LOW_BYTE:
  .db $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8,$e0,$08,$30,$58,$80,$a8,$d0,$f8
  .db $20,$48,$70,$98,$c0,$e8,$10,$38,$60,$88,$b0,$d8,$00,$28,$50,$78,$a0,$c8,$f0,$18
  .db $40,$68,$90,$b8,$e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98,$c0,$e8,$10,$38
  .db $60,$88,$b0,$d8,$00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8,$e0,$08,$30,$58
  .db $80,$a8,$d0,$f8,$20,$48,$70,$98,$c0,$e8,$10,$38,$60,$88,$b0,$d8,$00,$28,$50,$78
  .db $a0,$c8,$f0,$18,$40,$68,$90,$b8,$e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98
  .db $c0,$e8,$10,$38,$60,$88,$b0,$d8,$00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8
  .db $e0,$08,$30,$58,$80,$a8,$d0,$f8,$20,$48,$70,$98,$c0,$e8,$10,$38,$60,$88,$b0,$d8
  .db $00,$28,$50,$78,$a0,$c8,$f0,$18,$40,$68,$90,$b8,$e0,$08,$30,$58,$80,$a8,$d0,$f8
  .db $20,$48,$70,$98,$c0,$e8,$10,$38,$60,$88,$b0,$d8,$00,$28,$50,$78,$a0,$c8,$f0,$18

HIGH_BYTE:
  .db $20,$20,$20,$20,$20,$20,$20,$21,$21,$21,$21,$21,$21,$22,$22,$22,$22,$22,$22,$22
  .db $23,$23,$23,$23,$23,$23,$24,$24,$24,$24,$24,$24,$25,$25,$25,$25,$25,$25,$25,$26
  .db $26,$26,$26,$26,$26,$27,$27,$27,$27,$27,$27,$27,$28,$28,$28,$28,$28,$28,$29,$29
  .db $29,$29,$29,$29,$2a,$2a,$2a,$2a,$2a,$2a,$2a,$2b,$2b,$2b,$2b,$2b,$2b,$2c,$2c,$2c
  .db $2c,$2c,$2c,$2c,$2d,$2d,$2d,$2d,$2d,$2d,$2e,$2e,$2e,$2e,$2e,$2e,$2f,$2f,$2f,$2f
  .db $2f,$2f,$2f,$30,$30,$30,$30,$30,$30,$31,$31,$31,$31,$31,$31,$31,$32,$32,$32,$32
  .db $32,$32,$33,$33,$33,$33,$33,$33,$34,$34,$34,$34,$34,$34,$34,$35,$35,$35,$35,$35
  .db $35,$36,$36,$36,$36,$36,$36,$36,$37,$37,$37,$37,$37,$37,$38,$38,$38,$38,$38,$38
  .db $39,$39,$39,$39,$39,$39,$39,$3a,$3a,$3a,$3a,$3a,$3a,$3b,$3b,$3b,$3b,$3b,$3b,$3b
  .db $3c,$3c,$3c,$3c,$3c,$3c,$3d,$3d,$3d,$3d,$3d,$3d,$3e,$3e,$3e,$3e,$3e,$3e,$3e,$3f
; a basic font with bitmaps for all byte values.
; ascii + other symbols to defined later.

FONT:
  ; $00..$0F: Classic CP437 Control-Range Icons ($00 stays blank)
  .db $00,$00,$00,$00,$00,$00,$00,$00 ; $00 NUL (blank)
  .db $7e,$81,$a5,$81,$bd,$99,$81,$7e ; $01 ☺ Smiley outline
  .db $7e,$ff,$db,$ff,$c3,$e7,$ff,$7e ; $02 ☻ Smiley inverse
  .db $6c,$fe,$fe,$fe,$7c,$38,$10,$00 ; $03 ♥ Heart
  .db $10,$38,$7c,$fe,$7c,$38,$10,$00 ; $04 ♦ Diamond
  .db $18,$3c,$3c,$e7,$e7,$e7,$18,$3c ; $05 ♣ Club
  .db $18,$3c,$7e,$ff,$ff,$e7,$18,$3c ; $06 ♠ Spade
  .db $00,$00,$18,$3c,$3c,$18,$00,$00 ; $07 • Bullet
  .db $ff,$ff,$e7,$c3,$c3,$e7,$ff,$ff ; $08 ◘ Inverse bullet (intercepted by BS)
  .db $00,$3c,$66,$42,$42,$66,$3c,$00 ; $09 ○ White circle
  .db $ff,$c3,$99,$bd,$bd,$99,$c3,$ff ; $0A ◙ Inverse circle (intercepted by LF)
  .db $0e,$06,$0a,$3c,$66,$66,$66,$3c ; $0B ♂ Mars / Male
  .db $3c,$66,$66,$66,$3c,$18,$7e,$18 ; $0C ♀ Venus / Female
  .db $18,$1c,$1e,$18,$18,$78,$78,$30 ; $0D ♪ Eighth note (intercepted by CR)
  .db $3e,$22,$3e,$22,$22,$66,$66,$44 ; $0E ♫ Beamed notes
  .db $18,$5a,$3c,$e7,$e7,$3c,$5a,$18 ; $0F ☼ Sun / Gear
  ; $10..$1F: Triangles, Arrows & UI Glyphs
  .db $40,$60,$70,$7c,$70,$60,$40,$00 ; $10 ► Right triangle
  .db $02,$06,$0e,$3e,$0e,$06,$02,$00 ; $11 ◄ Left triangle
  .db $18,$3c,$7e,$18,$18,$7e,$3c,$18 ; $12 ↕ Up-Down arrow
  .db $66,$66,$66,$66,$66,$00,$66,$00 ; $13 ‼ Double exclamation
  .db $7f,$db,$db,$7b,$1b,$1b,$1b,$00 ; $14 ¶ Pilcrow
  .db $3e,$60,$3c,$66,$66,$3c,$06,$7c ; $15 § Section sign
  .db $00,$00,$00,$00,$ff,$ff,$ff,$00 ; $16 ▬ Lower thick bar
  .db $18,$3c,$7e,$18,$18,$7e,$3c,$7e ; $17 ↨ Up-Down arrow w/ base
  .db $18,$3c,$7e,$18,$18,$18,$18,$00 ; $18 ↑ Up arrow
  .db $18,$18,$18,$18,$7e,$3c,$18,$00 ; $19 ↓ Down arrow
  .db $00,$10,$30,$7e,$30,$10,$00,$00 ; $1A → Right arrow
  .db $00,$08,$0c,$7e,$0c,$08,$00,$00 ; $1B ← Left arrow
  .db $00,$00,$00,$60,$60,$7e,$00,$00 ; $1C ∟ Right angle
  .db $00,$24,$66,$ff,$66,$24,$00,$00 ; $1D ↔ Left-Right arrow
  .db $00,$18,$3c,$7e,$ff,$ff,$00,$00 ; $1E ▲ Up triangle
  .db $00,$ff,$ff,$7e,$3c,$18,$00,$00 ; $1F ▼ Down triangle
  ; Printable ASCII $20 (' ') through $7F (DEL block) — 96 * 8 = 768 bytes
  ; $20 ' ' .. $2F '/'
  .db $00,$00,$00,$00,$00,$00,$00,$00 ; $20 ' '
  .db $18,$18,$18,$18,$18,$00,$18,$00 ; $21 '!'
  .db $66,$66,$24,$00,$00,$00,$00,$00 ; $22 '"'
  .db $6c,$6c,$fe,$6c,$fe,$6c,$6c,$00 ; $23 '#'
  .db $18,$3e,$60,$3c,$06,$7c,$18,$00 ; $24 '$'
  .db $00,$c6,$cc,$18,$30,$66,$c6,$00 ; $25 '%'
  .db $38,$6c,$38,$76,$dc,$cc,$76,$00 ; $26 '&'
  .db $18,$18,$30,$00,$00,$00,$00,$00 ; $27 '''
  .db $0c,$18,$30,$30,$30,$18,$0c,$00 ; $28 '('
  .db $30,$18,$0c,$0c,$0c,$18,$30,$00 ; $29 ')'
  .db $00,$66,$3c,$ff,$3c,$66,$00,$00 ; $2A '*'
  .db $00,$18,$18,$7e,$18,$18,$00,$00 ; $2B '+'
  .db $00,$00,$00,$00,$00,$18,$18,$30 ; $2C ','
  .db $00,$00,$00,$7e,$00,$00,$00,$00 ; $2D '-'
  .db $00,$00,$00,$00,$00,$18,$18,$00 ; $2E '.'
  .db $06,$0c,$18,$30,$60,$40,$00,$00 ; $2F '/'

  ; $30 '0' .. $3F '?'
  .db $3c,$66,$6e,$76,$66,$66,$3c,$00 ; $30 '0'
  .db $18,$38,$18,$18,$18,$18,$7e,$00 ; $31 '1'
  .db $3c,$66,$06,$1c,$30,$66,$7e,$00 ; $32 '2'
  .db $3c,$66,$06,$1c,$06,$66,$3c,$00 ; $33 '3'
  .db $0c,$1c,$3c,$6c,$7e,$0c,$0c,$00 ; $34 '4'
  .db $7e,$60,$60,$3c,$06,$66,$3c,$00 ; $35 '5'
  .db $1c,$30,$60,$7c,$66,$66,$3c,$00 ; $36 '6'
  .db $7e,$06,$0c,$18,$30,$30,$30,$00 ; $37 '7'
  .db $3c,$66,$66,$3c,$66,$66,$3c,$00 ; $38 '8'
  .db $3c,$66,$66,$3e,$06,$06,$3c,$00 ; $39 '9'
  .db $00,$18,$18,$00,$18,$18,$00,$00 ; $3A ':'
  .db $00,$18,$18,$00,$18,$18,$30,$00 ; $3B ';'
  .db $06,$0c,$18,$30,$18,$0c,$06,$00 ; $3C '<'
  .db $00,$00,$7e,$00,$7e,$00,$00,$00 ; $3D '='
  .db $60,$30,$18,$0c,$18,$30,$60,$00 ; $3E '>'
  .db $3c,$66,$0c,$18,$18,$00,$18,$00 ; $3F '?'

  ; $40 '@' .. $4F 'O'
  .db $3c,$66,$6e,$6a,$6e,$60,$3c,$00 ; $40 '@'
  .db $18,$3c,$66,$66,$7e,$66,$66,$00 ; $41 'A'
  .db $7c,$66,$66,$7c,$66,$66,$7c,$00 ; $42 'B'
  .db $3c,$66,$60,$60,$60,$66,$3c,$00 ; $43 'C'
  .db $78,$6c,$66,$66,$66,$6c,$78,$00 ; $44 'D'
  .db $7e,$60,$60,$7c,$60,$60,$7e,$00 ; $45 'E'
  .db $7e,$60,$60,$7c,$60,$60,$60,$00 ; $46 'F'
  .db $3c,$66,$60,$6e,$66,$66,$3e,$00 ; $47 'G'
  .db $66,$66,$66,$7e,$66,$66,$66,$00 ; $48 'H'
  .db $3c,$18,$18,$18,$18,$18,$3c,$00 ; $49 'I'
  .db $1e,$0c,$0c,$0c,$cc,$cc,$78,$00 ; $4A 'J'
  .db $66,$6c,$78,$70,$78,$6c,$66,$00 ; $4B 'K'
  .db $60,$60,$60,$60,$60,$60,$7e,$00 ; $4C 'L'
  .db $63,$77,$7f,$6b,$63,$63,$63,$00 ; $4D 'M'
  .db $66,$76,$7e,$7e,$6e,$66,$66,$00 ; $4E 'N'
  .db $3c,$66,$66,$66,$66,$66,$3c,$00 ; $4F 'O'

  ; $50 'P' .. $5F '_'
  .db $7c,$66,$66,$7c,$60,$60,$60,$00 ; $50 'P'
  .db $3c,$66,$66,$66,$6a,$6c,$36,$00 ; $51 'Q'
  .db $7c,$66,$66,$7c,$6c,$66,$66,$00 ; $52 'R'
  .db $3c,$66,$60,$3c,$06,$66,$3c,$00 ; $53 'S'
  .db $7e,$18,$18,$18,$18,$18,$18,$00 ; $54 'T'
  .db $66,$66,$66,$66,$66,$66,$3c,$00 ; $55 'U'
  .db $66,$66,$66,$66,$66,$3c,$18,$00 ; $56 'V'
  .db $63,$63,$63,$6b,$7f,$77,$63,$00 ; $57 'W'
  .db $66,$66,$3c,$18,$3c,$66,$66,$00 ; $58 'X'
  .db $66,$66,$66,$3c,$18,$18,$18,$00 ; $59 'Y'
  .db $7e,$06,$0c,$18,$30,$60,$7e,$00 ; $5A 'Z'
  .db $3c,$30,$30,$30,$30,$30,$3c,$00 ; $5B '['
  .db $c0,$60,$30,$18,$0c,$06,$00,$00 ; $5C '\'
  .db $3c,$0c,$0c,$0c,$0c,$0c,$3c,$00 ; $5D ']'
  .db $10,$38,$6c,$c6,$00,$00,$00,$00 ; $5E '^'
  .db $00,$00,$00,$00,$00,$00,$00,$ff ; $5F '_'

  ; $60 '`' .. $6F 'o'
  .db $30,$18,$0c,$00,$00,$00,$00,$00 ; $60 '`'
  .db $00,$00,$3c,$06,$3e,$66,$3e,$00 ; $61 'a'
  .db $60,$60,$7c,$66,$66,$66,$7c,$00 ; $62 'b'
  .db $00,$00,$3c,$66,$60,$66,$3c,$00 ; $63 'c'
  .db $06,$06,$3e,$66,$66,$66,$3e,$00 ; $64 'd'
  .db $00,$00,$3c,$66,$7e,$60,$3c,$00 ; $65 'e'
  .db $1c,$36,$30,$7c,$30,$30,$30,$00 ; $66 'f'
  .db $00,$00,$3e,$66,$66,$3e,$06,$3c ; $67 'g'
  .db $60,$60,$7c,$66,$66,$66,$66,$00 ; $68 'h'
  .db $18,$00,$38,$18,$18,$18,$3c,$00 ; $69 'i'
  .db $06,$00,$0e,$06,$06,$66,$66,$3c ; $6A 'j'
  .db $60,$60,$66,$6c,$78,$6c,$66,$00 ; $6B 'k'
  .db $38,$18,$18,$18,$18,$18,$3c,$00 ; $6C 'l'
  .db $00,$00,$ec,$fe,$d6,$d6,$c6,$00 ; $6D 'm'
  .db $00,$00,$7c,$66,$66,$66,$66,$00 ; $6E 'n'
  .db $00,$00,$3c,$66,$66,$66,$3c,$00 ; $6F 'o'

  ; $70 'p' .. $7F DEL (solid cursor block)
  .db $00,$00,$7c,$66,$66,$7c,$60,$60 ; $70 'p'
  .db $00,$00,$3e,$66,$66,$3e,$06,$06 ; $71 'q'
  .db $00,$00,$7c,$66,$60,$60,$60,$00 ; $72 'r'
  .db $00,$00,$3e,$60,$3c,$06,$7c,$00 ; $73 's'
  .db $30,$30,$7c,$30,$30,$36,$1c,$00 ; $74 't'
  .db $00,$00,$66,$66,$66,$66,$3e,$00 ; $75 'u'
  .db $00,$00,$66,$66,$66,$3c,$18,$00 ; $76 'v'
  .db $00,$00,$c6,$d6,$d6,$fe,$6c,$00 ; $77 'w'
  .db $00,$00,$66,$3c,$18,$3c,$66,$00 ; $78 'x'
  .db $00,$00,$66,$66,$66,$3e,$06,$3c ; $79 'y'
  .db $00,$00,$7e,$0c,$18,$30,$7e,$00 ; $7A 'z'
  .db $0e,$18,$18,$70,$18,$18,$0e,$00 ; $7B '{'
  .db $18,$18,$18,$00,$18,$18,$18,$00 ; $7C '|'
  .db $70,$18,$18,$0e,$18,$18,$70,$00 ; $7D '}'
  .db $36,$6c,$00,$00,$00,$00,$00,$00 ; $7E '~'
  .db $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff ; $7F block cursor
  ; =========================================================================
  ; $80..$9F: Apple II MouseText & PETSCII Retro UI Icons
  ; =========================================================================
  .db $3c,$42,$99,$a5,$a5,$99,$42,$3c ; $80 ◉ Target / Bullseye
  .db $18,$3c,$66,$66,$3c,$18,$3c,$7e ; $81 .. Trophy / Goblet
  .db $00,$3e,$41,$5d,$55,$5d,$41,$3e ; $82 ⌘ Command / UI loop
  .db $ff,$81,$bd,$a5,$a5,$bd,$81,$ff ; $83 ▣ Nested box
  .db $7e,$42,$5a,$5a,$5a,$5a,$42,$7e ; $84 ▯ Inner frame
  .db $ff,$c3,$a5,$99,$99,$a5,$c3,$ff ; $85 ☒ Close-window box
  .db $00,$01,$03,$06,$8c,$d8,$70,$20 ; $86 ✓ Checkmark
  .db $00,$42,$24,$18,$18,$24,$42,$00 ; $87 ✗ Cross / X mark
  .db $38,$44,$7c,$00,$7c,$44,$38,$00 ; $88 Folder top/bottom
  .db $00,$3c,$7e,$ff,$ff,$ff,$ff,$00 ; $89 Closed folder
  .db $00,$3c,$7e,$ff,$c3,$c3,$ff,$00 ; $8A Open folder
  .db $7e,$3c,$18,$18,$18,$3c,$7e,$00 ; $8B ⌛ Hourglass
  .db $18,$3c,$7e,$ff,$3c,$3c,$3c,$3c ; $8C ⬆ Block up arrow
  .db $3c,$3c,$3c,$3c,$ff,$7e,$3c,$18 ; $8D ⬇ Block down arrow
  .db $10,$18,$fc,$fe,$fc,$18,$10,$00 ; $8E ➡ Block right arrow
  .db $08,$18,$3f,$7f,$3f,$18,$08,$00 ; $8F ⬅ Block left arrow

  .db $aa,$55,$aa,$55,$aa,$55,$aa,$55 ; $90 50% checkerboard
  .db $80,$40,$20,$10,$08,$04,$02,$01 ; $91 ╲ Diagonal backslash
  .db $01,$02,$04,$08,$10,$20,$40,$80 ; $92 ╱ Diagonal slash
  .db $81,$42,$24,$18,$18,$24,$42,$81 ; $93 ╳ Diagonal cross
  .db $f0,$f0,$f0,$f0,$00,$00,$00,$00 ; $94 ▘ Upper-left quadrant
  .db $0f,$0f,$0f,$0f,$00,$00,$00,$00 ; $95 ▝ Upper-right quadrant
  .db $00,$00,$00,$00,$f0,$f0,$f0,$f0 ; $96 ▖ Lower-left quadrant
  .db $00,$00,$00,$00,$0f,$0f,$0f,$0f ; $97 ▗ Lower-right quadrant
  .db $f0,$f0,$f0,$f0,$0f,$0f,$0f,$0f ; $98 ▚ Checker quadrants 1
  .db $0f,$0f,$0f,$0f,$f0,$f0,$f0,$f0 ; $99 ▞ Checker quadrants 2
  .db $18,$18,$3c,$3c,$7e,$7e,$ff,$ff ; $9A ◢◣ Pyramid
  .db $ff,$ff,$7e,$7e,$3c,$3c,$18,$18 ; $9B Inverted pyramid
  .db $3c,$42,$81,$81,$81,$81,$42,$3c ; $9C ○ Radio button off
  .db $3c,$42,$99,$bd,$bd,$99,$42,$3c ; $9D ◉ Radio button on
  .db $ff,$81,$81,$81,$81,$81,$81,$ff ; $9E □ Checkbox off
  .db $ff,$81,$85,$89,$d1,$a1,$81,$ff ; $9F ☑ Checkbox on

  ; =========================================================================
  ; $A0..$AF: Retro Symbols, Currency & Fractions
  ; =========================================================================
  .db $00,$00,$00,$00,$00,$00,$00,$00 ; $A0 Non-breaking space
  .db $18,$00,$18,$18,$18,$18,$18,$00 ; $A1 ¡ Inverted !
  .db $18,$3e,$60,$60,$60,$3e,$18,$00 ; $A2 ¢ Cent sign
  .db $1c,$36,$30,$7c,$30,$30,$7e,$00 ; $A3 £ Pound sterling
  .db $3c,$66,$99,$a5,$a1,$a5,$99,$42 ; $A4 © Copyright
  .db $3c,$42,$9d,$a5,$9d,$a5,$42,$3c ; $A5 ® Registered
  .db $00,$24,$48,$90,$48,$24,$00,$00 ; $A6 « Left guillemet
  .db $00,$48,$24,$12,$24,$48,$00,$00 ; $A7 » Right guillemet
  .db $00,$18,$00,$18,$18,$30,$66,$3c ; $A8 ¿ Inverted ?
  .db $00,$00,$00,$7e,$06,$06,$00,$00 ; $A9 ¬ Logical NOT
  .db $40,$c4,$48,$10,$26,$42,$04,$0e ; $AA ½ One-half
  .db $40,$c4,$48,$10,$22,$46,$0a,$0f ; $AB ¼ One-quarter
  .db $00,$00,$00,$00,$00,$00,$00,$ff ; $AC _ Lower 1/8 bar
  .db $00,$00,$00,$00,$00,$00,$ff,$ff ; $AD ▂ Lower 2/8 bar
  .db $00,$00,$00,$00,$ff,$ff,$ff,$ff ; $AE ▄ Lower 4/8 bar
  .db $00,$00,$ff,$ff,$ff,$ff,$ff,$ff ; $AF ▆ Lower 6/8 bar

  ; =========================================================================
  ; $B0..$DF: Standard IBM CP437 Box-Drawing & Block Shading
  ; =========================================================================
  .db $22,$88,$22,$88,$22,$88,$22,$88 ; $B0 ░ Light shade (25%)
  .db $55,$aa,$55,$aa,$55,$aa,$55,$aa ; $B1 ▒ Medium shade (50%)
  .db $dd,$77,$dd,$77,$dd,$77,$dd,$77 ; $B2 ▓ Dark shade (75%)
  .db $18,$18,$18,$18,$18,$18,$18,$18 ; $B3 │ Box vertical single
  .db $18,$18,$18,$f8,$18,$18,$18,$18 ; $B4 ┤ Box vertical single, left single
  .db $18,$18,$f8,$18,$f8,$18,$18,$18 ; $B5 ╡ Box vertical single, left double
  .db $36,$36,$36,$f6,$36,$36,$36,$36 ; $B6 ╢ Box vertical double, left single
  .db $00,$00,$00,$fe,$36,$36,$36,$36 ; $B7 ╖ Box down double, left single
  .db $00,$00,$f8,$18,$f8,$18,$18,$18 ; $B8 ╕ Box down single, left double
  .db $36,$36,$f6,$06,$f6,$36,$36,$36 ; $B9 ╣ Box vertical double, left double
  .db $36,$36,$36,$36,$36,$36,$36,$36 ; $BA ║ Box vertical double
  .db $00,$00,$fe,$06,$f6,$36,$36,$36 ; $BB ╗ Box down double, left double
  .db $36,$36,$f6,$06,$fe,$00,$00,$00 ; $BC ╝ Box up double, left double
  .db $36,$36,$36,$fe,$00,$00,$00,$00 ; $BD ╜ Box up double, left single
  .db $18,$18,$f8,$18,$f8,$00,$00,$00 ; $BE ╛ Box up single, left double
  .db $00,$00,$00,$f8,$18,$18,$18,$18 ; $BF ┐ Box down single, left single

  .db $18,$18,$18,$1f,$00,$00,$00,$00 ; $C0 └ Box up single, right single
  .db $18,$18,$18,$ff,$00,$00,$00,$00 ; $C1 ┴ Box up single, horizontal single
  .db $00,$00,$00,$ff,$18,$18,$18,$18 ; $C2 ┬ Box down single, horizontal single
  .db $18,$18,$18,$1f,$18,$18,$18,$18 ; $C3 ├ Box vertical single, right single
  .db $00,$00,$00,$ff,$00,$00,$00,$00 ; $C4 ─ Box horizontal single
  .db $18,$18,$18,$ff,$18,$18,$18,$18 ; $C5 ┼ Box vertical single, horizontal single
  .db $18,$18,$1f,$18,$1f,$18,$18,$18 ; $C6 ╞ Box vertical single, right double
  .db $36,$36,$36,$37,$36,$36,$36,$36 ; $C7 ╟ Box vertical double, right single
  .db $36,$36,$37,$30,$3f,$00,$00,$00 ; $C8 ╚ Box up double, right double
  .db $00,$00,$3f,$30,$37,$36,$36,$36 ; $C9 ╔ Box down double, right double
  .db $36,$36,$f7,$00,$ff,$00,$00,$00 ; $CA ╩ Box up double, horizontal double
  .db $00,$00,$ff,$00,$f7,$36,$36,$36 ; $CB ╦ Box down double, horizontal double
  .db $36,$36,$37,$30,$37,$36,$36,$36 ; $CC ╠ Box vertical double, right double
  .db $00,$00,$ff,$00,$ff,$00,$00,$00 ; $CD ═ Box horizontal double
  .db $36,$36,$f7,$00,$f7,$36,$36,$36 ; $CE ╬ Box vertical double, horizontal double
  .db $18,$18,$ff,$00,$ff,$00,$00,$00 ; $CF ╧ Box up single, horizontal double

  .db $36,$36,$36,$ff,$00,$00,$00,$00 ; $D0 ╨ Box up double, horizontal single
  .db $00,$00,$ff,$00,$ff,$18,$18,$18 ; $D1 ╤ Box down single, horizontal double
  .db $00,$00,$00,$ff,$36,$36,$36,$36 ; $D2 ╥ Box down double, horizontal single
  .db $36,$36,$36,$3f,$00,$00,$00,$00 ; $D3 ╙ Box up double, right single
  .db $18,$18,$1f,$18,$1f,$00,$00,$00 ; $D4 ╘ Box up single, right double
  .db $00,$00,$1f,$18,$1f,$18,$18,$18 ; $D5 ╒ Box down single, right double
  .db $00,$00,$00,$3f,$36,$36,$36,$36 ; $D6 ╓ Box down double, right single
  .db $36,$36,$36,$ff,$36,$36,$36,$36 ; $D7 ╫ Box vertical double, horizontal single
  .db $18,$18,$ff,$18,$ff,$18,$18,$18 ; $D8 ╪ Box vertical single, horizontal double
  .db $18,$18,$18,$f8,$00,$00,$00,$00 ; $D9 ┘ Box up single, left single
  .db $00,$00,$00,$1f,$18,$18,$18,$18 ; $DA ┌ Box down single, right single
  .db $ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff ; $DB █ Full solid block
  .db $00,$00,$00,$00,$ff,$ff,$ff,$ff ; $DC ▄ Lower half block
  .db $f0,$f0,$f0,$f0,$f0,$f0,$f0,$f0 ; $DD ▌ Left half block
  .db $0f,$0f,$0f,$0f,$0f,$0f,$0f,$0f ; $DE ▐ Right half block
  .db $ff,$ff,$ff,$ff,$00,$00,$00,$00 ; $DF ▀ Upper half block

  ; =========================================================================
  ; $E0..$FF: CP437 Greek & Math Symbols
  ; =========================================================================
  .db $00,$00,$3b,$66,$66,$66,$3b,$00 ; $E0 α Alpha
  .db $3c,$66,$66,$7c,$66,$66,$7c,$60 ; $E1 β Beta
  .db $7e,$62,$60,$60,$60,$60,$60,$00 ; $E2 Γ Gamma
  .db $00,$00,$7e,$36,$36,$36,$36,$00 ; $E3 π Pi
  .db $7e,$62,$30,$18,$30,$62,$7e,$00 ; $E4 Σ Sigma uppercase
  .db $00,$00,$3e,$66,$66,$66,$3c,$00 ; $E5 σ Sigma lowercase
  .db $00,$00,$66,$66,$66,$66,$7c,$60 ; $E6 µ Mu
  .db $00,$00,$7e,$18,$18,$18,$18,$00 ; $E7 τ Tau
  .db $18,$3c,$5a,$5a,$5a,$3c,$18,$00 ; $E8 Φ Phi uppercase
  .db $3c,$66,$66,$7e,$66,$66,$3c,$00 ; $E9 Θ Theta
  .db $3c,$66,$66,$66,$3c,$24,$66,$00 ; $EA Ω Omega
  .db $1c,$30,$18,$3c,$66,$66,$3c,$00 ; $EB δ Delta lowercase
  .db $00,$00,$66,$99,$99,$66,$00,$00 ; $EC ∞ Infinity
  .db $0c,$3e,$5a,$5a,$5a,$3e,$18,$00 ; $ED φ Phi lowercase
  .db $00,$00,$1e,$30,$3c,$30,$1e,$00 ; $EE ε Epsilon
  .db $00,$00,$3c,$66,$66,$66,$66,$00 ; $EF ∩ Intersection

  .db $00,$7e,$00,$7e,$00,$7e,$00,$00 ; $F0 ≡ Identical / Hamburger menu
  .db $18,$18,$7e,$18,$18,$00,$7e,$00 ; $F1 ± Plus-minus
  .db $60,$30,$18,$30,$60,$00,$7e,$00 ; $F2 ≥ Greater-or-equal
  .db $0c,$18,$30,$18,$0c,$00,$7e,$00 ; $F3 ≤ Less-or-equal
  .db $0e,$1b,$18,$18,$18,$18,$18,$18 ; $F4 ⌠ Integral top
  .db $18,$18,$18,$18,$18,$18,$d8,$70 ; $F5 ⌡ Integral bottom
  .db $00,$18,$00,$7e,$00,$18,$00,$00 ; $F6 ÷ Division sign
  .db $00,$36,$6c,$00,$36,$6c,$00,$00 ; $F7 ≈ Almost equal
  .db $38,$6c,$6c,$38,$00,$00,$00,$00 ; $F8 ° Degree symbol
  .db $00,$00,$00,$18,$18,$00,$00,$00 ; $F9 ∙ Bullet operator
  .db $00,$00,$00,$00,$18,$00,$00,$00 ; $FA · Middle dot
  .db $0f,$0c,$0c,$0c,$6c,$3c,$1c,$00 ; $FB √ Square root
  .db $78,$4c,$4c,$4c,$00,$00,$00,$00 ; $FC ⁿ Superscript n
  .db $38,$0c,$18,$30,$3c,$00,$00,$00 ; $FD ² Superscript 2
  .db $00,$00,$3c,$3c,$3c,$3c,$00,$00 ; $FE ■ Centered square
  .db $00,$00,$00,$00,$00,$00,$00,$00 ; $FF Blank / NBSP
;
;

FONT_5_7:
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $00
  .db $20, $20, $20, $20, $20, $00, $20, $00
  .db $50, $50, $50, $00, $00, $00, $00, $00
  .db $50, $50, $f8, $50, $f8, $50, $50, $00
  .db $20, $78, $a0, $70, $28, $f0, $20, $00
  .db $c0, $c8, $10, $20, $40, $98, $18, $00
  .db $40, $a0, $a0, $40, $a8, $90, $68, $00
  .db $20, $20, $20, $00, $00, $00, $00, $00
  .db $20, $40, $80, $80, $80, $40, $20, $00
  .db $20, $10, $08, $08, $08, $10, $20, $00
  .db $20, $a8, $70, $20, $70, $a8, $20, $00
  .db $00, $20, $20, $f8, $20, $20, $00, $00
  .db $00, $00, $00, $00, $20, $20, $40, $00
  .db $00, $00, $00, $f8, $00, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $20, $00
  .db $00, $08, $10, $20, $40, $80, $00, $00
  .db $70, $88, $98, $a8, $c8, $88, $70, $00
  .db $20, $60, $20, $20, $20, $20, $70, $00
  .db $70, $88, $08, $30, $40, $80, $f8, $00
  .db $f8, $08, $10, $30, $08, $88, $70, $00
  .db $10, $30, $50, $90, $f8, $10, $10, $00
  .db $f8, $80, $f0, $08, $08, $88, $70, $00
  .db $38, $40, $80, $f0, $88, $88, $70, $00
  .db $f8, $08, $10, $20, $40, $40, $40, $00
  .db $70, $88, $88, $70, $88, $88, $70, $00
  .db $70, $88, $88, $78, $08, $10, $e0, $00
  .db $00, $00, $20, $00, $20, $00, $00, $00
  .db $00, $00, $20, $00, $20, $20, $40, $00
  .db $10, $20, $40, $80, $40, $20, $10, $00
  .db $00, $00, $f8, $00, $f8, $00, $00, $00
  .db $40, $20, $10, $08, $10, $20, $40, $00
  .db $70, $88, $10, $20, $20, $00, $20, $00
  .db $70, $88, $a8, $b8, $b0, $80, $78, $00
  .db $20, $50, $88, $88, $f8, $88, $88, $00
  .db $f0, $88, $88, $f0, $88, $88, $f0, $00
  .db $70, $88, $80, $80, $80, $88, $70, $00
  .db $f0, $88, $88, $88, $88, $88, $f0, $00
  .db $f8, $80, $80, $f0, $80, $80, $f8, $00
  .db $f8, $80, $80, $f0, $80, $80, $80, $00
  .db $78, $80, $80, $80, $98, $88, $78, $00
  .db $88, $88, $88, $f8, $88, $88, $88, $00
  .db $70, $20, $20, $20, $20, $20, $70, $00
  .db $08, $08, $08, $08, $08, $88, $70, $00
  .db $88, $90, $a0, $c0, $a0, $90, $88, $00
  .db $80, $80, $80, $80, $80, $80, $f8, $00
  .db $88, $d8, $a8, $a8, $88, $88, $88, $00
  .db $88, $88, $c8, $a8, $98, $88, $88, $00
  .db $70, $88, $88, $88, $88, $88, $70, $00
  .db $f0, $88, $88, $f0, $80, $80, $80, $00
  .db $70, $88, $88, $88, $a8, $90, $68, $00
  .db $f0, $88, $88, $f0, $a0, $90, $88, $00
  .db $70, $88, $80, $70, $08, $88, $70, $00
  .db $f8, $20, $20, $20, $20, $20, $20, $00
  .db $88, $88, $88, $88, $88, $88, $70, $00
  .db $88, $88, $88, $88, $88, $50, $20, $00
  .db $88, $88, $88, $a8, $a8, $d8, $88, $00
  .db $88, $88, $50, $20, $50, $88, $88, $00
  .db $88, $88, $50, $20, $20, $20, $20, $00
  .db $f8, $08, $10, $20, $40, $80, $f8, $00
  .db $f8, $c0, $c0, $c0, $c0, $c0, $f8, $00
  .db $00, $80, $40, $20, $10, $08, $00, $00
  .db $f8, $18, $18, $18, $18, $18, $f8, $00
  .db $00, $00, $20, $50, $88, $00, $00, $00
  .db $00, $00, $00, $00, $00, $00, $00, $fc
  .db $40, $20, $10, $00, $00, $00, $00, $00
  .db $00, $00, $70, $08, $78, $88, $78, $00
  .db $80, $80, $f0, $88, $88, $88, $f0, $00
  .db $00, $00, $78, $80, $80, $80, $78, $00
  .db $08, $08, $78, $88, $88, $88, $78, $00
  .db $00, $00, $70, $88, $f8, $80, $78, $00
  .db $30, $48, $40, $f0, $40, $40, $40, $00
  .db $00, $00, $70, $88, $88, $78, $08, $70
  .db $80, $80, $f0, $88, $88, $88, $88, $00
  .db $20, $00, $60, $20, $20, $20, $70, $00
  .db $10, $00, $30, $10, $10, $10, $90, $60
  .db $80, $80, $88, $90, $e0, $90, $88, $00
  .db $60, $20, $20, $20, $20, $20, $70, $00
  .db $00, $00, $d8, $a8, $a8, $a8, $88, $00
  .db $00, $00, $f0, $88, $88, $88, $88, $00
  .db $00, $00, $70, $88, $88, $88, $70, $00
  .db $00, $00, $f0, $88, $88, $f0, $80, $80
  .db $00, $00, $78, $88, $88, $78, $08, $08
  .db $00, $00, $b8, $c0, $80, $80, $80, $00
  .db $00, $00, $78, $80, $70, $08, $f0, $00
  .db $40, $40, $f0, $40, $40, $48, $30, $00
  .db $00, $00, $88, $88, $88, $98, $68, $00
  .db $00, $00, $88, $88, $88, $50, $20, $00
  .db $00, $00, $88, $88, $a8, $a8, $d8, $00
  .db $00, $00, $88, $50, $20, $50, $88, $00
  .db $00, $00, $88, $88, $88, $78, $08, $70
  .db $00, $00, $f8, $10, $20, $40, $f8, $00
  .db $38, $60, $60, $c0, $60, $60, $38, $00
  .db $20, $20, $20, $20, $20, $20, $20, $20
  .db $e0, $30, $30, $18, $30, $30, $e0, $00
  .db $68, $b0, $00, $00, $00, $00, $00, $00
  .db $00, $a8, $50, $a8, $50, $a8, $00, $00

;
;

SIGN    = $D3
X2      = $D4
M2      = $D5
X1      = $D8
M1      = $D9
E       = $DC
OVLOC   = $3F5

;********************************

ADD     CLC             ;CLEAR CARRY
        LDX  #$2        ;INDEX FOR 3 BYTE ADD.
ADD1    LDA  M1,X
        ADC  M2,X       ;ADD A BYTE OF MANT2 TO MANT1
        STA  M1,X
        DEX             ;INDEX TO NEXT MORE SIGNIFICANT BYTE
        BPL  ADD1       ;LOOP UNTIL DONE
        RTS             ;RETURN
MD1     ASL  SIGN       ;CLEAR LSB OF SIGN
        JSR  ABSWAP     ;ABS VAL OF M1, THEN SWAP WITH M2
ABSWAP  BIT  M1         ;MANT1 NEGATIVE?
        BPL  ABSWAP1    ;NO, SWAP WITH MANT2 AND RETURN
        JSR  FCOMPL     ;YES, COMPLEMENT IT
        INC  SIGN       ;INCR SIGN, COMPLEMENTING LSB
ABSWAP1 SEC             ;SET CARRY FOR RETURN TO MUL/DIV
SWAP    LDX  #$4        ;INDEX FOR 4 BYTE SWAP
SWAP1   STY  E-1,X
        LDA  X1-1,X     ;SWAP A BYTE OF EXP/MANT1 WITH
        LDY  X2-1,X     ;EXP/MANT2 AND LEAVE A COPY OF
        STY  X1-1,X     ;MANT1 IN B (3 BYTES). E+3 USED
        STA  X2-1,X
        DEX             ;ADVANCE INDEX TO NEXT BYTE
        BNE  SWAP1      ;LOOP UNTIL DONE
        RTS             ;RETURN
FLOAT   LDA  #$8E       ;INIT EXP1 TO 14,
        STA  X1         ;THEN NORMALIZE TO FLOAT
NORM1   LDA  M1         ;HIGH ORDER MANT1 BYTE
        CMP  #$C0       ;UPPER TWO BITS UNEQUAL?
        BMI  RTS1       ;YES, RETURN WITH MANT1 NORMALIZED
        DEC  X1         ;DECREMENT EXP1
        ASL  M1+2
        ROL  M1+1       ;SHIFT MANT1 (3 BYTES) LEFT
        ROL  M1
NORM    LDA  X1         ;EXP1 ZERO?
        BNE  NORM1      ;NO, CONTINUE NORMALIZING
RTS1    RTS             ;RETURN
FSUB    JSR  FCOMPL     ;CMPL MANT1, CLEARS CARRY UNLESS 0
SWPALGN JSR  ALGNSWP    ;RIGHT SHIFT MANT1 OR SWAP WITH
FADD    LDA  X2
        CMP  X1         ;COMPARE EXP1 WITH EXP2
        BNE  SWPALGN    ;IF #, SWAP ADDENDS OR ALIGN MANTS
        JSR  ADD        ;ADD ALIGNED MANTISSAS
ADDEND  BVC  NORM       ;NO OVERFLOW, NORMALIZE RESULT
        BVS  RTLOG      ;OV: SHIFT M1 RIGHT, CARRY INTO SIGN
ALGNSWP BCC  SWAP       ;SWAP IF CARRY CLEAR,
;* ELSE SHIFT RIGHT ARITH.
RTAR    LDA  M1         ;SIGN OF MANT1 INTO CARRY FOR
        ASL             ;RIGHT ARITH. SHIFT
RTLOG   INC  X1         ;INCR X1 TO ADJUST FOR RIGHT SHIFT
        BEQ  OVFL       ;EXP1 OUT OF RANGE
RTLOG1  LDX  #$FA       ;INDEX FOR 6 BYTE RIGHT SHIFT
ROR1    ROR  E+3,X
        INX             ;NEXT BYTE OF SHIFT
        BNE  ROR1       ;LOOP UNTIL DONE
        RTS             ;RETURN
FMUL    JSR  MD1        ;ABS VAL OF MANT1, MANT2
        ADC  X1         ;ADD EXP1 TO EXP2 FOR PRODUCT EXP
        JSR  MD2        ;CHECK PROD EXP AND PREPARE FOR MUL
        CLC             ;CLEAR CARRY FOR FIRST BIT
MUL1    JSR  RTLOG1     ;M1 AND E RIGHT (PROD AND MPLIER)
        BCC  MUL2       ;IF CARRY CLEAR, SKIP PARTIAL PROD
        JSR  ADD        ;ADD MULTIPLICAND TO PRODUCT
MUL2    DEY             ;NEXT MUL ITERATION
        BPL  MUL1       ;LOOP UNTIL DONE
MDEND   LSR  SIGN       ;TEST SIGN LSB
NORMX   BCC  NORM       ;IF EVEN, NORMALIZE PROD, ELSE COMP
FCOMPL  SEC             ;SET CARRY FOR SUBTRACT
        LDX  #$3        ;INDEX FOR 3 BYTE SUBTRACT
COMPL1  LDA  #$0        ;CLEAR A
        SBC  X1,X       ;SUBTRACT BYTE OF EXP1
        STA  X1,X       ;RESTORE IT
        DEX             ;NEXT MORE SIGNIFICANT BYTE
        BNE  COMPL1     ;LOOP UNTIL DONE
        BEQ  ADDEND     ;NORMALIZE (OR SHIFT RT IF OVFL)
FDIV    JSR  MD1        ;TAKE ABS VAL OF MANT1, MANT2
        SBC  X1         ;SUBTRACT EXP1 FROM EXP2
        JSR  MD2        ;SAVE AS QUOTIENT EXP
DIV1    SEC             ;SET CARRY FOR SUBTRACT
        LDX  #$2        ;INDEX FOR 3 BYTE SUBTRACTION
DIV2    LDA  M2,X
        SBC  E,X        ;SUBTRACT A BYTE OF E FROM MANT2
        PHA             ;SAVE ON STACK
        DEX             ;NEXT MORE SIGNIFICQNT BYTE
        BPL  DIV2       ;LOOP UNTIL DONE
        LDX  #$FD       ;INDEX FOR 3 BYTE CONDITIONAL MOVE
DIV3    PLA             ;PULL BYTE OF DIFFERENCE OFF STACK
        BCC  DIV4       ;IF M2<E THEN DON'T RESTORE M2
        STA  M2+3,X
DIV4    INX             ;NEXT LESS SIGNIFICANT BYTE
        BNE  DIV3       ;LOOP UNTIL DONE
        ROL  M1+2
        ROL  M1+1       ;ROLL QUOTIENT LEFT, CARRY INTO LSB
        ROL  M1
        ASL  M2+2
        ROL  M2+1       ;SHIFT DIVIDEND LEFT
        ROL  M2
        BCS  OVFL       ;OVFL IS DUE TO UNNORMED DIVISOR
        DEY             ;NEXT DIVIDE ITERATION
        BNE  DIV1       ;LOOP UNTIL DONE 23 ITERATIONS
        BEQ  MDEND      ;NORM QUOTIENT AND CORRECT SIGN
MD2     STX  M1+2
        STX  M1+1       ;CLEAR MANT1 (3 BYTES) FOR MULXDIV
        STX  M1
        BCS  OVCHK      ;IF CALC. SET CARRY, CHECK FOR OVFL
        BMI  MD3        ;IF NEG THEN NO UNDERFLOW
        PLA             ;POP ONE RETURN LEVEL
        PLA
        BCC  NORMX      ;CLEAR X1 AND RETURN
MD3     EOR  #$80       ;COMPLEMENT SIGN BIT OF EXPONENT
        STA  X1         ;STORE IT
        LDY  #$17       ;COUNT 24 MUL/23 DIV ITERATIONS
        RTS             ;RETURN
OVCHK   BPL  MD3        ;IF POSITIVE EXP THEN NO OVFL
OVFL    JMP  OVLOC
FIX1    JSR  RTAR
FIX     LDA  X1
        BPL  UNDFL
        CMP  #$8E
        BNE  FIX1
        BIT  M1
        BPL  FIXRTS
        LDA  M1+2
        BEQ  FIXRTS
        INC  M1+1
        BNE  FIXRTS
        INC  M1
FIXRTS  RTS
UNDFL   LDA  #$0
        STA  M1
        STA  M1+1
        RTS

;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  draw a sierpinski using random walk
;  this only operates in 160x200 2bpp mode because it does clever
;  things. actually it works fine in 320x200 but it treats every pixel
;  as 2 bits. and white. which makes it look identical in either mode.
DRAW_SIERPINSKI:
  jsr CLEAR_SCREEN
  pha
DS1:          ; get random number 0-159, stop in PX, PX+1
  jsr RAND16
  cmp #160
  bcs DS1
  sta PX
  stz PX+1
DS2:          ; get random number 0-199, stop in PY
  jsr RAND16
  cmp #200
  bcs DS2
  sta PY

  stz ITER    ; initialize the iteration counter to 0
  stz ITER+1

DS3:
;  lda ITER+1
;  bne DS4
;  lda ITER
;  cmp #10
;  bcc DS4

  lda PX
  sta PLOT_X
  lda PX+1
  sta PLOT_X+1
  lda PY
  sta PLOT_Y
  lda ITER
  jsr PLOT2BPP
DS4:
  jsr RAND16
  jsr RAND16
  cmp #00
  bne DS4_1 
; option 0- move 1/2 way to 0,199
;  lsr PX+1  ; px+0/2 == px/2
;  ror PX
  lsr PX
;  stz PY+1
  lda PY
  clc
  adc #199     ; could probably save some time or code here by checking carry
  sta PY       ; and then doing something clever knowing that it will only ever
;  bcc DS4_1_1  ; be the lowest bit of the high order byte that will be set
;  inc PY+1     ; maybe not though because LSR pollutes the carry bit and the
;DS4_1_1:       ; result of the addition would be needed after shifting the low byte right.
;  lsr PY+1     ; so just do it straight. ETA: it was pointed out that carry is just
  ror PY        ; what the low bit would be in my routine here. so just ror it in.
  bra DS5
DS4_1:
  cmp #01
  bne DS4_2
; option 1- move 1/2 way to 79,0
  clc
  lda PX
  adc #79
  sta PX
;  lda PX+1
;  adc #0
;  sta PX+1
;  lsr PX+1
  ror PX
  lsr PY
  bra DS5

DS4_2:
; option 2- move 1/2 way to 159,199
  cmp #02
  bne DS4
  clc
  lda PX
  adc #159
  sta PX
;  bcc DS4_2_1
;  inc PX+1
;DS4_2_1:
;  lsr PX+1
  ror PX
  lda PY
  clc
  adc #199
  sta PY
;  bcc DS4_2_2
;  inc PY+1
;DS4_2_2:
;  lsr PY+1
  ror PY
DS5:
  inc ITER
  bne DS6
  inc ITER+1
DS6:
  lda ITER+1
  cmp #>5000
  bne DS7
  lda ITER
  cmp #<5000
  beq DS8
DS7:
  jmp DS3
DS8:
  pla
  rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  draw a bouncing dots
;
BOUNCING_DOTS:
  rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  draw a bouncing lines
;
BOUNCING_LINES:
  rts
;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  test appleii characters
;
TEST_APPLEII:
  jsr CLEAR_SCREEN
  lda #4
  sta VPOS
  stz HPOS
  ldx #0
TEST_APPLEII_LOOP:
  lda APPLE_II_WORDS, x
  beq DONE_APPLEII_LOOP
  jsr DRAW_APPLEII
  inx
  inc HPOS
  bra TEST_APPLEII_LOOP
DONE_APPLEII_LOOP:
  rts
APPLE_II_WORDS:
  .db "APPLE ][ 0123456789 abcdefghi" , 0x0

;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; draw a 5x7 character
; code in A, draw at HPOS, VPOS
DRAW_APPLEII:
  phx
  phy
  pha
  lda HPOS  ;; byte is HOPS / 4 * 3  == (HPOS/2) + (HPOS/4)
  lsr 
  and #$FE
  sta SCRATCH
  lsr 
  clc
  adc SCRATCH
  sta SCRATCH
  lda VPOS
  ina
  asl
  asl
  asl
  ldx BYTES_PER_ROW        ;  double the scanline line index when in 80 byte
  cpx #80                  ;  per line mode, only works for line doubled
  bne FORTY_BYTES_PER_LINE_x ;  which is the only way to get 80 columns on the BE board
  asl                      ;
  dea
FORTY_BYTES_PER_LINE_x:
  tax
  dex
  clc
  lda LOW_BYTE, x
  adc SCRATCH
  sta PLOT_ADDR
  lda HIGH_BYTE, x
  adc #0
  sta PLOT_ADDR+1

  ; CHAR_ADDR = FONT + (char * 8)
  stz CHAR_ADDR+1
  pla
  asl
  rol CHAR_ADDR+1
  asl
  rol CHAR_ADDR+1
  asl
  rol CHAR_ADDR+1

  clc
  adc #<FONT_5_7
  sta CHAR_ADDR
  lda #>FONT_5_7
  adc CHAR_ADDR+1
  sta CHAR_ADDR+1

  lda HPOS
  and #$03
  tax
  ldy #7
DRAW_5_7_LOOP:
  cpx #0
  bne DRAW_5_7_NOT_0
  lda (PLOT_ADDR)  ; phase 0
  and #$03
  ora (CHAR_ADDR), y
  sta (PLOT_ADDR)
  bra DRAW_5_7_NEXT_ROW
DRAW_5_7_NOT_0
  cpx #1
  bne DRAW_5_7_NOT_1
  stz SCRATCH      ; phase 1
  lda (CHAR_ADDR), y
  asl
  rol SCRATCH
  asl
  rol SCRATCH
  sta SCRATCH+1
  lda (PLOT_ADDR)
  and #$FC
  ora SCRATCH
  sta (PLOT_ADDR)
  phy
  ldy #1
  lda (PLOT_ADDR),y
  and #$0F
  ora SCRATCH+1
  sta (PLOT_ADDR),y
  ply
  bra DRAW_5_7_NEXT_ROW
DRAW_5_7_NOT_1:
  cpx #2
  bne DRAW_5_7_NOT_2
  stz SCRATCH+1    ; phase 2
  lda (CHAR_ADDR), y
  asl
  rol SCRATCH+1
  asl
  rol SCRATCH+1
  asl
  rol SCRATCH+1
  asl
  rol SCRATCH+1
  sta SCRATCH
  phy
  ldy #1
  lda (PLOT_ADDR),y
  and #$F0
  ora SCRATCH+1
  sta (PLOT_ADDR),y
  iny
  lda (PLOT_ADDR),y
  and #$3F
  ora SCRATCH
  sta (PLOT_ADDR),y
  ply
  bra DRAW_5_7_NEXT_ROW
DRAW_5_7_NOT_2:
  lda (CHAR_ADDR), y  ; phase 3
  lsr
  lsr
  sta SCRATCH
  phy
  ldy #2
  lda (PLOT_ADDR),y
  and #$C0
  ora SCRATCH
  sta (PLOT_ADDR),y
  ply

DRAW_5_7_NEXT_ROW:
  sec
  lda PLOT_ADDR
  sbc BYTES_PER_ROW
  sta PLOT_ADDR
  bcs DRAW_5_7_SUB0
  dec PLOT_ADDR+1
DRAW_5_7_SUB0:
  dey
  bmi DRAW_5_7_DONE
  jmp DRAW_5_7_LOOP
DRAW_5_7_DONE:
  ply
  plx
  rts


; draw a character at HPOS, VPOS
; character in A
; only works in 1bpp and 40 bytes per line
; Draw character in A at (HPOS, VPOS) with CR/LF & scroll support
DRAW_CHARACTER:
  pha
  cmp #$08          ; Backspace?
  bne CHK_CR
  lda HPOS
  beq bs_done       ; already at column 0 -> do nothing
  dea               ; move cursor left 1 column
  sta HPOS
bs_done:
  pla
  rts
CHK_CR:
  pla
  cmp #$0d          ; Carriage Return?
  bne CHK_LF
  stz HPOS
  jmp ADVANCE_LINE
  rts

CHK_LF:
  cmp #$0a          ; Line Feed?
  bne DRAW_GLYPH
  jmp ADVANCE_LINE

DRAW_GLYPH:
  phx
  phy
  pha

  ; Base address of bottom scanline (VPOS*8 + 7) + HPOS
  lda VPOS
  ina
  asl
  asl
  asl
  ldx BYTES_PER_ROW        ;  double the scanline line index when in 80 byte
  cpx #80                  ;  per line mode, only works for line doubled
  bne FORTY_BYTES_PER_LINE ;  which is the only way to get 80 columns on the BE board
  asl                      ;
  dea
FORTY_BYTES_PER_LINE:
  tax
  dex
  clc
  lda LOW_BYTE, x
  adc HPOS
  sta PLOT_ADDR
  lda HIGH_BYTE, x
  adc #0
  sta PLOT_ADDR+1

  ; CHAR_ADDR = FONT + (char * 8)
  stz CHAR_ADDR+1
  pla
  asl
  rol CHAR_ADDR+1
  asl
  rol CHAR_ADDR+1
  asl
  rol CHAR_ADDR+1
  clc
  adc #<FONT
  sta CHAR_ADDR
  lda #>FONT
  adc CHAR_ADDR+1
  sta CHAR_ADDR+1

  ldy #7
DRAW_CHARACTER_LOOP:
  lda (CHAR_ADDR), y
  sta (PLOT_ADDR)
  sec
  lda PLOT_ADDR
  sbc BYTES_PER_ROW
  sta PLOT_ADDR
  bcs DRAW_CHARACTER_SUB0
  dec PLOT_ADDR+1
DRAW_CHARACTER_SUB0:
  dey
  bpl DRAW_CHARACTER_LOOP

  ply
  plx

  ; Advance cursor horizontally
  lda HPOS
  ina
  cmp NUM_COLUMNS
  bne SAVE_HPOS
  stz HPOS
ADVANCE_LINE:
  lda VPOS
  ina
  cmp NUM_ROWS           ; Past bottom row (0..24)?
  bne SAVE_VPOS
  jsr SCROLL_UP     ; Scroll up 1 text row and keep VPOS = 24
  rts
SAVE_VPOS:
  sta VPOS
  rts
SAVE_HPOS:
  sta HPOS
  rts

; --- Initialize VIA Port B + CB1 for Pi Pico USB Keyboard ---
KBD_INIT:
  LDA #$7F
  STA VIA_IER         ; disable all VIA IRQs so CLI in Wozmon never fires on CB1!
  LDA #$00
  STA VIA_DDRB        ; PB0..PB7 = inputs (from Pico GP0..GP7)
  LDA VIA_PCR
  AND #$0F            ; clear CB1/CB2 control bits (bits 4..7)
  ORA #$10            ; CB1 active on positive (rising) edge, CB2 normal input
  STA VIA_PCR
  LDA #$10
  STA VIA_IFR         ; clear any pending CB1 flag
  RTS

; --- Blocking Key Read: waits for CB1 rising edge, returns ASCII in A ---
KBD_GETCH:
  jsr DRAW_CURSOR
  LDA VIA_IFR
  AND #$10            ; check bit 4 (CB1 rising-edge flag)
  BEQ KBD_GETCH       ; wait until key arrives
  jsr CURSOR_OFF
  LDA #$10
  STA VIA_IFR         ; explicitly clear CB1 flag in IFR!
  LDA VIA_PORTB       ; read ASCII byte from PB0..PB7
  RTS


; --- Non-Blocking Poll: Carry = 1 + ASCII in A if pressed, Carry = 0 if not ---
KBD_POLL:
  LDA VIA_IFR
  AND #$10            ; check bit 4 (CB1 flag)
  BEQ KBD_POLL_nokey
  LDA VIA_PORTB       ; reading PORTB clears CB1 flag
  SEC
  RTS
KBD_POLL_nokey:
  CLC
  RTS

DRAW_CURSOR:
  phx
  phy
  pha

  inc CURSOR_TICK
  bne CURSOR_NOT_TICKED
  inc CURSOR_TICK+1
  bne CURSOR_NOT_TICKED
  lda #$80
  sta CURSOR_TICK+1

DRAW_CURSOR_2:
  ; Base address of bottom scanline (VPOS*8 + 7) + HPOS
  lda VPOS
  ina
  asl
  asl
  asl
  ldx BYTES_PER_ROW
  cpx #80
  bne DC_IS_FORTY
  asl
  dea
DC_IS_FORTY:
  tax
  dex
  clc
  lda LOW_BYTE, x
  adc HPOS
  sta PLOT_ADDR
  lda HIGH_BYTE, x
  adc #0
  sta PLOT_ADDR+1

  ldy #7
DRAW_CURSOR_LOOP:
  lda (PLOT_ADDR)
  EOR #$FF
  sta (PLOT_ADDR)
  sec
  lda PLOT_ADDR
  sbc BYTES_PER_ROW
  sta PLOT_ADDR
  bcs DRAW_CURSOR_SUB0
  dec PLOT_ADDR+1
DRAW_CURSOR_SUB0:
  dey
  bpl DRAW_CURSOR_LOOP

  lda CURSOR_ON_OR_OFF
  eor #$01
  sta CURSOR_ON_OR_OFF

CURSOR_NOT_TICKED:
  pla
  ply
  plx
  rts

CURSOR_OFF:
  phx
  phy
  pha
  lda CURSOR_ON_OR_OFF
  beq CURSOR_NOT_TICKED
  bra DRAW_CURSOR_2


; Reuses CHAR_ADDR ($84,$85) as SRC and PLOT_ADDR ($93,$94) as DST
SCROLL_UP:
  phx
  phy
  pha

  lda #<$2140       ; Source = Row 1 ($2000 + 8*40 = $2140)
  sta CHAR_ADDR
  lda #>$2140
  sta CHAR_ADDR+1

  lda #<$2000       ; Dest = Row 0 ($2000)
  sta PLOT_ADDR
  lda #>$2000
  sta PLOT_ADDR+1

  ldx #30           ; 30 * 256 = 7,680 bytes (rows 1..24 -> 0..23)
  ldy #0
SCROLL_COPY_LOOP:
  lda (CHAR_ADDR), y
  sta (PLOT_ADDR), y
  iny
  bne SCROLL_COPY_LOOP
  inc CHAR_ADDR+1
  inc PLOT_ADDR+1
  dex
  bne SCROLL_COPY_LOOP

  ; Clear bottom text row (Row 24: $3E00..$3F3F = 320 bytes)
  ; Note: PLOT_ADDR is already at $3E00 after 30 page increments!
  lda #$00
  ldy #0
SCROLL_CLR_PAGE:
  sta (PLOT_ADDR), y
  iny
  bne SCROLL_CLR_PAGE
  inc PLOT_ADDR+1   ; now $3F00

  ldy #63           ; clear $3F00..$3F3F
SCROLL_CLR_TAIL:
  sta (PLOT_ADDR), y
  dey
  bpl SCROLL_CLR_TAIL

  pla
  ply
  plx
  rts

INIT_MODE:
  lda #40
  sta NUM_COLUMNS
  sta BYTES_PER_ROW
  lda #25
  sta NUM_ROWS
  stz CURSOR_ON_OR_OFF  ; do this here just because it's convenient.
  rts

CLEAR_SCREEN:
  phx
  phy
  pha

  lda #<$2000
  sta PLOT_ADDR
  lda #>$2000
  sta PLOT_ADDR+1

  lda #$00          ; fill value ($00 = black, $FF = white)
  ldx #31           ; 31 full 256-byte pages ($2000..$3EFF)
  ldy #0
CLR_PAGE_LOOP:
  sta (PLOT_ADDR), y
  iny
  bne CLR_PAGE_LOOP
  inc PLOT_ADDR+1
  dex
  bne CLR_PAGE_LOOP

  ; Clear remaining 64 bytes ($3F00..$3F3F)
  ldy #63
CLR_TAIL_LOOP:
  sta (PLOT_ADDR), y
  dey
  bpl CLR_TAIL_LOOP

  stz HPOS
  stz VPOS

  pla
  ply
  plx
  rts

;   .org $FA00

SAY_HELLO:
  jsr serial_hello
  rts

message:
  .asciiz "Entering monitor."
ok:
  .asciiz "ok"
woz_line:
  .asciiz "reading line."

;; write a string to the serial
;; maximum of 255 characters
serial_hello:
  ldx #$0
serialprinting:
  lda message,x
  beq done_serial
  jsr ECHO
  inx
  bne serialprinting
done_serial:
  rts

   .org $FB00

INSDS1:
            ldx     PCL             ;print PCL,H
            ldy     PCH
            jsr     PRYX2
            jsr     PRBLNK          ;followed by a blank
INSDS2: 
            lda     (PCL,x)         ;get op code
            tay
            lsr                     ;even/odd test
            bcc     IEVEN
            ror                     ;bit 1 test
            bcs     ERR             ;XXXXXX11 invalid op
            and     #$87            ;mask bits
IEVEN:
            lsr                     ;LSB into carry for L/R test
            tax
            lda     FMT1,x          ;get format index byte
            jsr     SCRN2           ;R/L H-byte on carry
            bne     GETFMT
ERR:
            ldy     #$44            ;substitute $44 for invalid ops
            lda     #$00            ;set print format index to 0
GETFMT:
            tax
            lda     FMT2,x          ;index into print format table
            sta     FORMAT          ;save for adr field formatting
            and     #$03            ;mask for 2-bit length (P=1 byte, 1=2 byte, 2=3 byte)
            sta     LENGTH
            jsr     NEWOPS
            beq     GOTONE
            and     #$8f            ;mask for 1XXX1010 test
            tax                     ; save it
            tya                     ;opcode to A again
            ldy     #$03
            cpx     #$8a
            beq     MNNDX3
MNNDX1:
            lsr      
            bcc     MNNDX3          ;form index into mnemonic table
            lsr      
MNNDX2:
            lsr                     ;1) 1XXX1010=>00101XXX
            ora     #$20            ;2) XXXYYY01=>00111XXX
            dey                     ;3) XXXYYY10=>00110XXX
            bne     MNNDX2          ;4) XXXYY100=>00100XXX
            iny                     ;5) XXXXX000=>000XXXXX
MNNDX3:
            dey
            bne     MNNDX1
GOTONE:
            rts

            .db     $ff,$ff,$ff

INSTDSP:
            jsr     INSDS1          ;gen fmt, len bytes
            pha                     ;save mnemonic table index
PRNTOP:
            lda     (PCL),y
            jsr     PRBYTEX
            ldx     #$01            ;print 2 blanks
PRNTBL:
            jsr     PRBL2
            cpy     LENGTH          ;print inst (1-3 bytes)
            iny                     ;in a 12 chr field
            bcc     PRNTOP
            ldx     #$03            ;char count for mnemonic print
            cpy     #$04
            bcc     PRNTBL
            pla                     ;recover mnemonic index
            tay
            lda     MNEML,y
            sta     LMNEM           ;fech 3-char mnemonic
            lda     MNEMR,y         ;  (packed in 2-bytes)
            sta     RMNEM
PRMN1:
            lda     #$00
            ldy     #$05
PRMN2:
            asl     RMNEM           ;shift 5 bits of
            rol     LMNEM           ;  character into A
            rol                     ;    (clear carry)
            dey
            bne     PRMN2
            adc     #$3f            ;add "?" offset
            jsr     COUTX            ;output a char of mnem
            dex
            bne     PRMN1
            jsr     PRBLNK          ;output 3 blanks
            ldy     LENGTH
            ldx     #$06            ;cnt for 6 format bits
PRADR1:
            cpx     #$03
            beq     PRADR5          ;if X=3 then addr.
PRADR2:
            asl     FORMAT
            bcc     PRADR3
            lda     CHAR1-1,x
            jsr     COUTX
            lda     CHAR2-1,x
            beq     PRADR3
            jsr     COUTX
PRADR3:
            dex
            bne     PRADR1
            rts

PRADR4:
            dey
            bmi     PRADR2
            jsr     PRBYTEX
PRADR5:
            lda     FORMAT
            cmp     #$e8            ;handle rel adr mode
            lda     (PCL),y         ;special (print target,
            bcc     PRADR4          ;  not offset)
RELADR:
            jsr     PCADJ3
            tax                     ;PCL,PCH+OFFSET+1 to A,Y
            inx
            bne     PRNTYX          ;+1 to Y,X
            iny
PRNTYX:
            tya
PRNTAX:
            jsr     PRBYTEX          ;output target adr
PRNTX:
            txa                     ;  of branch and return
            jmp     PRBYTEX

PRBLNK:
            ldx     #$03            ;blank count
PRBL2:
            lda     #$20            ;load a space
PRBL3:
            jsr     COUTX            ;output a blank
            dex
            bne     PRBL2           ;loop until count=0
            rts

PCADJ:
            sec                     ;0=1-byte,1=2-byte,
PCADJ2:
            lda     LASTIN          ;  2=3-byte
PCADJ3:
            ldy     PCH
            tax                     ;test displacement sign
            bpl     PCADJ4          ;  (for rel branch)
            dey                     ;extend neg by decr PCH
PCADJ4:
            adc     PCL
            bcc     RTS2            ;PCL+LENGTH(or DISPL)+1 to A
            iny                     ;  carry into Y (PCH)
RTS2:
            rts

; FMT1 bytes:  XXXXXXY0 instrs
; if Y=0       then left half byte
; if Y=1       then right half byte
;                   (x=index)
FMT1:
                .db     $0f
                .db     $22
                .db     $ff
                .db     $33
                .db     $cb
                .db     $62
                .db     $ff
                .db     $73
                .db     $03
                .db     $22
                .db     $ff
                .db     $33
                .db     $cb
                .db     $66
                .db     $ff
                .db     $77
                .db     $0f
                .db     $20
                .db     $ff
                .db     $33
                .db     $cb
                .db     $60
                .db     $ff
                .db     $70
                .db     $0f
                .db     $22
                .db     $ff
                .db     $39
                .db     $cb
                .db     $66
                .db     $ff
                .db     $7d
                .db     $0b
                .db     $22
                .db     $ff
                .db     $33
                .db     $cb
                .db     $a6
                .db     $ff
                .db     $73
                .db     $11
                .db     $22
                .db     $ff
                .db     $33
                .db     $cb
                .db     $a6
                .db     $ff
                .db     $87
                .db     $01
                .db     $22
                .db     $ff
                .db     $33
                .db     $cb
                .db     $60
                .db     $ff
                .db     $70
                .db     $01
                .db     $22
                .db     $ff
                .db     $33
                .db     $cb
                .db     $60
                .db     $ff
                .db     $70
                .db     $24
                .db     $31
                .db     $65
                .db     $78
; ZZXXXY01 instr's
FMT2:
                .db     $00               ;ERR
                .db     $21               ;IMM
                .db     $81               ;Z-PAGE
                .db     $82               ;ABS
                .db     $59               ;(ZPAG,X)
                .db     $4d               ;(ZPAG),Y
                .db     $91               ;ZPAG,X
                .db     $92               ;ABS,X
                .db     $86               ;ABS,Y
                .db     $4a               ;(ABS)
                .db     $85               ;ZPAG,Y
                .db     $9d               ;RELATIVE
                .db     $49               ;(ZPAG)    (new)
                .db     $5a               ;(ABS,X)   (new)
CHAR2:
            .db     "Y"
            .db     $00
            .db     "X"
            .db     "$"
            .db     "$"
            .db     $00
CHAR1:
            .db     ".),#($"
; MNEML is of form:
; (A) XXXXX000
; (B) XXXYY100
; (C) 1XXX1010
; (D) XXXYYY10
; (E) XXXYYY01
;     (X=index)
MNEML:
                .db     $1c
                .db     $8a
                .db     $1c
                .db     $23
                .db     $5d
                .db     $8b
                .db     $1b
                .db     $a1
                .db     $9d
                .db     $8a
                .db     $1d
                .db     $23
                .db     $9d
                .db     $8b
                .db     $1d
                .db     $a1
                .db     $1c               ;BRA
                .db     $29
                .db     $19
                .db     $ae
                .db     $69
                .db     $a8
                .db     $19
                .db     $23
                .db     $24
                .db     $53
                .db     $1b
                .db     $23
                .db     $24
                .db     $53
                .db     $19
                .db     $a1               ; (A) FORMAT ABOVE
                .db     $ad               ; TSB
                .db     $1a
                .db     $5b
                .db     $5b
                .db     $a5
                .db     $69
                .db     $24
                .db     $24               ; (B) FORMAT
                .db     $ae
                .db     $ae
                .db     $a8
                .db     $ad
                .db     $29
                .db     $8a
                .db     $7c
                .db     $8b               ; (C) FORMAT
                .db     $15
                .db     $9c
                .db     $6d
                .db     $9c
                .db     $a5
                .db     $69
                .db     $29
                .db     $53               ; (D) FORMAT
                .db     $84
                .db     $13
                .db     $34
                .db     $11
                .db     $a5
                .db     $69
                .db     $23               ; (E) FORMAT
                .db     $a0
;
                .db     $8a, $8b, $a5, $ac, $00

MNEMR:
                .db     $d8
                .db     $62
                .db     $5a
                .db     $48
                .db     $26
                .db     $62
                .db     $94
                .db     $88
                .db     $54
                .db     $44
                .db     $c8
                .db     $54
                .db     $68
                .db     $44
                .db     $e8
                .db     $94
                .db     $c4
                .db     $b4
                .db     $08
                .db     $84
                .db     $74
                .db     $b4
                .db     $28
                .db     $6e
                .db     $74
                .db     $f4
                .db     $cc
                .db     $4a
                .db     $72
                .db     $f2
                .db     $a4
                .db     $8a
                .db     $06
                .db     $aa
                .db     $a2
                .db     $a2
                .db     $74
                .db     $74
                .db     $74
                .db     $72
                .db     $44
                .db     $68
                .db     $b2
                .db     $32
                .db     $b2
                .db     $72
                .db     $22
                .db     $72
                .db     $1a
                .db     $1a
                .db     $26
                .db     $26
                .db     $72
                .db     $72
                .db     $88
                .db     $c8
                .db     $c4
                .db     $ca
                .db     $26
                .db     $48
                .db     $44
                .db     $44
                .db     $a2
                .db     $c8
;
                .db  $74, $74, $76, $c6, $00

SCRN2:
  bcc RTMSKZ
  lsr
  lsr
  lsr
  lsr
RTMSKZ:
  and #$0f
  rts

PRBYTEX:
  php
  pha
  pha
  lsr
  lsr
  lsr
  lsr
  jsr PRNIBBLE
  pla
  and #$0f
  jsr PRNIBBLE
  pla
  plp
  rts

PRNIBBLE:
  clc
  adc #$30
  cmp #$3A
  bmi PRNIBBLE2
  adc #6
PRNIBBLE2:
  jmp print_char


PRYX2:
  jsr CROUT
  jsr PRNTYX
  ldy #$00
  lda #$2d    ; print '-'
  jmp COUTX

NEWOPS:
         tya                       ;get the opcode
         ldx     #22               ;[NUMOPS] check through new opcodes
NEWOP1:
         cmp     OPTBL,x           ;does it match?
         beq     GETINDX           ;=>yes, get new index
         dex
         bpl     NEWOP1            ;else check next one
         rts                       ;not found, exit with BNE
         .db     $ff               ;[BRK $00]
GETINDX:
         lda INDX,x
         ldy #$00
CRRTS:
         rts

                   ; 
                   ; OPTBL is a table containing the new opcodes that
                   ; wouldn't fit into the existing lookup table.
                   ; 
OPTBL           .db     $12               ;ORA (ZPAG)
                .db     $14               ;TRB ZPAG
                .db     $1a               ;INC A
                .db     $1c               ;TRB ABS
                .db     $32               ;AND (ZPAG)
                .db     $34               ;BIT ZPAG,X
                .db     $3a               ;DEC A
                .db     $3c               ;BIT ABS,X
                .db     $52               ;EOR (ZPAG)
                .db     $5a               ;PHY
                .db     $64               ;STZ ZPAG
                .db     $72               ;ADC (ZPAG)
                .db     $74               ;STZ ZPAG,X
                .db     $7a               ;PLY
                .db     $7c               ;JMP (ABS,X)
                .db     $89               ;BIT IMM
                .db     $92               ;STA (ZPAG)
                .db     $9c               ;STZ ABS
                .db     $9e               ;STZ ABS,X
                .db     $b2               ;LDA (ZPAG)
                .db     $d2               ;CMP (ZPAG)
                .db     $f2               ;SBC (ZPAG)
                .db     $44               ;??? (the unknown opcode)
; [NUMOPS EQU *-OPTBL-1] number of bytes to check
INDX            .db     $38
                .db     $43
                .db     $37
                .db     $43
                .db     $39
                .db     $21
                .db     $36
                .db     $21
                .db     $3a
                .db     $40
                .db     $42
                .db     $3b
                .db     $42
                .db     $41
                .db     $22
                .db     $21
                .db     $3c
                .db     $42
                .db     $42
                .db     $3d
                .db     $3e
                .db     $3f
                .db     $44
                .db     $00


XAML  = $24                            ; Last "opened" location Low
XAMH  = $25                            ; Last "opened" location High
STL   = $26                            ; Store address Low
STH   = $27                            ; Store address High
L     = $28                            ; Hex value parsing Low
H     = $29                            ; Hex value parsing High
YSAV  = $2A                            ; Used to see if hex value is given
MODE  = $2B                            ; $00=XAM, $7F=STOR, $AE=BLOCK XAM

WRITE_PTR = $30
READ_PTR = $31
INPUT_BUFFER = $100

IN    = $0200                          ; Input buffer

  .org $fdf9   ;; clear the screen on reset but not on reentry to wozmon
RESET:
  cld
  jsr CLEAR_SCREEN
  jsr INIT_MODE
WOZMON:        ;; this is FE00
                CLD
                LDX     #$ff
                TXS
                jsr INIT_BUFFER
                CLI
                LDA     #$1F           ; 8-N-1, 19200 baud.
                STA     ACIA_CTRL
                LDA     #$89           ; No parity, no echo, interrupts.
                STA     ACIA_CMD
;                jsr CLEAR_SCREEN
                jsr KBD_INIT
                jsr SAY_HELLO
                LDA     #$1B           ; Begin with escape.

NOTCR:
                CMP     #$08           ; Backspace key?
                BEQ     BACKSPACE      ; Yes.
                CMP     #$1B           ; ESC?
                BEQ     ESCAPE         ; Yes.
                INY                    ; Advance text index.
                BPL     NEXTCHAR       ; Auto ESC if line longer than 127.

ESCAPE:
                LDA     #$5C           ; "\".
                JSR     ECHO           ; Output it.

BACKTOTOP:
GETLINE:
                LDA     #$0D           ; Send CR
                JSR     ECHO

                LDY     #$01           ; Initialize text index.
BACKSPACE:      DEY                    ; Back up text index.
                BMI     GETLINE        ; Beyond start of line, reinitialize.

NEXTCHAR:
  jsr DRAW_CURSOR
  jsr KBD_POLL
  bcc NOUSB_KEY
  jsr CURSOR_OFF
  bra GOTKEY
NOUSB_KEY:
          jsr BUFFER_SIZE
          beq NEXTCHAR
          cmp #$10            ; if the buffer is emptyish enable flow
          bcs MOSTLY_FULL
          stz PORTA
MOSTLY_FULL:
          jsr READ_BUFFER
GOTKEY:
                STA     IN,Y           ; Add to text buffer.
                JSR     ECHO           ; Display character.
                CMP     #$0D           ; CR?
                BNE     NOTCR          ; No.

                LDY     #$FF           ; Reset text index.
                LDA     #$00           ; For XAM mode.
                TAX                    ; X=0.
SETBLOCK:
                ASL
SETSTOR:
                ASL                    ; Leaves $7B if setting STOR mode.
                STA     MODE           ; $00 = XAM, $74 = STOR, $B8 = BLOK XAM.
BLSKIP:
                INY                    ; Advance text index.
NEXTITEM:
                LDA     IN,Y           ; Get character.
                CMP     #$0D           ; CR?
                BEQ     GETLINE        ; Yes, done this line.
                CMP     #$2E           ; "."?
                BCC     BLSKIP         ; Skip delimiter.
                BEQ     SETBLOCK       ; Set BLOCK XAM mode.
                CMP     #$3A           ; ":"?
                BEQ     SETSTOR        ; Yes, set STOR mode.
                CMP     #$52           ; "R"?
                BEQ     RUN            ; Yes, run user program.
                CMP     #$4C           ; "L" KAO
                BNE     NODISASSEM
                JMP     DISASSEM       ; KAO
NODISASSEM:     
                STX     L              ; $00 -> L.
                STX     H              ;    and H.
                STY     YSAV           ; Save Y for comparison

NEXTHEX:
                LDA     IN,Y           ; Get character for hex test.
                EOR     #$30           ; Map digits to $0-9.
                CMP     #$0A           ; Digit?
                BCC     DIG            ; Yes.
                ADC     #$88           ; Map letter "A"-"F" to $FA-FF.
                CMP     #$FA           ; Hex letter?
                BCC     NOTHEX         ; No, character not hex.
DIG:
                ASL
                ASL                    ; Hex digit to MSD of A.
                ASL
                ASL

                LDX     #$04           ; Shift count.
HEXSHIFT:
                ASL                    ; Hex digit left, MSB to carry.
                ROL     L              ; Rotate into LSD.
                ROL     H              ; Rotate into MSD's.
                DEX                    ; Done 4 shifts?
                BNE     HEXSHIFT       ; No, loop.
                INY                    ; Advance text index.
                BNE     NEXTHEX        ; Always taken. Check next character for hex.

NOTHEX:
                CPY     YSAV           ; Check if L, H empty (no hex digits).
;                BEQ     ESCAPE         ; Yes, generate ESC sequence.
                BNE NOT_ESCAPE
                JMP ESCAPE
NOT_ESCAPE:

                BIT     MODE           ; Test MODE byte.
                BVC     NOTSTOR        ; B6=0 is STOR, 1 is XAM and BLOCK XAM.

                LDA     L              ; LSD's of hex data.
                STA     (STL,X)        ; Store current 'store index'.
                INC     STL            ; Increment store index.
                BNE     NEXTITEM       ; Get next item (no carry).
                INC     STH            ; Add carry to 'store index' high order.
TONEXTITEM:     JMP     NEXTITEM       ; Get next command item.

RUN:
                JMP     (XAML)         ; Run at current XAM index.

NOTSTOR:
                BMI     XAMNEXT        ; B7 = 0 for XAM, 1 for BLOCK XAM.

                LDX     #$02           ; Byte count.
SETADR:         LDA     L-1,X          ; Copy hex data to
                STA     STL-1,X        ;  'store index'.
                STA     XAML-1,X       ; And to 'XAM index'.
                DEX                    ; Next of 2 bytes.
                BNE     SETADR         ; Loop unless X = 0.

NXTPRNT:
                BNE     PRDATA         ; NE means no address to print.
                LDA     #$0D           ; CR.
                JSR     ECHO           ; Output it.
                LDA     XAMH           ; 'Examine index' high-order byte.
                JSR     PRBYTE         ; Output it in hex format.
                LDA     XAML           ; Low-order 'examine index' byte.
                JSR     PRBYTE         ; Output it in hex format.
                LDA     #$3A           ; ":".
                JSR     ECHO           ; Output it.

PRDATA:
                LDA     #$20           ; Blank.
                JSR     ECHO           ; Output it.
                LDA     (XAML,X)       ; Get data byte at 'examine index'.
                JSR     PRBYTE         ; Output it in hex format.
XAMNEXT:        STX     MODE           ; 0 -> MODE (XAM mode).
                LDA     XAML
                CMP     L              ; Compare 'examine index' to hex data.
                LDA     XAMH
                SBC     H
                BCS     TONEXTITEM     ; Not less, so no more data to output.

                INC     XAML
                BNE     MOD8CHK        ; Increment 'examine index'.
                INC     XAMH

MOD8CHK:
                LDA     XAML           ; Check low-order 'examine index' byte
                AND     #$07           ; For MOD 8 = 0
                BPL     NXTPRNT        ; Always taken.

PRBYTE:
                PHA                    ; Save A for LSD.
                LSR
                LSR
                LSR                    ; MSD to LSD position.
                LSR
                JSR     PRHEX          ; Output hex digit.
                PLA                    ; Restore A.

PRHEX:
                AND     #$0F           ; Mask LSD for hex print.
                ORA     #$30           ; Add "0".
                CMP     #$3A           ; Digit?
                BCC     ECHO           ; Yes, output it.
                ADC     #$06           ; Add offset for letter.

ECHO:
COUTX:
print_char:
  pha
  jsr DRAW_CHARACTER
  pla
  pha
  phx
  phy
  sta ACIA_DATA
  ldy #$02
  ldx #$ff
tx_wait:
;  lda ACIA_STATUS     ; instead of a delay loop use the real status
;  and #$10            ; since this is a R65C51 that is not broken
;  beq tx_wait
  dex
  bne tx_wait
  dey
  bne tx_wait
  ply
  plx
  pla
  rts

CROUT:
  lda #$0d
  bne COUTX

INIT_BUFFER:
	stz READ_PTR
        stz WRITE_PTR
        lda #$01
        sta DDRA
        stz PORTA
        rts

WRITE_BUFFER:
        php
        phx
        pha
        ldx WRITE_PTR
        sta INPUT_BUFFER, x
        inx
        txa
        and #$1f
        sta WRITE_PTR
        pla
        plx
        plp
        rts

READ_BUFFER:
        php
        phx
        ldx READ_PTR
        lda INPUT_BUFFER, x
        pha
        inx
        txa
        and #$1f
        sta READ_PTR
        pla
        plx
        plp
        rts

BUFFER_SIZE:
        lda WRITE_PTR
        sec
        sbc READ_PTR
        bpl BUFFER_SIZE_DONE
        clc
        adc #$20
BUFFER_SIZE_DONE:
        cmp #$00    ; set processor flags based on size of buffer
        rts

IRQ_HANDLER:
; this irq handler does not handle break
        pha
        phx
        lda ACIA_STATUS
        lda ACIA_DATA
        jsr WRITE_BUFFER
        jsr BUFFER_SIZE
        cmp #$18
        bcc NOT_FULL
        lda #$01
        sta PORTA
NOT_FULL:
        plx 
        pla
        rti

DISASSEM:
        lda XAML
        sta PCL
        lda XAMH
        sta PCH
        ldx #$14
MOREDIS:
        phx
        jsr INSTDSP
        ldy LENGTH
        iny
        tya
        clc
        adc PCL
        sta PCL
        lda #$00
        adc PCH
        sta PCH
        plx
        dex
        bne MOREDIS
;DONEDIS:
        jsr CROUT
        lda PCL
        sta XAML
        lda PCH
        sta XAMH
        jmp BACKTOTOP

  .org $FFFA ;; this should be FFFA for ROM

                .word   $0F00          ; NMI vector
                .word   RESET          ; RESET vector
                .word   IRQ_HANDLER    ; IRQ vector
