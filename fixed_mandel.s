; ============================================================================
; 160x100 x 4bpp Mandelbrot Set for WDC65C02S
; - Q4.12 Signed Fixed-Point Math (1.0 = $1000)
; - Fast 1 KB Quarter-Square Table Multiplier (generated at startup)
; - Output: $2000-$3F3F (80 bytes/row x 100 rows, high nibble = left pixel)
; ============================================================================

;        .setcpu "65C02"

; --- Zero Page Variables ($00-$2F) ---
;        .segment "ZEROPAGE"
fb_ptr = $80   ;:     .res 2      ; $00-$01: Framebuffer pointer ($2000-$3F3F)
cre    = $82   ;:        .res 2      ; $02-$03: Current C_real (Q4.12)
cim    = $84   ;:        .res 2      ; $04-$05: Current C_imag (Q4.12)
zre    = $86   ;:        .res 2      ; $06-$07: Z_real (Q4.12)
zim    = $88   ;:        .res 2      ; $08-$09: Z_imag (Q4.12)
zre2   = $8A   ;:       .res 2      ; $0A-$0B: Z_real^2 (Q4.12)
zim2   = $8C   ;:       .res 2      ; $0C-$0D: Z_imag^2 (Q4.12)
zre_zim= $8E   ;:    .res 2      ; $0E-$0F: Z_real * Z_imag (Q4.12)

mul_a  = $90  ;:      .res 2      ; $10-$11: Multiplier input A (16-bit signed)
mul_b  = $92  ;:      .res 2      ; $12-$13: Multiplier input B (16-bit signed)
prod   = $94  ;:       .res 4      ; $14-$17: 32-bit unsigned product
mul_sign = $98 ;:   .res 1      ; $18:     Sign flag for signed multiply
tmp_lo   = $99 ;:     .res 1      ; $19:     Temp scratch
tmp_hi   = $9A ;:     .res 1      ; $1A:     Temp scratch

px_x     = $9B ;:       .res 1      ; $1B:     X pixel counter (0..159)
px_y     = $9C ;:       .res 1      ; $1C:     Y row counter (0..99)
iter     = $9D  ;:       .res 1      ; $1D:     Iteration counter (0..15)
packed_px = $9E ;:  .res 1      ; $1E:     2-pixel byte buffer (high nibble + low nibble)

; Table generator scratch
gen_idx = $A0 ;:    .res 2      ; $20-$21: 0..511 index
gen_sq  = $A2 ;:     .res 3      ; $22-$24: 24-bit running square
gen_step = $A5 ;:   .res 2      ; $25-$26: Odd step (1, 3, 5...)

; --- 1 KB Quarter-Square Lookup Tables (Page-Aligned at $0400) ---
sqr_lo_0 = $0400        ; Low byte of floor(x^2 / 4) for x = 0..255
sqr_lo_1 = $0500        ; Low byte of floor(x^2 / 4) for x = 256..511
sqr_hi_0 = $0600        ; High byte of floor(x^2 / 4) for x = 0..255
sqr_hi_1 = $0700        ; High byte of floor(x^2 / 4) for x = 256..511

; --- Constants (Q4.12 Format: 1.0 = $1000) ---
RE_START = $DC00        ; -2.25
IM_START = $EC00        ; -1.25
RE_STEP  = $0053        ; +3.25 / 160 (~0.02026)
IM_STEP  = $0066        ; +2.50 / 100 (~0.02490)
BAILOUT  = $4000        ; 4.00 in Q4.12
MAX_ITER = 15           ; 0..14 = colors 1..15, 15 (inside) = color 0

;        .segment "CODE"
       .org  $800
start:
        JSR init_qsqr_tables    ; Build 1 KB Quarter-Square tables at $0400-$07FF

        LDA #$00
        STA fb_ptr
        LDA #$20
        STA fb_ptr+1            ; Framebuffer starts at $2000

        LDA #<IM_START
        STA cim
        LDA #>IM_START
        STA cim+1

        STZ px_y                ; Y = 0..99

row_loop:
        LDA #<RE_START
        STA cre
        LDA #>RE_START
        STA cre+1

        STZ px_x                ; X = 0..159

col_loop:
        ; Compute 1 pixel -> returns 4-bit color (0..15) in A
        JSR calc_pixel

        ; Pack 2 pixels per byte: even X -> high nibble, odd X -> low nibble
;        BBS0 px_x, odd_pixel   ; 65C02 bit-branch: if bit 0 of px_x is 1, odd pixel
  pha
  lda #1
  bit px_x
  pla
  bne odd_pixel

even_pixel:
        ASL A
        ASL A
        ASL A
        ASL A
        STA packed_px
        BRA next_x

odd_pixel:
        ORA packed_px
        STA (fb_ptr)            ; 65C02 indirect store without Y!
        INC fb_ptr
        BNE next_x
        INC fb_ptr+1

