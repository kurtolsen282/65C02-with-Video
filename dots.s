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
LINES_OR_DOTS = $30  ; reuse $30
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

PLOT2BPP = $a5c0
RAND16 = $a56d
printstring = $a101
PRESS_ANY_KEY_WORDS = $a0f2 
KBD_GETCH = $b794 
WOZMON = $fe00
CLEAR_SCREEN = $b857
KBD_POLL = $b7aa 
BRESENHAM_LINE = $a3eb 

   .org $1000
  jsr CLEAR_SCREEN
  jsr BOUNCING_DOTS
  lda #<PRESS_ANY_KEY_WORDS
  sta STRING
  lda #>PRESS_ANY_KEY_WORDS
  sta STRING+1
  jsr printstring
  jsr KBD_GETCH
  jmp WOZMON

x0 = $400
y0 = $402
x1 = $404
y1 = $406
color = $41A

;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  draw a bouncing dots
;  this uses 12.4 fixed point signed arithmetic
;  this only works for 160x200 mode
X_ARRAYL = $500
X_ARRAYH = $540
Y_ARRAYL = $580
Y_ARRAYH = $5C0
DX_ARRAY = $600
DY_ARRAY = $640
; to erase
OX_ARRAY = $680
OY_ARRAY = $6C0

NUM_DOTS = $700  ; initialize this to how many dots you want

BOUNCING_DOTS:
  lda #64
  sta NUM_DOTS
  stz LINES_OR_DOTS
BOUNCING:
; start by getting some random x,y points within 159,199
  ldx NUM_DOTS
  dex
BD_0:
  jsr RAND8
  cmp #160
  bcs BD_0
  sta X_ARRAYH, X
  stz X_ARRAYL, X
BD_2:
  jsr RAND8
  cmp #200
  bcs BD_2
  sta Y_ARRAYH, X
  stz Y_ARRAYL, X
; get DX and DY
  jsr RAND8
  sta DX_ARRAY,X
  jsr RAND8
  sta DY_ARRAY,X
BD_4_3:
  stz OX_ARRAY,X
  stz OY_ARRAY,X
  dex
  bpl BD_0

BD_ITERATE:
  ldx NUM_DOTS
  dex
  lda LINES_OR_DOTS
  bne LINES
BD_PLOT_1:
  ;erase
  lda OX_ARRAY,X
  cmp X_ARRAYH,X
  bne ERASE_IT
  lda OY_ARRAY,X
  cmp Y_ARRAYH,X
  beq DONT_PLOT
ERASE_IT:
  lda OX_ARRAY,X
  sta PLOT_X
  stz PLOT_X+1
  lda OY_ARRAY,X
  sta PLOT_Y
  lda #0
  jsr PLOT2BPP
  ;draw
  lda X_ARRAYH, x
  sta PLOT_X
  sta OX_ARRAY,X
  stz PLOT_X+1
  lda Y_ARRAYH, x
  sta PLOT_Y
  sta OY_ARRAY,X

  lda #3
  jsr PLOT2BPP
DONT_PLOT:
  dex
  bpl BD_PLOT_1
  jmp MOVE_THEM
LINES:
  dex ; move one more down so that X and X+1 are two points in the array
;;;;;;
BD_LINE_1:
  ;erase
  lda OX_ARRAY,X
  cmp X_ARRAYH,X
  bne ERASE_LINE
  lda OY_ARRAY,X
  cmp Y_ARRAYH,X
  bne ERASE_LINE
  lda OX_ARRAY+1,X
  cmp X_ARRAYH+1,X
  bne ERASE_LINE
  lda OY_ARRAY+1,X
  cmp Y_ARRAYH+1,X
  beq DONT_LINE
ERASE_LINE:
  lda OX_ARRAY,X
  sta x0
  stz x0+1
  lda OY_ARRAY,X
  sta y0
  stz y0+1
  lda OX_ARRAY+1, X
  sta x1
  stz x1+1
  lda OY_ARRAY+1,X
  sta y1
  stz y1+1
  lda #0
  sta color
  jsr BRESENHAM_LINE
  ;draw
  lda X_ARRAYH, x
  sta x0
  stz x0+1
  sta OX_ARRAY,X
  lda Y_ARRAYH, x
  sta y0
  stz y0+1
  sta OY_ARRAY,X
  lda X_ARRAYH+1, x
  sta x1
  stz x1+1
  sta OX_ARRAY+1,X
  lda Y_ARRAYH+1, x
  sta y1
  stz y1+1
  sta OY_ARRAY+1,X
  lda #3
  sta color
  jsr BRESENHAM_LINE
DONT_LINE:
  dex
  dex
  bmi LINE_OUT
  jmp BD_LINE_1

LINE_OUT:
;;;;;;
MOVE_THEM:
  ; move the dots and check bounds
  ldx NUM_DOTS
  dex

BD_MOVE:
  jsr ADD_X_AND_DX
  cmp #160
  bcc GO_TO_Y
BOUNCE_X:
  lda DX_ARRAY, X
  EOR #$FF
  ina
  sta DX_ARRAY,X
  jsr ADD_X_AND_DX
GO_TO_Y:
  jsr ADD_Y_AND_DY
  cmp #200
  bcc NO_BOUNCE_Y
BOUNCE_Y:
  lda DY_ARRAY, X
  EOR #$FF
  ina
  sta DY_ARRAY,X
  jsr ADD_Y_AND_DY
  
NO_BOUNCE_Y:
  dex
  bpl BD_MOVE
  jsr KBD_POLL
  bcs BD_DONE
  jmp BD_ITERATE
BD_DONE:
  rts

ADD_X_AND_DX:
  clc
  lda X_ARRAYL, X
  adc DX_ARRAY, X
  sta X_ARRAYL, X
  lda #$80
  bit DX_ARRAY, X
  bne BD_MOVE_X_NEG
  lda X_ARRAYH, X
  adc #0
  sta X_ARRAYH, X
  bra ADD_X_OUT
BD_MOVE_X_NEG:
  lda X_ARRAYH, X
  adc #$FF
  sta X_ARRAYH, X
ADD_X_OUT:
  rts

ADD_Y_AND_DY:
  clc
  lda Y_ARRAYL, X
  adc DY_ARRAY, X
  sta Y_ARRAYL, X
  lda #$80
  bit DY_ARRAY, X
  bne BD_MOVE_Y_NEG
  lda Y_ARRAYH, X
  adc #0
  sta Y_ARRAYH, X
  bra ADD_Y_OUT
BD_MOVE_Y_NEG:
  lda Y_ARRAYH, X
  adc #$FF
  sta Y_ARRAYH, X
ADD_Y_OUT:
  rts

RAND8:
  ldy #7
R8_1:
  jsr RAND16
  dey
  bpl R8_1
  rts

;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;  draw a bouncing lines
;
BOUNCING_LINES:
  lda #8
  sta NUM_DOTS
  sta LINES_OR_DOTS  ; 8 isn't special here, just any non-zero value
  jmp BOUNCING