next_x:
        ; cre += RE_STEP
        CLC
        LDA cre
        ADC #<RE_STEP
        STA cre
        LDA cre+1
        ADC #>RE_STEP
        STA cre+1

        INC px_x
        LDA px_x
        CMP #160
        BNE col_loop

        ; cim += IM_STEP
        CLC
        LDA cim
        ADC #<IM_STEP
        STA cim
        LDA cim+1
        ADC #>IM_STEP
        STA cim+1

        INC px_y
        LDA px_y
        CMP #100
        BNE row_loop

done:
        BRA done                ; Finished! Halt or return to monitor

; ============================================================================
; calc_pixel: Iterates Z = Z^2 + C for (cre, cim)
; Returns: A = 4-bit color (0 = inside set, 1..15 = escape iteration)
; ============================================================================
calc_pixel:
        ; Z = C on first iteration (saves 1 loop pass!)
        LDA cre
        STA zre
        LDA cre+1
        STA zre+1
        LDA cim
        STA zim
        LDA cim+1
        STA zim+1

        LDA #1
        STA iter

iter_loop:
        ; 1. Compute zre2 = zre * zre (Q4.12)
        LDA zre
        STA mul_a
        STA mul_b
        LDA zre+1
        STA mul_a+1
        STA mul_b+1
        JSR mul_q412
        LDA mul_a
        STA zre2
        LDA mul_a+1
        STA zre2+1

        ; 2. Compute zim2 = zim * zim (Q4.12)
        LDA zim
        STA mul_a
        STA mul_b
        LDA zim+1
        STA mul_a+1
        STA mul_b+1
        JSR mul_q412
        LDA mul_a
        STA zim2
        LDA mul_a+1
        STA zim2+1

        ; 3. Bailout check: if (zre2 + zim2) >= 4.0 ($4000), escaped!
        CLC
        LDA zre2
        ADC zim2
        LDA zre2+1
        ADC zim2+1
        BCS escaped            ; Overflow > 7.999
        CMP #>BAILOUT
        BCS escaped            ; >= 4.0 ($4000)

        ; 4. Compute zre_zim = zre * zim (Q4.12)
        LDA zre
        STA mul_a
        LDA zre+1
        STA mul_a+1
        LDA zim
        STA mul_b
        LDA zim+1
        STA mul_b+1
        JSR mul_q412

        ; 5. New zim = 2 * (zre * zim) + cim
        ASL mul_a
        ROL mul_a+1             ; * 2
        CLC
        LDA mul_a
        ADC cim
        STA zim
        LDA mul_a+1
        ADC cim+1
        STA zim+1

        ; 6. New zre = zre2 - zim2 + cre
        SEC
        LDA zre2
        SBC zim2
        STA tmp_lo
        LDA zre2+1
        SBC zim2+1
        STA tmp_hi

        CLC
        LDA tmp_lo
        ADC cre
        STA zre
        LDA tmp_hi
        ADC cre+1
        STA zre+1

        INC iter
        LDA iter
        CMP #MAX_ITER
   beq iter_loop_done
   jmp iter_loop
;        BNE iter_loop
iter_loop_done:

        LDA #$00                ; Inside set -> color 0 (black)
        RTS

escaped:
        LDA iter                ; Escaped -> color 1..14
        RTS

; ============================================================================
; mul_q412: Signed 16x16 Fixed-Point Multiply (Q4.12 * Q4.12 -> Q4.12)
; Inputs:  mul_a (16-bit signed), mul_b (16-bit signed)
; Output:  mul_a (16-bit signed Q4.12 result = (mul_a * mul_b) >> 12)
; ============================================================================
mul_q412:
        ; Record sign = mul_a_hi EOR mul_b_hi
        LDA mul_a+1
        EOR mul_b+1
        STA mul_sign

        ; Take |mul_a|
        LDA mul_a+1
        BPL abs_b
        SEC
        LDA #$00
        SBC mul_a
        STA mul_a
        LDA #$00
        SBC mul_a+1
        STA mul_a+1

abs_b:
        ; Take |mul_b|
        LDA mul_b+1
        BPL do_umul
        SEC
        LDA #$00
        SBC mul_b
        STA mul_b
        LDA #$00
        SBC mul_b+1
        STA mul_b+1

do_umul:
        ; Clear upper product bytes
        STZ prod+2
        STZ prod+3

        ; --- Partial 1: mul_a_lo * mul_b_lo -> prod+0, prod+1 ---
        LDX mul_a
        LDY mul_b
        JSR mul8x8_qsqr
        STA prod
        STX prod+1

        ; --- Partial 2: mul_a_hi * mul_b_hi -> prod+2, prod+3 ---
        LDX mul_a+1
        LDY mul_b+1
        JSR mul8x8_qsqr
        STA prod+2
        STX prod+3

        ; --- Partial 3: mul_a_hi * mul_b_lo -> add to prod+1..3 ---
        LDX mul_a+1
        LDY mul_b
        JSR mul8x8_qsqr
        CLC
        ADC prod+1
        STA prod+1
        TXA
        ADC prod+2
        STA prod+2
        BCC p4
        INC prod+3

p4:
        ; --- Partial 4: mul_a_lo * mul_b_hi -> add to prod+1..3 ---
        LDX mul_a
        LDY mul_b+1
        JSR mul8x8_qsqr
        CLC
        ADC prod+1
        STA prod+1
        TXA
        ADC prod+2
        STA prod+2
        BCC shift_q412
        INC prod+3

shift_q412:
        ; Extract bits [27:12] of 32-bit prod (shift right by 12 = right 1 byte + 4 bits)
        ; prod+1 has bits [15:8], prod+2 has bits [23:16], prod+3 has bits [31:24]
        LDA prod+1
        LSR prod+3
        ROR prod+2
        ROR A
        LSR prod+3
        ROR prod+2
        ROR A
        LSR prod+3
        ROR prod+2
        ROR A
        LSR prod+3
        ROR prod+2
        ROR A
        STA mul_a               ; Result low byte = bits [19:12]
        LDA prod+2
        STA mul_a+1             ; Result high byte = bits [27:20]

        ; Apply sign if mul_sign bit 7 is set
        LDA mul_sign
        BPL mul_done
        SEC
        LDA #$00
        SBC mul_a
        STA mul_a
        LDA #$00
        SBC mul_a+1
        STA mul_a+1

mul_done:
        RTS

; ============================================================================
; mul8x8_qsqr: Fast Unsigned 8x8 -> 16-bit Quarter-Square Multiply
; Inputs:  X = A (0..255), Y = B (0..255)
; Output:  A = low byte of (X * Y), X = high byte of (X * Y)
; Formula: Q(X + Y) - Q(|X - Y|)
; ============================================================================
mul8x8_qsqr:
        STX tmp_lo              ; Save X
        STY tmp_hi              ; Save Y

        ; 1. Compute diff = |X - Y| -> Y
        TXA
        SEC
        SBC tmp_hi
        BCS diff_ok
        EOR #$FF
        INC A
diff_ok:
        TAY                     ; Y = |X - Y| (0..255, always in page 0!)

        ; 2. Compute sum = X + Y (0..510)
        LDA tmp_lo
        CLC
        ADC tmp_hi
        TAX                     ; X = low byte of sum
        BCS sum_over_255

        ; Sum <= 255: read from sqr_lo_0 / sqr_hi_0
        SEC
        LDA sqr_lo_0,X
        SBC sqr_lo_0,Y
        PHA                     ; Save result low byte
        LDA sqr_hi_0,X
        SBC sqr_hi_0,Y
        TAX                     ; X = result high byte

  PLA                     ; A = result low byte
  RTS
sum_over_255:
; Sum >= 256: read from sqr_lo_1 / sqr_hi_1
  SEC
  LDA sqr_lo_1,X
  SBC sqr_lo_0,Y
  PHA                     ; Save result low byte
  LDA sqr_hi_1,X
  SBC sqr_hi_0,Y
  TAX                     ; X = result high byte
  PLA                     ; A = result low byte
  RTS
; ============================================================================
; init_qsqr_tables: Populates $0400-$07FF with floor(x^2 / 4) for x = 0..511
; Uses identity: x^2 = sum of odd numbers (1 + 3 + 5 + ...), no multiply needed!
; ============================================================================
init_qsqr_tables:
  STZ gen_idx
  STZ gen_idx+1
  STZ gen_sq
  STZ gen_sq+1
  STZ gen_sq+2
  LDA #$01
  STA gen_step
  STZ gen_step+1
gen_loop:
; Compute quarter-square = gen_sq >> 2 into tmp_lo (low) and tmp_hi (high)
  LDA gen_sq+2
  STA tmp_hi
  LDA gen_sq+1
  LSR tmp_hi
  ROR A
  LSR tmp_hi
  ROR A
  STA tmp_hi              ; High byte of floor(x^2 / 4)
  LDA gen_sq+1
  LSR A
  LDA gen_sq
  ROR A
  STA tmp_lo
  LDA gen_sq+1
  LSR A
  LSR A
  LDA tmp_lo
  ROR A
  STA tmp_lo              ; Low byte of floor(x^2 / 4)
; Store into page 0 (x < 256) or page 1 (x >= 256)
  LDX gen_idx
  LDA gen_idx+1
  BNE store_page1
  LDA tmp_lo
  STA sqr_lo_0,X
  LDA tmp_hi
  STA sqr_hi_0,X
  BRA advance_sq
store_page1:
  LDA tmp_lo
  STA sqr_lo_1,X
  LDA tmp_hi
  STA sqr_hi_1,X
advance_sq:
; gen_sq += gen_step
  CLC
  LDA gen_sq
  ADC gen_step
  STA gen_sq
  LDA gen_sq+1
  ADC gen_step+1
  STA gen_sq+1
  BCC inc_step
  INC gen_sq+2
inc_step:
; gen_step += 2
  CLC
  LDA gen_step
  ADC #$02
  STA gen_step
  BCC inc_idx
  INC gen_step+1
  inc_idx:
  INC gen_idx
  BNE check_done
  INC gen_idx+1
check_done:
  LDA gen_idx+1
  CMP #$02                ; Stop when gen_idx == 512 ($0200)
  BNE gen_loop
  RTS
