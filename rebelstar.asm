  ORG $607C

; Start the game: ask for the difficulty level
;
; The BASIC loader runs this with RANDOMIZE USR 24700 straight after loading.
; It clears the screen, asks for a difficulty level from 1 to 8, and then takes
; units out of the game for any level below 8.
;
; Each level below 8 removes one group of four units from the table at 60D1:
; three Operatives and one Raider. A unit is removed by setting its arrival
; turn (byte 29 of its record) to 255. The game ends at turn 80 (see 7532), so
; that turn itself never comes, but a Raider can still turn up once the defence
; lasers have fallen; see the bugs page. So level 8 plays with every unit, and
; level 1 removes 21 Operatives and 7 Raiders. See the difficulty level fact.
;
; When this routine returns, BASIC line 5 calls 6144 over and over, once for
; each game turn.
  CALL $7596              ; Clear the screen
  LD A,$08                ; Set bit 3 of FLAGS2 (CAPS LOCK on), so the ROM
                          ; returns upper case letters
  LD ($5C6A),A            ; Set FLAGS2 (CAPS LOCK)
  LD HL,$060A             ; Print position: row 10, column 6
  LD ($8822),HL           ; Set the message print position
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,$6E                ; Print message 110 ("WHAT DIFFICULTY LEVEL DO YOU
                          ; WANT?")
  CALL $8824              ; Print a message from table A
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$060C             ; Print position: row 12, column 6
  LD ($8822),HL           ; Set the message print position
  LD A,$6F                ; Print message 111 ("(PRESS 1 TO 8)")
  CALL $8824              ; Print a message from table A
  CALL $02BF              ; Read the keyboard (ROM KEYBOARD routine): A=key
                          ; code
  CP $31                  ; Wait for a key from '1' to '8'
  JR C,$60A4              ;
  CP $39                  ;
  JR NC,$60A4             ;
  PUSH AF                 ; Save the key
  LD HL,$A637             ; Make the 'key accepted' sound (A637)
  CALL $A70F              ; Play a sound effect
  POP AF                  ; Restore the key
  LD B,A                  ; B=key code
  LD A,$38                ; A=8-level (56 is the code for '8')
  SUB B                   ; A=8-level
  RET Z                   ; Return if the level is 8 (keep every unit)
  SLA A                   ; A=number of units to remove (4 for each level below
  SLA A                   ; 8)
  LD B,A                  ; B=number of units to remove
  LD HL,$60D1             ; HL=table of addresses of arrival turns at 60D1
  PUSH HL                 ; Save the table pointer
  LD E,(HL)               ; DE=address of the next unit's arrival turn
  INC HL                  ;
  LD D,(HL)               ;
  EX DE,HL                ; HL=address of the arrival turn
  LD (HL),$FF             ; Set it to 255 (the unit never arrives)
  POP HL                  ; Restore the table pointer
  INC HL                  ; Move to the next table entry
  INC HL                  ;
  DJNZ $60C4              ; Loop back until every chosen unit has been removed
  RET                     ; Return to BASIC

; Difficulty level table
;
; Used by the routine at 607C. Addresses of the arrival turns (byte 29 of the
; unit records) of the units removed at lower difficulty levels, in groups of
; four. Level 7 removes the first group, level 6 the first two groups, and so
; on down to level 1, which removes all seven.
;
; Group 1: Master droid (250), Patrol droid (241), Sentry droid (224), Nelson
; Smith (213, a Raider).
  DEFW $BDF5
  DEFW $BC8D
  DEFW $B9E5
  DEFW $B82D
; Group 2: Sentry droid (220), Android (232), Patrol droid (249), Leon Trotsky
; (201, a Raider).
  DEFW $B945
  DEFW $BB25
  DEFW $BDCD
  DEFW $B64D
; Group 3: Master droid (254), Android (233), Patrol droid (244), Jim Digriz
; (204, a Raider).
  DEFW $BE95
  DEFW $BB4D
  DEFW $BD05
  DEFW $B6C5
; Group 4: Patrol droid (246), Android (237), Sentry droid (227), Slarty
; Bartfast (216, a Raider).
  DEFW $BD55
  DEFW $BBED
  DEFW $BA5D
  DEFW $B8A5
; Group 5: Master droid (252), Android (230), Sentry droid (228), Billy Bragg
; (202, a Raider).
  DEFW $BE45
  DEFW $BAD5
  DEFW $BA85
  DEFW $B675
; Group 6: Patrol droid (240), Android (235), Sentry droid (225), Rita Rumpole
; (218, a Raider).
  DEFW $BC65
  DEFW $BB9D
  DEFW $BA0D
  DEFW $B8F5
; Group 7: Master droid (253), Patrol droid (247), Android (238), Obiwan Kenobi
; (211, a Raider).
  DEFW $BE6D
  DEFW $BD7D
  DEFW $BC15
  DEFW $B7DD
; Unused (the table has room for more entries than the 28 that level 1 needs).
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00

; Play one game turn
;
; BASIC line 5 (RANDOMIZE USR 24900: GO TO 5) calls this routine again and
; again, so each call plays one complete game turn: the Raiders' turn and then
; the Operatives' turn (617C). The game never returns to BASIC for good; it
; ends with a jump to the ROM reset at address 0 (see 7532).
;
; On the very first call the turn number is still 0, so the routine first puts
; every unit whose arrival turn is 0 onto the map (9E63), the Raiders first and
; then the Operatives.
  DI                      ; Disable interrupts
  PUSH IX                 ; Save IX and IY, which BASIC needs
  PUSH IY                 ; Save IY
  LD A,($77B5)            ; A=turn number
  OR A                    ; Is this the first turn (turn number 0)?
  JR NZ,$6164             ; Jump if not
  LD A,$00                ; Side 0 (the Raiders)
  LD ($8C5D),A            ; Set the current side
  CALL $9E63              ; Put the Raiders who arrive on turn 0 onto the map
  LD A,$01                ; Side 1 (the Operatives)
  LD ($8C5D),A            ; Set the current side
  CALL $9E63              ; Put the Operatives who arrive on turn 0 onto the
                          ; map
  LD A,$00                ; Side 0 again
  LD ($8C5D),A            ; Set the current side
  CALL $8370              ; Draw the border around the map window
  CALL $843C              ; Draw the map window
  CALL $774D              ; Check whether the Raiders' reinforcements are due
  CALL $617C              ; Play the turn for both sides
  LD HL,$3C00             ; Point CHARS back at the ROM character set (15360)
  LD ($5C36),HL           ; for BASIC
  POP IY                  ; Restore IY and IX
  POP IX                  ; Restore IX
  EI                      ; Enable interrupts
  RET                     ; Return to BASIC (which calls this routine again)

; Play the turn for both sides
;
; Used by the routine at 6144. This routine adds 1 to the turn number and then
; plays one turn for each side in turn, starting with the Raiders.
;
; At the start of a side's turn, every unit of that side that is on the map
; gets its action points back. A unit gets its maximum action points (byte 6),
; halved if it is wounded (950E) and halved again if its stamina is below 32.
; Its stamina then changes by the action points it saved minus the action
; points it spent last turn (see the units page), and its opportunity fire
; flags are cleared.
;
; For the Raiders, the opportunity fire buffer at B414 is cleared and the
; routine allows 166 entries in it. The human player then plays (77B6). For the
; Operatives the computer plays (6415). After each side, 7532 checks whether
; the game is over.
  LD A,($8C64)            ; B=number of sides (2)
  LD B,A                  ; B=number of sides
  LD HL,$8C5D             ; Start with side 0 (the Raiders)
  LD (HL),$00             ; Set side whose turn it is to 0
  LD HL,$77B5             ; Add 1 to the turn number
  INC (HL)                ; Increment turn number
  PUSH BC                 ; Save the side counter
  LD A,($8C5D)            ; A=current side
  OR A                    ; Is it the Raiders?
  JR NZ,$61AF             ; Jump if not (only the Raiders have an opportunity
                          ; fire buffer)
  INC A                   ; A=1
  LD B,A                  ; B=1 (side 0 + 1)
  LD HL,$B220             ; HL=45600 (the buffers are at 45600+500*(side+1):
                          ; the Raiders' is at B414)
  LD DE,$01F4             ; DE=500
  ADD HL,DE               ; Add 500 (once for the Raiders)
  DJNZ $6198              ; Loop back until B is zero
  LD ($A082),HL           ; Set the buffer pointer
  LD DE,($A082)           ; DE=buffer+1
  INC DE                  ; Move DE to the next byte
  LD (HL),$FF             ; Fill the 500-byte buffer with 255 (empty)
  LD BC,$01F3             ; BC=499
  LDIR                    ; Copy BC bytes from HL to DE (a fill when DE=HL+1)
  LD A,$A6                ; The buffer has room for 166 cells (3 bytes each)
  LD ($A084),A            ; Set the number of opportunity fire cells left
  CALL $874C              ; Clear the message area of the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,($8C5D)            ; A=29+side: message 29 ("THE RAIDERS") or 30 ("THE
                          ; OPERATIVES")
  ADD A,$1D               ; A=29+side
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  CALL $8829              ; Print the side's name
  LD B,$37                ; B=55 (number of units)
  LD A,$C8                ; Start with unit 200
  LD ($8BDE),A            ;
  PUSH BC                 ; Save the unit counter
  LD A,($8BDE)            ; Point IX at the unit's record
  CALL $87DE              ;
  LD A,(IX+$12)           ; A=unit's side
  LD HL,$8C5D             ; Compare the unit's side with the side whose turn it
  CP (HL)                 ; is
  JP NZ,$625C             ; Jump if not
  LD A,$00                ; Clear the stamina change
  LD ($9D7F),A            ; Set amount to add
  LD A,(IX+$06)           ; A=unit's maximum action points
  OR A                    ; Is the unit dead or not in use (0 action points)?
  JP Z,$625C              ; Jump if so
  SLA A                   ; Action point allowance x2
  LD ($8CD8),A            ; Store it
  LD ($93AA),IX           ; Make this the current unit
  SLA (IX+$22)            ; Double the action points the unit spent last turn
  CALL $950E              ; Is the unit wounded?
  LD A,($9526)            ; A=1 if it is
  OR A                    ; Is it wounded?
  JR Z,$6204              ; Jump if not
  LD HL,$8CD8             ; Halve the allowance for a wounded unit
  SRL (HL)                ; Halve action point allowance (doubled)
  LD A,(IX+$22)           ; A=action points spent (doubled)
  LD HL,$8CD8             ; Compare with the allowance
  CP (HL)                 ; Has the unit spent less than the allowance?
  JR C,$6211              ; Jump if less
  LD A,(HL)               ; Otherwise A=allowance
  LD (IX+$22),A           ; Limit the points spent to it
  LD A,(IX+$22)           ; A=action points spent (doubled)
  LD B,(IX+$23)           ; B=unit's stamina cost divisor
  CALL $8F04              ; C=action points spent / stamina cost divisor
                          ; (rounded)
  LD A,C                  ; A=-C (stamina lost)
  NEG                     ;
  LD ($9D7F),A            ; Store the stamina change
  LD A,($8CD8)            ; A=allowance
  LD B,(IX+$22)           ; B=action points the unit has spent this turn
  SUB B                   ; A=allowance - points spent (the points saved)
  LD B,(IX+$24)           ; B=unit's stamina recovery divisor
  CALL $8F04              ; C=points saved / stamina recovery divisor (rounded)
  LD A,C                  ; A=stamina gained
  LD HL,$9D7F             ; HL=stamina change
  ADD A,(HL)              ; Add the stamina lost
  LD (HL),A               ; Store the stamina change
  LD A,$20                ; Offset 32: the unit's stamina (byte 33) and maximum
                          ; stamina (byte 32)
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add the stamina change to the unit's stamina,
                          ; keeping it between 0 and the maximum
  LD A,(IX+$21)           ; A=unit's stamina
  CP $20                  ; Is it 32 or more?
  JR NC,$6247             ; Jump if so
  LD HL,$8CD8             ; Halve the allowance for a tired unit
  SRL (HL)                ; Halve action point allowance (doubled)
  LD A,($8CD8)            ; A=allowance (doubled)
  SRL A                   ; Halve it
  LD (IX+$07),A           ; Set the unit's action points for this turn
  LD A,$00                ; Clear the action points spent this turn
  LD (IX+$22),A           ; Set action points the unit has spent this turn
  RES 6,(IX+$27)          ; Clear bit 6 of the unit's flags
  RES 7,(IX+$27)          ; Clear bit 7 of the unit's flags (opportunity fire
                          ; set)
  LD HL,$8BDE             ; Move to the next unit
  INC (HL)                ; Increment code of the current unit
  POP BC                  ; Restore the unit counter
  DEC B                   ; Decrease it
  JP NZ,$61CC             ; Jump back until every unit has been done
  LD B,$FF                ; B=255 (pause length)
  CALL $8587              ; Pause for a moment
  CALL $8587              ; Pause briefly
  CALL $8587              ; Pause briefly
  CALL $8587              ; Pause briefly
  DJNZ $6267              ; Loop back until B is zero
  LD HL,$A6CD             ; Make the 'new turn' sound (A6CD)
  CALL $A70F              ; Play a sound effect
  CALL $7885              ; Show the cursor cell information and the turn
                          ; controls
  CALL $843C              ; Draw the map window
  CALL $9E63              ; Put any units that arrive on this turn onto the map
  CALL $843C              ; Draw the map window again
  LD A,($8C5D)            ; A=current side
  OR A                    ; Is it the Raiders?
  JR Z,$6292              ; Jump if so
  CALL $6415              ; Let the computer play the Operatives' turn
  JR $6295                ; Jump forward
  CALL $77B6              ; Let the human player play the Raiders' turn
  CALL $7532              ; Check whether the game is over
  LD HL,$8C5D             ; Move to the next side
  INC (HL)                ; Increment side whose turn it is
  POP BC                  ; Restore the side counter
  DEC B                   ; Decrease it
  JP NZ,$6189             ; Jump back until both sides have played
  RET                     ; Return

; Zone table pointer
;
; Used by the routine at 62A4.
  DEFB $00,$00

; Find the AI zone that contains a cell
;
; Used by the routines at 64D3, 68BD and 6AAF. The map is divided into 40 zones
; (numbered 0 to 39) by the 52 rectangles in the table at 6FC6.
;
;   E Row of the cell
;   D Column of the cell
; O:A Zone number, or 255 if the cell is in no zone
  LD B,$34                ; B=52 (number of rectangles)
  LD HL,$6FC6             ; Point at the first rectangle
  LD ($62A2),HL           ;
  PUSH BC                 ; Save the counter
  LD HL,($62A2)           ; HL=address of the rectangle
  LD A,E                  ; A=row of the cell
  CP (HL)                 ; Is it above the rectangle's top row?
  JR C,$62C5              ; Jump if so
  INC HL                  ; Move to the rectangle's bottom row (exclusive)
  CP (HL)                 ; Is the cell's row below the rectangle?
  JR NC,$62C5             ; Jump if so
  LD A,D                  ; A=column of the cell
  INC HL                  ; Move to the rectangle's left column
  CP (HL)                 ; Is the cell left of the rectangle?
  JR C,$62C5              ; Jump if so
  INC HL                  ; Move to the rectangle's right column (exclusive)
  CP (HL)                 ; Is the cell right of the rectangle?
  JR NC,$62C5             ; Jump if so
  INC HL                  ; Move to the zone number
  LD A,(HL)               ; A=zone number
  POP BC                  ; Restore the counter
  RET                     ; Return with the zone number
  LD HL,($62A2)           ; HL=address of the rectangle
  LD BC,$0005             ; Move to the next rectangle
  ADD HL,BC               ;
  LD ($62A2),HL           ;
  POP BC                  ; Restore the counter
  DJNZ $62AC              ; Loop back until every rectangle has been checked
  LD A,$FF                ; A=255: the cell is in no zone
  RET                     ; Return

; AI waypoint and zone variables
;
; Used by the routines at 62D9 and 64D3.
  DEFB $00                ; Row of the next waypoint
  DEFB $00                ; Column of the next waypoint
  DEFB $00                ; Zone the unit is in
  DEFB $00                ; Zone the unit is heading for

; Find the waypoint that leads towards the target zone
;
; Used by the routine at 64D3. The route table at 6BF6 has a list for each
; zone. Each list is a series of waypoints, each followed by the zones that the
; waypoint leads to. This routine finds the list for the current zone (62D7)
; and then the first waypoint whose zones include the target zone (62D8).
;
; On return the waypoint is in 62D5 and 62D6. If no waypoint lists the target
; zone, the last waypoint in the list is used.
  LD HL,$6BF6             ; Point at the route table
  LD A,(HL)               ; A=next byte
  CP $FF                  ; Is it 255 (the start of a zone's list)?
  INC HL                  ; Move to the next byte
  JR NZ,$62DC             ; Jump back if not
  LD B,(HL)               ; B=zone the list is for
  LD A,($62D7)            ; A=current zone
  CP B                    ; Is this the list for the current zone?
  INC HL                  ; Move to the first entry of the list
  JR NZ,$62DC             ; Jump back to find the next list if not
  LD A,(HL)               ; A=next byte of the list
  CP $FE                  ; Is it 254 (a waypoint)?
  JR NZ,$62FA             ; Jump if not
  INC HL                  ; Move to the waypoint's row
  LD A,(HL)               ; Store the waypoint's row
  LD ($62D5),A            ;
  INC HL                  ; Move to the waypoint's column
  LD A,(HL)               ; Store the waypoint's column
  LD ($62D6),A            ;
  INC HL                  ; Move to the first zone number after the waypoint
  LD B,(HL)               ; B=zone number
  LD A,($62D8)            ; A=target zone
  CP B                    ; Is it the target zone?
  RET Z                   ; Return if so
  LD A,(HL)               ; A=zone number
  CP $FF                  ; Is it 255 (the end of the list)?
  RET Z                   ; Return if so
  INC HL                  ; Move to the next byte
  JR $62EA                ; Jump back

; Distance calculation variables
;
; Used by the routine at 630C.
  DEFB $00                ; Row of the first point
  DEFB $00                ; Column of the first point
  DEFB $00                ; Row of the second point
  DEFB $00                ; Column of the second point
  DEFB $00                ; Absolute difference of the rows

; Measure the distance between two points
;
; Used by the routines at 636A and 6AAF. The distance is twice the larger of
; the row and column differences plus the smaller one, so a diagonal step
; counts 3 and a straight step 2.
;
; O:A Distance
  LD A,($6307)            ; A=row of the first point - row of the second point
  LD HL,$6309             ;
  SUB (HL)                ; Make it positive
  JP P,$6318              ;
  NEG                     ; A=-A
  LD ($630B),A            ; Store the row difference
  LD A,($6308)            ; A=column of the first point - column of the second
  LD HL,$630A             ; point
  SUB (HL)                ; Make it positive
  JP P,$6327              ;
  NEG                     ; A=-A
  LD HL,$630B             ; HL=row difference
  CP (HL)                 ; Is the column difference smaller than the row
                          ; difference?
  JR C,$6331              ; Jump if so
  SLA A                   ; A=2*column difference+row difference
  ADD A,(HL)              ; A=A+absolute difference of the rows
  RET                     ; Return
  ADD A,(HL)              ; A=column difference+2*row difference
  ADD A,(HL)              ; A=A+absolute difference of the rows
  RET                     ; Return

; AI movement work area
;
; Used by the routines at 636A, 6692 and 6B53.
  DEFB $00                ; Row of the AI unit
  DEFB $00                ; Column of the AI unit
  DEFW $0000              ; Work pointer
  DEFW $0000              ; Work pointer
  DEFB $00,$00            ; Direction table: (row step, column step) for no
  DEFB $FF,$FF            ; move, then the eight neighbours (up-left, up,
  DEFB $FF,$00            ; up-right, left, right, down-left, down, down-right)
  DEFB $FF,$01            ;
  DEFB $00,$FF            ;
  DEFB $00,$01            ;
  DEFB $01,$FF            ;
  DEFB $01,$00            ;
  DEFB $01,$01            ;
  DEFB $00,$00,$00        ; Neighbour list: up to ten entries of (row, column,
  DEFB $00,$00,$00        ; distance or score)
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;
  DEFB $00,$00,$00        ;

; List the eight neighbours of the AI unit by distance from the waypoint
;
; Used by the routine at 6692. Fills the neighbour list at 634C with the eight
; cells around the unit, each with its distance (630C) from the waypoint at
; 62D5, and sorts the list so the nearest comes first.
  LD HL,$634C             ; Point at the neighbour list
  LD ($6336),HL           ; Set the list pointer
  LD HL,$633C             ; Point at the eight directions (not the 'no move'
                          ; entry)
  LD ($6338),HL           ; Set the direction pointer
  LD HL,($62D5)           ; HL=waypoint (row, column)
  LD ($6307),HL           ; Make it the first point for the distance
                          ; calculation
  LD B,$08                ; B=8 (neighbours)
  PUSH BC                 ; Save the counter
  LD HL,($6338)           ; HL=direction pointer
  LD E,(HL)               ; E=row step
  INC HL                  ; Move to the column step
  LD D,(HL)               ; D=column step
  INC HL                  ; Move to the next direction
  LD ($6338),HL           ; Store the direction pointer
  LD HL,($6336)           ; HL=list pointer
  LD A,($6334)            ; A=unit's row
  ADD A,E                 ; Add the row step
  LD ($6309),A            ; Make it the second point's row
  LD (HL),A               ; Store it in the list
  INC HL                  ; Move to the next byte
  LD A,($6335)            ; A=unit's column
  ADD A,D                 ; Add the column step
  LD ($630A),A            ; Make it the second point's column
  LD (HL),A               ; Store it in the list
  INC HL                  ; Move to the next byte
  LD ($6336),HL           ; Store the list pointer
  CALL $630C              ; A=distance from the waypoint
  LD HL,($6336)           ; HL=list pointer
  LD (HL),A               ; Store the distance in the list
  INC HL                  ; Move to the next entry
  LD ($6336),HL           ; Store the list pointer
  POP BC                  ; Restore the counter
  DJNZ $637E              ; Loop back for all eight neighbours
  LD HL,$634C             ; Sort the neighbour list
  LD ($63BE),HL           ;
  LD A,$07                ; There are 8 entries
  LD ($63C2),A            ;
  CALL $63C3              ; Sort them by distance
  RET                     ; Return

; Sort variables
;
; Used by the routine at 63C3.
  DEFW $0000              ; Address of the list to sort
  DEFW $0000              ; Sort pointer
  DEFB $00                ; Number of entries

; Sort a list of three-byte entries
;
; Used by the routines at 636A, 6AAF and 6B53. A bubble sort that puts the
; entries of a list into order of their third byte, smallest first.
;
; On entry, 63BE holds the address of the list and 63C2 one less than the
; number of entries.
  LD A,($63C2)            ; A=number of entries
  LD B,A                  ; B=number of passes
  PUSH BC                 ; Save the pass counter
  LD A,($63C2)            ; A=number of entries
  LD B,A                  ; B=number of comparisons
  LD HL,($63BE)           ; HL=start of the list
  LD D,$00                ; Point HL at the third byte of the last entry
  LD E,B                  ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  INC HL                  ;
  INC HL                  ;
  LD ($63C0),HL           ; Store the sort pointer
  PUSH BC                 ; Save the comparison counter
  LD HL,($63C0)           ; HL=sort pointer
  LD DE,$0003             ; Compare this entry's third byte with the previous
  XOR A                   ; entry's
  LD A,(HL)               ;
  SBC HL,DE               ;
  CP (HL)                 ;
  JR NC,$6400             ; Jump if they are in order
  LD B,$03                ; B=3 (bytes to swap)
  LD HL,($63C0)           ; HL=sort pointer
  LD DE,$0003             ; Swap one byte of the two entries
  XOR A                   ;
  LD A,(HL)               ;
  SBC HL,DE               ;
  LD C,(HL)               ;
  LD (HL),A               ; Store this entry's byte in the previous entry
  ADD HL,DE               ; Move back to this entry
  LD (HL),C               ; Store the previous entry's byte here
  DEC HL                  ; Move to the next byte down
  LD ($63C0),HL           ; Store the sort pointer
  DJNZ $63EA              ; Loop back for all three bytes
  JR $640C                ; Jump forward
  LD HL,($63C0)           ; HL=sort pointer
  LD DE,$0003             ; Move back to the previous entry
  XOR A                   ;
  SBC HL,DE               ;
  LD ($63C0),HL           ; Store the sort pointer
  POP BC                  ; Restore the comparison counter
  DJNZ $63DA              ; Loop back for the next pair
  POP BC                  ; Restore the pass counter
  DJNZ $63C7              ; Loop back for the next pass
  RET                     ; Return

; Map scan pointer for the Operatives' turn
;
; Used by the routine at 6415.
  DEFB $00,$00

; Play the Operatives' turn
;
; Used by the routine at 617C. The computer plays every Operative in the order
; in which they appear on the map, scanning from the top left. A unit is played
; if it belongs to the side whose turn it is and has at least 2 action points
; (8CDB). Its turn is played by 64D3, and whatever action points it has left
; afterwards are lost.
  LD HL,$C350             ; Start at the top left of the map
  LD ($6413),HL           ; Set the scan pointer
  LD HL,($6413)           ; HL=scan pointer
  LD A,(HL)               ; A=map code
  LD ($8765),A            ; Store it as the map code under the cursor
  CP $C8                  ; Is it a unit?
  JR C,$6482              ; Jump if not
  CALL $8CDB              ; Is it a unit of the current side with action points
                          ; left?
  JR Z,$6482              ; Jump if not
  LD A,($8765)            ; A=unit code
  LD ($8BDE),A            ; Make it the current unit
  CALL $87DE              ; Point IX at the unit's record
  LD ($93AA),IX           ; Store the address of its record
  LD A,(IX+$07)           ; A=unit's action points
  CP $02                  ; Does it have at least 2?
  JR C,$6482              ; Jump if not
  LD HL,$0000             ; Cursor at the top left of the window
  LD ($84DE),HL           ; Set the cursor position
  LD HL,($6413)           ; HL=unit's map address
  LD ($6499),HL           ; Store it
  CALL $8CBC              ; Get the unit's row and column
  CALL $8D1C              ; Centre the map window on the unit
  CALL $8DA3              ; Remember the unit's position and action points
  CALL $9400              ; Check whether the unit is burdened
  CALL $950E              ; Check whether the unit is wounded
  CALL $8E26              ; Show the unit's panel
  LD HL,$649B             ; Clear the path history (649B)
  LD (HL),$FF             ;
  LD DE,$649C             ;
  LD BC,$0033             ;
  LDIR                    ;
  LD HL,($8BDC)           ; HL=unit's position
  LD ($649B),HL           ; Make it the first entry of the path history
  LD HL,$649D             ; Point at the next free entry
  LD ($64D1),HL           ;
  CALL $64D3              ; Play the unit's turn
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,$00                ; A=0
  LD (IX+$07),A           ; Take away any action points the unit has left
  LD HL,($6413)           ; HL=scan pointer
  INC HL                  ; Move to the next cell
  LD ($6413),HL           ; Store the scan pointer
  LD DE,$D2F0             ; Has the scan reached the end of the map (54000)?
  XOR A                   ;
  SBC HL,DE               ;
  LD A,H                  ; Jump back if not
  OR A                    ;
  JR NZ,$641B             ;
  LD A,L                  ;
  OR A                    ;
  JR NZ,$641B             ;
  RET                     ; Return

; AI unit variables and path history
;
; Used by the routines at 6415, 6692 and 6AAF.
  DEFB $00                ; Zone the AI unit is in
  DEFW $0000              ; Map address of the AI unit
  DEFB $00,$00            ; Path history: the cells the unit has visited this
  DEFB $00,$00            ; turn (row, column), ending with 255
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFW $0000              ; Path history pointer

; Play one Operative's turn
;
; Used by the routine at 6415. The unit first looks for enemies it can see
; (69E7).
;
; If it can see none, it chooses a zone to head for. Every zone is scored by
; the Raiders in it (68BD), each score is weighted by how close the zone is to
; the unit's own zone (6956), and the zone with the best score wins. If no zone
; scores anything the unit does nothing. Otherwise it walks towards the
; waypoint that leads to the chosen zone (62D9), or, once it is in that zone,
; towards the nearest Raider in it (6AAF), one step at a time (6692), until it
; runs out of action points, sees an enemy, or is blocked.
;
; If it can see an enemy (65A0), it fires a snap shot at a random visible enemy
; whenever it has at least 3 more action points than the shot costs. Otherwise
; it takes cover: it steps to the neighbouring cell from which the fewest
; enemies can be seen (6B53), and keeps doing so until no enemy is in sight or
; it runs out of action points. If it is already in the best cell, it fires as
; long as it can afford the bare cost of a shot.
  CALL $69E7              ; Find the enemies the unit can see
  LD A,($6996)            ; A=first entry of the visible enemy list
  CP $FF                  ; Is the list empty?
  JP NZ,$65A0             ; Jump if not
  CALL $68BD              ; Score the zones by the Raiders in them
  LD DE,($8BDC)           ; DE=unit's position
  CALL $62A4              ; A=unit's zone
  LD ($6952),A            ; Store it
  LD B,$28                ; B=40 (zones)
  LD HL,$6893             ; Point at the zone scores
  LD ($6336),HL           ; Set the pointer
  PUSH BC                 ; Save the counter
  LD A,$28                ; A=zone number (0-39)
  SUB B                   ; A=zone number (0-39)
  LD ($6953),A            ; Store it as the zone being scored
  CALL $6956              ; A=closeness factor for this zone
  LD B,A                  ; B=closeness factor
  LD HL,($6336)           ; HL=pointer to the zone's score
  LD C,(HL)               ; C=zone's score
  LD A,$00                ; A=0
  ADD A,C                 ; A=score*closeness factor
  DJNZ $6504              ; Loop back until B is zero
  LD (HL),A               ; Store the weighted score
  INC HL                  ; Move to the next zone
  LD ($6336),HL           ; Store the pointer
  POP BC                  ; Restore the counter
  DJNZ $64F3              ; Loop back for all 40 zones
  LD A,$00                ; A=0
  LD ($62D8),A            ; Target zone 0 by default
  LD ($6336),A            ; Best score so far 0 (6336 is used as a work byte)
  LD B,$28                ; B=40
  LD HL,$6893             ; Point at the weighted scores
  LD C,(HL)               ; C=weighted score
  LD A,($6336)            ; A=best score so far
  CP C                    ; Is this score better?
  JR NC,$652D             ; Jump if not
  LD A,C                  ; A=this score
  LD ($6336),A            ; Make it the best score so far
  LD A,$28                ; A=zone number
  SUB B                   ;
  LD ($62D8),A            ; Make it the target zone
  INC HL                  ; Move to the next zone
  DJNZ $651C              ; Loop back for all 40 zones
  LD A,($6336)            ; A=best score
  OR A                    ; Is it 0?
  RET Z                   ; Return if so (no Raiders worth chasing)
  LD DE,($8BDC)           ; DE=unit's position
  CALL $62A4              ; A=unit's zone
  LD ($62D7),A            ; Store it
  LD HL,$62D8             ; HL=target zone
  CP (HL)                 ; Is the unit already in the target zone?
  JR Z,$6579              ; Jump if so
  CALL $62D9              ; Find the waypoint that leads to the target zone
  CALL $6692              ; Take one step towards the waypoint
  RET Z                   ; Return if the unit could not move
  CP $01                  ; Is the unit out of action points or dead?
  RET Z                   ; Return if so
  CALL $69E7              ; Look for visible enemies again
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  JR NC,$6565             ; Jump if so
  LD A,($6996)            ; A=first entry of the visible enemy list
  CP $FF                  ; Is it empty?
  JP NZ,$65A0             ; Jump if not (an enemy is in sight)
  LD HL,($8BDC)           ; HL=unit's position
  LD DE,($62D5)           ; DE=waypoint
  XOR A                   ; Has the unit reached the waypoint?
  SBC HL,DE               ;
  LD A,H                  ;
  OR A                    ;
  JR NZ,$6548             ;
  LD A,L                  ;
  OR A                    ;
  JR NZ,$6548             ; Jump back to take another step if not
  JR $6535                ; Jump back to find the next waypoint
  CALL $6AAF              ; Find the nearest Raider in the target zone
  LD HL,($6996)           ; HL=Raider's position
  LD ($62D5),HL           ; Make it the waypoint
  CALL $6692              ; Take one step towards it
  RET Z                   ; Return if the unit could not move
  CP $01                  ; Is the unit out of action points or dead?
  RET Z                   ; Return if so
  CALL $69E7              ; Look for visible enemies
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  JR NC,$6582             ; Jump back if so
  LD A,($6996)            ; A=first entry of the visible enemy list
  CP $FF                  ; Is it empty?
  JR NZ,$65A0             ; Jump if not
  JR $6582                ; Jump back to take another step
; An enemy is in sight.
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  CALL $87FB              ; Point IX at its object record
  LD ($8108),IX           ; Store the address of the weapon's record
  LD IY,($93AA)           ; IY=address of the unit's record
  LD A,(IY+$06)           ; A=unit's maximum action points
  LD B,(IX+$07)           ; B=weapon's snap shot rate
  CALL $7A8A              ; C=snap shot cost (8*maximum action points/snap shot
                          ; rate)
  LD A,C                  ; A=snap shot cost plus a margin of 3 action points
  INC A                   ;
  INC A                   ;
  INC A                   ;
  LD ($668B),A            ; Store the cost plus margin
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$07)           ; A=unit's action points
  LD HL,$668B             ; HL=cost plus margin
  CP (HL)                 ; Has the unit enough action points to fire?
  JR C,$663F              ; Jump if not
  LD HL,($84DE)           ; Save the cursor position
  LD ($668C),HL           ; Set saved cursor position to cursor position
  LD HL,($82B8)           ; Save the window origin
  LD ($668E),HL           ; Set saved window origin to window origin
  LD HL,($8BDC)           ; Save the target cell
  LD ($6690),HL           ; Set saved target cell to target cell
  CALL $98BC              ; Enter fire mode
  CALL $7A48              ; A=random number below the number of visible enemies
  SLA A                   ; A=2*A
  LD D,$00                ; DE=offset of the enemy in the list
  LD E,A                  ;
  LD HL,$6996             ; Point at the visible enemy list
  ADD HL,DE               ; Point at the chosen enemy
  LD A,(HL)               ; A=enemy's row
  LD ($82B8),A            ; Put it in the window origin
  INC HL                  ; Move to the column
  LD A,(HL)               ; A=enemy's column
  LD ($82B9),A            ; Put it in the window origin
  LD HL,$0808             ; Cursor position (row 8, column 8): the target, as
                          ; pixel coordinates in the window
  LD ($84DE),HL           ; Set the cursor position
  CALL $813F              ; Show the fire panel
  LD A,$01                ; Signal that the computer is firing
  LD ($9C26),A            ; Set 'computer is firing' flag
  CALL $99B4              ; Fire a snap shot
  LD A,$00                ; Clear the 'computer is firing' flag
  LD ($9C26),A            ; Set 'computer is firing' flag
  LD HL,($668C)           ; Restore the cursor position
  LD ($84DE),HL           ; Set cursor position to saved cursor position
  LD HL,($668E)           ; Restore the window origin
  LD ($82B8),HL           ; Set window origin to saved window origin
  LD HL,($6690)           ; Restore the target cell
  LD ($8BDC),HL           ; Set target cell to saved target cell
  LD A,$00                ; A=0
  LD ($80FF),A            ; Leave fire mode
  LD A,$0A                ; Restore the normal cursor limits
  LD ($863E),A            ;
  LD A,$00                ;
  LD ($863F),A            ;
  LD HL,$D2F0             ; Use the normal tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  CALL $843C              ; Draw the map window
  CALL $8E26              ; Show the unit's panel
  JP $64D3                ; Start the unit's turn again (it may fire again)
  CALL $6B53              ; Look for a better cell nearby
  LD A,($6B52)            ; A=1 if the unit is already in the best cell
  OR A                    ; Is the unit already in the best cell?
  JR Z,$665C              ; Jump if not
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$07)           ; A=unit's action points
  ADD A,$03               ; Add 3
  LD HL,$668B             ; HL=cost plus margin
  CP (HL)                 ; Can the unit afford a shot without the margin?
  RET C                   ; Return if not (its turn is over)
  CALL $69E7              ; Look for visible enemies again
  JP $65CF                ; Jump back to fire
  LD A,$01                ; A=1
  LD ($668A),A            ; Signal 'aim for the best neighbour'
  LD HL,($634C)           ; HL=best cell
  LD ($62D5),HL           ; Make it the waypoint
  CALL $6692              ; Take one step towards it
  LD HL,$668A             ; Clear the flag
  LD (HL),$00             ; Set AI 'aim for the best neighbour' flag to 0
  RET Z                   ; Return if the unit could not move
  CP $01                  ; Is the unit out of action points or dead?
  RET Z                   ; Return if so
  CALL $69E7              ; Look for visible enemies
  LD A,($6996)            ; A=first entry of the list
  CP $FF                  ; Is it empty?
  JR NZ,$663F             ; Jump back if not
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  CALL NC,$8D62           ; If so, put it back where it started this move
  RET                     ; Return

; AI step variables
;
; Used by the routines at 64D3 and 6692.
  DEFB $00                ; 'Aim for the best neighbour' flag
  DEFB $00                ; Snap shot cost plus a margin of 3
  DEFW $0000              ; Saved cursor position
  DEFW $0000              ; Saved window origin
  DEFW $0000              ; Saved target cell

; Take one step towards the waypoint
;
; Used by the routine at 64D3. The eight neighbouring cells are tried in order
; of their distance from the waypoint (636A). A cell is skipped if moving there
; is not possible (789C) or if the unit has already been there this turn (the
; path history at 649B). When the 'aim for the best neighbour' flag is set (the
; unit is taking cover), the path history is ignored but cells holding another
; unit are skipped. The routine stops at once if the unit cannot afford the
; move to the nearest cell.
;
; When a move is made, the unit's record and the map are updated, opportunity
; fire is checked (A19E), and the new cell is added to the path history.
;
; O:A 1 if the unit could not afford the move or was blocked; 2 if it moved and
;     is still alive
  LD HL,($8BDC)           ; HL=unit's position
  LD ($6334),HL           ; Store it
  CALL $636A              ; List the neighbours by distance from the waypoint
  LD B,$08                ; B=8 (neighbours)
  LD HL,$634C             ; Point at the neighbour list
  LD ($6336),HL           ; Set the pointer
  PUSH BC                 ; Save the counter
  LD HL,($6336)           ; HL=pointer
  LD A,(HL)               ; A=neighbour's row
  LD ($8BDC),A            ; Make it the target cell's row
  INC HL                  ; Move to the column
  LD A,(HL)               ; A=neighbour's column
  LD ($8BDD),A            ; Make it the target cell's column
  INC HL                  ; Skip the distance
  INC HL                  ; Move to the next neighbour
  LD ($6336),HL           ; Store the pointer
  LD HL,($8BDC)           ; HL=target cell
  LD ($679F),HL           ; Save it
  LD A,$00                ; A=0
  LD ($8590),A            ; Assume a diagonal move
  LD A,($6334)            ; A=unit's row
  LD HL,$8BDC             ; HL=target row
  CP (HL)                 ; Is the row the same?
  JR Z,$66D5              ; Jump if so (a straight move)
  LD A,($6335)            ; A=unit's column
  INC HL                  ; Point at the target column
  CP (HL)                 ; Is the column the same?
  JR Z,$66D5              ; Jump if so (a straight move)
  LD A,$01                ; A=1
  LD ($8590),A            ; Flag a diagonal move
  CALL $789C              ; Check whether the unit can move there
  LD HL,($679F)           ; HL=target cell
  LD ($8BDC),HL           ; Restore it
  LD A,($668A)            ; A='aim for the best neighbour' flag
  OR A                    ; Is it set?
  JR Z,$66EC              ; Jump if not
  LD HL,($82C0)           ; HL=map address of the target cell
  LD A,(HL)               ; A=map code there
  CP $C8                  ; Is it a unit?
  JR NC,$6728             ; Jump if so (try the next neighbour)
  LD A,($8BE1)            ; A=movement status
  CP $02                  ; Is it 2 (not enough action points)?
  JR Z,$672F              ; Jump if so
  LD A,($668A)            ; A='aim for the best neighbour' flag
  OR A                    ; Is it set?
  JR NZ,$6721             ; Jump if so
  LD B,$18                ; B=24 (path history entries)
  LD HL,$649B             ; Point at the path history
  LD ($6338),HL           ; Set the pointer
  LD A,(HL)               ; A=row of the visited cell
  CP $FF                  ; Is it the end of the history?
  JR Z,$6721              ; Jump if so
  LD D,(HL)               ; D=row of the visited cell
  LD A,($8BDC)            ; A=target row
  CP D                    ; Do they match?
  JR NZ,$6717             ; Jump if not
  INC HL                  ; Move to the column
  LD D,(HL)               ; D=column of the visited cell
  LD A,($8BDD)            ; A=target column
  CP D                    ; Do they match?
  JR NZ,$6717             ; Jump if not
  JR $6728                ; The unit has been here before: try the next
                          ; neighbour
  LD HL,($6338)           ; HL=pointer
  INC HL                  ; Move to the next visited cell
  INC HL                  ;
  LD ($6338),HL           ; Store the pointer
  DJNZ $6701              ; Loop back for every visited cell
  LD A,($8BE1)            ; A=movement status
  CP $05                  ; Is it 5 (the move is possible)?
  JR Z,$673C              ; Jump if so
  POP BC                  ; Restore the counter
  DEC B                   ; Decrease it
  JP NZ,$66A3             ; Jump back to try the next neighbour
  JR $6730                ; Jump forward (no neighbour would do)
  POP BC                  ; Restore the counter
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  CALL NC,$8D62           ; If so, put it back where it started this move
  LD A,$01                ; A=1
  OR A                    ; Reset the zero flag
  RET                     ; Return
; The unit moves.
  POP BC                  ; Restore the counter
  LD HL,($679F)           ; HL=target cell
  LD ($8BDC),HL           ; Restore it
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$07)           ; A=unit's action points
  LD HL,$8BE0             ; HL=movement cost
  SUB (HL)                ; Take it away
  LD (IX+$07),A           ; Store the action points left
  LD HL,$8BE0             ; HL=movement cost
  ADD A,(HL)              ; A=action points before the move (the action points
                          ; left plus the cost)
  LD (IX+$22),A           ; Store as the action points the unit has spent this
                          ; turn
  LD HL,($6499)           ; HL=map address of the unit's old cell
  LD A,(IX+$14)           ; A=map code under the unit
  LD (HL),A               ; Put it back in the old cell
  LD HL,($82C0)           ; HL=map address of the new cell
  LD ($6499),HL           ; Store it
  LD A,(HL)               ; A=map code in the new cell
  LD (IX+$14),A           ; Remember it as the map code under the unit
  LD A,($8BDE)            ; A=unit code
  LD (HL),A               ; Put the unit in the new cell
  CALL $8D1C              ; Centre the map window on the unit
  CALL $8EC8              ; Show the unit's action points and protection
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  CALL C,$8DA3            ; If not, remember the unit's position and action
                          ; points
  CALL $A19E              ; Let the Raiders take opportunity fire at the unit
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$09)           ; A=unit's constitution
  OR A                    ; Is the unit dead?
  RET Z                   ; Return if so
  LD HL,($64D1)           ; HL=path history pointer
  LD A,($8BDC)            ; Add the new cell to the path history
  LD (HL),A               ;
  INC HL                  ;
  LD A,($8BDD)            ;
  LD (HL),A               ; Store column of the target cell at HL
  INC HL                  ; Move to the next entry
  LD ($64D1),HL           ; Store the path history pointer
  LD A,$02                ; A=2: the unit moved and is alive
  OR A                    ; Reset the zero flag
  RET                     ; Return

; AI zone scoring data
;
; Used by the routines at 64D3 and 68BD.
  DEFW $0000              ; Saved target cell
  DEFW $67A3              ; Address of the AI group's zone weights
; Zone weights for each AI group (byte 17 of an Operative's record holds 200
; plus its group number). Each group has one byte for each of the 40 zones: how
; much a Raider in that zone attracts the group's units. There is no table for
; group 0 (it would overlap the code before this block).
  DEFB $03,$00,$02,$03,$03,$03,$02,$01 ; Group 1 (the Sentry droids 220 to 222,
  DEFB $01,$01,$01,$01,$01,$01,$01,$01 ; the Androids 230 to 233, the Master
  DEFB $05,$05,$05,$05,$05,$05,$03,$05 ; droid 250 and the Patrol droid 240)
  DEFB $01,$01,$01,$01,$01,$01,$01,$01 ;
  DEFB $01,$01,$00,$01,$01,$01,$01,$01 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Group 2 (the Sentry droids 224 and
  DEFB $00,$00,$00,$00,$00,$01,$01,$03 ; 225, the Androids 235 and 236, the
  DEFB $04,$05,$05,$05,$05,$05,$03,$05 ; Master droid 251 and the Patrol droid
  DEFB $03,$02,$02,$03,$02,$04,$01,$01 ; 244)
  DEFB $01,$02,$01,$01,$01,$01,$01,$01 ;
  DEFB $01,$03,$04,$01,$01,$01,$04,$04 ; Group 3 (the Sentry droid 223, the
  DEFB $04,$04,$04,$04,$04,$03,$01,$01 ; Android 234 and the Patrol droid 243)
  DEFB $04,$05,$05,$05,$05,$05,$03,$05 ;
  DEFB $01,$01,$01,$01,$01,$01,$01,$01 ;
  DEFB $01,$01,$00,$01,$01,$01,$01,$01 ;
  DEFB $01,$01,$01,$01,$01,$01,$02,$01 ; Group 4 (the Sentry droids 226 and
  DEFB $01,$01,$01,$01,$01,$01,$01,$02 ; 227, the Androids 237 and 238, the
  DEFB $04,$05,$05,$05,$05,$05,$04,$05 ; Master droid 252 and the Patrol droids
  DEFB $03,$02,$02,$03,$02,$03,$01,$01 ; 241, 242 and 245 to 249)
  DEFB $01,$02,$01,$01,$01,$01,$01,$01 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Group 5 (the Sentry droids 228 and
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; 229, the Android 239 and the Master
  DEFB $01,$03,$02,$03,$05,$03,$00,$02 ; droids 253 and 254)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Unused: a sixth table that no unit
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; uses
  DEFB $04,$05,$05,$05,$05,$05,$02,$05 ;
  DEFB $03,$02,$02,$03,$02,$03,$01,$01 ;
  DEFB $01,$01,$00,$01,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Zone scores worked out by 68BD
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFW $0000              ; Saved target cell

; Score the zones by the Raiders in them
;
; Used by the routine at 64D3. Every Raider on the map adds to the score of the
; zone it stands in. The amount added is the zone's weight for the AI unit's
; group (the table at 67A3) times a quarter of the Raider's value (byte 2 of
; its record). A Raider in no zone adds nothing.
  LD HL,($8BDC)           ; HL=target cell
  LD ($68BB),HL           ; Save it
  LD HL,$677B             ; HL=26491 (the table for group 0, if there were one)
  LD DE,$0028             ; DE=40
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$11)           ; A=unit's AI group (200+group)
  SUB $C8                 ; A=group number
  LD B,A                  ; B=group number
  ADD HL,DE               ; Point HL at the group's zone weights
  DJNZ $68D3              ; Loop back until B is zero
  LD ($67A1),HL           ; Store the address
  LD HL,$6893             ; Clear the 40 zone scores
  LD DE,$6894             ;
  LD BC,$0027             ;
  LD (HL),$00             ;
  LDIR                    ;
  LD HL,$C350             ; Start at the top left of the map
  LD ($6336),HL           ; Set the scan pointer
  LD HL,($6336)           ; HL=scan pointer
  LD A,(HL)               ; A=map code
  CP $C8                  ; Is it a unit?
  JR C,$6932              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  OR A                    ; Is it a Raider?
  JR NZ,$6932             ; Jump if not
  LD HL,($6336)           ; HL=scan pointer
  CALL $8CBC              ; Get the Raider's row and column
  LD DE,($8BDC)           ; DE=Raider's position
  CALL $62A4              ; A=Raider's zone
  CP $FF                  ; Is the Raider in no zone?
  JR Z,$6932              ; Jump if so
  LD HL,$6893             ; Point at the zone scores
  LD D,$00                ; Point at this zone's score
  LD E,A                  ;
  ADD HL,DE               ;
  LD ($6338),HL           ; Store the pointer
  LD HL,($67A1)           ; HL=group's zone weights
  ADD HL,DE               ; Point at this zone's weight
  LD A,(HL)               ; A=weight
  OR A                    ; Is it 0?
  JR Z,$6932              ; Jump if so
  LD B,A                  ; B=weight
  LD C,(IX+$02)           ; C=Raider's value
  SRL C                   ; C=Raider's value/4
  SRL C                   ;
  LD A,$00                ; A=0
  ADD A,C                 ; A=weight*value/4
  DJNZ $692A              ; Loop back until B is zero
  LD HL,($6338)           ; HL=pointer to the zone's score
  ADD A,(HL)              ; Add the zone's score
  LD (HL),A               ; Store the new score
  LD HL,($6336)           ; HL=scan pointer
  INC HL                  ; Move to the next cell
  LD ($6336),HL           ; Store the scan pointer
  LD DE,$D2F0             ; Has the scan reached the end of the map (54000)?
  XOR A                   ;
  SBC HL,DE               ;
  LD A,H                  ;
  OR A                    ;
  JR NZ,$68EC             ; Jump back if not
  LD A,L                  ;
  OR A                    ;
  JR NZ,$68EC             ;
  LD IX,($93AA)           ; IX=address of the unit's record
  LD HL,($68BB)           ; HL=saved target cell
  LD ($8BDC),HL           ; Restore it
  RET                     ; Return

; Zone closeness variables
;
; Used by the routines at 64D3 and 6956.
  DEFB $00                ; AI unit's zone
  DEFB $00                ; Zone being scored
  DEFB $00                ; The larger of the two zone numbers
  DEFB $00                ; The smaller of the two zone numbers

; Get the closeness factor of two zones
;
; Used by the routine at 64D3. Looks up how close the zone being scored (6953)
; is to the AI unit's zone (6952) in the table at 70CA. The factor is 6 for the
; unit's own zone and from 1 (far away) to 4 (near) for the others.
;
; The table is a triangle with one row for each zone from 1 to 39, ended by
; 255; the row for zone n holds the factors for zones 0 to n-1. The routine
; counts 255 bytes from the start of the table until it has passed as many as
; the larger zone number. When both zones are 0 that count can never be reached
; until the 8-bit counter wraps round, so the routine reads on through memory;
; see the bugs page.
;
; O:A Closeness factor
  LD A,($6952)            ; A=AI unit's zone
  LD HL,$6953             ; HL=zone being scored
  CP (HL)                 ; Is the unit's zone the smaller?
  JR C,$6968              ; Jump if so
  LD ($6954),A            ; Store the unit's zone as the larger
  LD A,(HL)               ; Store the scored zone as the smaller
  LD ($6955),A            ;
  JR $696F                ; Jump forward
  LD ($6955),A            ; Store the unit's zone as the smaller
  LD A,(HL)               ; Store the scored zone as the larger
  LD ($6954),A            ;
  LD B,$00                ; B=0 (rows passed)
  LD HL,$70C9             ; Point at the closeness table
  INC HL                  ; Move to the next byte
  LD A,(HL)               ; A=byte
  CP $FF                  ; Is it the end of a row?
  JR NZ,$6974             ; Jump back if not
  INC B                   ; Count the row
  LD A,($6954)            ; A=larger zone number
  CP B                    ; Has the routine reached its row?
  JR NZ,$6974             ; Jump back if not
  LD D,$00                ; DE=smaller zone number+1
  LD A,($6955)            ;
  INC A                   ;
  LD E,A                  ;
  ADD HL,DE               ; Point at the entry for the smaller zone
  LD A,(HL)               ; A=closeness factor
  CP $FF                  ; Is it the end of the row (the two zones are the
                          ; same)?
  RET NZ                  ; Return if not
  LD A,$06                ; A=6 (the unit's own zone)
  RET                     ; Return

; Visible enemy variables
;
; Used by the routines at 64D3, 69E7 and 6AAF.
  DEFW $0000              ; Unused
  DEFW $0000              ; Map scan pointer
  DEFW $0000              ; Visible enemy list pointer
  DEFB $00,$00            ; Visible enemy list: (row, column) of each enemy the
  DEFB $00,$00            ; unit can see, ending with 255 (6AAF uses three
  DEFB $00,$00            ; bytes an entry)
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00,$00            ;
  DEFB $00                ;
  DEFB $00,$00,$00,$FF,$FF ; Unused
  DEFB $00                ; Code of the enemy being checked

; Find the enemies the unit can see
;
; Used by the routines at 64D3 and 6B53. For every Raider on the map, the
; routine traces a line from the AI unit to the Raider, one cell at a time
; (7DA9 and 7EB2). The Raider is seen if the line reaches it without passing
; through another unit or a cell whose terrain blocks the view (a terrain whose
; line-of-sight flag, byte 6 of its record, is 0). Objects do not block the
; view.
;
; The positions of the Raiders that can be seen go into the list at 6996, and
; their number goes into 7A47 (ready for picking one at random).
  LD HL,$C350             ; Start at the top left of the map
  LD ($6992),HL           ; Set the scan pointer
  LD HL,$6996             ; Point at the visible enemy list
  LD ($6994),HL           ; Set the list pointer
  LD (HL),$FF             ; Clear the list (fill it with 255)
  LD DE,$6997             ;
  LD BC,$0031             ;
  LDIR                    ;
  LD HL,($8BDC)           ; HL=AI unit's position
  LD ($68BB),HL           ; Save it
  LD A,$00                ; A=0
  LD ($7A47),A            ; No enemies seen yet
  LD HL,($6992)           ; HL=scan pointer
  LD A,(HL)               ; A=map code
  LD ($69E6),A            ; Store it
  CP $C8                  ; Is it a unit?
  JR C,$6A8F              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  OR A                    ; Is it a Raider?
  JR NZ,$6A8F             ; Jump if not
  LD HL,($6992)           ; HL=scan pointer
  CALL $8CBC              ; Get the Raider's row and column
  LD HL,$0000             ; Clear the line variables
  LD ($7D70),HL           ;
  LD ($7D72),HL           ;
  LD ($7D74),HL           ;
  LD ($7D76),HL           ;
  LD A,($68BB)            ; A=AI unit's row
  LD ($7D72),A            ; Line starts at the AI unit's row
  LD ($7D7A),A            ; Also the current row
  LD A,($68BC)            ; A=AI unit's column
  LD ($7D70),A            ; Line starts at the AI unit's column
  LD ($7D78),A            ; Also the current column
  LD A,($8BDC)            ; A=Raider's row
  LD ($7D76),A            ; Line ends at the Raider's row
  LD A,($8BDD)            ; A=Raider's column
  LD ($7D74),A            ; Line ends at the Raider's column
  CALL $7DA9              ; Set up the line
  CALL $7EB2              ; Take one step along the line
  LD A,($7D7A)            ; A=row of the current point
  LD E,A                  ; E=row
  LD A,($7D78)            ; A=column of the current point
  LD D,A                  ; D=column
  CALL $8424              ; HL=map address of the point
  LD B,(HL)               ; B=map code there
  LD A,($69E6)            ; A=code of the Raider
  CP B                    ; Has the line reached the Raider?
  JR Z,$6A7B              ; Jump if so
  LD A,(HL)               ; A=map code
  CP $C8                  ; Is it a unit (in the way)?
  JR NC,$6A8F             ; Jump if so
  CP $92                  ; Is it an object?
  JR NC,$6A52             ; Jump back to take another step if so (objects do
                          ; not block the view)
  CALL $880C              ; Point IY at the terrain's record
  LD A,(IY+$06)           ; A=terrain's line-of-sight flag
  OR A                    ; Can the unit see through it?
  JR NZ,$6A52             ; Jump back to take another step if so
  JR $6A8F                ; Jump forward (the view is blocked)
  LD A,($7D7A)            ; A=row of the Raider
  LD HL,($6994)           ; HL=list pointer
  LD (HL),A               ; Store the row
  INC HL                  ; Move to the next byte
  LD A,($7D78)            ; A=column of the Raider
  LD (HL),A               ; Store the column
  INC HL                  ; Move to the next entry
  LD ($6994),HL           ; Store the list pointer
  LD HL,$7A47             ; Count the enemy
  INC (HL)                ;
  LD HL,($6992)           ; HL=scan pointer
  INC HL                  ; Move to the next cell
  LD ($6992),HL           ; Store the scan pointer
  LD DE,$D2F0             ; Has the scan reached the end of the map (54000)?
  XOR A                   ;
  SBC HL,DE               ;
  LD A,H                  ;
  OR A                    ;
  JP NZ,$6A08             ; Jump back if not
  LD A,L                  ;
  OR A                    ;
  JP NZ,$6A08             ;
  LD HL,($68BB)           ; HL=saved position
  LD ($8BDC),HL           ; Restore the AI unit's position
  RET                     ; Return

; List pointer for the nearest Raider search
;
; Used by the routine at 6AAF.
  DEFB $00,$00

; Find the nearest Raider in the AI unit's zone
;
; Used by the routine at 64D3. Lists every Raider in the same zone as the AI
; unit, with its distance (630C), sorts the list (63C3) and leaves the nearest
; Raider first in the list at 6996.
  LD HL,$6996             ; Point at the list
  LD ($6AAD),HL           ; Set the list pointer
  LD (HL),$FF             ; Clear the list
  LD DE,$6997             ;
  LD BC,$004A             ;
  LDIR                    ;
  LD DE,($8BDC)           ; DE=AI unit's position
  CALL $62A4              ; A=AI unit's zone
  LD ($6498),A            ; Store it
  LD HL,($8BDC)           ; HL=AI unit's position
  LD ($68BB),HL           ; Save it
  LD HL,$C350             ; Start at the top left of the map
  LD ($6992),HL           ; Set the scan pointer
  LD HL,($6992)           ; HL=scan pointer
  LD A,(HL)               ; A=map code
  CP $C8                  ; Is it a unit?
  JR C,$6B20              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  OR A                    ; Is it a Raider?
  JR NZ,$6B20             ; Jump if not
  LD HL,($6992)           ; HL=scan pointer
  CALL $8CBC              ; Get the Raider's row and column
  LD DE,($8BDC)           ; DE=Raider's position
  CALL $62A4              ; A=Raider's zone
  LD HL,$6498             ; HL=AI unit's zone
  CP (HL)                 ; Is the Raider in the same zone?
  JR NZ,$6B20             ; Jump if not
  LD HL,($6AAD)           ; HL=list pointer
  LD A,($8BDC)            ; Store the Raider's row
  LD (HL),A               ;
  INC HL                  ;
  LD A,($8BDD)            ; Store the Raider's column
  LD (HL),A               ;
  INC HL                  ; Move to the distance byte
  LD ($6AAD),HL           ; Store the list pointer
  LD HL,($8BDC)           ; HL=Raider's position
  LD ($6307),HL           ; Make it the first point
  LD HL,($68BB)           ; HL=AI unit's position
  LD ($6309),HL           ; Make it the second point
  CALL $630C              ; A=distance between them
  LD HL,($6AAD)           ; HL=list pointer
  LD (HL),A               ; Store the distance
  INC HL                  ; Move to the next entry
  LD ($6AAD),HL           ; Store the list pointer
  LD HL,($6992)           ; HL=scan pointer
  INC HL                  ; Move to the next cell
  LD ($6992),HL           ; Store the scan pointer
  LD DE,$D2F0             ; Has the scan reached the end of the map (54000)?
  XOR A                   ;
  SBC HL,DE               ;
  LD A,H                  ;
  OR A                    ;
  JP NZ,$6AD5             ; Jump back if not
  LD A,L                  ;
  OR A                    ;
  JP NZ,$6AD5             ;
  LD HL,$6996             ; Sort the list
  LD ($63BE),HL           ;
  LD A,$18                ; 24 entries
  LD ($63C2),A            ;
  CALL $63C3              ; Sort it by distance
  LD HL,($68BB)           ; HL=saved position
  LD ($8BDC),HL           ; Restore the AI unit's position
  RET                     ; Return

; Best cell variables
;
; Used by the routine at 6B53.
  DEFW $0000              ; Neighbour list pointer
  DEFW $0000              ; Direction table pointer
  DEFW $0000              ; Position of the AI unit
  DEFB $00                ; 'Already in the best cell' flag

; Find the nearby cell from which the fewest enemies can be seen
;
; Used by the routine at 64D3 when the unit can see an enemy but cannot afford
; a shot. For the unit's own cell and its eight neighbours, the routine counts
; the enemies that could be seen from there (69E7), and sorts the cells by that
; count (63C3). Cells the unit cannot see through (and so could not stand in)
; count as 255.
;
; The sort puts the smallest count first, so the cell at the front of the list
; at 634C is the one from which the fewest enemies can be seen: the best cover.
; If that is the unit's own cell, the 'already in the best cell' flag is set.
  LD A,$00                ; A=0
  LD ($6B52),A            ; Clear the 'already in the best cell' flag
  LD HL,$634C             ; Point at the neighbour list
  LD ($6B4C),HL           ; Set the list pointer
  LD HL,$633A             ; Point at the direction table (starting with 'no
                          ; move')
  LD ($6B4E),HL           ; Set the direction pointer
  LD DE,($8BDC)           ; DE=AI unit's position
  LD ($6B50),DE           ; Save it
  CALL $8424              ; HL=map address of the AI unit
  LD A,(HL)               ; A=unit code
  LD (HL),$00             ; Take the unit off the map while counting
  PUSH AF                 ; Save the unit code
  PUSH HL                 ; Save the map address
  LD B,$09                ; B=9 (the unit's cell and its eight neighbours)
  PUSH BC                 ; Save the counter
  LD HL,($6B4E)           ; HL=direction pointer
  LD E,(HL)               ; E=row step
  INC HL                  ; Move to the column step
  LD D,(HL)               ; D=column step
  INC HL                  ; Move to the next direction
  LD ($6B4E),HL           ; Store the direction pointer
  LD HL,($6B4C)           ; HL=list pointer
  LD A,($6B50)            ; A=AI unit's row
  ADD A,E                 ; Add the row step
  LD (HL),A               ; Store it in the list
  LD ($8BDC),A            ; Make it the AI unit's row for the count
  LD A,($6B51)            ; A=AI unit's column
  ADD A,D                 ; Add the column step
  INC HL                  ; Move to the next byte
  LD (HL),A               ; Store it in the list
  LD ($8BDD),A            ; Make it the AI unit's column for the count
  INC HL                  ; Move to the next byte
  LD ($6B4C),HL           ; Store the list pointer
  LD DE,($8BDC)           ; DE=cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code
  CALL $880C              ; Point IY at its terrain record
  LD A,(IY+$06)           ; A=terrain's line-of-sight flag
  OR A                    ; Can the unit see through it?
  JR NZ,$6BAE             ; Jump if so
  LD B,$FF                ; B=255 (not a cell to stand in)
  JR $6BBE                ; Jump forward
  CALL $69E7              ; Count the enemies that can be seen from the cell
  LD B,$FF                ; B=255 (count-1)
  LD HL,$6994             ; Point just before the visible enemy list
  INC HL                  ; Move to the next entry
  INC HL                  ;
  INC B                   ; Count it
  LD A,(HL)               ; A=row byte
  CP $FF                  ; Is it the end of the list?
  JR NZ,$6BB6             ; Jump back if not
  LD HL,($6B4C)           ; HL=list pointer
  LD (HL),B               ; Store the count
  INC HL                  ; Move to the next entry
  LD ($6B4C),HL           ; Store the list pointer
  LD HL,($6B50)           ; HL=AI unit's real position
  LD ($8BDC),HL           ; Restore it
  POP BC                  ; Restore the counter
  DJNZ $6B76              ; Loop back for all nine cells
  POP HL                  ; Restore the map address
  POP AF                  ; Restore the unit code
  LD (HL),A               ; Put the unit back on the map
  LD HL,$634C             ; Sort the list
  LD ($63BE),HL           ;
  LD A,$08                ; There are 9 entries
  LD ($63C2),A            ;
  CALL $63C3              ; Sort them by count
  LD A,($8BDC)            ; A=AI unit's row
  LD HL,$634C             ; HL=row of the first cell in the list
  CP (HL)                 ; Are they the same?
  RET NZ                  ; Return if not
  LD A,($8BDD)            ; A=AI unit's column
  LD HL,$634D             ; HL=column of the first cell
  CP (HL)                 ; Are they the same?
  RET NZ                  ; Return if not
  LD A,$01                ; A=1
  LD ($6B52),A            ; Set the 'already in the best cell' flag
  RET                     ; Return

; AI route table
;
; Used by the routine at 62D9. For each zone there is a list that starts with
; 255 and the zone number. Then come one or more waypoints, each written as
; 254, row, column, and each followed by the zones that the waypoint leads
; towards. A unit in the zone heading for a listed zone walks to that waypoint.
  DEFB $FF,$00,$FE,$24,$0D,$01,$02,$FE
  DEFB $19,$0F,$03,$0D,$0E,$0F,$10,$19
  DEFB $1A,$22,$24,$25,$26,$27,$23,$FE
  DEFB $23,$13,$07,$08,$09,$0A,$0B,$0C
  DEFB $FE,$12,$22,$04,$05,$FE,$0B,$13
  DEFB $FF,$01,$FE,$24,$10,$FF,$02,$FE
  DEFB $29,$10,$01,$FE,$24,$1C,$07,$08
  DEFB $09,$0A,$0B,$0C,$0D,$FE,$22,$13
  DEFB $FF,$03,$FE,$13,$0E,$00,$FE,$13
  DEFB $12,$04,$FE,$0C,$1B,$05,$06,$16
  DEFB $13,$11,$14,$15,$17,$1B,$1C,$FE
  DEFB $24,$13,$01,$02,$07,$08,$09,$0A
  DEFB $0B,$0C,$0D,$FE,$1C,$28,$FF,$04
  DEFB $FE,$13,$0E,$00,$FE,$13,$18,$05
  DEFB $FE,$0C,$19,$06,$16,$13,$11,$14
  DEFB $15,$17,$1C,$1B,$1D,$1E,$1F,$20
  DEFB $18,$21,$FE,$18,$11,$FF,$05,$FE
  DEFB $13,$13,$00,$04,$FE,$0C,$1B,$06
  DEFB $16,$13,$11,$14,$15,$17,$1C,$1B
  DEFB $1D,$1E,$1F,$20,$18,$21,$FE,$1D
  DEFB $16,$02,$03,$01,$07,$08,$09,$0A
  DEFB $0B,$0C,$0D,$FE,$1B,$1B,$FF,$06
  DEFB $FE,$13,$0E,$00,$FE,$13,$12,$04
  DEFB $03,$02,$01,$07,$08,$09,$0A,$0B
  DEFB $0C,$FE,$13,$1B,$0E,$0F,$22,$24
  DEFB $23,$27,$25,$26,$10,$05,$0D,$FE
  DEFB $06,$20,$FF,$07,$FE,$24,$1B,$02
  DEFB $01,$03,$00,$04,$05,$06,$16,$0E
  DEFB $FE,$23,$1E,$08,$FE,$2C,$1D,$0B
  DEFB $FE,$26,$1E,$FF,$08,$FE,$23,$1D
  DEFB $07,$0B,$02,$01,$03,$0E,$00,$04
  DEFB $05,$06,$16,$FE,$2A,$26,$FF,$09
  DEFB $FE,$26,$1D,$07,$02,$01,$03,$00
  DEFB $04,$05,$06,$16,$0B,$FE,$2A,$23
  DEFB $FF,$0A,$FE,$24,$23,$08,$FE,$2A
  DEFB $22,$09,$07,$0B,$02,$01,$03,$00
  DEFB $04,$05,$06,$FE,$2A,$27,$FF,$0B
  DEFB $FE,$2B,$1D,$07,$02,$01,$03,$00
  DEFB $04,$05,$06,$FE,$2B,$2C,$FF,$0C
  DEFB $FE,$2A,$26,$0A,$09,$08,$07,$02
  DEFB $01,$03,$00,$04,$05,$06,$FE,$25
  DEFB $2B,$FF,$0D,$FE,$2C,$2C,$0B,$FE
  DEFB $25,$2A,$0C,$0A,$09,$08,$07,$02
  DEFB $01,$FE,$20,$2E,$FF,$0E,$FE,$1C
  DEFB $1B,$03,$02,$01,$07,$05,$04,$00
  DEFB $06,$16,$13,$15,$FE,$1D,$27,$FF
  DEFB $0F,$FE,$24,$2C,$0D,$0C,$0A,$09
  DEFB $08,$07,$0B,$02,$01,$FE,$1D,$3B
  DEFB $25,$24,$26,$27,$23,$FE,$16,$3B
  DEFB $22,$FE,$1C,$25,$0E,$03,$00,$04
  DEFB $05,$06,$FE,$15,$29,$10,$11,$12
  DEFB $13,$14,$15,$FE,$14,$2F,$19,$18
  DEFB $17,$1B,$16,$1C,$FE,$14,$38,$FF
  DEFB $10,$FE,$11,$12,$13,$14,$15,$FE
  DEFB $15,$2A,$FF,$11,$FE,$08,$22,$13
  DEFB $16,$06,$05,$04,$00,$1B,$1C,$1D
  DEFB $1E,$17,$18,$21,$1F,$20,$FE,$0D
  DEFB $22,$14,$15,$FE,$12,$1E,$12,$FE
  DEFB $15,$1D,$FF,$12,$FE,$12,$1D,$FF
  DEFB $13,$FE,$08,$21,$11,$10,$12,$FE
  DEFB $09,$26,$14,$FE,$09,$2B,$15,$17
  DEFB $FE,$07,$2B,$FF,$14,$FE,$08,$26
  DEFB $13,$16,$06,$05,$04,$00,$03,$02
  DEFB $01,$07,$08,$09,$1B,$1C,$1D,$21
  DEFB $1E,$1F,$20,$FE,$0D,$2B,$15,$17
  DEFB $FE,$0D,$21,$FF,$15,$FE,$0D,$2A
  DEFB $14,$11,$12,$10,$0F,$0E,$0D,$0C
  DEFB $0B,$0A,$25,$24,$26,$27,$FE,$08
  DEFB $2B,$FF,$16,$FE,$07,$2B,$10,$11
  DEFB $12,$13,$14,$15,$FE,$07,$30,$17
  DEFB $FE,$06,$1F,$06,$00,$04,$05,$03
  DEFB $02,$01,$0E,$07,$08,$09,$FE,$06
  DEFB $34,$FF,$17,$FE,$09,$2C,$11,$13
  DEFB $14,$15,$12,$10,$FE,$06,$30,$16
  DEFB $06,$00,$04,$05,$03,$02,$01,$FE
  DEFB $0D,$30,$FF,$18,$FE,$0C,$30,$17
  DEFB $13,$11,$14,$15,$12,$FE,$0E,$2F
  DEFB $19,$0F,$10,$0E,$0D,$0C,$0B,$08
  DEFB $09,$07,$03,$02,$01,$FE,$0E,$38
  DEFB $1A,$25,$24,$26,$FE,$0D,$3B,$27
  DEFB $21,$22,$23,$1F,$20,$FE,$0C,$37
  DEFB $1D,$FE,$0C,$34,$FF,$19,$FE,$0D
  DEFB $2F,$18,$1B,$17,$16,$21,$1D,$1C
  DEFB $20,$1E,$1F,$14,$15,$13,$11,$06
  DEFB $FE,$12,$34,$1A,$FE,$15,$2F,$FF
  DEFB $1A,$FE,$0D,$38,$18,$21,$1B,$17
  DEFB $1D,$1E,$1F,$20,$1C,$16,$13,$11
  DEFB $14,$15,$06,$22,$FE,$12,$33,$19
  DEFB $FE,$15,$38,$FF,$1B,$FE,$03,$35
  DEFB $1C,$1E,$20,$FE,$06,$35,$1D,$FE
  DEFB $06,$33,$16,$13,$11,$12,$14,$15
  DEFB $06,$00,$04,$05,$03,$02,$01,$FE
  DEFB $0D,$34,$FF,$1C,$FE,$04,$47,$1E
  DEFB $FE,$04,$4B,$1F,$20,$23,$27,$26
  DEFB $25,$24,$22,$21,$FE,$04,$34,$FF
  DEFB $1D,$FE,$06,$34,$1B,$16,$11,$13
  DEFB $14,$15,$06,$00,$04,$05,$FE,$0D
  DEFB $37,$FF,$1E,$FE,$03,$47,$FF,$1F
  DEFB $FE,$0D,$47,$FF,$20,$FE,$03,$4B
  DEFB $1C,$1E,$FE,$0E,$4B,$23,$27,$26
  DEFB $24,$25,$22,$FE,$0D,$4A,$FF,$21
  DEFB $FE,$0E,$42,$22,$FE,$0D,$4B,$20
  DEFB $1C,$1E,$FE,$0C,$47,$1F,$FE,$0E
  DEFB $4A,$23,$27,$26,$24,$25,$FE,$0D
  DEFB $3A,$FF,$22,$FE,$0D,$42,$21,$1F
  DEFB $20,$1E,$1C,$1D,$18,$1B,$17,$16
  DEFB $13,$15,$06,$FE,$15,$4A,$23,$FE
  DEFB $1D,$42,$24,$27,$26,$25,$FE,$16
  DEFB $3A,$FF,$23,$FE,$15,$49,$22,$FE
  DEFB $1D,$4B,$27,$26,$24,$25,$FE,$0D
  DEFB $4A,$FF,$24,$FE,$1C,$42,$22,$FE
  DEFB $2C,$44,$26,$FE,$21,$4A,$27,$23
  DEFB $1E,$1F,$20,$21,$1C,$27,$FE,$1D
  DEFB $3E,$FF,$25,$FE,$1D,$3F,$24,$22
  DEFB $27,$20,$1F,$1E,$21,$1C,$FE,$2C
  DEFB $3F,$26,$FE,$1D,$3A,$FF,$26,$FE
  DEFB $2B,$44,$24,$FE,$2B,$4B,$27,$23
  DEFB $22,$21,$16,$1F,$1E,$1C,$FE,$2C
  DEFB $3E,$FF,$27,$FE,$2C,$4A,$26,$25
  DEFB $FE,$1C,$4B,$23,$22,$1E,$1F,$20
  DEFB $21,$1C,$27,$1B,$18,$17,$16,$11
  DEFB $13,$14,$15,$06,$FE,$21,$49,$FF

; AI zone rectangles
;
; Used by the routine at 62A4. 52 rectangles, five bytes each: top row, bottom
; row (exclusive), left column, right column (exclusive), zone number. One
; rectangle has zone 255, which counts as no zone. See the AI page for a map of
; the zones.
  DEFB $0D,$18,$0B,$11,$00
  DEFB $29,$2C,$0C,$13,$01
  DEFB $25,$29,$10,$11,$01
  DEFB $23,$25,$0A,$1C,$02
  DEFB $1C,$21,$03,$0A,$FF
  DEFB $18,$23,$0A,$1C,$03
  DEFB $0D,$18,$11,$15,$04
  DEFB $0D,$18,$15,$1C,$05
  DEFB $07,$0A,$09,$0B,$06
  DEFB $03,$0D,$0B,$20,$06
  DEFB $23,$2C,$1C,$1E,$07
  DEFB $2C,$2F,$1A,$1D,$07
  DEFB $23,$25,$1E,$27,$08
  DEFB $25,$2C,$1E,$23,$09
  DEFB $25,$2C,$23,$27,$0A
  DEFB $2C,$2D,$1D,$2D,$0B
  DEFB $24,$2C,$27,$2B,$0C
  DEFB $27,$2C,$2B,$2E,$0D
  DEFB $2C,$2F,$2D,$30,$0D
  DEFB $24,$27,$2B,$31,$0D
  DEFB $1B,$23,$1C,$27,$0E
  DEFB $1B,$24,$27,$2A,$0F
  DEFB $15,$24,$2A,$3B,$0F
  DEFB $1D,$23,$3B,$3F,$25
  DEFB $15,$1B,$1C,$2A,$10
  DEFB $0D,$0F,$1C,$22,$11
  DEFB $0F,$15,$1C,$1E,$11
  DEFB $07,$0D,$20,$22,$11
  DEFB $0F,$15,$1E,$22,$12
  DEFB $07,$09,$22,$2D,$13
  DEFB $09,$12,$22,$2B,$14
  DEFB $09,$12,$2B,$2D,$15
  DEFB $12,$15,$22,$2D,$15
  DEFB $06,$07,$20,$34,$16
  DEFB $07,$0D,$2D,$34,$17
  DEFB $0D,$0E,$2D,$3B,$18
  DEFB $0E,$15,$2D,$34,$19
  DEFB $0E,$15,$34,$3B,$1A
  DEFB $03,$0D,$34,$35,$1B
  DEFB $03,$04,$35,$4C,$1C
  DEFB $04,$0D,$35,$45,$1D
  DEFB $04,$09,$45,$4B,$1E
  DEFB $09,$0D,$45,$4B,$1F
  DEFB $04,$0E,$4B,$4D,$20
  DEFB $0D,$0E,$3B,$4B,$21
  DEFB $0E,$1D,$3B,$4A,$22
  DEFB $0E,$1D,$4A,$4D,$23
  DEFB $1D,$2C,$3F,$4A,$24
  DEFB $23,$2C,$3E,$3F,$25
  DEFB $2C,$2F,$3C,$3F,$25
  DEFB $2C,$2D,$3F,$4D,$26
  DEFB $1D,$2C,$4A,$4D,$27

; AI zone closeness table
;
; Used by the routine at 6956. The routine starts reading one byte before this
; block (at 28873, the last byte of the zone rectangles). A triangle of
; factors, one row for each zone from 1 to 39, each row ended by 255 (the first
; byte is the end of the empty row for zone 0). The row for zone n holds the
; closeness factors of zones 0 to n-1: 4 for a near zone down to 1 for a far
; one.
  DEFB $FF,$03,$FF,$03,$04,$FF,$04,$04
  DEFB $04,$FF,$04,$03,$03,$04,$FF,$04
  DEFB $03,$03,$04,$04,$FF,$04,$02,$02
  DEFB $03,$04,$04,$FF,$02,$03,$04,$03
  DEFB $02,$02,$01,$FF,$02,$03,$04,$03
  DEFB $02,$02,$01,$04,$FF,$02,$03,$04
  DEFB $03,$02,$02,$01,$04,$04,$FF,$02
  DEFB $02,$03,$02,$01,$01,$01,$04,$04
  DEFB $04,$FF,$01,$02,$03,$02,$01,$01
  DEFB $01,$04,$03,$03,$03,$FF,$01,$02
  DEFB $02,$02,$01,$01,$01,$03,$04,$04
  DEFB $04,$03,$FF,$01,$01,$02,$02,$01
  DEFB $02,$01,$03,$03,$03,$03,$04,$04
  DEFB $FF,$03,$03,$03,$04,$03,$03,$03
  DEFB $02,$02,$02,$01,$02,$03,$03,$FF
  DEFB $01,$02,$02,$03,$02,$02,$01,$02
  DEFB $02,$02,$03,$03,$03,$04,$04,$FF
  DEFB $01,$01,$01,$02,$01,$02,$01,$01
  DEFB $01,$01,$01,$02,$02,$03,$03,$04
  DEFB $FF,$01,$01,$01,$01,$01,$01,$02
  DEFB $01,$01,$01,$01,$01,$01,$01,$02
  DEFB $02,$04,$FF,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$02,$02,$04,$04,$FF,$02,$01
  DEFB $01,$01,$02,$03,$03,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$02,$04
  DEFB $03,$FF,$01,$01,$01,$01,$01,$02
  DEFB $02,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$02,$03,$04,$03,$04,$FF,$01
  DEFB $01,$01,$01,$02,$02,$03,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$03
  DEFB $04,$03,$04,$04,$FF,$02,$01,$01
  DEFB $02,$03,$03,$04,$01,$01,$01,$01
  DEFB $01,$01,$01,$02,$02,$02,$03,$02
  DEFB $04,$04,$04,$FF,$01,$01,$01,$01
  DEFB $02,$02,$03,$01,$01,$01,$01,$01
  DEFB $02,$02,$03,$03,$03,$03,$02,$04
  DEFB $04,$04,$04,$FF,$01,$01,$01,$01
  DEFB $01,$02,$02,$01,$01,$01,$01,$01
  DEFB $02,$02,$03,$03,$03,$02,$01,$03
  DEFB $03,$04,$04,$04,$FF,$01,$01,$01
  DEFB $02,$01,$02,$01,$01,$01,$01,$02
  DEFB $02,$02,$03,$03,$04,$04,$03,$02
  DEFB $03,$03,$04,$03,$04,$04,$FF,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$02,$02,$02,$04,$03
  DEFB $02,$02,$03,$03,$04,$04,$04,$04
  DEFB $04,$FF,$01,$01,$01,$01,$01,$02
  DEFB $02,$01,$01,$01,$01,$01,$01,$01
  DEFB $02,$03,$02,$02,$01,$04,$04,$04
  DEFB $04,$04,$04,$04,$04,$FF,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$02,$02,$02,$03,$03,$03,$02
  DEFB $02,$04,$FF,$01,$01,$01,$01,$01
  DEFB $02,$02,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$02,$02,$03,$02,$04,$03
  DEFB $04,$04,$04,$04,$04,$04,$04,$04
  DEFB $FF,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$02
  DEFB $02,$02,$02,$02,$03,$04,$03,$FF
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$02
  DEFB $01,$01,$01,$01,$01,$01,$02,$02
  DEFB $03,$02,$03,$03,$03,$03,$03,$FF
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$02
  DEFB $01,$01,$01,$01,$01,$01,$02,$02
  DEFB $03,$02,$02,$02,$04,$02,$04,$04
  DEFB $FF,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $03,$02,$01,$01,$02,$02,$02,$03
  DEFB $03,$04,$03,$04,$03,$03,$03,$03
  DEFB $04,$04,$FF,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $02,$02,$04,$02,$01,$01,$01,$01
  DEFB $01,$02,$03,$03,$03,$03,$03,$03
  DEFB $03,$02,$04,$03,$04,$FF,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$03,$02,$01
  DEFB $01,$01,$01,$01,$01,$02,$02,$02
  DEFB $02,$02,$03,$02,$02,$04,$04,$04
  DEFB $04,$FF,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$02
  DEFB $02,$03,$02,$01,$01,$01,$01,$01
  DEFB $01,$01,$02,$02,$03,$01,$01,$01
  DEFB $02,$02,$02,$04,$04,$FF,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$02,$02,$02,$02,$04,$02,$01
  DEFB $01,$01,$01,$01,$01,$01,$02,$02
  DEFB $02,$01,$02,$01,$02,$02,$02,$04
  DEFB $03,$04,$FF,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$02,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$02,$02,$02,$03,$04,$04
  DEFB $FF,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$01,$01,$01,$01,$01,$01
  DEFB $03,$01,$01,$01,$01,$01,$01,$01
  DEFB $01,$01,$02,$02,$01,$02,$01,$02
  DEFB $02,$03,$03,$04,$04,$04,$03,$04

; Unused
;
; Zeros.
  DEFS $136

; Map scan pointer for the end-of-game check
;
; Used by the routine at 7532.
  DEFB $00,$00

; Check whether the game is over
;
; Used by the routine at 617C after each side's turn. The checks are made in
; this order:
;
; * If the turn number is 80, the Raiders lose.
; * If no Raider is on the map, the Raiders lose.
; * If the ISAAC computer at row 13, column 38 (map address C786) has been
;   destroyed, the Raiders win.
;
; Because the turn limit is checked first, destroying the computer during the
; Raiders' 80th turn still loses the game; see the bugs page. Either way the
; game ends by clearing the screen, drawing a picture (7603 or 76A8) and
; playing a tune, waiting for a key, and then resetting the Spectrum with a
; jump to address 0.
  LD A,($77B5)            ; A=turn number
  CP $50                  ; Is it turn 80?
  JR Z,$755F              ; Jump if so (the Raiders lose)
  LD HL,$C350             ; Start at the top left of the map
  LD ($7530),HL           ;
  LD HL,($7530)           ; HL=scan pointer
  LD A,(HL)               ; A=map code
  CP $C8                  ; Is it a unit?
  JR C,$7550              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  OR A                    ; Is it a Raider?
  JR Z,$7577              ; Jump if so (at least one Raider is left)
  LD HL,($7530)           ; HL=scan pointer
  INC HL                  ; Move to the next cell
  LD ($7530),HL           ; Store the scan pointer
  LD DE,$D2F0             ; Has the scan reached the end of the map (54000)?
  XOR A                   ;
  SBC HL,DE               ;
  JR NZ,$753F             ; Jump back if not
; The Raiders have lost.
  CALL $7596              ; Clear the screen
  LD HL,$76A8             ; The 'RAIDERS LOSE' picture
  LD ($75D5),HL           ;
  CALL $75D7              ; Draw it
  CALL $75A4              ; Play the end-of-game tune
  CALL $79B3              ; Wait until no key is pressed
  CALL $79CB              ; Wait for a key press
  JP $0000                ; Reset the Spectrum
  LD HL,$C786             ; HL=map address of the ISAAC computer
  LD A,(HL)               ; A=map code there
  CP $72                  ; Is it still the ISAAC computer (114)?
  RET Z                   ; Return if so (the game goes on)
; The Raiders have won.
  CALL $7596              ; Clear the screen
  LD HL,$7603             ; The 'RAIDERS WIN' picture
  LD ($75D5),HL           ;
  CALL $75D7              ; Draw it
  CALL $75A4              ; Play the end-of-game tune
  CALL $79B3              ; Wait until no key is pressed
  CALL $79CB              ; Wait for a key press
  JP $0000                ; Reset the Spectrum

; Clear the screen
;
; Used by the routines at 607C and 7532. Fills the display file and the
; attribute file with 0 (black ink on black paper).
  LD HL,$4000             ; HL=16384 (start of the display file), DE=16385,
  LD DE,$4001             ; BC=6911
  LD BC,$1AFF             ;
  LD (HL),$00             ; Clear the first byte
  LDIR                    ; Copy it to the rest of the display file and
                          ; attributes
  RET                     ; Return

; Play the end-of-game tune
;
; Used by the routine at 7532. Plays a fixed series of the game's sound
; effects.
  LD HL,$A637             ; The 'key accepted' sound
  CALL $A70F              ; Play a sound effect
  LD HL,$A66B             ; The 'no ammunition' sound
  CALL $A70F              ; Play a sound effect
  LD HL,$A6BF             ; Sound effect at A6BF
  CALL $A70F              ; Play a sound effect
  LD HL,$A6DD             ; The 'weapon loaded' sound
  CALL $A70F              ; Play a sound effect
  LD HL,$A6CD             ; The 'new turn' sound
  CALL $A70F              ; Play a sound effect
  LD B,$0C                ; B=12 (repeats)
  PUSH BC                 ; Save the counter
  LD HL,$A5FB             ; The 'shot hits' sound
  CALL $A70F              ; Play a sound effect
  POP BC                  ; Restore the counter
  DJNZ $75C4              ; Loop back 12 times
  LD HL,$A657             ; The 'unit dies' sound
  CALL $A70F              ; Play a sound effect
  RET                     ; Return

; End-of-game picture pointer
;
; Used by the routine at 75D7.
  DEFW $0000

; Draw an end-of-game picture
;
; Used by the routine at 7532. The picture is 165 map codes (11 rows of 15),
; drawn with the map's own tile graphics. The routine writes 15 tiles on each
; row, but the map window and its border are only 11 tiles wide, so the
; right-hand part spills into the side panel.
;
; On entry, 75D5 holds the address of the picture.
  LD HL,$0000             ; Start at the top left of the map window
  LD ($82BA),HL           ;
  LD B,$A5                ; B=165 (tiles)
  PUSH BC                 ; Save the counter
  LD HL,($75D5)           ; HL=picture pointer
  LD A,(HL)               ; A=next map code
  INC HL                  ; Move the pointer on
  LD ($75D5),HL           ; Store it
  CALL $779C              ; Draw the tile
  LD A,($82BB)            ; A=tile column
  INC A                   ; Move one column right
  LD ($82BB),A            ; Store it
  CP $0F                  ; Has the row of 15 tiles been drawn?
  JR NZ,$75FF             ; Jump if not
  LD A,$00                ; A=0
  LD ($82BB),A            ; Back to the first column
  LD HL,$82BA             ; HL=tile row
  INC (HL)                ; Move down a row
  POP BC                  ; Restore the counter
  DJNZ $75DF              ; Loop back for all 165 tiles
  RET                     ; Return

; 'RAIDERS WIN' picture
;
; Used by the routine at 7532. 165 map codes (11 rows of 15 tiles).
  DEFB $0A,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$0B
  DEFB $01,$04,$0B,$0A,$0B,$07,$04,$0B,$04,$02,$04,$0B,$0A,$0B,$01
  DEFB $01,$01,$0C,$0F,$10,$01,$01,$01,$0F,$19,$01,$0C,$09,$0B,$01
  DEFB $01,$03,$03,$03,$03,$03,$03,$0C,$03,$02,$03,$03,$09,$0C,$01
  DEFB $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01
  DEFB $01,$00,$6E,$72,$7D,$7D,$7D,$7D,$7D,$7D,$7D,$72,$70,$00,$01
  DEFB $01,$00,$6E,$7D,$06,$06,$06,$07,$04,$0B,$04,$7D,$70,$00,$01
  DEFB $01,$00,$6E,$7D,$01,$01,$01,$01,$01,$01,$01,$7D,$70,$00,$01
  DEFB $01,$00,$6E,$7D,$09,$08,$0C,$08,$03,$09,$05,$7D,$70,$00,$01
  DEFB $01,$00,$6E,$72,$7D,$7D,$7D,$7D,$7D,$7D,$7D,$72,$70,$00,$01
  DEFB $09,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$0C

; 'RAIDERS LOSE' picture
;
; Used by the routine at 7532. 165 map codes (11 rows of 15 tiles).
  DEFB $0A,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$0B
  DEFB $01,$04,$0B,$0A,$0B,$07,$04,$0B,$04,$02,$04,$0B,$0A,$0B,$01
  DEFB $01,$01,$0C,$0F,$10,$01,$01,$01,$0F,$19,$01,$0C,$09,$0B,$01
  DEFB $01,$03,$03,$03,$03,$03,$03,$0C,$03,$02,$03,$03,$09,$0C,$01
  DEFB $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01
  DEFB $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01
  DEFB $01,$00,$00,$06,$00,$0A,$0B,$0A,$0B,$04,$02,$00,$00,$00,$01
  DEFB $01,$00,$00,$01,$00,$01,$01,$09,$0B,$0F,$19,$00,$00,$00,$01
  DEFB $01,$00,$00,$03,$02,$09,$0C,$09,$0C,$03,$02,$00,$00,$00,$01
  DEFB $01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01
  DEFB $09,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$02,$0C

; Check whether the Raiders' reinforcements are due
;
; Used by the routine at 6144 once a game turn. While any of the three defence
; lasers (map code 42) on row 45 of the map, at columns 27, 46 and 61 (map
; addresses D17B, D18E and D19D), is still standing, nothing happens.
;
; Once all three are destroyed, every Raider whose arrival turn is 100 or more
; gets a real arrival turn: the current turn plus (arrival turn - 100). Three
; Raiders are set up this way: Topper Henley and Obiwan Kenobi (arrival turn
; 102, so they arrive two turns later) and Zeera Camay (104, four turns later).
; They then land on the map at the start of that turn (9E63). The arrival turn
; 255 of a Raider left out by the difficulty level is changed in the same way;
; see the bugs page.
  LD A,($D17B)            ; A=map code at row 45, column 27
  CP $2A                  ; Is the defence laser still there?
  RET Z                   ; Return if so
  LD A,($D18E)            ; A=map code at row 45, column 46
  CP $2A                  ; Is the defence laser still there?
  RET Z                   ; Return if so
  LD A,($D19D)            ; A=map code at row 45, column 61
  CP $2A                  ; Is the defence laser still there?
  RET Z                   ; Return if so
  LD B,$37                ; B=55 (units)
  LD A,$C8                ; Start with unit 200
  LD ($8BDE),A            ;
  PUSH BC                 ; Save the counter
  LD A,($8BDE)            ; A=unit code
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  OR A                    ; Is it a Raider?
  JR NZ,$7786             ; Jump if not
  LD A,(IX+$1D)           ; A=unit's arrival turn
  CP $64                  ; Is it 100 or more (a reinforcement)?
  JR C,$7786              ; Jump if not
  LD A,(IX+$1D)           ; A=arrival turn
  SUB $64                 ; Take away 100
  LD HL,$77B5             ; Add the current turn
  ADD A,(HL)              ;
  LD (IX+$1D),A           ; Set the unit's arrival turn
  LD HL,$8BDE             ; Move to the next unit
  INC (HL)                ; Increment code of the current unit
  POP BC                  ; Restore the counter
  DJNZ $7766              ; Loop back for all 55 units
  RET                     ; Return

; Scores
;
; The routine at 9D66 adds to these scores whenever a unit is killed or a piece
; of terrain destroyed, but nothing ever reads them; see the trivia page.
  DEFW $0000              ; Raiders' score
  DEFW $0000              ; Operatives' score
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Unused
  DEFW $D2F0              ; Address of the tile graphic table in use (D2F0
                          ; normally, D5F0 in fire mode)

; Draw a map tile
;
; Used by many routines. Draws the 16x16 tile for a map code at a position in
; the map window. Each entry in the tile graphic table (normally D2F0) is three
; bytes: the address of the tile's four characters (32 bytes) and the attribute
; byte.
;
;   A Map code
; I:#R33466 Tile position (row, column) in the map window
  LD D,$00                ; DE=map code
  LD E,A                  ;
  LD HL,($779A)           ; HL=address of the tile graphic table
  ADD HL,DE               ; HL=table+code (the entries are 3 bytes each)
  ADD HL,DE               ; HL=table+2*code
  ADD HL,DE               ; HL=table+3*code
  LD E,(HL)               ; E=low byte of the graphic address
  INC HL                  ; Move to the high byte
  LD D,(HL)               ; D=high byte
  INC HL                  ; Move to the attribute
  LD A,(HL)               ; A=attribute
  EX DE,HL                ; HL=graphic address
  LD ($5C36),HL           ; Point CHARS at the tile's characters
  LD ($82BF),A            ; Set the print attribute
  CALL $83F6              ; Draw the tile
  RET                     ; Return

; Turn number
;
; Incremented at the start of each game turn by 617C. The game ends when it
; reaches 80 (7532).
  DEFB $00

; Play the Raiders' turn
;
; Used by the routine at 617C. The player moves the cursor around the map
; (84E8) and presses a key:
;
; +-----+---------------------------------------------------------+
; | Key | Action                                                  |
; +-----+---------------------------------------------------------+
; | 0   | End the turn                                            |
; | J   | Centre the map window on the cursor (8D19)              |
; | N   | Select the next unit with action points left (8C67)     |
; | I   | Show information about the unit under the cursor (A452) |
; | S   | Select the unit under the cursor and control it (77E6)  |
; +-----+---------------------------------------------------------+
;
; Cursor movement (Q, W, E, A, D, Z, X and C) is handled inside 84E8.
  CALL $84E8              ; Wait for a key, moving the cursor if a direction
                          ; key is pressed
  LD A,($84E4)            ; A=key code
  CP $23                  ; Is it '0' (end the turn)?
  JR Z,$77DF              ; Jump if so
  CP $09                  ; Is it 'J' (centre)?
  CALL Z,$8D19            ; Centre the map window on the cursor if so
  LD A,($84E4)            ; A=key code
  CP $08                  ; Is it 'N' (next unit)?
  CALL Z,$8C67            ; Select the next unit if so
  LD A,($84E4)            ; A=key code
  CP $12                  ; Is it 'I' (information)?
  CALL Z,$A452            ; Show information about the unit under the cursor if
                          ; so
  LD A,($84E4)            ; A=key code
  CP $1E                  ; Is it 'S' (select)?
  CALL Z,$77E6            ; Select the unit under the cursor if so
  JR $77B6                ; Jump back for the next key
  LD HL,$A637             ; Make the 'key accepted' sound
  CALL $A70F              ; Call it to end the turn
  RET                     ; Return

; Select and control the unit under the cursor
;
; Used by the routine at 77B6 when S is pressed. Nothing happens unless the
; cursor is on a unit of the player's side with action points left, which has
; not set opportunity fire this turn (bit 7 of its flags) and has not been
; deactivated by a droid key (bit 4).
;
; The selected unit's panel is shown and the unit is controlled by 9653 until
; it has no action points left, is killed, or the player presses K. While the
; unit is selected it flashes: it is drawn for a while and then blanked out for
; a while.
;
; If the unit holds a cup of coffee and has all its action points, the player
; is first asked whether it should drink it (A551).
  LD A,($8765)            ; A=map code under the cursor
  CP $C8                  ; Is it a unit?
  RET C                   ; Return if not
  CALL $8CDB              ; Is it a unit of the current side with action points
                          ; left?
  RET Z                   ; Return if not
  LD A,($8765)            ; A=unit code
  LD ($8BDE),A            ; Make it the current unit
  CALL $87DE              ; Point IX at the unit's record
  LD ($93AA),IX           ; Store the address of its record
  BIT 7,(IX+$27)          ; Has the unit set opportunity fire?
  RET NZ                  ; Return if so
  BIT 4,(IX+$27)          ; Has the unit been deactivated by a droid key?
  RET NZ                  ; Return if so
  CALL $8D19              ; Centre the map window on the cursor
  LD HL,$A6E9             ; Make the 'unit selected' sound (A6E9)
  CALL $A70F              ; Play a sound effect
  CALL $A551              ; Offer the unit a drink if it holds a cup of coffee
  CALL $9400              ; Check whether the unit is burdened
  CALL $950E              ; Check whether the unit is wounded
  CALL $8E26              ; Show the unit's panel
  CALL $8D02              ; Remember the cursor position and the unit's map
                          ; address
  CALL $8DA3              ; Remember the unit's position and action points
  CALL $843C              ; Draw the map window
  LD B,$50                ; B=80 (delay loop: show the unit for a while)
  PUSH BC                 ; Save the counter
  CALL $9653              ; Read a key and carry out the unit's action
  CALL $8D02              ; Remember the cursor position and the unit's map
                          ; address
  JR NZ,$7871             ; Jump if the action ended the unit's control
  LD IX,($93AA)           ; IX=address of the unit's record
  BIT 7,(IX+$27)          ; Has the unit set opportunity fire?
  JR NZ,$7871             ; Jump if so
  CALL $8587              ; Pause
  POP BC                  ; Restore the counter
  DJNZ $7827              ; Loop back
  LD A,$00                ; A=0 (black ink on black paper)
  LD ($82BF),A            ; Set the print attribute
  LD HL,$D8EF             ; Point CHARS at the blank floor tile (D8EF)
  LD ($5C36),HL           ;
  LD HL,($84DE)           ; HL=cursor position
  LD ($82BA),HL           ; Make it the tile position
  CALL $83F6              ; Blank out the unit
  LD B,$28                ; B=40 (delay loop: keep it blank for a while)
  PUSH BC                 ; Save the counter
  CALL $9653              ; Read a key and carry out the unit's action
  CALL $8D02              ; Remember the cursor position and the unit's map
                          ; address
  JR NZ,$7871             ; Jump if the action ended the unit's control
  LD IX,($93AA)           ; IX=address of the unit's record
  BIT 7,(IX+$27)          ; Has the unit set opportunity fire?
  JR NZ,$7871             ; Jump if so
  CALL $8587              ; Pause
  POP BC                  ; Restore the counter
  DJNZ $7856              ; Loop back
  JR $7822                ; Jump back to show the unit again
  POP BC                  ; Discard the counter
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$07)           ; A=unit's action points
  CP $01                  ; Is there just 1 left?
  JR NZ,$7882             ; Jump if not
  LD A,$00                ; A=0
  LD (IX+$07),A           ; Throw away the last action point (nothing costs
                          ; only 1)
  CALL $843C              ; Draw the map window, and continue into 7885

; Show the cursor information and the turn controls
;
; Used by the routines at 617C, 8C67 and A452. The routine at 77E6 also runs on
; into it when a unit's control ends. Prints the panel labels and the turn
; controls (message 4) on the right of the screen, and what is under the
; cursor.
  CALL $8733              ; Print the cursor information panel labels
  LD A,$05                ; Attribute: cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1811             ; Print position: row 17, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$04                ; Print message 4 (the turn controls: "S=SELECT 0=END
                          ; TURN N=NEXT UNIT I=INFO J=CENTRE")
  CALL $8829              ; Print it
  CALL $8766              ; Show what is under the cursor
  RET                     ; Return

; Check whether the current unit can move to a cell
;
; Used by the routines at 6692 and 96B7. Works out whether the current unit can
; move into the target cell (8BDC) and how many action points it would cost.
;
; +--------+----------------------------------------------------------------------------------------------+
; | Status | Meaning                                                                                      |
; +--------+----------------------------------------------------------------------------------------------+
; | 0      | The cell holds an enemy unit (the move becomes a melee attack)                               |
; | 1      | The terrain is impassable for this unit's movement class                                     |
; | 2      | Not enough action points                                                                     |
; | 3      | The cell holds an enemy, but the unit is standing on another unit, so it cannot attack       |
; | 4      | The cell holds a friendly unit and the two together are too large to squeeze past each other |
; | 5      | The move is possible                                                                         |
; +--------+----------------------------------------------------------------------------------------------+
;
; The cost is the terrain's movement cost for the unit's movement class (from
; the terrain record, F3E8), plus the obstruction of the object shown in the
; cell if there are objects there (8BE3), plus 1 for a diagonal move. The total
; is doubled if the unit is burdened (9400). A friendly unit in the way does
; not block the move if the two units' sizes add up to less than 21; the cost
; is then worked out for the terrain under the friendly unit.
;
; I:#R35804 Row and column of the target cell
; I:#R34192 1 for a diagonal move
; O:#R35808 Movement cost
; O:#R35809 Movement status
  LD A,$00                ; A=0
  LD ($8BE0),A            ; Start with a cost of 0
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=map address of the target cell
  LD ($82C0),HL           ; Store it
  LD A,(HL)               ; A=map code there
  LD ($8BDF),A            ; Store it
  CP $C8                  ; Is it a unit?
  JR C,$78F2              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  LD HL,$8C5D             ; HL=side whose turn it is
  CP (HL)                 ; Is it a friendly unit?
  JR Z,$78D4              ; Jump if so
  LD A,$00                ; A=0
  LD ($8BE1),A            ; Status 0: attack the enemy
  LD IX,($93AA)           ; IX=address of the current unit's record
  LD A,(IX+$14)           ; A=map code under the current unit
  CP $C8                  ; Is the current unit standing on another unit?
  RET C                   ; Return if not
  LD A,$03                ; A=3
  LD ($8BE1),A            ; Status 3: no attack from on top of another unit
  RET                     ; Return
  LD A,(IX+$14)           ; A=map code under the friendly unit
  LD ($8BDF),A            ; Use that as the map code of the target cell
  LD B,(IX+$03)           ; B=friendly unit's size
  LD IX,($93AA)           ; IX=address of the current unit's record
  LD A,(IX+$03)           ; A=current unit's size
  ADD A,B                 ; Add the friendly unit's size
  CP $15                  ; Is the total less than 21?
  JR C,$78EF              ; Jump if so
  LD A,$04                ; A=4
  LD ($8BE1),A            ; Status 4: too large to squeeze past
  RET                     ; Return
  LD A,($8BDF)            ; A=map code of the target cell
  CP $92                  ; Is it an object?
  JR C,$7908              ; Jump if not
  CALL $87FB              ; Point IX at the object's record
  LD A,(IX+$0A)           ; A=object's obstruction
  LD ($8BE0),A            ; Start the cost with it
  CALL $8BE3              ; Collect the objects in the cell
  LD A,($8BAD)            ; A=terrain under the objects
  LD ($8BDF),A            ; Use that as the map code of the target cell
  LD A,($8BDF)            ; A=map code of the target cell
  CALL $880C              ; Point IY at its terrain record
  LD IX,($93AA)           ; IX=address of the current unit's record
  LD A,(IX+$05)           ; A=unit's movement class
  LD D,$00                ; DE=movement class
  LD E,A                  ;
  ADD IY,DE               ; Point IY at the movement cost for that class
  LD A,(IY+$00)           ; A=movement cost
  CP $FF                  ; Is it 255 (impassable)?
  JR NZ,$7927             ; Jump if not
  LD A,$01                ; A=1
  LD ($8BE1),A            ; Status 1: impassable
  RET                     ; Return
  LD HL,$8BE0             ; HL=cost so far
  ADD A,(HL)              ; Add the movement cost
  LD (HL),A               ; Store the cost
  LD A,($8590)            ; A=diagonal move flag
  OR A                    ; Is this a diagonal move?
  JR Z,$7933              ; Jump if not
  INC (HL)                ; Add 1 for a diagonal move
  LD A,($93FF)            ; A=burdened flag
  OR A                    ; Is the unit burdened?
  JR Z,$793B              ; Jump if not
  SLA (HL)                ; Double the cost
  LD A,(IX+$07)           ; A=unit's action points
  CP (HL)                 ; Has the unit enough?
  JR NC,$7947             ; Jump if so
  LD A,$02                ; A=2
  LD ($8BE1),A            ; Status 2: not enough action points
  RET                     ; Return
  LD A,$05                ; A=5
  LD ($8BE1),A            ; Status 5: the move is possible
  RET                     ; Return

; Move the current unit to the target cell
;
; Used by the routine at 96B7 after 789C has found that the move is possible.
; Takes away the cost, moves the unit on the map and plays the footstep sound.
; A unit left with fewer than 2 action points loses them; if it then stands on
; another unit it is put back where it was before the move (8D62).
;
; O:F Zero flag set if the unit's control should continue (it has action points
;     and is alive)
  LD IX,($93AA)           ; IX=address of the current unit's record
  LD A,(IX+$07)           ; A=unit's action points
  LD HL,$8BE0             ; HL=movement cost
  SUB (HL)                ; Take it away
  LD (IX+$07),A           ; Store the action points left
  LD A,(IX+$22)           ; A=action points spent this turn
  LD HL,$8BE0             ; HL=movement cost
  ADD A,(HL)              ; Add the cost
  LD (IX+$22),A           ; Store it
  LD HL,($8C62)           ; HL=map address of the unit's old cell
  LD A,(IX+$14)           ; A=map code under the unit
  LD (HL),A               ; Put it back in the old cell
  LD HL,($82C0)           ; HL=map address of the new cell
  LD A,(HL)               ; A=map code there
  LD (IX+$14),A           ; Remember it as the map code under the unit
  LD A,($8BDE)            ; A=unit code
  LD (HL),A               ; Put the unit in the new cell
  CALL $8D19              ; Centre the map window on the unit
  LD HL,$A5F3             ; Make the footstep sound (A5F3)
  CALL $A70F              ; Play a sound effect
  LD A,(IX+$07)           ; A=unit's action points
  CP $02                  ; Are there 2 or more left?
  JR NC,$799B             ; Jump if so
  LD A,$00                ; A=0
  LD (IX+$07),A           ; Take away the last action point
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  JP NC,$8D62             ; If so, put it back where it was before the move
  NOP                     ; Three NOPs: something has been taken out here
  NOP                     ;
  NOP                     ;
  LD A,$01                ; A=1
  OR A                    ; Reset the zero flag (end the unit's control)
  RET                     ; Return
  CALL $8D02              ; Remember the cursor position and the unit's map
                          ; address
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  JR NC,$79A8             ; Jump if so
  CALL $8DA3              ; Remember the unit's position and action points
  NOP                     ; Three more NOPs
  NOP                     ;
  NOP                     ;
  LD A,(IX+$09)           ; A=unit's constitution
  OR A                    ; Is the unit dead?
  JR Z,$7997              ; Jump if so
  XOR A                   ; Set the zero flag (carry on controlling the unit)
  RET                     ; Return

; Wait until no key is pressed
;
; Used by many routines. While it waits, the routine keeps adding 1 to one byte
; of the random pool at 79F7 and moving on to the next byte (7A1B), so how long
; the player holds a key down stirs the pool used by the random number routine
; (7A48). (Tested, log keywait.txt: it returned at once with no key held and
; was still waiting after 100 frames with a key held.)
  PUSH HL                 ; Save the registers
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save BC
  PUSH AF                 ; Save AF
  LD HL,($7A19)           ; HL=random pool pointer
  INC (HL)                ; Stir the pool byte
  CALL $028E              ; Scan the keyboard (ROM KEY-SCAN)
  LD A,E                  ; A=key number
  CP $FF                  ; Is it 255 (no key pressed)?
  JR NZ,$79B7             ; Jump back if not (a key is still down)
  CALL $7A1B              ; Move the random pool pointer on
  POP AF                  ; Restore the registers
  POP BC                  ; Restore BC
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Wait for a key press
;
; Used by the routines at 7532 and A466. Stirs the random pool in the same way
; as 79B3.
  PUSH HL                 ; Save the registers
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save BC
  PUSH AF                 ; Save AF
  LD HL,($7A19)           ; HL=random pool pointer
  INC (HL)                ; Stir the pool byte
  CALL $028E              ; Scan the keyboard (ROM KEY-SCAN)
  LD A,E                  ; A=key number
  CP $FF                  ; Is it 255 (no key pressed)?
  JR Z,$79CF              ; Jump back if so
  CALL $7A1B              ; Move the random pool pointer on
  POP AF                  ; Restore the registers
  POP BC                  ; Restore BC
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Unused border flash routine
;
; Nothing calls this routine. It would set the border to the colour in A, wait
; about a quarter of a second and set the border back to black. See the trivia
; page.
;
; A Border colour
  PUSH HL                 ; Save HL, DE and BC
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save the loop counter
  OUT ($FE),A             ; Set the border colour
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  DJNZ $79EA              ; Loop back 255 times
  LD A,$00                ; A=0
  OUT ($FE),A             ; Set the border to black
  POP BC                  ; Restore BC, DE and HL
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Random pool
;
; 32 bytes that 79B3 and 79CB stir while waiting for keys and that 7A48 adds
; into each random number. At load time they are all 0.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00            ; Unused (the end of the pool: when a pointer reaches
                          ; 31255 it goes back to 79F7)
  DEFW $79F7              ; Random pool pointer used while waiting for keys

; Move the key-wait random pool pointer on
;
; Used by the routines at 79B3 and 79CB. The pointer at 7A19 goes round the 32
; bytes of the pool.
  LD HL,($7A19)           ; HL=pointer
  INC HL                  ; Move to the next byte
  LD ($7A19),HL           ; Store the pointer
  OR A                    ; Clear the carry flag
  LD DE,$7A17             ; DE=31255 (end of the pool)
  SBC HL,DE               ; Has the pointer reached the end?
  RET NZ                  ; Return if not
  LD HL,$79F7             ; Back to the start of the pool
  LD ($7A19),HL           ; Store the pointer
  RET                     ; Return

; Random pool pointer used by the random number routine
;
; Used by the routines at 7A32 and 7A48.
  DEFW $79F7

; Move the random-number pool pointer on
;
; Used by the routine at 7A48. The pointer at 7A30 goes round the 32 bytes of
; the pool.
  LD HL,($7A30)           ; HL=pointer
  INC HL                  ; Move to the next byte
  LD ($7A30),HL           ; Store the pointer
  OR A                    ; Clear the carry flag
  LD DE,$7A17             ; DE=31255 (end of the pool)
  SBC HL,DE               ; Has the pointer reached the end?
  RET NZ                  ; Return if not
  LD HL,$79F7             ; Back to the start of the pool
  LD ($7A30),HL           ; Store the pointer
  RET                     ; Return

; Random number range
;
; Set before each call to 7A48. The AI also uses it to count the enemies a unit
; can see (69E7).
  DEFB $64

; Generate a random number
;
; Used by many routines. Returns a number from 0 to N-1, where N is the value
; in 7A47.
;
; Each attempt adds up the R register, a byte of the ROM picked by R (from 1536
; to 1663), the current byte of the random pool (which is then incremented) and
; the low byte of the FRAMES counter. If the total (modulo 256) is below N it
; is the result; otherwise the routine tries again, up to 255 times. If every
; attempt fails, the result is N/2, so for small ranges the middle value turns
; up more often than the others. See the random numbers page.
;
; I:#R31303 Range N
; O:A Random number from 0 to N-1
  PUSH HL                 ; Save HL, DE and BC
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save BC
  LD B,$FF                ; B=255 (attempts)
  PUSH BC                 ; Save the counter
  LD A,R                  ; A=R register
  LD H,$06                ; HL=1536+R
  LD L,A                  ;
  LD B,(HL)               ; B=ROM byte
  LD A,R                  ; A=R register again
  ADD A,B                 ; Add the ROM byte
  LD HL,($7A30)           ; HL=random pool pointer
  ADD A,(HL)              ; Add the pool byte
  INC (HL)                ; Stir the pool byte
  LD HL,$5C78             ; HL=FRAMES
  ADD A,(HL)              ; Add its low byte
  LD HL,$7A47             ; HL=range
  CP (HL)                 ; Is the total below the range?
  JR C,$7A70              ; Jump if so
  POP BC                  ; Restore the counter
  DJNZ $7A4D              ; Loop back for another attempt
  LD A,($7A47)            ; A=range
  SRL A                   ; Halve it: give up and use the middle value
  JR $7A71                ; Jump forward
  POP BC                  ; Discard the counter
  PUSH AF                 ; Save the result
  CALL $7A32              ; Move the random pool pointer on
  POP AF                  ; Restore the result
  POP BC                  ; Restore BC, DE and HL
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Look up the damage table
;
; Used by the routines at 9797, 9832 and 99B4. Gives the base damage that a
; weapon's damage row does against a target's damage class, from the table at
; B14C (eight bytes a row).
;
;   A Damage row (from the weapon, or the unit's unarmed damage)
;   B Target's damage class
; O:A Base damage
  LD H,$00                ; HL=8*damage row
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD D,$00                ; Add the damage class
  LD E,B                  ;
  ADD HL,DE               ;
  LD DE,$B14C             ; DE=45388 (the damage table)
  ADD HL,DE               ; Point at the table entry
  LD A,(HL)               ; A=base damage
  RET                     ; Return

; Divide 8*A by B
;
; Used by many routines, mostly to work out action point costs: the cost of an
; action done at a rate of B per 8 turns' worth of action points is 8*(maximum
; action points)/B.
;
;   A Dividend/8
;   B Divisor
; O:C 8*A/B, rounded down
  LD H,$00                ; HL=8*A
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD D,$00                ; DE=divisor
  LD E,B                  ;
  OR A                    ; Clear the carry flag
  LD C,$00                ; C=0
  SBC HL,DE               ; Take away the divisor
  RET C                   ; Return if the result went below 0
  INC C                   ; Count the subtraction
  JR $7A96                ; Jump back

; Damage variables
;
; Used by the routines at 7AA2, 9797 and 99B4.
  DEFB $00                ; Target unit's code
  DEFW $0000              ; Address of the target unit's record
  DEFW $0000              ; Map address of the target
  DEFB $00                ; Damage

; Deal damage to a unit
;
; Used by the routines at 9797 and 99B4 (which also fires opportunity shots for
; A215). The damage done is the sum of two random numbers from 0 to the base
; damage, less the target's armour (byte 13 of its record) and less the
; protection of the terrain it stands on (byte 7 of the terrain record). If
; either subtraction leaves nothing, no damage is done. The damage is never
; more than the target's constitution.
;
; The explosion is drawn (7C3E) and the damage is taken off the target's
; constitution. If the target survives, it also loses morale: 16 times
; (8*damage/maximum constitution), rounded down, but never more morale than it
; has.
;
; If the constitution reaches 0 the target dies (7B1E): its body or wreck and
; everything it carried are left in its cell (droids keep their carried
; objects, which vanish with them), its value (byte 2 of its record) is added
; to the score of the killer's side, the killer gains morale equal to the dead
; unit's value, every unit on the dead unit's side loses a quarter of the value
; in morale, and every unit on the other side (the killer too) gains the same.
; All 55 units are changed, even those that are dead or have not arrived.
; Nothing in the game uses morale except to show it: see the units page.
;
;   A Base damage (from the damage table)
; I:#R31388 Code of the target unit
; I:#R35804 Row and column of the target
  OR A                    ; Is the base damage 0?
  RET Z                   ; Return if so
  INC A                   ; A=base damage+1
  LD ($7A47),A            ; Set the random number range (0 to the base damage)
  CALL $7A48              ; First random number
  LD B,A                  ; B=first number
  CALL $7A48              ; Second random number
  ADD A,B                 ; Add them
  LD ($7AA1),A            ; Store the damage
  LD A,($7A9C)            ; A=target unit's code
  CALL $87DE              ; Point IX at the target's record
  LD ($7A9D),IX           ; Store the address of its record
  LD A,($7AA1)            ; A=damage
  SUB (IX+$0D)            ; Take away the target's armour
  RET C                   ; Return if the armour stops it all
  RET Z                   ; Return if nothing is left
  LD ($7AA1),A            ; Store the damage
  CALL $908C              ; Find the terrain under the target
  LD A,($8BDF)            ; A=map code of that terrain
  CALL $880C              ; Point IY at its terrain record
  LD A,($7AA1)            ; A=damage
  SUB (IY+$07)            ; Take away the terrain's protection
  RET C                   ; Return if the protection stops it all
  RET Z                   ; Return if nothing is left
  LD ($7AA1),A            ; Store the damage
  LD IX,($7A9D)           ; IX=address of the target's record
  CP (IX+$09)             ; Is the damage less than the target's constitution?
  JR C,$7AE8              ; Jump if so
  LD A,(IX+$09)           ; Otherwise the damage is the whole constitution
  LD ($7AA1),A            ; Store the damage
  CALL $7C3E              ; Draw the explosion
  LD A,(IX+$09)           ; A=target's constitution
  LD HL,$7AA1             ; HL=damage
  SUB (HL)                ; Take it away
  LD (IX+$09),A           ; Store the constitution left
  OR A                    ; Is the target dead?
  JR Z,$7B1E              ; Jump if so
  LD A,($7AA1)            ; A=damage
  LD B,(IX+$08)           ; B=target's maximum constitution
  CALL $7A8A              ; C=8*damage/maximum constitution
  LD A,C                  ; A=8*damage/maximum constitution
  SLA A                   ; A=16*C (morale lost)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  CP (IX+$0C)             ; Is that less than the target's morale?
  JR C,$7B15              ; Jump if so
  LD A,(IX+$0C)           ; Otherwise take away all its morale
  LD B,A                  ; B=morale lost
  LD A,(IX+$0C)           ; A=target's morale
  SUB B                   ; Take away the morale lost
  LD (IX+$0C),A           ; Store the morale left
  RET                     ; Return
; The target unit dies.
  CALL $908C              ; Find the terrain under the target
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD ($7A9F),HL           ; Store it
  LD A,($8BDF)            ; A=terrain under the target
  LD (HL),A               ; Take the unit off the map
  LD IX,($7A9D)           ; IX=address of the target's record
  LD A,(IX+$04)           ; A=object left when the unit dies (body or wreck)
  OR A                    ; Is there one?
  JR Z,$7B4A              ; Jump if not
  LD ($90FC),A            ; It is the object to put down
  LD A,$00                ; A=0
  LD ($90FD),A            ; With no ammunition
  CALL $90FE              ; Add it to the objects in the cell
  BIT 3,(IX+$27)          ; Does the unit keep its carried objects when it dies
                          ; (bit 3 of its flags)?
  JR NZ,$7B74             ; Jump if so (they vanish with it)
  LD HL,($7A9D)           ; HL=address of the target's record
  LD DE,$0015             ; Point at its first carried object
  ADD HL,DE               ;
  LD ($8F18),HL           ; Store the inventory pointer
  LD B,$04                ; B=4 (carried objects)
  PUSH BC                 ; Save the counter
  LD HL,($8F18)           ; HL=inventory pointer
  LD A,(HL)               ; A=carried object
  OR A                    ; Is the slot empty?
  JR Z,$7B69              ; Jump if so
  LD ($90FC),A            ; It is the object to put down
  INC HL                  ; Move to its ammunition
  LD A,(HL)               ; A=ammunition
  LD ($90FD),A            ; Store it
  CALL $90FE              ; Add the object to the objects in the cell
  LD HL,($8F18)           ; HL=inventory pointer
  INC HL                  ; Move to the next slot
  INC HL                  ;
  LD ($8F18),HL           ; Store the inventory pointer
  POP BC                  ; Restore the counter
  DJNZ $7B56              ; Loop back for all four slots
  CALL $8BE3              ; Collect the objects in the cell
  LD A,($8BAE)            ; A=first object found
  OR A                    ; Are there any?
  JR Z,$7B87              ; Jump if not
  CALL $90B9              ; Find the object to show in the cell
  LD A,($90B8)            ; A=that object
  LD HL,($7A9F)           ; HL=map address of the target
  LD (HL),A               ; Show it on the map
  LD IX,($7A9D)           ; IX=address of the target's record
  LD A,(IX+$02)           ; A=dead unit's value
  LD ($9D7F),A            ; Store it as the amount to add
  LD IX,($93AA)           ; IX=address of the current unit's record (the
                          ; killer)
  LD B,A                  ; B=value
  LD A,(IX+$12)           ; A=killer's side
  LD ($9D65),A            ; Score for the killer's side
  LD A,B                  ; A=value
  CALL $9D66              ; Add the value to the killer's side's score
  LD A,$0B                ; Offset 11: morale
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add the value to the killer's morale
  LD A,($9D7F)            ; A=value
  SRL A                   ; A=value/4
  SRL A                   ;
  LD ($A081),A            ; Store the morale change
  LD B,$37                ; B=55 (units)
  LD A,$C8                ; Start with unit 200 (36632 is the unit counter
  LD ($8F18),A            ; here)
  PUSH BC                 ; Save the counter
  LD A,($8F18)            ; A=unit code
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  LD IY,($7A9D)           ; IY=address of the dead unit's record
  CP (IY+$12)             ; Is the unit on the dead unit's side?
  JR Z,$7BDC              ; Jump if so
  LD A,($A081)            ; Morale change: +value/4
  LD ($9D7F),A            ;
  LD A,$0B                ; Offset 11: morale
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add it to the unit's morale
  JR $7BEC                ; Jump forward
  LD A,($A081)            ; Morale change: -value/4
  NEG                     ;
  LD ($9D7F),A            ; Set amount to add
  LD A,$0B                ; Offset 11: morale
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Take it from the unit's morale
  LD HL,$8F18             ; Move to the next unit
  INC (HL)                ; Increment work variable
  POP BC                  ; Restore the counter
  DJNZ $7BB9              ; Loop back for all 55 units
  CALL $843C              ; Draw the map window
  LD HL,$A657             ; Make the 'unit dies' sound (A657)
  CALL $A70F              ; Play a sound effect
  RET                     ; Return

; Explosion graphics
;
; Used by the routine at 7C3E. Two frames, each four characters (a 16x16 tile).
  DEFB $00,$00,$01,$11,$0B,$0E,$0C,$38 ; Frame 1
  DEFB $00,$00,$00,$08,$F0,$60,$30,$1C ;
  DEFB $08,$0C,$0E,$13,$00,$00,$00,$00 ;
  DEFB $10,$30,$70,$C8,$80,$80,$00,$00 ;
  DEFB $01,$01,$23,$1E,$18,$10,$30,$F0 ; Frame 2
  DEFB $00,$00,$84,$F8,$18,$08,$0C,$0F ;
  DEFB $30,$10,$18,$1F,$31,$40,$00,$00 ;
  DEFB $10,$30,$70,$C8,$80,$80,$00,$00 ;
  DEFB $00                ; Map code under the explosion

; Draw an explosion
;
; Used by the routine at 7AA2. The explosion is drawn at the cursor position,
; (damage+1)/2 times, so bigger hits flash longer. Each time the two frames are
; shown with a sound, and the map tile is put back.
;
; I:#R31393 Damage
  CALL $843C              ; Draw the map window
  LD DE,($84DE)           ; DE=cursor position
  LD HL,($82B8)           ; HL=window origin
  ADD HL,DE               ; Add them
  EX DE,HL                ; DE=cell under the cursor
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code there
  LD ($7C3D),A            ; Store it
  LD A,($7AA1)            ; A=damage
  INC A                   ; Add 1
  SRL A                   ; Halve it
  LD B,A                  ; B=number of flashes
  PUSH BC                 ; Save the counter
  LD DE,($84DE)           ; DE=cursor position
  LD ($82BA),DE           ; Make it the tile position
  LD HL,$7BFD             ; Point CHARS at frame 1
  LD ($5C36),HL           ;
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  CALL $83F6              ; Draw frame 1
  LD HL,$A609             ; Make the explosion sound (A609)
  CALL $A70F              ; Play a sound effect
  LD HL,$7C1D             ; Point CHARS at frame 2
  LD ($5C36),HL           ;
  CALL $83F6              ; Draw frame 2
  CALL $A712              ; Play the sound again
  LD A,($7C3D)            ; A=map code under the explosion
  CALL $779C              ; Draw the map tile again
  CALL $A712              ; Play the sound again
  POP BC                  ; Restore the counter
  DJNZ $7C58              ; Loop back
  RET                     ; Return

; Pixel plotting variables
;
; Used by the routine at 7C92.
  DEFB $0A                ; Pixel column (0-175 across the map window)
  DEFB $0A                ; Pixel row (0-175 down the map window)
  DEFB $00                ; Non-zero if the pixel was already set
  DEFB $00                ; Plot mode: 0 set, 1 reset, 2 invert

; Plot a pixel in the map window
;
; Used by the routines at 7D35, 7EFD and 80D2. The screen address of each pixel
; row of the map window comes from the table at BEC8. In mode 0 the routine
; also notes whether the pixel was already set, which is how a shot finds out
; that it has hit something.
;
; I:#R31886 Pixel column
; I:#R31887 Pixel row
; I:#R31889 Plot mode
; O:#R31888 Non-zero if the pixel was already set (mode 0)
  LD H,$00                ; H=0
  LD A,($7C8F)            ; A=pixel row
  LD L,A                  ; L=pixel row
  ADD HL,HL               ; HL=2*row
  LD DE,$BEC8             ; DE=48840 (screen line address table)
  ADD HL,DE               ; Point at the row's entry
  LD E,(HL)               ; E=low byte of the screen address
  INC HL                  ; Move to the high byte
  LD D,(HL)               ; D=high byte
  LD A,($7C8E)            ; A=pixel column
  SRL A                   ; A=column/8 (the character column)
  SRL A                   ;
  SRL A                   ;
  LD H,$00                ; HL=A
  LD L,A                  ;
  ADD HL,DE               ; HL=screen address of the byte
  LD A,($7C8E)            ; A=pixel column
  AND $07                 ; A=column mod 8
  INC A                   ; Add 1
  LD B,A                  ; B=number of shifts
  SCF                     ; Set the carry flag
  LD A,$00                ; A=0
  RRA                     ; Shift the carry bit into place
  DJNZ $7CB7              ; Loop back
  LD B,A                  ; B=pixel mask
  LD A,($7C91)            ; A=plot mode
  CP $01                  ; Is it 1 (reset)?
  JR Z,$7CCF              ; Jump if so
  CP $02                  ; Is it 2 (invert)?
  JR Z,$7CD5              ; Jump if so
  LD A,B                  ; A=pixel mask
  AND (HL)                ; Is the pixel already set?
  LD ($7C90),A            ; Store the result
  LD A,B                  ; A=pixel mask
  OR (HL)                 ; Set the pixel
  LD (HL),A               ; Store the byte
  RET                     ; Return
  LD A,B                  ; A=pixel mask
  XOR $FF                 ; Invert it
  AND (HL)                ; Reset the pixel
  LD (HL),A               ; Store the byte
  RET                     ; Return
  LD A,B                  ; A=pixel mask
  XOR (HL)                ; Invert the pixel
  LD (HL),A               ; Store the byte
  RET                     ; Return

; Shot trail buffer
;
; Used by the routines at 7D35, 7E55 and 7F32. The last 44 pixels of a shot's
; path, two bytes each (column, row), so that the trail can be rubbed out
; behind the shot. 255 marks an empty entry and 254 the end of the buffer.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $FE                ; End of the buffer (254)
  DEFB $FE                ; Unused
  DEFW $0000              ; Trail buffer pointer

; Move a shot one pixel along
;
; Used by the routine at 7E55. Plots the shot's new pixel (noting whether it
; was already set, which means the shot has hit something) and rubs out the
; pixel at the far end of its trail.
;
; I:#R31886 Pixel column of the shot
; I:#R31887 Pixel row of the shot
; O:#R31888 Non-zero if the shot has hit something
  LD HL,($7D33)           ; HL=trail buffer pointer
  LD A,($7C8E)            ; A=pixel column
  LD (HL),A               ; Store it in the buffer
  INC HL                  ; Move to the next byte
  LD A,($7C8F)            ; A=pixel row
  LD (HL),A               ; Store it in the buffer
  INC HL                  ; Move to the next entry
  LD ($7D33),HL           ; Store the pointer
  LD A,(HL)               ; A=next byte
  CP $FE                  ; Is it the end of the buffer?
  JR NZ,$7D50             ; Jump if not
  LD HL,$7CD9             ; Go back to the start of the buffer
  LD ($7D33),HL           ;
  LD A,$00                ; A=0
  LD ($7C91),A            ; Mode 0: set the pixel
  CALL $7C92              ; Plot the shot's pixel
  LD HL,($7D33)           ; HL=trail buffer pointer
  LD A,(HL)               ; A=column of the oldest pixel in the trail
  LD ($7C8E),A            ; Store it
  INC HL                  ; Move to its row
  LD A,(HL)               ; A=row of the oldest pixel
  LD ($7C8F),A            ; Store it
  CP $FF                  ; Is the entry empty?
  RET Z                   ; Return if so
  LD A,$01                ; A=1
  LD ($7C91),A            ; Mode 1: reset the pixel
  CALL $7C92              ; Rub out the oldest pixel
  RET                     ; Return

; Line variables
;
; Used by the routines at 69E7, 7D92, 7DA9, 7E55, 7EB2, 7EF2, 99B4 and A0AC. A
; line is traced with Bresenham's method. The positions are map pixels when a
; shot is fired (16 to a cell) and map cells when the AI looks for enemies.
  DEFW $0001              ; Column where the line starts
  DEFW $0001              ; Row where the line starts
  DEFW $0001              ; Column where the line ends
  DEFW $00A0              ; Row where the line ends
  DEFB $00                ; Current column (for a shot, a pixel column in the
                          ; map window)
  DEFB $00                ; Unused
  DEFB $00                ; Current row (for a shot, a pixel row in the map
                          ; window)
  DEFB $00                ; Unused
  DEFW $0000              ; Column distance
  DEFW $0000              ; Row distance
  DEFW $0000              ; Row step for a diagonal step (1 or -1)
  DEFW $0000              ; Column step for a diagonal step (1 or -1)
  DEFW $0000              ; Row step for a straight step
  DEFW $0000              ; Column step for a straight step
  DEFW $0000              ; Error term
  DEFW $0000              ; Length along the long axis
  DEFW $0000              ; Length along the short axis
  DEFW $FFFF              ; Range: the distance at which the line stops
  DEFW $0000              ; Distance travelled: 2 for each straight step, 3 for
                          ; each diagonal step

; Update the line's error term
;
; Used by the routines at 7EB2 and A0AC.
;
; O:F Carry flag set for a straight step, reset for a diagonal step
  LD HL,($7D88)           ; HL=error term
  LD DE,($7D8C)           ; DE=length along the short axis
  ADD HL,DE               ; Add it
  LD ($7D88),HL           ; Store the error term
  LD DE,($7D8A)           ; DE=length along the long axis
  XOR A                   ; Clear the carry flag
  SBC HL,DE               ; Has the error term reached the long axis length?
  RET C                   ; Return (carry set) if not: a straight step
  LD ($7D88),HL           ; Store the error term less the long axis length
  RET                     ; Return (carry reset): a diagonal step

; Set up a line
;
; Used by the routines at 69E7, 7E55 and A0AC. Works out the distances and
; steps for a line from 7D70-7D72 to 7D74-7D76, and clears the shot trail
; buffer.
  LD HL,($7D74)           ; HL=end column
  LD DE,($7D70)           ; DE=start column
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; HL=end column-start column
  JR C,$7DC0              ; Jump if the line goes left
  LD ($7D7C),HL           ; Store the column distance
  LD HL,$0001             ; Column step +1
  LD ($7D82),HL           ;
  JR $7DD3                ; Jump forward
  LD HL,($7D70)           ; Column distance=start column-end column
  LD DE,($7D74)           ;
  OR A                    ;
  SBC HL,DE               ;
  LD ($7D7C),HL           ; Store it
  LD HL,$FFFF             ; Column step -1
  LD ($7D82),HL           ;
  LD HL,($7D76)           ; HL=end row
  LD DE,($7D72)           ; DE=start row
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; HL=end row-start row
  JR C,$7DEA              ; Jump if the line goes up
  LD ($7D7E),HL           ; Store the row distance
  LD HL,$0001             ; Row step +1
  LD ($7D80),HL           ;
  JR $7DFD                ; Jump forward
  LD HL,($7D72)           ; Row distance=start row-end row
  LD DE,($7D76)           ;
  OR A                    ;
  SBC HL,DE               ;
  LD ($7D7E),HL           ; Store it
  LD HL,$FFFF             ; Row step -1
  LD ($7D80),HL           ;
  LD HL,($7D7C)           ; HL=column distance
  LD DE,($7D7E)           ; DE=row distance
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Is the column distance the larger?
  JR C,$7E23              ; Jump if not
  LD HL,($7D7E)           ; The short axis is the rows
  LD ($7D8C),HL           ;
  LD HL,($7D7C)           ; The long axis is the columns
  LD ($7D8A),HL           ;
  LD HL,($7D82)           ; A straight step moves along the columns
  LD ($7D86),HL           ;
  LD HL,$0000             ; and not along the rows
  LD ($7D84),HL           ;
  JR $7E3B                ; Jump forward
  LD HL,($7D7C)           ; The short axis is the columns
  LD ($7D8C),HL           ;
  LD HL,($7D7E)           ; The long axis is the rows
  LD ($7D8A),HL           ;
  LD HL,($7D80)           ; A straight step moves along the rows
  LD ($7D84),HL           ;
  LD HL,$0000             ; and not along the columns
  LD ($7D86),HL           ;
  LD HL,($7D8A)           ; HL=length along the long axis
  SRL H                   ; Halve it
  RR L                    ;
  LD ($7D88),HL           ; Start the error term at half the long axis
  CALL $7F32              ; Clear the shot trail buffer
  LD HL,$7CD9             ; Point at the start of the buffer
  LD ($7D33),HL           ;
  LD HL,$0000             ; Distance travelled 0
  LD ($7D90),HL           ;
  RET                     ; Return

; Draw a shot
;
; Used by the routine at 99B4. Moves the shot one pixel at a time from the
; firer towards the target point, scrolling the map window when the shot leaves
; it, until it hits something (a pixel that was already set), reaches the edge
; of the map or reaches the weapon's range. The trail is then rubbed out.
;
; On return, 7C90 is non-zero if the shot hit something; 7D78 and 7D7A hold its
; last position in the window and 7D90 the distance it travelled.
  CALL $7DA9              ; Set up the line
  LD A,$01                ; A=1
  LD ($A758),A            ; Start the shot sound at its highest pitch
  LD A,$0B                ; A=11
  LD ($7F40),A            ; Scroll the window by up to 11 cells
  LD A,$00                ; A=0
  LD ($7F41),A            ; Clear the 'shot left the map' flag
  LD A,($7D78)            ; A=pixel column of the shot
  CP $B0                  ; Has it gone off the right of the window?
  CALL Z,$7F42            ; Scroll the window right if so
  LD A,($7D78)            ; A=pixel column of the shot
  CP $FF                  ; Has it gone off the left of the window?
  CALL Z,$7F80            ; Scroll the window left if so
  LD A,($7D7A)            ; A=pixel row of the shot
  CP $B0                  ; Has it gone off the bottom of the window?
  CALL Z,$7FB7            ; Scroll the window down if so
  LD A,($7D7A)            ; A=pixel row of the shot
  CP $FF                  ; Has it gone off the top of the window?
  CALL Z,$7FFA            ; Scroll the window up if so
  LD A,($7F41)            ; A='shot left the map' flag
  OR A                    ; Is it set?
  JP NZ,$7EFD             ; Jump if so
  LD A,($7D78)            ; A=pixel column
  LD ($7C8E),A            ; Store it for plotting
  LD A,($7D7A)            ; A=pixel row
  LD ($7C8F),A            ; Store it for plotting
  CALL $7D35              ; Plot the shot and rub out the end of its trail
  LD A,($7C90)            ; A=non-zero if the pixel was already set
  OR A                    ; Has the shot hit something?
  JP NZ,$7EFD             ; Jump if so
  CALL $A75B              ; Make a tick of the shot sound
  CALL $7EB2              ; Take one step along the line
  CALL $7EF2              ; Is the shot still in range?
  JR NC,$7EFD             ; Jump if not
  JP $7E5D                ; Jump back for the next pixel

; Take one step along a line
;
; Used by the routines at 69E7 and 7E55.
  CALL $7D92              ; Update the error term
  JR NC,$7ED4             ; Jump if this is a diagonal step
  LD A,($7D7A)            ; A=current row
  LD HL,$7D84             ; Add the straight row step
  ADD A,(HL)              ; A=A+row step for a straight step
  LD ($7D7A),A            ; Store it
  LD A,($7D78)            ; A=current column
  LD HL,$7D86             ; Add the straight column step
  ADD A,(HL)              ; A=A+column step for a straight step
  LD ($7D78),A            ; Store it
  LD HL,($7D90)           ; Add 2 to the distance travelled
  INC HL                  ;
  INC HL                  ;
  LD ($7D90),HL           ;
  RET                     ; Return
  LD A,($7D7A)            ; A=current row
  LD HL,$7D80             ; Add the diagonal row step
  ADD A,(HL)              ; A=A+row step for a diagonal step
  LD ($7D7A),A            ; Store it
  LD A,($7D78)            ; A=current column
  LD HL,$7D82             ; Add the diagonal column step
  ADD A,(HL)              ; A=A+column step for a diagonal step
  LD ($7D78),A            ; Store it
  LD HL,($7D90)           ; Add 3 to the distance travelled
  INC HL                  ;
  INC HL                  ;
  INC HL                  ;
  LD ($7D90),HL           ;
  RET                     ; Return

; Check whether a line is still in range
;
; Used by the routines at 7E55 and A0AC.
;
; O:F Carry flag set if the distance travelled is less than the range
  LD HL,($7D90)           ; HL=distance travelled
  LD DE,($7D8E)           ; DE=range
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Compare them
  RET                     ; Return

; Rub out the rest of a shot's trail
;
; Used by the routine at 7E55 when the shot stops.
  LD A,$01                ; A=1
  LD ($7C91),A            ; Mode 1: reset pixels
  LD B,$2C                ; B=44 (entries in the trail buffer)
  PUSH BC                 ; Save the counter
  LD HL,($7D33)           ; HL=trail buffer pointer
  LD A,(HL)               ; A=next byte
  CP $FE                  ; Is it the end of the buffer?
  JR NZ,$7F13             ; Jump if not
  LD HL,$7CD9             ; Go back to the start of the buffer
  LD ($7D33),HL           ;
  LD A,(HL)               ; A=pixel column
  CP $FF                  ; Is the entry empty?
  JR Z,$7F26              ; Jump if so
  LD ($7C8E),A            ; Store the pixel column
  INC HL                  ; Move to the row
  LD A,(HL)               ; A=pixel row
  LD ($7C8F),A            ; Store it
  CALL $7C92              ; Rub out the pixel
  CALL $A75B              ; Make a tick of the shot sound
  LD HL,($7D33)           ; HL=trail buffer pointer
  INC HL                  ; Move to the next entry
  INC HL                  ;
  LD ($7D33),HL           ; Store the pointer
  POP BC                  ; Restore the counter
  DJNZ $7F04              ; Loop back for all 44 entries
  RET                     ; Return

; Clear the shot trail buffer
;
; Used by the routines at 7DA9, 7F42, 7F80, 7FB7 and 7FFA.
  LD HL,$7CD9             ; HL=start of the buffer, DE=HL+1, BC=87
  LD DE,$7CDA             ;
  LD BC,$0057             ;
  LD (HL),$FF             ; Mark the first entry empty
  LDIR                    ; Fill the rest of the buffer with 255
  RET                     ; Return

; Window scrolling variables
;
; Used by the routines at 7E55 and 7F42.
  DEFB $00                ; Distance to scroll (cells)
  DEFB $00                ; 'Shot left the map' flag

; Scroll the map window right during a shot
;
; Used by the routine at 7E55 when the shot goes off the right of the window.
; The window moves right by up to 11 cells (as far as the edge of the map
; allows) and the shot's position is moved left to match. If the window is
; already at the right edge of the map, the 'shot left the map' flag is set
; instead.
  LD A,($82B9)            ; A=left column of the window
  CP $45                  ; Is it 69 (the right edge of the map is in view)?
  JR NZ,$7F4F             ; Jump if not
  LD A,$01                ; A=1
  LD ($7F41),A            ; Set the 'shot left the map' flag
  RET                     ; Return
  ADD A,$0B               ; Add 11
  CP $45                  ; Would the window go past the edge?
  JR C,$7F5E              ; Jump if not
  LD A,$45                ; A=69
  LD HL,$82B9             ; HL=left column
  SUB (HL)                ; A=distance to the edge
  LD ($7F40),A            ; Scroll by that much instead
  LD A,($7F40)            ; A=scroll distance
  LD HL,$82B9             ; HL=left column of the window
  ADD A,(HL)              ; Add the scroll distance
  LD (HL),A               ; Store the new left column
  LD A,($7F40)            ; A=scroll distance
  SLA A                   ; A=16*scroll distance (pixels)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  LD B,A                  ; B=pixels
  LD A,($7D78)            ; A=pixel column of the shot
  SUB B                   ; Move it left
  LD ($7D78),A            ; Store it
  CALL $7F32              ; Clear the shot trail buffer
  CALL $843C              ; Draw the map window
  RET                     ; Return

; Scroll the map window left during a shot
;
; Used by the routine at 7E55 when the shot goes off the left of the window.
; Works like 7F42.
  LD A,($82B9)            ; A=left column of the window
  OR A                    ; Is it 0 (the left edge of the map is in view)?
  JR NZ,$7F8C             ; Jump if not
  LD A,$01                ; A=1
  LD ($7F41),A            ; Set the 'shot left the map' flag
  RET                     ; Return
  SUB $0B                 ; Take away 11
  JR NC,$7F96             ; Jump if the window can move the full 11 cells
  LD A,($82B9)            ; A=left column
  LD ($7F40),A            ; Scroll only as far as the edge
  LD A,($82B9)            ; A=left column
  LD HL,$7F40             ; HL=scroll distance
  SUB (HL)                ; Take it away
  LD ($82B9),A            ; Store the new left column
  LD A,($7F40)            ; A=scroll distance
  SLA A                   ; A=16*scroll distance (pixels)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  LD HL,$7D78             ; HL=pixel column of the shot
  ADD A,(HL)              ; Move it right
  LD (HL),A               ; Store it
  CALL $7F32              ; Clear the shot trail buffer
  CALL $843C              ; Draw the map window
  RET                     ; Return

; Scroll the map window down during a shot
;
; Used by the routine at 7E55 when the shot goes off the bottom of the window.
; Works like 7F42, with 39 as the lowest top row.
  LD A,($82B8)            ; A=top row of the window
  CP $27                  ; Is it 39 (the bottom edge of the map is in view)?
  JR NZ,$7FC4             ; Jump if not
  LD A,$01                ; A=1
  LD ($7F41),A            ; Set the 'shot left the map' flag
  RET                     ; Return
  LD A,($82B8)            ; A=top row
  ADD A,$0B               ; Add 11
  CP $27                  ; Would the window go past the edge?
  JR C,$7FD6              ; Jump if not
  LD A,$27                ; A=39
  LD HL,$82B8             ; HL=top row
  SUB (HL)                ; A=distance to the edge
  LD ($7F40),A            ; Scroll by that much instead
  LD A,($7F40)            ; A=scroll distance
  LD HL,$82B8             ; HL=top row of the window
  ADD A,(HL)              ; Add the scroll distance
  LD ($82B8),A            ; Store the new top row
  LD A,($7F40)            ; A=scroll distance
  SLA A                   ; A=16*scroll distance (pixels)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  LD B,A                  ; B=pixels
  LD A,($7D7A)            ; A=pixel row of the shot
  SUB B                   ; Move it up
  LD ($7D7A),A            ; Store it
  CALL $7F32              ; Clear the shot trail buffer
  CALL $843C              ; Draw the map window
  RET                     ; Return

; Scroll the map window up during a shot
;
; Used by the routine at 7E55 when the shot goes off the top of the window.
; Works like 7F42.
  LD A,($82B8)            ; A=top row of the window
  OR A                    ; Is it 0 (the top edge of the map is in view)?
  JR NZ,$8006             ; Jump if not
  LD A,$01                ; A=1
  LD ($7F41),A            ; Set the 'shot left the map' flag
  RET                     ; Return
  SUB $0B                 ; Take away 11
  JR NC,$8010             ; Jump if the window can move the full 11 cells
  LD A,($82B8)            ; A=top row
  LD ($7F40),A            ; Scroll only as far as the edge
  LD A,($82B8)            ; A=top row
  LD HL,$7F40             ; HL=scroll distance
  SUB (HL)                ; Take it away
  LD ($82B8),A            ; Store the new top row
  LD A,($7F40)            ; A=scroll distance
  SLA A                   ; A=16*scroll distance (pixels)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  LD HL,$7D7A             ; HL=pixel row of the shot
  ADD A,(HL)              ; Move it down
  LD (HL),A               ; Store it
  CALL $7F32              ; Clear the shot trail buffer
  CALL $843C              ; Draw the map window
  RET                     ; Return

; Fire-mode cursor box offsets
;
; Used by the routine at 80D2. 41 (row, column) pixel offsets from the cursor
; point: the outline of a small box. Each pair is (row offset, column offset).
  DEFB $FB,$00
  DEFB $FC,$00
  DEFB $FD,$00
  DEFB $FE,$00
  DEFB $FF,$00
  DEFB $00,$00
  DEFB $01,$00
  DEFB $02,$00
  DEFB $03,$00
  DEFB $04,$00
  DEFB $05,$00
  DEFB $00,$FB
  DEFB $00,$FC
  DEFB $00,$FD
  DEFB $00,$FE
  DEFB $00,$FF
  DEFB $00,$01
  DEFB $00,$02
  DEFB $00,$03
  DEFB $00,$04
  DEFB $00,$05
  DEFB $FC,$FF
  DEFB $FC,$FE
  DEFB $FD,$FD
  DEFB $FE,$FC
  DEFB $FF,$FC
  DEFB $01,$FC
  DEFB $02,$FC
  DEFB $03,$FD
  DEFB $04,$FE
  DEFB $04,$FF
  DEFB $04,$01
  DEFB $04,$02
  DEFB $03,$03
  DEFB $02,$04
  DEFB $01,$04
  DEFB $FF,$04
  DEFB $FE,$04
  DEFB $FD,$03
  DEFB $FC,$02
  DEFB $FC,$01

; Fire-mode cursor box variables
;
; Used by the routines at 808A and 80D2.
  DEFW $0000              ; Offset table pointer
  DEFB $00                ; Pixel row of the box
  DEFB $00                ; Pixel column of the box
  DEFW $0000              ; Previous box position (row, column)
  DEFB $00                ; Flash phase

; Flash the fire-mode cursor box
;
; Used by the routines at 86FC and 8718 (when the game is in fire mode they
; come here instead of drawing the normal cursor). The box is drawn by
; inverting pixels, so drawing it twice in the same place rubs it out. When the
; cursor has moved, the old box is rubbed out first.
  LD A,($863D)            ; A='window scrolled' flag
  OR A                    ; Has the window scrolled?
  JR NZ,$80C3             ; Jump if so
  LD A,$01                ; A=1
  LD HL,$8089             ; HL=flash phase
  SUB (HL)                ; Flip it
  LD (HL),A               ; Store it
  LD A,($858F)            ; A='cursor moved' flag
  OR A                    ; Has the cursor moved?
  JR Z,$80A3              ; Jump if not
  LD A,($8089)            ; A=flash phase
  OR A                    ; Is it 0?
  JR Z,$80B3              ; Jump if so (rub out the old box first)
  LD HL,($84DE)           ; HL=cursor position
  LD ($8085),HL           ; Make it the box position
  CALL $80D2              ; Invert the box
  LD HL,($84DE)           ; HL=cursor position
  LD ($8087),HL           ; Remember it as the previous box position
  RET                     ; Return
  LD HL,($8087)           ; HL=previous box position
  LD ($8085),HL           ; Make it the box position
  CALL $80D2              ; Invert the box (rubbing out the old one)
  LD A,$01                ; A=1
  LD ($8089),A            ; Set the flash phase
  JR $80A3                ; Jump back to draw the new box
  CALL $843C              ; Draw the map window (which rubs out the box)
  LD A,$01                ; A=1
  LD ($8089),A            ; Set the flash phase
  LD A,$00                ; A=0
  LD ($863D),A            ; Clear the 'window scrolled' flag
  JR $80A3                ; Jump back to draw the box

; Invert the fire-mode cursor box
;
; Used by the routine at 808A.
;
; I:#R32901 Pixel row and column of the box
  LD A,$02                ; A=2
  LD ($7C91),A            ; Mode 2: invert pixels
  LD HL,$8031             ; Point at the offset table
  LD ($8083),HL           ; Set the table pointer
  LD B,$29                ; B=41 (pixels)
  PUSH BC                 ; Save the counter
  LD HL,($8083)           ; HL=table pointer
  LD E,(HL)               ; E=row offset
  INC HL                  ; Move to the column offset
  LD D,(HL)               ; D=column offset
  INC HL                  ; Move to the next pair
  LD ($8083),HL           ; Store the table pointer
  LD A,($8086)            ; A=pixel column of the box
  ADD A,D                 ; Add the column offset
  LD ($7C8E),A            ; Store it for plotting
  LD A,($8085)            ; A=pixel row of the box
  ADD A,E                 ; Add the row offset
  LD ($7C8F),A            ; Store it for plotting
  CALL $7C92              ; Invert the pixel
  POP BC                  ; Restore the counter
  DJNZ $80DF              ; Loop back for all 41 pixels
  RET                     ; Return

; Fire mode variables
;
; Used by the fire mode routines (98BC, 991C, 99B4).
  DEFB $00                ; Fire mode flag (1 while aiming)
  DEFB $00,$00            ; Unused
  DEFW $0000              ; Window origin when fire mode was entered
  DEFB $00                ; Pixel column of the firer in the map window
  DEFB $00                ; Pixel row of the firer in the map window
  DEFW $0000              ; Cursor position (row, column) of the firer when
                          ; fire mode was entered
  DEFW $0000              ; Address of the record of the object in use (the
                          ; weapon)
  DEFB $00                ; Damage lost over the distance of the shot
  DEFW $0000              ; Saved window origin
  DEFW $0000              ; Saved cursor position

; Convert the fire-mode cursor to map pixel coordinates
;
; Used by the routines at 98BC and 99B4. In fire mode the cursor position
; (84DE) is in pixels within the map window, so the map pixel position is 16
; times the window origin plus the cursor position.
;
; O:#R33080 Map pixel column
; O:#R33082 Map pixel row
  LD A,($82B9)            ; A=left column of the window
  LD H,$00                ; HL=16*left column
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD A,($84DF)            ; A=pixel column of the cursor
  LD D,$00                ; Add it
  LD E,A                  ;
  ADD HL,DE               ;
  LD ($8138),HL           ; Store the map pixel column
  LD A,($82B8)            ; A=top row of the window
  LD H,$00                ; HL=16*top row
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD A,($84DE)            ; A=pixel row of the cursor
  LD D,$00                ; Add it
  LD E,A                  ;
  ADD HL,DE               ;
  LD ($813A),HL           ; Store the map pixel row
  RET                     ; Return

; Fire panel variables
;
; Used by the routines at 810F, 813F and 99B4.
  DEFW $0000              ; Map pixel column
  DEFW $0000              ; Map pixel row
  DEFB $00                ; Chance to hit (per cent)
  DEFB $00                ; Cost of an aimed shot
  DEFB $00                ; Cost of a snap shot

; Show the fire panel
;
; Used by the routines at 64D3, 991C, 99B4, A0AC, A215 and A442. Prints the
; fire mode panel on the right of the screen and works out the shot figures:
;
; * Chance to hit (per cent) = weapon's base accuracy + weapon's accuracy bonus
;   per skill point x unit's weapon skill
; * Aimed shot cost = 8 x unit's maximum action points / weapon's aimed shot
;   rate
; * Snap shot cost = 8 x unit's maximum action points / weapon's snap shot rate
;
; The loop that multiplies the accuracy bonus by the weapon skill runs 256
; times when the skill is 0. Because 256 times anything is 0 in eight bits,
; this still gives the right answer.
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$22                ; Message 34 (the panel labels: "% Chance On Target",
                          ; "AMMO:", "ACTION POINTS:")
  CALL $8829              ; Print it
  LD A,$05                ; Attribute: cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,$23                ; Message 35 (the fire mode keys)
  CALL $8829              ; Print it
  LD A,$07                ; Attribute: white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$180F             ; Print position: row 15, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$24                ; Message 36 ("Cost=" twice)
  CALL $8829              ; Print it
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD IX,($93AA)           ; IX=address of the current unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  LD HL,$1800             ; Print position: row 0, column 24
  CALL $87CF              ; Print the weapon's name
  LD B,(IX+$10)           ; B=unit's weapon skill
  LD IX,($8108)           ; IX=address of the weapon's record
  LD A,$00                ; A=0
  ADD A,(IX+$04)          ; Add the weapon's accuracy bonus once for each skill
                          ; point
  DJNZ $8184              ; Loop back
  ADD A,(IX+$03)          ; Add the weapon's base accuracy
  LD ($813C),A            ; Store the chance to hit
  LD HL,$1804             ; Print position: row 4, column 24
  LD ($82BC),HL           ; Set the print position
  CALL $8DBA              ; Print the chance to hit
  LD B,(IX+$06)           ; B=weapon's aimed shot rate
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$06)           ; A=unit's maximum action points
  CALL $7A8A              ; C=8*maximum action points/aimed shot rate
  LD A,C                  ; A=aimed shot cost
  LD ($813D),A            ; Store it
  LD HL,$1D0F             ; Print position: row 15, column 29
  LD ($82BC),HL           ; Set the print position
  CALL $8DBA              ; Print the aimed shot cost
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD IX,($8108)           ; IX=address of the weapon's record
  LD B,(IX+$07)           ; B=weapon's snap shot rate
  CALL $7A8A              ; C=8*maximum action points/snap shot rate
  LD A,C                  ; A=snap shot cost
  LD ($813E),A            ; Store it
  LD HL,$1D12             ; Print position: row 18, column 29
  LD ($82BC),HL           ; Set the print position
  CALL $8DBA              ; Print the snap shot cost
  LD HL,$1806             ; Print position: row 6, column 24
  LD IX,($93AA)           ; IX=address of the unit's record
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$01)           ; A=ammunition in the weapon
  CALL $8DBA              ; Print it
  LD HL,$1809             ; Print position: row 9, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$07)           ; A=unit's action points
  CALL $8DBA              ; Print them
  RET                     ; Return

; Deviate one coordinate of a missed shot
;
; Used by the routine at 99B4 when a shot misses. The coordinate moves by
; D/(65+R) pixels (rounded, but with the rounding test the wrong way round),
; where D is an eighth of the maximum deviation (823C) and R is a random number
; from 0 to 84+1.5 x the chance to hit. A better chance to hit therefore means
; a smaller miss. Whether the coordinate moves up or down (left or right) is
; decided by a second random number from 0 to 99 (below 50 means minus).
;
; I:#R33342 Coordinate (map pixels)
; O:HL New coordinate
  LD HL,$813C             ; HL=chance to hit
  LD B,(HL)               ; B=chance to hit
  LD A,$55                ; A=85
  ADD A,B                 ; Add the chance
  SRL B                   ; Halve the chance
  ADD A,B                 ; Add half the chance
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number
  ADD A,$41               ; Add 65 (in one byte: wraps round to 0 or a small
                          ; number when the random number is 191 or more; see
                          ; the bugs page)
  LD D,$00                ; DE=divisor
  LD E,A                  ;
  LD HL,($823C)           ; HL=maximum deviation
  SRL H                   ; Divide it by 8
  RR L                    ;
  SRL H                   ;
  RR L                    ;
  SRL H                   ;
  RR L                    ;
  LD C,$00                ; C=0
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Take away the divisor
  JR C,$8217              ; Jump if the result went below 0
  INC C                   ; Count the subtraction
  JR $820F                ; Jump back
  ADD HL,DE               ; HL=remainder
  SRL D                   ; DE=divisor/2
  RR E                    ; Carry the shifted bit into the low byte
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Compare the remainder with half the divisor
  JR NC,$8222             ; Jump if the remainder is at least half (no rounding
                          ; up)
  INC C                   ; Round the result up (when the remainder is below
                          ; half: the test is the wrong way round)
  LD D,$00                ; DE=deviation
  LD E,C                  ;
  LD HL,($823E)           ; HL=coordinate
  LD A,$64                ; A=100
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number from 0 to 99
  CP $32                  ; Is it 50 or more?
  JR C,$8236              ; Jump if not
  ADD HL,DE               ; Move the coordinate one way
  RET                     ; Return
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Move the coordinate the other way
  RET                     ; Return

; Shot deviation variables
;
; Used by the routines at 81E9 and 99B4.
  DEFW $0000              ; Length of the shot (twice the longer distance plus
                          ; the shorter one, in map pixels)
  DEFW $0000              ; Maximum deviation
  DEFW $0000              ; Coordinate to deviate
  DEFB $00                ; How far the roll missed by (roll-chance+1)

; Find the cell where a shot stopped
;
; Used by the routine at 99B4. Turns the shot's last pixel position in the map
; window into a cell, sets it as the target cell and returns its map address.
;
; O:HL Map address of the cell
  LD A,($7D7A)            ; A=pixel row of the shot
  SRL A                   ; A=row/16
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  LD ($84DE),A            ; Put it in the cursor position
  LD A,($7D78)            ; A=pixel column of the shot
  SRL A                   ; A=column/16
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  LD ($84DF),A            ; Put it in the cursor position
  CALL $8C51              ; Set the target cell from the cursor
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  RET                     ; Return

; Draw the 'hit' animation
;
; Used by the routine at 9832 when a unit attacks a piece of terrain. Draws
; four frames (EC0F) at the cursor, each with a burst of the sound at A629.
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$A629             ; HL=sound effect data at A629
  CALL $A706              ; Copy it to the sound workspace
  LD B,$04                ; B=4 (frames)
  LD HL,$EC0F             ; Point at the first frame
  PUSH BC                 ; Save the counter
  PUSH HL                 ; Save the frame address
  LD ($5C36),HL           ; Point CHARS at the frame
  LD HL,($84DE)           ; HL=cursor position
  LD ($82BA),HL           ; Make it the tile position
  CALL $83F6              ; Draw the frame
  CALL $A712              ; Play the sound
  POP HL                  ; Restore the frame address
  LD DE,$0020             ; Move to the next frame
  ADD HL,DE               ; Point at the next frame
  POP BC                  ; Restore the counter
  DJNZ $8278              ; Loop back for all four frames
  RET                     ; Return

; Check whether the fire-mode cursor is on the firer
;
; Used by the routines at 991C, 99A2 and 99B4. A unit cannot aim at itself.
;
; O:A Map code of the cell under the cursor
; O:F Zero flag set if it is the current unit
  LD A,($84DE)            ; A=pixel row of the cursor
  SRL A                   ; A=row/16
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  LD E,A                  ; E=cursor cell row
  LD A,($84DF)            ; A=pixel column of the cursor
  SRL A                   ; A=column/16
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  LD D,A                  ; D=cursor cell column
  LD HL,($82B8)           ; HL=window origin
  ADD HL,DE               ; Add the cursor cell
  EX DE,HL                ; DE=cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code there
  LD HL,$8BDE             ; HL=current unit's code
  CP (HL)                 ; Is it the current unit?
  RET                     ; Return

; Screen variables
;
; Used by many routines.
  DEFB $00                ; Top row of the map window (0-39)
  DEFB $00                ; Left column of the map window (0-69)
  DEFB $00                ; Tile row in the map window (0-10)
  DEFB $00                ; Tile column in the map window (0-10)
  DEFB $00                ; Print row (0-23)
  DEFB $00                ; Print column (0-31)
  DEFB $41                ; [B_ATTR] Border attribute
  DEFB $38                ; Print attribute
  DEFW $0000              ; Work pointer (used by many routines)
  DEFW $4000              ; [P_DATA] Screen address of the first pixel line of
  DEFW $4020              ; each character row (0-23)
  DEFW $4040              ;
  DEFW $4060              ;
  DEFW $4080              ;
  DEFW $40A0              ;
  DEFW $40C0              ;
  DEFW $40E0              ;
  DEFW $4800              ;
  DEFW $4820              ;
  DEFW $4840              ;
  DEFW $4860              ;
  DEFW $4880              ;
  DEFW $48A0              ;
  DEFW $48C0              ;
  DEFW $48E0              ;
  DEFW $5000              ;
  DEFW $5020              ;
  DEFW $5040              ;
  DEFW $5060              ;
  DEFW $5080              ;
  DEFW $50A0              ;
  DEFW $50C0              ;
  DEFW $50E0              ;

; Print a character
;
; Used by many routines. Copies the eight bytes of a character from the
; character set that CHARS (23606) points at to the screen and sets its
; attribute. Both the font and the tiles are drawn this way: each tile is four
; characters.
;
; Julian Gollop's own label for this routine was FPRINT (see his names).
;
;   A Character code
; I:#R33468 Print position (row, column)
; I:#R33471 Attribute
  PUSH HL                 ; Save HL, DE and AF
  PUSH DE                 ; Save DE
  PUSH AF                 ; Save AF
  LD DE,($82BC)           ; DE=print position
  LD A,D                  ; A=column
  LD D,$00                ; DE=row
  LD HL,$82C2             ; Point at the row's entry in the screen address
  ADD HL,DE               ; table
  ADD HL,DE               ;
  LD E,(HL)               ; E=low byte of the address
  INC HL                  ; Move to the high byte
  LD D,(HL)               ; D=high byte
  LD L,A                  ; HL=column
  LD H,$00                ;
  ADD HL,DE               ; HL=screen address of the character cell
  POP AF                  ; Restore the character code
  PUSH HL                 ; Save the screen address
  LD DE,($5C36)           ; DE=CHARS
  LD H,$00                ; HL=8*character code
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,DE               ; Point at the character's bytes
  POP DE                  ; DE=screen address
  LD B,$08                ; B=8 (pixel lines)
  LD A,(HL)               ; [PR_LOO] A=byte of the character
  LD (DE),A               ; Put it on the screen
  INC D                   ; Move down a pixel line
  INC HL                  ; Move to the next byte
  DJNZ $8318              ; Loop back for all eight
  EX DE,HL                ; HL=screen address below the cell
  DEC H                   ; Back to the last pixel line of the cell
  LD A,H                  ; HL=attribute address of the cell
  RRCA                    ;
  RRCA                    ;
  RRCA                    ;
  AND $03                 ;
  OR $58                  ;
  LD H,A                  ;
  LD A,($82BF)            ; A=attribute
  LD (HL),A               ; Set it
  POP DE                  ; Restore DE and HL
  POP HL                  ; Restore HL
  RET                     ; Return

; Border graphics
;
; Used by the routine at 8370. Eight characters: the left and right edges, the
; top and bottom edges, and the four corners of the border round the map
; window.
;
; Julian Gollop's own label for this table was B_DATA (see his names).
  DEFB $73,$73,$73,$73,$73,$73,$73,$73
  DEFB $00,$FF,$FF,$FF,$00,$00,$FF,$FF
  DEFB $CE,$CE,$CE,$CE,$CE,$CE,$CE,$CE
  DEFB $FF,$FF,$00,$00,$FF,$FF,$FF,$00
  DEFB $00,$0F,$1F,$3F,$78,$70,$71,$73
  DEFB $00,$F0,$F8,$FC,$1E,$0E,$8E,$CE
  DEFB $73,$71,$70,$78,$3F,$1F,$0F,$00
  DEFB $CE,$8E,$0E,$1E,$FC,$F8,$F0,$00

; Draw the border around the map window
;
; Used by the routine at 6144.
  PUSH HL                 ; Save the registers
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save BC
  PUSH AF                 ; Save AF
  LD HL,($5C36)           ; Save CHARS
  LD ($82C0),HL           ; Set work pointer to CHARS (character set pointer)
  LD HL,$8330             ; Point CHARS at the border graphics
  LD ($5C36),HL           ;
  LD A,($82BE)            ; A=border attribute
  LD ($82BF),A            ; Make it the print attribute
  LD B,$16                ; B=22 (character rows down each side)
  PUSH BC                 ; [BP_L1] Save the counter
  LD A,$17                ; A=row (1-22)
  SUB B                   ;
  LD H,A                  ; H=row
  LD L,$00                ; L=0
  LD ($82BC),HL           ; Set the print position (column 0)
  LD A,$01                ; Character 1 (the left edge)
  CALL $82F2              ; Print it
  LD L,$17                ; Column 23
  LD ($82BC),HL           ; Set the print position
  LD A,$03                ; Character 3 (the right edge)
  CALL $82F2              ; Print it
  POP BC                  ; Restore the counter
  DJNZ $8388              ; Loop back for all 22 rows
  LD B,$16                ; B=22 (character columns along the top and bottom)
  PUSH BC                 ; [BP_L2] Save the counter
  LD A,$17                ; A=23-B (unused)
  SUB B                   ; Subtract the counter
  LD L,B                  ; L=column (22 down to 1)
  LD H,$00                ; H=0 (row 0)
  LD ($82BC),HL           ; Set the print position
  LD A,$00                ; Character 0 (the top edge)
  CALL $82F2              ; Print it
  LD H,$17                ; Row 23
  LD ($82BC),HL           ; Set the print position
  LD A,$02                ; Character 2 (the bottom edge)
  CALL $82F2              ; Print it
  POP BC                  ; Restore the counter
  DJNZ $83A6              ; Loop back for all 22 columns
  LD HL,$0000             ; Top left corner
  LD ($82BC),HL           ; Set the print position
  LD A,$04                ; Character 4
  CALL $82F2              ; Print it
  LD H,$17                ; Top right corner
  LD ($82BC),HL           ; Set the print position
  LD A,$05                ; Character 5
  CALL $82F2              ; Print it
  LD L,$17                ; Bottom right corner
  LD ($82BC),HL           ; Set the print position
  LD A,$07                ; Character 7
  CALL $82F2              ; Print it
  LD H,$00                ; Bottom left corner
  LD ($82BC),HL           ; Set the print position
  LD A,$06                ; Character 6
  CALL $82F2              ; Print it
  LD HL,($82C0)           ; Restore CHARS
  LD ($5C36),HL           ;
  POP AF                  ; Restore the registers
  POP BC                  ; Restore BC
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Draw a tile in the map window
;
; Used by many routines. Prints characters 0 to 3 of the graphics that CHARS
; points at as a 2x2 block at a tile position in the map window (tile row r,
; column c is at character row 2r+1, column 2c+1, inside the border).
;
; I:#R33466 Tile position (row, column)
  LD HL,($82BA)           ; HL=tile position
  SLA H                   ; H=2*column
  INC H                   ; Add 1 for the border
  SLA L                   ; L=2*row
  INC L                   ; Add 1 for the border
  LD ($82BC),HL           ; Set the print position
  LD A,$00                ; Character 0 (top left)
  CALL $82F2              ; Print it
  INC H                   ; One column right
  LD ($82BC),HL           ; Set the print position
  LD A,$01                ; Character 1 (top right)
  CALL $82F2              ; Print it
  DEC H                   ; One column left
  INC L                   ; One row down
  LD ($82BC),HL           ; Set the print position
  LD A,$02                ; Character 2 (bottom left)
  CALL $82F2              ; Print it
  INC H                   ; One column right
  LD ($82BC),HL           ; Set the print position
  LD A,$03                ; Character 3 (bottom right)
  CALL $82F2              ; Print it
  RET                     ; Return

; Get the map address of a cell
;
; Used by many routines. The map at C350 is 80 cells wide and 50 high, one byte
; per cell.
;
;   E Row (0-49)
;   D Column (0-79)
; O:HL 50000+80*row+column
  LD L,E                  ; HL=64*row
  LD H,$00                ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD A,D                  ; A=column
  LD D,$00                ; D=0, so DE=row
  LD B,$10                ; B=16
  ADD HL,DE               ; [LOO_1] Add the row 16 more times (HL=80*row)
  DJNZ $8432              ; Loop back
  LD E,A                  ; DE=column
  ADD HL,DE               ; Add it
  LD DE,$C350             ; DE=50000 (the map)
  ADD HL,DE               ; Add it
  RET                     ; Return

; Draw the map window
;
; Used by many routines. Draws the 11x11 cells of the map whose top left corner
; is at the window origin (82B8), a row at a time.
  LD DE,($82B8)           ; DE=window origin
  CALL $8424              ; HL=its map address
  LD ($82C0),HL           ; Store it
  LD B,$0B                ; B=11 (rows)
  PUSH BC                 ; [OUTL] Save the counter
  LD A,$0B                ; A=tile row (0-10)
  SUB B                   ;
  LD ($82BA),A            ; Set the tile row
  LD A,$00                ; A=0
  LD ($82BB),A            ; Start at tile column 0
  LD B,$0B                ; B=11 (columns)
  PUSH BC                 ; [INL] Save the counter
  LD HL,($82C0)           ; HL=map pointer
  LD A,(HL)               ; A=map code
  INC HL                  ; Move to the next cell
  LD ($82C0),HL           ; Store the map pointer
  CALL $779C              ; Draw the tile
  LD HL,($82BA)           ; HL=tile position
  INC H                   ; Move one column right
  LD ($82BA),HL           ; Store it
  POP BC                  ; Restore the counter
  DJNZ $8456              ; Loop back for all 11 columns
  LD HL,($82C0)           ; HL=map pointer
  LD DE,$0045             ; Move to the start of the next row (80-11=69 cells
                          ; on)
  ADD HL,DE               ; Point at the start of the next row
  LD ($82C0),HL           ; Store the map pointer
  POP BC                  ; Restore the counter
  DJNZ $8448              ; Loop back for all 11 rows
  RET                     ; Return

; Draw the map window a column at a time
;
; Used by the routine at 86C6 after the window has scrolled sideways. Draws the
; same 11x11 cells as 843C, but column by column.
;
; Julian Gollop's own label for this routine was P2SCRN (see his names).
  LD DE,($82B8)           ; DE=window origin
  CALL $8424              ; HL=its map address
  LD ($82C0),HL           ; Store it
  LD B,$0B                ; B=11 (columns)
  PUSH BC                 ; [OUTL2] Save the counter
  LD A,$0B                ; A=tile column (0-10)
  SUB B                   ;
  LD ($82BB),A            ; Set the tile column
  LD A,$00                ; A=0
  LD ($82BA),A            ; Start at tile row 0
  LD B,$0B                ; B=11 (rows)
  PUSH BC                 ; [INL2] Save the counter
  LD HL,($82C0)           ; HL=map pointer
  LD A,(HL)               ; A=map code
  LD DE,$0050             ; DE=80
  ADD HL,DE               ; Move down a row
  LD ($82C0),HL           ; Store the map pointer
  CALL $779C              ; Draw the tile
  LD HL,($82BA)           ; HL=tile position
  INC L                   ; Move one row down
  LD ($82BA),HL           ; Store it
  POP BC                  ; Restore the counter
  DJNZ $8494              ; Loop back for all 11 rows
  LD HL,($82C0)           ; HL=map pointer
  LD DE,$036F             ; DE=879 (11 rows less one cell)
  XOR A                   ; Clear the carry flag
  SBC HL,DE               ; Move back to the top of the next column
  LD ($82C0),HL           ; Store the map pointer
  POP BC                  ; Restore the counter
  DJNZ $8486              ; Loop back for all 11 columns
  RET                     ; Return

; Cursor graphic
;
; Used by the routine at 86FC. Four characters: a square bracket in each corner
; of the tile.
;
; Julian Gollop's own label for this table was C1_DAT (see his names).
  DEFB $00,$7F,$7F,$7F,$7F,$78,$78,$78
  DEFB $00,$FE,$FE,$FE,$FE,$1E,$1E,$1E
  DEFB $78,$78,$78,$7F,$7F,$7F,$7F,$00
  DEFB $1E,$1E,$1E,$FE,$FE,$FE,$FE,$00

; Cursor variables
;
; Used by the cursor and keyboard routines.
;
; Julian Gollop's own label for the first variable here was K_STAT (see his
; names).
  DEFB $01                ; Information shown flag (1 while the cursor cell's
                          ; information is on the panel)
  DEFB $00                ; Cursor row in the map window (0-10, or a pixel row
                          ; in fire mode)
  DEFB $00                ; Cursor column in the map window (0-10, or a pixel
                          ; column in fire mode)
  DEFW $84BD              ; [CURDAT] Address of the cursor graphic
  DEFW $0000              ; [CURTEM] Previous cursor position
  DEFB $00                ; Key code (from the ROM KEY-SCAN routine)
  DEFW $0001              ; [COUNT] Cursor flash timer
  DEFB $00                ; [CURTYP] Cursor flash phase

; Read the keyboard once and handle the cursor
;
; Used by the routines at 77B6 and 991C. Flashes the cursor (drawing it and
; then the map tile under it in turn, each for a while), scans the keyboard
; once, moves the cursor if a direction key is pressed (8591) and keeps the
; cursor cell information up to date (8540). After a cursor move the routine
; goes round again at once; otherwise it returns, with or without a key.
;
; O:#R34020 Key code (255 if no key is pressed)
  PUSH AF                 ; Save the registers
  PUSH BC                 ; Save BC
  PUSH DE                 ; Save DE
  PUSH HL                 ; Save HL
  LD HL,($84E5)           ; [CURLOO] HL=cursor flash timer
  DEC HL                  ; Count it down
  LD ($84E5),HL           ; Store it
  LD A,H                  ; Has it reached 0? (H+L is 0 only when both are 0,
  ADD A,L                 ; or when they add up to 256)
  JR NZ,$851B             ; Jump if not
  LD A,($84E7)            ; A=flash phase
  OR A                    ; Is it 0?
  JR NZ,$850D             ; Jump if not
  CALL $86FC              ; Draw the cursor
  LD A,$01                ; A=1
  LD ($84E7),A            ; Next phase: show the map tile
  LD HL,$FDE8             ; Timer: 65,000 for the cursor
  LD ($84E5),HL           ; Set it
  JR $851B                ; Jump forward
  CALL $8718              ; [UNDO] Draw the map tile under the cursor
  LD A,$00                ; A=0
  LD ($84E7),A            ; Next phase: show the cursor
  LD HL,$C738             ; Timer: 51,000 for the tile
  LD ($84E5),HL           ; Set it
  CALL $028E              ; [CONT13] Scan the keyboard (ROM KEY-SCAN)
  LD A,E                  ; A=key number
  LD ($84E4),A            ; Store it
  CALL $8591              ; Move the cursor if a direction key is pressed
  CALL $8540              ; Update the cursor cell information
  LD A,($858F)            ; A='cursor moved' flag
  OR A                    ; Has the cursor moved?
  JR Z,$853B              ; Jump if not
  LD HL,$0001             ; Timer 1: draw the cursor straight away
  LD ($84E5),HL           ; Set it
  LD A,$00                ; A=0
  LD ($84E7),A            ; Cursor phase
  JR $84EC                ; Jump back to read the keyboard again
  POP HL                  ; [BAKKY] Restore the registers
  POP DE                  ; Restore DE
  POP BC                  ; Restore BC
  POP AF                  ; Restore AF
  RET                     ; Return

; Keep the cursor cell information up to date
;
; Used by the routine at 84E8. While the cursor moves, the information is
; cleared; when the cursor has stopped, the side panel shows what is in the
; cell under it (8766) and the turn controls. In fire mode only the clearing is
; done.
;
; Julian Gollop's own label for this routine was KS_CHK (see his names).
  LD A,($858F)            ; A='cursor moved' flag
  OR A                    ; Has the cursor moved?
  JR NZ,$856C             ; Jump if so
  LD A,($84DD)            ; A=information shown flag
  OR A                    ; Is the information already shown?
  RET NZ                  ; Return if so
  LD A,$01                ; A=1
  LD ($84DD),A            ; Set the flag
  LD A,($80FF)            ; A=fire mode flag
  OR A                    ; Is the game in fire mode?
  RET NZ                  ; Return if so
  CALL $8733              ; Print the panel labels ("MAP:", "OBJECT:", "UNIT:",
                          ; "OBJECT IN USE:")
  CALL $8766              ; Show what is under the cursor
  LD HL,$1811             ; Print position: row 17, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$05                ; Attribute: cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,$04                ; Message 4 (the turn controls)
  CALL $8829              ; Print it
  RET                     ; Return
  LD A,($84DD)            ; [PRESSD] A=information shown flag
  OR A                    ; Is the information shown?
  RET Z                   ; Return if not
  LD A,($80FF)            ; A=fire mode flag
  OR A                    ; Is the game in fire mode?
  JR NZ,$857A             ; Jump if so
  CALL $8733              ; Print the panel labels again (rubbing out the
                          ; information)
  LD B,$A0                ; [QUARK] B=160
  CALL $8587              ; [LOO_6] Pause
  DJNZ $857C              ; Loop back
  LD A,$00                ; [NOGGY] A=0
  LD ($84DD),A            ; Clear the information shown flag
  RET                     ; Return

; Pause briefly
;
; Used by many routines. A delay loop of 255 DJNZ instructions (about a
; millisecond).
  PUSH BC                 ; Save BC
  LD B,$FF                ; B=255
  DJNZ $858A              ; [LOO_4] Count down
  POP BC                  ; Restore BC
  RET                     ; Return

; Cursor movement flags
;
; Used by the routines at 8591 to 86C6.
;
; Julian Gollop's own label for the first variable here was LR_SCR (see his
; names).
  DEFB $00                ; 'Window scrolled sideways' flag
  DEFB $00                ; 'Cursor moved' flag
  DEFB $00                ; 'Diagonal move' flag

; Move the cursor if a direction key is pressed
;
; Used by the routine at 84E8. Outside fire mode the screen is updated at once
; (86C6).
;
; Julian Gollop's own label for this routine was PRE_K (see his names).
;
; A Key code
  CALL $85A1              ; Move the cursor
  LD A,($80FF)            ; A=fire mode flag
  OR A                    ; Is the game in fire mode?
  RET NZ                  ; Return if so
  LD A,($858F)            ; A='cursor moved' flag
  OR A                    ; Has the cursor moved?
  CALL NZ,$86C6           ; Update the screen if so
  RET                     ; Return

; Move the cursor for a direction key
;
; Used by the routines at 8591 and 9653. The eight keys around S move the
; cursor: Q, W and E up, A and D sideways, Z, X and C down. When the cursor is
; at the edge of the window, the window scrolls instead (as long as the map
; goes on).
;
; A Key code (from the ROM KEY-SCAN routine)
  LD HL,$858E             ; Clear the movement flags
  LD (HL),$00             ;
  LD HL,$858F             ;
  LD (HL),$00             ;
  LD HL,$8590
  LD (HL),$00             ; Set 'diagonal move' flag to 0
  LD HL,($84DE)           ; HL=cursor position
  LD ($84E2),HL           ; Remember it as the previous position
  CP $16                  ; Is it D (key 22)?
  JR NZ,$85C3             ; Jump if not
  CALL $8640              ; Move right
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  RET                     ; Return
  CP $26                  ; [NOT_R] Is it A (key 38)?
  JR NZ,$85D0             ; Jump if not
  CALL $8664              ; Move left
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  RET                     ; Return
  CP $1D                  ; [NOT_L] Is it W (key 29)?
  JR NZ,$85DD             ; Jump if not
  CALL $8688              ; Move up
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  RET                     ; Return
  CP $17                  ; [NOT_U] Is it X (key 23)?
  JR NZ,$85EA             ; Jump if not
  CALL $86A7              ; Move down
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  RET                     ; Return
  CP $15                  ; [NOT_D] Is it E (key 21)?
  JR NZ,$85FF             ; Jump if not
  CALL $8688              ; Move up
  CALL $8640              ; Move right
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  LD A,$01                ; A=1
  LD ($8590),A            ; Set the 'diagonal move' flag
  RET                     ; Return
  CP $25                  ; [NOT_UR] Is it Q (key 37)?
  JR NZ,$8614             ; Jump if not
  CALL $8688              ; Move up
  CALL $8664              ; Move left
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  LD A,$01                ; A=1
  LD ($8590),A            ; Set the 'diagonal move' flag
  RET                     ; Return
  CP $1F                  ; [NOT_UL] Is it Z (key 31)?
  JR NZ,$8629             ; Jump if not
  CALL $86A7              ; Move down
  CALL $8664              ; Move left
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  LD A,$01                ; A=1
  LD ($8590),A            ; Set the 'diagonal move' flag
  RET                     ; Return
  CP $0F                  ; [NOT_DL] Is it C (key 15)?
  RET NZ                  ; Return if not
  CALL $86A7              ; Move down
  CALL $8640              ; Move right
  LD A,$01                ; A=1
  LD ($858F),A            ; Set the 'cursor moved' flag
  LD A,$01                ; A=1
  LD ($8590),A            ; Set the 'diagonal move' flag
  RET                     ; Return

; Cursor limits
;
; Used by the routines at 8640 to 86C6. In fire mode the limits become 167 and
; 8, because the cursor then moves a pixel at a time.
  DEFB $00                ; 'Window scrolled' flag
  DEFB $0A                ; Highest cursor position before the window scrolls
                          ; (10)
  DEFB $00                ; Lowest cursor position before the window scrolls
                          ; (0)

; Move the cursor right
;
; Used by the routine at 85A1.
;
; Julian Gollop's own label for this routine was RIGHT (see his names).
  LD HL,($84DE)           ; HL=cursor position
  LD A,($863E)            ; A=highest cursor position
  CP H                    ; Is the cursor at the right of the window?
  JR NZ,$865F             ; Jump if not
  LD HL,($82B8)           ; HL=window origin
  LD A,$45                ; A=69
  CP H                    ; Is the right edge of the map already in view?
  RET Z                   ; Return if so
  INC H                   ; Move the window one column right
  LD ($82B8),HL           ; Store the window origin
  LD A,$01                ; A=1
  LD ($863D),A            ; Set the 'window scrolled' flag
  LD A,$01                ; A=1
  LD ($858E),A            ; Set the 'window scrolled sideways' flag
  RET                     ; Return
  INC H                   ; [NO_RSC] Move the cursor one column right
  LD ($84DE),HL           ; Store the cursor position
  RET                     ; Return

; Move the cursor left
;
; Used by the routine at 85A1.
;
; Julian Gollop's own label for this routine was LEFT (see his names).
  LD HL,($84DE)           ; HL=cursor position
  LD A,($863F)            ; A=lowest cursor position
  CP H                    ; Is the cursor at the left of the window?
  JR NZ,$8683             ; Jump if not
  LD HL,($82B8)           ; HL=window origin
  LD A,$00                ; A=0
  CP H                    ; Is the left edge of the map already in view?
  RET Z                   ; Return if so
  DEC H                   ; Move the window one column left
  LD ($82B8),HL           ; Store the window origin
  LD A,$01                ; A=1
  LD ($863D),A            ; Set the 'window scrolled' flag
  LD A,$01                ; A=1
  LD ($858E),A            ; Set the 'window scrolled sideways' flag
  RET                     ; Return
  DEC H                   ; [NO_LSC] Move the cursor one column left
  LD ($84DE),HL           ; Store the cursor position
  RET                     ; Return

; Move the cursor up
;
; Used by the routine at 85A1.
;
; Julian Gollop's own label for this routine was UP (see his names).
  LD HL,($84DE)           ; HL=cursor position
  LD A,($863F)            ; A=lowest cursor position
  CP L                    ; Is the cursor at the top of the window?
  JR NZ,$86A2             ; Jump if not
  LD HL,($82B8)           ; HL=window origin
  LD A,$00                ; A=0
  CP L                    ; Is the top edge of the map already in view?
  RET Z                   ; Return if so
  DEC L                   ; Move the window one row up
  LD ($82B8),HL           ; Store the window origin
  LD A,$01                ; A=1
  LD ($863D),A            ; Set the 'window scrolled' flag
  RET                     ; Return
  DEC L                   ; [NO_USC] Move the cursor one row up
  LD ($84DE),HL           ; Store the cursor position
  RET                     ; Return

; Move the cursor down
;
; Used by the routine at 85A1.
;
; Julian Gollop's own label for this routine was DOWN (see his names).
  LD HL,($84DE)           ; HL=cursor position
  LD A,($863E)            ; A=highest cursor position
  CP L                    ; Is the cursor at the bottom of the window?
  JR NZ,$86C1             ; Jump if not
  LD HL,($82B8)           ; HL=window origin
  LD A,$27                ; A=39
  CP L                    ; Is the bottom edge of the map already in view?
  RET Z                   ; Return if so
  INC L                   ; Move the window one row down
  LD ($82B8),HL           ; Store the window origin
  LD A,$01                ; A=1
  LD ($863D),A            ; Set the 'window scrolled' flag
  RET                     ; Return
  INC L                   ; [NO_DSC] Move the cursor one row down
  LD ($84DE),HL           ; Store the cursor position
  RET                     ; Return

; Update the screen after a cursor move
;
; Used by the routine at 8591. If the window scrolled, it is redrawn (column by
; column after a sideways scroll) and the cursor drawn. Otherwise the cursor is
; drawn in its new place, the old cell is redrawn, and there is a short pause.
;
; Julian Gollop's own label for this routine was REPRIN (see his names).
  LD A,($863D)            ; A='window scrolled' flag
  OR A                    ; Did the window scroll?
  JR Z,$86E5              ; Jump if not
  LD A,$00                ; A=0
  LD ($863D),A            ; Clear the flag
  LD A,($858E)            ; A='window scrolled sideways' flag
  OR A                    ; Was it a sideways scroll?
  JR Z,$86DE              ; Jump if not
  CALL $847A              ; Draw the window column by column
  CALL $86FC              ; Draw the cursor
  RET                     ; Return
  CALL $843C              ; [NORMAL] Draw the window
  CALL $86FC              ; Draw the cursor
  RET                     ; Return
  CALL $86FC              ; [NOT_SC] Draw the cursor
  LD B,$50                ; B=80 (not used: the pause below sets B again)
  LD DE,($82B8)           ; DE=window origin
  LD HL,($84E2)           ; HL=previous cursor position
  CALL $8726              ; Redraw the map tile there
  LD B,$50                ; B=80
  CALL $8587              ; [LOO_11] Pause
  DJNZ $86F6              ; Loop back
  RET                     ; Return

; Draw the cursor
;
; Used by many routines. In fire mode the box cursor is flashed instead (808A).
;
; Julian Gollop's own label for this routine was P_CURS (see his names).
  LD A,($80FF)            ; A=fire mode flag
  OR A                    ; Is the game in fire mode?
  JP NZ,$808A             ; Flash the box cursor instead if so
  LD HL,($84E0)           ; HL=address of the cursor graphic
  LD ($5C36),HL           ; Point CHARS at it
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,($84DE)           ; HL=cursor position
  LD ($82BA),HL           ; Make it the tile position
  CALL $83F6              ; Draw the cursor
  RET                     ; Return

; Draw the map tile under the cursor
;
; Used by the routines at 84E8 and 86C6 (which uses the entry point at 8726).
; In fire mode the box cursor is flashed instead (808A).
;
; The entry point at 8726 draws the map tile for a tile position HL in the map
; window whose origin is DE.
;
; Julian Gollop's own label for this routine was UNPRIN (see his names).
  LD A,($80FF)            ; A=fire mode flag
  OR A                    ; Is the game in fire mode?
  JP NZ,$808A             ; Flash the box cursor instead if so
  LD DE,($82B8)           ; DE=window origin
  LD HL,($84DE)           ; HL=cursor position
; This entry point is used by the routine at 86C6.
  LD ($82BA),HL           ; [UP2] Make it the tile position
  ADD HL,DE               ; Add the window origin
  EX DE,HL                ; DE=cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code
  CALL $779C              ; Draw the tile
  RET                     ; Return

; Print the cursor information panel labels
;
; Used by many routines. Prints message 53 ("MAP:", "OBJECT:", "UNIT:", "OBJECT
; IN USE:" and the blank lines between them) down the right of the screen,
; which also rubs out whatever was there.
  PUSH HL                 ; Save the registers
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save BC
  PUSH AF                 ; Save AF
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$35                ; Message 53
  CALL $8824              ; Print it
  POP AF                  ; Restore the registers
  POP BC                  ; Restore BC
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Clear the side panel
;
; Used by many routines. Prints message 54 (the unit panel's labels) in black
; ink on black paper, which blanks the panel.
  PUSH HL                 ; Save the registers
  PUSH DE                 ; Save DE
  PUSH BC                 ; Save BC
  PUSH AF                 ; Save AF
  LD A,$00                ; A=0 (black ink on black paper)
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$36                ; Message 54
  CALL $8824              ; Print it (invisibly)
  POP AF                  ; Restore the registers
  POP BC                  ; Restore BC
  POP DE                  ; Restore DE
  POP HL                  ; Restore HL
  RET                     ; Return

; Map code under the cursor
;
; Set by the routines at 6415 and 8766.
  DEFB $00

; Show what is under the cursor
;
; Used by the routines at 7885 and 8540. Prints the name of the terrain in the
; cell under the cursor beside 'MAP:', the object there beside 'OBJECT:', the
; unit beside 'UNIT:' and its object in use beside 'OBJECT IN USE:'.
  LD DE,($84DE)           ; DE=cursor position
  LD HL,($82B8)           ; HL=window origin
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  ADD HL,DE               ; Add them
  EX DE,HL                ; DE=cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code
  LD ($8765),A            ; Store it
  CP $C8                  ; Is it a unit?
  JR NC,$878A             ; Jump if so
  CP $92                  ; Is it an object?
  JR NC,$87B9             ; Jump if so
  LD HL,$1801             ; Print position: row 1, column 24 (beside 'MAP:')
  CALL $87CF              ; Print the terrain's name
  RET                     ; Return
  LD HL,$1809             ; [CHR_DO] Print position: row 9, column 24 (beside
                          ; 'UNIT:')
  CALL $87CF              ; Print the unit's name
  LD A,($8765)            ; A=unit code
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  LD HL,$180E             ; Print position: row 14, column 24 (beside 'OBJECT
                          ; IN USE:')
  CALL $87CF              ; Print the object's name
  LD A,(IX+$14)           ; A=map code under the unit
  CP $92                  ; Is it an object?
  JR C,$87B2              ; Jump if not
  LD HL,$1805             ; Print position: row 5, column 24 (beside 'OBJECT:')
  CALL $87CF              ; Print the object's name
  CALL $8BE3              ; Collect the objects in the cell
  LD A,($8BAD)            ; A=terrain under the objects
  LD HL,$1801             ; [NOT_OB] Print position: row 1, column 24 (beside
                          ; 'MAP:')
  CALL $87CF              ; Print the terrain's name
  RET                     ; Return
  CALL $8BE3              ; [OBJ_DO] Collect the objects in the cell
  LD A,($8BAD)            ; A=terrain under them
  LD HL,$1801             ; Print position: row 1, column 24 (beside 'MAP:')
  CALL $87CF              ; Print the terrain's name
  LD A,($8765)            ; A=object code
  LD HL,$1805             ; Print position: row 5, column 24 (beside 'OBJECT:')
  CALL $87CF              ; Print the object's name
  RET                     ; Return

; Print the name of a map code
;
; Used by many routines. Looks up the message number for the map code in the
; table at AF4C and prints it.
;
; A Map code
; HL Print position
  LD ($8822),HL           ; Set the message print position
  LD D,$00                ; DE=map code
  LD E,A                  ;
  LD HL,$AF4C             ; Point at the name table
  ADD HL,DE               ; Point at the entry for the map code
  LD A,(HL)               ; A=message number
  CALL $8824              ; Print the message
  RET                     ; Return

; Point IX at a unit's record
;
; Used by many routines. The unit records start at B608 and are 40 bytes long.
;
;   A Unit code (200-254)
; O:IX Address of the unit's record (46600+40*(code-200))
  SUB $C8                 ; A=unit number (0-54)
  LD H,$00                ; HL=32*unit number
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD D,$00                ; DE=unit number
  LD E,A                  ;
  ADD HL,DE               ; HL=40*unit number
  ADD HL,DE               ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  ADD HL,DE               ;
  LD IX,$B608             ; IX=46600
  EX DE,HL                ; DE=offset
  ADD IX,DE               ; IX=address of the unit's record
  RET                     ; Return

; Point IX at an object type's record
;
; Used by many routines. The object type records start at F1FE and are 16 bytes
; long.
;
;   A Object code (146-174)
; O:IX Address of the record (61950+16*(code-146))
  SUB $92                 ; A=object number
  LD H,$00                ; HL=16*object number
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD IX,$F1FE             ; IX=61950
  EX DE,HL                ; DE=offset
  ADD IX,DE               ; IX=address of the record
  RET                     ; Return

; Point IY at a terrain record
;
; Used by many routines. The terrain records start at F3E8 and are 10 bytes
; long.
;
;   A Map code (0-145)
; O:IY Address of the record (62440+10*code)
  LD H,$00                ; HL=8*code
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD D,$00                ; DE=code
  LD E,A                  ;
  ADD HL,DE               ; HL=10*code
  ADD HL,DE               ;
  LD IY,$F3E8             ; IY=62440
  EX DE,HL                ; DE=offset
  ADD IY,DE               ; IY=address of the record
  RET                     ; Return

; Message printing variables
;
; Used by the routine at 8824.
;
; Julian Gollop's own label for the first variable here was MESPOS (see his
; names).
  DEFW $0000              ; Message text pointer
  DEFB $00                ; [MESLEN] Message length
  DEFW $0000              ; Message print position (row, column)

; Print a message from table A
;
; Used by many routines. There are two message tables: table A (A7AB, 112
; messages: names and the difficulty prompt) and table B (9EDB, 47 messages:
; panel text and game messages). Each entry is four bytes: the address of the
; text, its length and an unused 0. The text has no end marker, and '/' starts
; a new line at the column where the message began.
;
; The entry point at 8829 prints a message from table B.
;
; Julian Gollop's own label for this routine was MPRINT (see his names).
;
;   A Message number
; I:#R34850 Print position (row, column)
; I:#R33471 Attribute
  LD DE,$A7AB             ; DE=table A
  JR $882C                ; Jump forward
; This entry point is used by the routines at 617C, 7885, 813F, 8540, 8E26,
; 8F1B, 9136, 9202, 928D, 936C, 944D, 96B7, 9797, 99B4, 9DB2, A0AC, A466 and
; A551.
  LD DE,$9EDB             ; DE=table B
  LD HL,$BF30             ; [CONT7] Point CHARS at the game's font (48944 is
  LD ($5C36),HL           ; 256 bytes before C030, so character 32 is the first
                          ; one there)
  LD H,$00                ; HL=4*message number
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,DE               ; Point at the table entry
  LD E,(HL)               ; E=low byte of the text address
  INC HL                  ; Move to the high byte
  LD D,(HL)               ; D=high byte
  INC HL                  ; Move to the length
  LD A,(HL)               ; A=length
  LD ($881F),DE           ; Store the text address
  LD ($8821),A            ; Store the length
  LD HL,($8822)           ; HL=print position
  LD ($82BC),HL           ; Make it the character print position
  LD B,A                  ; B=length
  PUSH BC                 ; [LOO_7] Save the counter
  LD HL,($881F)           ; HL=text pointer
  LD A,(HL)               ; A=next character
  INC HL                  ; Move the pointer on
  LD ($881F),HL           ; Store it
  CP $2F                  ; Is it '/'?
  JR NZ,$8864             ; Jump if not
  LD HL,($8822)           ; HL=message print position
  INC L                   ; Move down a row (back to the message's first
                          ; column)
  LD ($8822),HL           ; Store it
  LD ($82BC),HL           ; Make it the character print position
  JR $886E                ; Jump forward
  CALL $82F2              ; [NONEW] Print the character
  LD HL,($82BC)           ; HL=print position
  INC H                   ; Move one column right
  LD ($82BC),HL           ; Store it
  POP BC                  ; [LOOBAK] Restore the counter
  DJNZ $884B              ; Loop back for every character
  RET                     ; Return

; Messages 0 to 30 (table B)
;
; Used by the routine at 8829. Panel text and game messages. A '/' starts a new
; line. The text is printed exactly as it is here, spelling and all (CANT,
; PROTEC:).
  DEFM "YOU/CANT/MOVE/THERE!" ; Message 0
  DEFM "NOT/ENOUGH/ACTION/POINTS  " ; Message 1
  DEFM "NO/COMBAT,/YOU/ARE/MOVING/PAST/A/FRIENDLY/UNIT" ; Message 2
  DEFM "YOU/ARE/TOO/LARGE/TO/SQUEEZE/PAST" ; Message 3
  DEFM "S=SELECT/0=END   /  TURN  /N=NEXT  /  UNIT  /" ; Message 4
  DEFM "I=INFO  /J=CENTRE"                             ;
  DEFM "        /        /MORALE: /        /STAMINA:/" ; Message 5
  DEFM "        /ACTION  /POINTS: /        /PROTEC: /" ;
  DEFM "        "                                      ;
  DEFM "        /        /K=CANCEL/I=INFO  /F=FIRE  /" ; Message 6
  DEFM "  MODE  /M=DROP  /  OBJECT/O=CHANGE/  OBJECT/" ;
  DEFM "P=PICKUP/  OBJECT/L=LOAD  "                    ;
  DEFM "PANICKED"         ; Message 7
  DEFM "SCARED"           ; Message 8
  DEFM "AFRAID"           ; Message 9
  DEFM "NERVOUS"          ; Message 10
  DEFM "OK"               ; Message 11
  DEFM "GREAT"            ; Message 12
  DEFM "FEEBLE"           ; Message 13
  DEFM "WEAK"             ; Message 14
  DEFM "TIRED"            ; Message 15
  DEFM "TIRING"           ; Message 16
  DEFM "OK"               ; Message 17
  DEFM "GREAT"            ; Message 18
  DEFM "OBJECT  /IN USE: /        /        /Ammo:   /" ; Message 19
  DEFM "        /"                                     ;
  DEFM "Which do/you want/to use? /Press1-4/0=None  /" ; Message 20
  DEFM "K=Return/"                                     ;
  DEFM "(1)     /        /        /(2)     /        /" ; Message 21
  DEFM "        /(3)     /        /        /(4)     /" ;
  DEFM "        /        "                             ;
  DEFM "NO/ROOM/TO/DROP/OBJECT" ; Message 22
  DEFM "( ):    "         ; Message 23
  DEFM "Press1- /K=Return" ; Message 24
  DEFM "YOU/ALREADY/CARRY/FOUR/THINGS" ; Message 25
  DEFM "OBJECT/IS/TOO/HEAVY/TO/CARRY" ; Message 26
  DEFM "WOUNDED!"         ; Message 27
  DEFM "BURDENED"         ; Message 28
  DEFM "THE /RAIDERS"     ; Message 29
  DEFM "THE /OPERA-/TIVES" ; Message 30

; Objects in the target cell
;
; Set by the routine at 8BE3.
  DEFB $00                ; Terrain under the objects
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Up to 20 (object code, ammunition)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; pairs
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00            ; Unused
  DEFW $8BAE              ; List pointer
  DEFW $F99C              ; Object table pointer
  DEFB $00                ; Row of the target cell
  DEFB $00                ; Column of the target cell
  DEFB $00                ; Code of the current unit
  DEFB $00                ; Map code of the target cell (or the terrain under
                          ; it)
  DEFB $00                ; Movement cost
  DEFB $00                ; Movement status (see 789C)
  DEFB $00                ; Number of objects in the cell

; Collect the objects in a cell
;
; Used by many routines. Objects lying on the map are kept in the object table
; at F99C: 200 entries of five bytes (object code, row, column, terrain under
; the object, ammunition). The map itself shows only one of them (90B9); this
; routine looks through the whole table for the objects in the target cell.
;
; Up to 20 objects are copied as (object code, ammunition) pairs into the list
; at 8BAE, which has room for 20, and the terrain under them is put in 8BAD.
; Only the first ten pairs of the list are cleared beforehand, and the routines
; that use the list look at no more than ten entries.
;
; I:#R34014 Cursor position (the target cell is worked out from it)
; O:#R35757 Terrain under the objects
; O:#R35758 List of (object, ammunition) pairs, ending with 0
; O:#R35810 Number of objects
  LD HL,$8BAE             ; Clear the list at 8BAE
  LD DE,$8BAF             ;
  LD (HL),$00             ;
  LD BC,$0013             ;
  LDIR                    ;
  LD A,$00                ; A=0
  LD ($8BE2),A            ; No objects found yet
  CALL $8C51              ; Set the target cell from the cursor
  LD HL,$8BAE             ; Point at the list
  LD ($8BD8),HL           ; Set the list pointer
  LD HL,$F99C             ; Point at the object table
  LD ($8BDA),HL           ; Set the table pointer
  LD B,$C8                ; B=200 (entries)
  PUSH BC                 ; Save the counter
  LD IX,($8BDA)           ; IX=table pointer
  LD A,(IX+$00)           ; A=object code
  OR A                    ; Is the entry in use?
  JR Z,$8C42              ; Jump if not
  LD A,($8BDC)            ; A=target row
  CP (IX+$01)             ; Is the object in that row?
  JR NZ,$8C42             ; Jump if not
  LD A,($8BDD)            ; A=target column
  CP (IX+$02)             ; Is the object in that column?
  JR NZ,$8C42             ; Jump if not
  LD A,(IX+$03)           ; A=terrain under the object
  LD ($8BAD),A            ; Store it
  LD HL,($8BD8)           ; HL=list pointer
  LD A,(IX+$00)           ; A=object code
  LD (HL),A               ; Add it to the list
  INC HL                  ; Move to the next byte
  LD A,(IX+$04)           ; A=object's ammunition
  LD (HL),A               ; Add it to the list
  INC HL                  ; Move to the next pair
  LD ($8BD8),HL           ; Store the list pointer
  LD A,($8BE2)            ; A=number of objects found
  INC A                   ; Count this one
  LD ($8BE2),A            ; Store the count
  CP $14                  ; Has it reached 20?
  JR Z,$8C4F              ; Jump if so (stop looking)
  LD DE,$0005             ; Move to the next table entry
  ADD IX,DE               ; IX=IX+DE
  LD ($8BDA),IX           ; Store the table pointer
  POP BC                  ; Restore the counter
  DJNZ $8C06              ; Loop back for all 200 entries
  RET                     ; Return
  POP BC                  ; Discard the counter
  RET                     ; Return

; Set the target cell from the cursor
;
; Used by many routines.
;
; O:#R35804 Row and column of the cell under the cursor
  LD DE,($84DE)           ; DE=cursor position
  LD HL,($82B8)           ; HL=window origin
  ADD HL,DE               ; Add them
  LD ($8BDC),HL           ; Store the target cell
  RET                     ; Return

; Turn variables
;
; Used by many routines.
  DEFB $00                ; Side whose turn it is (0 Raiders, 1 Operatives)
  DEFW $0000              ; Saved cursor position
  DEFW $0000              ; Saved window origin
  DEFW $0000              ; Map address of the current unit
  DEFB $02                ; Number of sides (2)
  DEFW $C350              ; Map pointer for 'next unit' (8C67)

; Select the next unit
;
; Used by the routine at 77B6 when N is pressed. Searches the map onwards from
; where the last search stopped for a unit of the current side with action
; points left, and centres the window on it. The search wraps round from the
; bottom right of the map to the top left and gives up after 4000 cells.
  LD BC,$0FA0             ; BC=4000 (cells)
  PUSH BC                 ; Save the counter
  LD HL,($8C65)           ; HL=map pointer
  INC HL                  ; Move to the next cell
  LD ($8C65),HL           ; Store the pointer
  LD A,(HL)               ; A=map code
  CP $C8                  ; Is it a unit?
  JR C,$8CA0              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  LD HL,$8C5D             ; HL=side whose turn it is
  CP (HL)                 ; Is it on the current side?
  JR NZ,$8CA0             ; Jump if not
  LD A,(IX+$07)           ; A=unit's action points
  OR A                    ; Has it any left?
  JR Z,$8CA0              ; Jump if not
  LD HL,($8C65)           ; HL=map pointer
  CALL $8CBC              ; Get the unit's row and column
  LD HL,$0000             ; Cursor at the top left of the window
  LD ($84DE),HL           ; Set the cursor position
  CALL $8D1C              ; Centre the window on the unit
  CALL $7885              ; Show the cursor cell information
  POP BC                  ; Discard the counter
  CALL $79B3              ; Wait until no key is pressed
  RET                     ; Return
  LD HL,($8C65)           ; HL=map pointer
  XOR A                   ; Clear the carry flag
  LD DE,$D2EF             ; DE=53999 (the last cell)
  SBC HL,DE               ; Is the pointer at the last cell?
  JR NZ,$8CB1             ; Jump if not
  LD HL,$C34F             ; HL=49999 (one before the first cell)
  LD ($8C65),HL           ; Wrap round
  POP BC                  ; Restore the counter
  DEC BC                  ; Count down
  LD A,B                  ; A=high byte of the counter
  OR A                    ; Is it 0?
  JR NZ,$8C6A             ; Jump back if not
  LD A,C                  ; A=low byte of the counter
  OR A                    ; Is it 0?
  JR NZ,$8C6A             ; Jump back if not
  RET                     ; Return

; Get the row and column of a map address
;
; Used by many routines.
;
;   HL Map address
; O:#R35804 Row and column
  XOR A                   ; Clear the carry flag
  LD DE,$C350             ; DE=50000
  SBC HL,DE               ; HL=offset into the map
  LD DE,$0050             ; DE=80 (cells in a row)
  LD B,$00                ; B=0 (rows)
  SBC HL,DE               ; Take away a row
  JR C,$8CCE              ; Jump if the result went below 0
  INC B                   ; Count the row
  JR $8CC7                ; Jump back
  ADD HL,DE               ; HL=column
  LD A,B                  ; A=row
  LD ($8BDC),A            ; Store the row
  LD A,L                  ; A=column
  LD ($8BDD),A            ; Store the column
  RET                     ; Return

; Action point allowance
;
; Used by the routine at 617C (twice the action points a unit gets for the
; turn).
  DEFB $00
  DEFB $00,$00            ; Unused

; Check whether the unit under the cursor can be played
;
; Used by the routines at 6415 and 77E6.
;
; I:#R34661 Map code of a unit
; O:F Zero flag reset if the unit is on the current side and has action points
;     left
  LD A,($8765)            ; A=unit code
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  LD HL,$8C5D             ; HL=side whose turn it is
  CP (HL)                 ; Is it on the current side?
  JR Z,$8CEC              ; Jump if so
  XOR A                   ; Set the zero flag (no)
  RET                     ; Return
  LD A,(IX+$07)           ; A=unit's action points
  OR A                    ; Has it any left?
  RET Z                   ; Return (zero flag set) if not
  LD A,$01                ; A=1
  OR A                    ; Reset the zero flag (yes)
  RET                     ; Return

; Restore the saved cursor position and window origin
;
; Used by many routines. Puts back the view saved by 8D02.
  LD HL,($8C5E)           ; HL=saved cursor position
  LD ($84DE),HL           ; Restore it
  LD HL,($8C60)           ; HL=saved window origin
  LD ($82B8),HL           ; Restore it
  RET                     ; Return

; Save the cursor position and window origin
;
; Used by many routines. Also notes the map address of the cell under the
; cursor (the current unit's cell).
  LD HL,($84DE)           ; HL=cursor position
  LD ($8C5E),HL           ; Save it
  LD DE,($82B8)           ; DE=window origin
  LD ($8C60),DE           ; Save it
  ADD HL,DE               ; Add them
  EX DE,HL                ; DE=cell under the cursor
  CALL $8424              ; HL=its map address
  LD ($8C62),HL           ; Store it as the current unit's map address
  RET                     ; Return

; Centre the map window on the cursor
;
; Used by many routines. The window is moved so that the target cell is in its
; middle (or as near as the edges of the map allow), and the cursor is put on
; that cell.
;
; The entry point at 8D1C centres the window on the cell already in 8BDC.
  CALL $8C51              ; Set the target cell from the cursor
; This entry point is used by the routines at 6415, 6692 and 8C67.
  LD HL,($8BDC)           ; HL=target cell
  LD A,H                  ; A=column
  CP $05                  ; Is it 5 or more?
  JP P,$8D27              ; Jump if so
  LD A,$05                ; Otherwise use 5
  CP $4A                  ; Is it less than 74?
  JP M,$8D2E              ; Jump if so
  LD A,$4A                ; Otherwise use 74
  SUB $05                 ; Take away 5
  LD ($82B9),A            ; That is the window's left column
  LD B,A                  ; B=left column
  LD A,H                  ; A=target column
  SUB B                   ; Take away the left column
  LD ($84DF),A            ; That is the cursor column
  LD A,L                  ; A=row
  CP $05                  ; Is it 5 or more?
  JP P,$8D41              ; Jump if so
  LD A,$05                ; Otherwise use 5
  CP $2C                  ; Is it less than 44?
  JP M,$8D48              ; Jump if so
  LD A,$2C                ; Otherwise use 44
  SUB $05                 ; Take away 5
  LD ($82B8),A            ; That is the window's top row
  LD B,A                  ; B=top row
  LD A,L                  ; A=target row
  SUB B                   ; Take away the top row
  LD ($84DE),A            ; That is the cursor row
  LD HL,$0001             ; Timer 1: draw the cursor straight away
  LD ($84E5),HL           ; Set it
  LD A,$00                ; A=0
  LD ($84E7),A            ; Cursor phase
  CALL $843C              ; Draw the map window
  RET                     ; Return

; Put the current unit back where it started its move
;
; Used by the routines at 64D3, 6692, 794D and 9653. A unit may move through a
; friendly unit but may not stop on top of one. When a unit ends its control
; (or runs out of action points) while it stands on another unit, it is moved
; back to the cell and given back the action points it had when 8DA3 last noted
; them.
;
; O:F Zero flag set
  LD IX,($93AA)           ; IX=address of the current unit's record
  CALL $8C51              ; Set the target cell from the cursor
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address (where the unit is now)
  LD DE,($8DB7)           ; DE=position noted by 8DA3
  LD ($82B8),DE           ; Move the window origin there (8D19 puts it right
                          ; below)
  LD A,(IX+$14)           ; A=map code under the unit
  LD (HL),A               ; Put it back in the cell
  CALL $8424              ; HL=map address of the noted position
  LD A,(HL)               ; A=map code there
  LD (IX+$14),A           ; Remember it as the map code under the unit
  LD A,($8BDE)            ; A=unit code
  LD (HL),A               ; Put the unit back in the noted cell
  LD HL,$0000             ; Cursor at the top left of the window
  LD ($84DE),HL           ; Set the cursor position
  LD A,($8DB9)            ; A=action points noted
  LD (IX+$07),A           ; Give them back
  CALL $8DA3              ; Note the position and action points again
  CALL $8D19              ; Centre the window on the cursor
  CALL $8EC8              ; Show the unit's action points and protection
  CALL $79B3              ; Wait until no key is pressed
  LD A,$00                ; A=0
  OR A                    ; Set the zero flag
  RET                     ; Return

; Note the current unit's position and action points
;
; Used by many routines, whenever the unit is not standing on another unit.
  CALL $8C51              ; Set the target cell from the cursor
  LD HL,($8BDC)           ; HL=target cell
  LD ($8DB7),HL           ; Note it
  LD IX,($93AA)           ; IX=address of the current unit's record
  LD A,(IX+$07)           ; A=unit's action points
  LD ($8DB9),A            ; Note them
  RET                     ; Return

; Noted position and action points
;
; Used by the routines at 8D62 and 8DA3.
  DEFW $0000              ; Position (row, column)
  DEFB $00                ; Action points

; Print a number
;
; Used by many routines. Prints a number from 0 to 255 in three character
; cells: one or two digits followed by spaces, or three digits. The entry point
; at 8E05 prints a two-digit number.
;
;   A Number
; I:#R33468 Print position
  CP $0A                  ; Is it less than 10?
  JR NC,$8DD9             ; Jump if not
  ADD A,$30               ; A=digit
  CALL $82F2              ; Print it
  LD A,$20                ; A=' '
  LD HL,($82BC)           ; Move one column right
  INC H                   ;
  LD ($82BC),HL           ; Set the print position
  CALL $82F2              ; Print a space
  LD A,$20                ; A=' '
  INC H                   ; Move one column right
  LD ($82BC),HL           ; Set the print position
  CALL $82F2              ; Print a space
  RET                     ; Return
  CP $64                  ; Is it less than 100?
  JR NC,$8DEA             ; Jump if not
  CALL $8E05              ; Print the two digits
  INC H                   ; Move one column right
  LD ($82BC),HL           ; Set the print position
  LD A,$20                ; A=' '
  CALL $82F2              ; Print a space
  RET                     ; Return
  CP $C8                  ; Is it 200 or more?
  JR C,$8DF5              ; Jump if not
  SUB $C8                 ; Take away 200
  LD C,A                  ; C=last two digits
  LD A,$32                ; A='2'
  JR $8DFA                ; Jump forward
  SUB $64                 ; Take away 100
  LD C,A                  ; C=last two digits
  LD A,$31                ; A='1'
  CALL $82F2              ; Print the hundreds digit
  LD HL,($82BC)           ; HL=print position
  INC H                   ; Move one column right
  LD ($82BC),HL           ; Set the print position
  LD A,C                  ; A=last two digits
  LD B,$00                ; B=0 (tens)
  CP $0A                  ; Is it less than 10?
  JP M,$8E11              ; Jump if so
  SUB $0A                 ; Take away 10
  INC B                   ; Count the ten
  JR $8E07                ; Jump back
  LD C,A                  ; C=units
  LD A,B                  ; A=tens
  ADD A,$30               ; A=tens digit
  LD HL,($82BC)           ; HL=print position
  CALL $82F2              ; Print it
  LD A,C                  ; A=units
  ADD A,$30               ; A=units digit
  INC H                   ; Move one column right
  LD ($82BC),HL           ; Set the print position
  CALL $82F2              ; Print it
  RET                     ; Return

; Show the current unit's panel
;
; Used by many routines. Prints the unit's name, its morale and stamina as
; words, its action points and protection, the unit control keys, and WOUNDED!
; or BURDENED where they apply.
;
; Morale and stamina are shown as one of six words, picked by dividing the
; value (limited to 160) by 32: PANICKED, SCARED, AFRAID, NERVOUS, OK, GREAT
; for morale, and FEEBLE, WEAK, TIRED, TIRING, OK, GREAT for stamina.
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$05                ; Message 5 (the labels "MORALE:", "STAMINA:",
                          ; "ACTION POINTS:", "PROTEC:")
  CALL $8829              ; Print it
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,($8BDE)            ; A=unit code
  LD HL,$1800             ; Print position: row 0, column 24
  CALL $87CF              ; Print the unit's name
  LD A,$05                ; Attribute: cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$180B             ; Print position: row 11, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$06                ; Message 6 (the unit control keys)
  CALL $8829              ; Print it
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1803             ; Print position: row 3, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,(IX+$0C)           ; A=unit's morale
  CP $A0                  ; Is it less than 160?
  JR C,$8E6C              ; Jump if so
  LD A,$A0                ; Otherwise use 160
  SRL A                   ; Divide by 32 (0-5)
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  ADD A,$07               ; Messages 7 to 12 (PANICKED to GREAT)
  CALL $8829              ; Print the morale word
  LD HL,$1805             ; Print position: row 5, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,(IX+$21)           ; A=unit's stamina
  CP $A0                  ; Is it less than 160?
  JR C,$8E8A              ; Jump if so
  LD A,$A0                ; Otherwise use 160
  SRL A                   ; Divide by 32 (0-5)
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  ADD A,$0D               ; Messages 13 to 18 (FEEBLE to GREAT)
  CALL $8829              ; Print the stamina word
  CALL $8EC8              ; Print the action points and protection
  LD A,$D6                ; Attribute: flashing bright yellow ink on red
  LD ($82BF),A            ; Set the print attribute
  LD A,($9526)            ; A=wounded flag
  OR A                    ; Is the unit wounded?
  JR Z,$8EB2              ; Jump if not
  LD HL,$180B             ; Print position: row 11, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$1B                ; Message 27 ("WOUNDED!")
  CALL $8829              ; Print it
  LD A,$CD                ; Attribute: 205 (flashing bright cyan ink on blue)
  LD ($82BF),A            ; Set the print attribute
  LD A,($93FF)            ; A=burdened flag
  OR A                    ; Is the unit burdened?
  RET Z                   ; Return if not
  LD HL,$180C             ; Print position: row 12, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$1C                ; Message 28 ("BURDENED")
  CALL $8829              ; Print it
  RET                     ; Return

; Show the current unit's action points and protection
;
; Used by many routines. The protection shown is that of the terrain under the
; unit (byte 7 of its terrain record), or of the terrain under the objects if
; the unit stands on objects.
  LD HL,$BF30             ; Point CHARS at the game's font
  LD ($5C36),HL           ; Set it
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1808             ; Print position: row 8, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$07)           ; A=unit's action points
  CALL $8DBA              ; Print them
  LD A,(IX+$14)           ; A=map code under the unit
  CP $92                  ; Is it an object?
  JR C,$8EF0              ; Jump if not
  CALL $8BE3              ; Collect the objects in the cell
  LD A,($8BAD)            ; A=terrain under them
  CALL $880C              ; Point IY at the terrain's record
  LD HL,$180A             ; Print position: row 10, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IY+$07)           ; A=terrain's protection
  CALL $8DBA              ; Print it
  LD IY,$0000             ; IY=0
  RET                     ; Return

; Divide A by B and round
;
; Used by many routines, mostly to work out an action cost as a fraction of a
; unit's maximum action points.
;
;   A Dividend
;   B Divisor
; O:C A/B rounded to the nearest whole number (halves round up)
  LD C,$00                ; C=0
  CP B                    ; Is A less than B?
  JR C,$8F0D              ; Jump if so
  SUB B                   ; Take B away
  INC C                   ; Count it
  JR $8F06                ; Jump back
  INC B                   ; B=(B+1)/2
  SRL B                   ;
  CP B                    ; Is the remainder less than half of B?
  RET C                   ; Return if so
  INC C                   ; Otherwise round up
  RET                     ; Return

; Inventory variables
;
; Used by the routines at 7AA2, 8F1B, 90B9 and 9235.
  DEFW $0000              ; Inventory pointer
  DEFW $0000              ; Work variable
  DEFW $0000              ; Work variable
  DEFB $00                ; Unused

; Change the object in use
;
; Used by the routine at 9653 when O is pressed. Shows the object in use and
; the (up to) four objects the unit carries, and waits for a key:
;
; * 1 to 4 make that carried object the object in use. This costs a tenth of
;   the unit's maximum action points (rounded) if nothing is in use, or a fifth
;   if another object is in use.
; * 0 puts the object in use away, for a tenth of the maximum action points.
; * K returns without doing anything.
;
; The object in use is not a separate thing: it is a copy of one of the carried
; objects (its code goes in byte 19 of the unit's record and its ammunition in
; byte 1), so choosing an object does not take it out of the inventory.
; Afterwards the unit's tile is changed to show the unit holding the object
; (904B). Units with bit 2 of their flags set (all the droids) cannot change
; their object.
  CALL $843C              ; Draw the map window
  LD IX,($93AA)           ; IX=address of the unit's record
  BIT 2,(IX+$27)          ; Can the unit change its object (bit 2 of its
                          ; flags)?
  RET NZ                  ; Return if not
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$13                ; Message 19 ("OBJECT IN USE:", "Ammo:")
  CALL $8829              ; Print it
  LD A,$45                ; Attribute: bright cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,$14                ; Message 20 ("Which do you want to use? Press1-4
                          ; 0=None K=Return")
  CALL $8829              ; Print it
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,$15                ; Message 21 ("(1)" to "(4)")
  CALL $8829              ; Print it
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1802             ; Print position: row 2, column 24
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  JR Z,$8F68              ; Jump if not
  CALL $87CF              ; Print its name
  LD HL,$1D04             ; Print position: row 4, column 28
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$01)           ; A=its ammunition
  CALL $8DBA              ; Print it
  LD ($82C0),IX           ; IX=address of the unit's record
  LD HL,($82C0)           ; HL=same
  LD DE,$0015             ; Point at the first carried object
  ADD HL,DE               ;
  LD ($8F14),HL           ; Store the inventory pointer
  LD HL,$180D             ; Print position: row 13, column 24 (first slot's
                          ; name)
  LD ($82C0),HL           ; Store it
  LD HL,$1B0C             ; Print position: row 12, column 27 (first slot's
                          ; ammunition)
  LD ($8F16),HL           ; Store it
  LD B,$04                ; B=4 (slots)
  PUSH BC                 ; Save the counter
  LD HL,($8F14)           ; HL=inventory pointer
  LD B,(HL)               ; B=object code
  INC HL                  ; Move to its ammunition
  LD A,(HL)               ; A=ammunition
  LD ($8F18),A            ; Store it
  INC HL                  ; Move to the next slot
  LD ($8F14),HL           ; Store the inventory pointer
  LD A,B                  ; A=object code
  OR A                    ; Is the slot empty?
  JR Z,$8FB2              ; Jump if so
  LD HL,($82C0)           ; HL=name print position
  CALL $87CF              ; Print the object's name
  LD HL,($8F16)           ; HL=ammunition print position
  LD ($82BC),HL           ; Set the print position
  LD A,$07                ; Attribute: white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,($8F18)            ; A=ammunition
  CALL $8DBA              ; Print it
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,($82C0)           ; HL=name print position
  LD DE,$0003             ; Move down three rows
  ADD HL,DE               ;
  LD ($82C0),HL           ; Store it
  LD HL,($8F16)           ; HL=ammunition print position
  ADD HL,DE               ; Move down three rows
  LD ($8F16),HL           ; Store it
  POP BC                  ; Restore the counter
  DJNZ $8F84              ; Loop back for all four slots
  CALL $02BF              ; Read the keyboard (ROM KEYBOARD routine): A=key
                          ; code
  CP $4B                  ; Is it 'K'?
  JP Z,$9042              ; Jump if so (return)
  OR A                    ; Is a key pressed?
  JR Z,$8FC6              ; Jump back if not
  LD ($84E4),A            ; Store the key
  CP $30                  ; Is it '0'?
  JR NZ,$8FF2             ; Jump if not
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD B,$0A                ; B=10
  CALL $8F04              ; C=a tenth of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JP Z,$9042              ; Jump if not
  LD A,$00                ; A=0
  LD (IX+$01),A           ; No ammunition in use
  LD (IX+$13),A           ; No object in use
  JP $9039                ; Jump forward
  CP $35                  ; Is the key above '4'?
  JR NC,$8FC6             ; Jump back if so
  CP $31                  ; Is it below '1'?
  JR C,$8FC6              ; Jump back if so
  LD ($84E4),A            ; Store the key
  LD B,$0A                ; B=10 (cost: a tenth of the action points)
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  JR Z,$9007              ; Jump if not
  LD B,$05                ; B=5 (cost: a fifth of the action points)
  LD A,(IX+$06)           ; A=unit's maximum action points
  CALL $8F04              ; C=cost
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JP Z,$9042              ; Jump if not
  JR C,$8FC6              ; Jump back if the carry flag is set (it never is
                          ; here)
  LD A,($84E4)            ; A=key
  SUB $31                 ; A=slot number (0-3)
  SLA A                   ; A=2*slot
  ADD A,$15               ; Add 21 (the first slot's offset in the record)
  LD D,$00                ; DE=offset of the slot
  LD E,A                  ;
  LD ($82C0),IX           ; HL=address of the unit's record
  LD HL,($82C0)           ; HL=address of the record
  ADD HL,DE               ; Point at the slot
  LD A,(HL)               ; A=object in the slot
  LD (IX+$13),A           ; Make it the object in use
  INC HL                  ; Move to its ammunition
  LD A,(HL)               ; A=ammunition
  LD (IX+$01),A           ; Copy it to the object in use
  LD HL,$A677             ; Make the 'object changed' sound (A677)
  CALL $A70F              ; Play a sound effect
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  CALL $904B              ; Change the unit's tile to show the object
  CALL $8E26              ; Show the unit's panel
  CALL $79B3              ; Wait until no key is pressed
  LD A,$FF                ; A=255
  RET                     ; Return

; Change a unit's tile to show its object in use
;
; Used by many routines. Each unit code has its own entry in the tile graphic
; table at D2F0, and this routine points it at the right picture for the unit's
; type and the object in use, taken from the table at B04C (32 two-byte entries
; for each unit type: the first for no object, then one for each object code
; from 146 up).
  LD A,($8BDE)            ; A=unit code
  LD D,$00                ; DE=unit code
  LD E,A                  ;
  LD HL,$0000             ; HL=0
  ADD HL,DE               ; HL=3*unit code
  ADD HL,DE               ;
  ADD HL,DE               ;
  LD DE,$D2F0             ; DE=54000 (the tile graphic table)
  ADD HL,DE               ; Point at the unit code's entry
  LD ($82C0),HL           ; Store it
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  JR Z,$906A              ; Jump if not (use entry 0)
  SUB $91                 ; A=object code-145 (entries 1 up)
  LD D,$00                ; DE=entry number
  LD E,A                  ;
  LD A,(IX+$00)           ; A=unit's type
  LD H,$00                ; HL=64*type
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,DE               ; Add 2*entry number
  ADD HL,DE               ;
  LD DE,$B04C             ; DE=45132 (the unit graphics table)
  ADD HL,DE               ; Point at the entry
  LD E,(HL)               ; E=low byte of the graphic address
  INC HL                  ; Move to the high byte
  LD D,(HL)               ; D=high byte
  LD HL,($82C0)           ; HL=address of the unit code's tile entry
  LD (HL),E               ; Store the low byte
  INC HL                  ; Move to the high byte
  LD (HL),D               ; Store the high byte
  CALL $843C              ; Draw the map window
  RET                     ; Return

; Find the terrain in the target cell
;
; Used by the routines at 7AA2 and 9136. Looks past any unit and objects in the
; target cell to the terrain underneath.
;
; I:#R35804 Row and column of the target cell
; O:#R35807 Map code of the terrain (0-145)
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code
  CP $C8                  ; Is it a unit?
  JR C,$90A6              ; Jump if not
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $92                  ; Is it an object?
  JR NC,$90AE             ; Jump if so
  LD ($8BDF),A            ; Store the terrain
  RET                     ; Return
  CP $92                  ; Is it an object?
  JR NC,$90AE             ; Jump if so
  LD ($8BDF),A            ; Store the terrain
  RET                     ; Return
  CALL $8BE3              ; Collect the objects in the cell
  LD A,($8BAD)            ; A=terrain under them
  LD ($8BDF),A            ; Store it
  RET                     ; Return

; Object shown in a cell
;
; Set by the routine at 90B9.
  DEFB $00

; Choose the object to show in a cell
;
; Used by many routines after 8BE3. Of the objects in the cell, the one shown
; on the map is the one with the highest obstruction (byte 10 of its record);
; when several share the highest obstruction, the first one in the list wins.
;
; I:#R35758 List of objects in the cell
; O:#R37048 Object to show (0 if there are none)
  LD HL,$8BAE             ; Point at the list
  LD ($82C0),HL           ; Set the pointer
  LD A,($8BAE)            ; A=first object
  LD ($90B8),A            ; Start with it
  LD B,$0A                ; B=10 (list entries)
  PUSH BC                 ; Save the counter
  LD HL,($82C0)           ; HL=pointer
  LD A,(HL)               ; A=object code
  OR A                    ; Is the entry empty?
  JR Z,$90E7              ; Jump if so
  CALL $87FB              ; Point IX at the object's record
  LD A,(IX+$0A)           ; A=its obstruction
  LD ($8F16),A            ; Store it
  LD A,($90B8)            ; A=object chosen so far
  CALL $87FB              ; Point IX at its record
  LD A,(IX+$0A)           ; A=obstruction of the object chosen so far
  LD HL,$8F16             ; HL=obstruction of this object
  CP (HL)                 ; Is this object's obstruction higher?
  JR C,$90F3              ; Jump if so
  LD HL,($82C0)           ; HL=pointer
  INC HL                  ; Move to the next pair
  INC HL                  ;
  LD ($82C0),HL           ; Store the pointer
  POP BC                  ; Restore the counter
  DJNZ $90C7              ; Loop back for all ten entries
  RET                     ; Return
  LD HL,($82C0)           ; HL=pointer
  LD A,(HL)               ; A=this object
  LD ($90B8),A            ; Choose it instead
  JR $90E7                ; Jump back

; Object being moved
;
; Used by the routines that put objects down and pick them up.
  DEFB $00                ; Object code
  DEFB $00                ; Ammunition

; Put an object in the object table
;
; Used by the routines at 7AA2 and 9136. Puts the object in 90FC (with the
; ammunition in 90FD) into the first free entry of the object table at F99C, at
; the target cell and with the terrain in 8BDF under it. If all 200 entries are
; in use, the object simply disappears.
  LD HL,$F99C             ; Point at the object table
  LD ($82C0),HL           ; Set the table pointer
  LD B,$C8                ; B=200 (entries)
  PUSH BC                 ; Save the counter
  LD HL,($82C0)           ; HL=table pointer
  LD A,(HL)               ; A=object code
  OR A                    ; Is the entry free?
  JR NZ,$9128             ; Jump if not
  LD A,($90FC)            ; A=object code to put down
  LD (HL),A               ; Store it
  INC HL                  ; Move to the row
  LD A,($8BDC)            ; A=target row
  LD (HL),A               ; Store it
  INC HL                  ; Move to the column
  LD A,($8BDD)            ; A=target column
  LD (HL),A               ; Store it
  INC HL                  ; Move to the terrain byte
  LD A,($8BDF)            ; A=terrain in the cell
  LD (HL),A               ; Store it
  INC HL                  ; Move to the ammunition byte
  LD A,($90FD)            ; A=ammunition
  LD (HL),A               ; Store it
  POP BC                  ; Restore the counter
  RET                     ; Return
  LD HL,($82C0)           ; HL=table pointer
  LD DE,$0005             ; Move to the next entry
  ADD HL,DE               ; Point at the next entry
  LD ($82C0),HL           ; Store the table pointer
  POP BC                  ; Restore the counter
  DJNZ $9106              ; Loop back for all 200 entries
  RET                     ; Return

; Drop the object in use
;
; Used by the routine at 9653 when M is pressed. The unit puts down its object
; in use in its own cell. It costs a tenth of the unit's maximum action points
; (rounded). There must be room in the cell (9235): fewer than ten objects, and
; their total bulk with the new object less than 21; otherwise the message 'NO
; ROOM TO DROP OBJECT' appears and nothing happens (the action points are not
; spent).
;
; The object leaves the inventory (91C5), the cell's displayed object is chosen
; again (90B9), and the unit's tile and burden are updated. Units with bit 1 of
; their flags set (all the droids) cannot drop or pick up objects.
;
; O:A 255 if the object was dropped, 250 if not
  CALL $843C              ; Draw the map window
  LD IX,($93AA)           ; IX=address of the unit's record
  BIT 1,(IX+$27)          ; Can the unit drop objects (bit 1 of its flags)?
  RET NZ                  ; Return if not
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  JR Z,$91C2              ; Jump if not
  LD ($90FC),A            ; It is the object to put down
  LD B,$0A                ; B=10
  LD A,(IX+$06)           ; A=unit's maximum action points
  CALL $8F04              ; C=a tenth of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JR NZ,$915E             ; Jump if so
  CALL $8E26              ; Show the unit's panel
  JR $91C2                ; Jump forward
  CALL $9235              ; Is there room in the cell?
  JR NZ,$918B             ; Jump if so
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$16                ; Message 22 ("NO ROOM TO DROP OBJECT")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $9178              ; Loop back
  CALL $8E26              ; Show the unit's panel
  JR $91C2                ; Jump forward
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$01)           ; A=ammunition in the object in use
  LD ($90FD),A            ; It is the ammunition of the object to put down
  CALL $908C              ; Find the terrain in the unit's cell
  CALL $90FE              ; Put the object in the object table
  CALL $8BE3              ; Collect the objects in the cell
  CALL $90B9              ; Choose the object to show
  CALL $91C5              ; Take the object out of the inventory
  LD A,($90B8)            ; A=object to show
  LD (IX+$14),A           ; Make it the map code under the unit
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  CALL $904B              ; Change the unit's tile (it now holds nothing)
  CALL $9400              ; Check whether the unit is still burdened
  CALL $8E26              ; Show the unit's panel
  LD HL,$A643             ; Make the 'object dropped' sound (A643)
  CALL $A70F              ; Play a sound effect
  LD A,$FF                ; A=255
  RET                     ; Return
  LD A,$FA                ; A=250
  RET                     ; Return

; Take the object in use out of the inventory
;
; Used by the routine at 9136. Finds the first slot holding the object in use
; with the same ammunition, empties it, and clears the object in use.
  LD HL,($93AA)           ; HL=address of the unit's record
  LD IX,($93AA)           ; IX=same
  LD DE,$0015             ; Point at the first slot
  ADD HL,DE               ;
  LD ($82C0),HL           ; Store the pointer
  LD B,$04                ; B=4 (slots)
  PUSH BC                 ; Save the counter
  LD A,(IX+$13)           ; A=object in use
  LD HL,($82C0)           ; HL=pointer
  CP (HL)                 ; Is it in this slot?
  JR NZ,$91F5             ; Jump if not
  INC HL                  ; Move to the slot's ammunition
  LD A,(IX+$01)           ; A=ammunition of the object in use
  CP (HL)                 ; Does it match?
  JR NZ,$91F5             ; Jump if not
  LD (HL),$00             ; Empty the ammunition byte
  DEC HL                  ; Back to the object byte
  LD (HL),$00             ; Empty the slot
  LD A,$00                ; A=0
  LD (IX+$13),A           ; No object in use
  LD (IX+$01),A           ; No ammunition in use
  POP BC                  ; Restore the counter
  RET                     ; Return
  LD HL,($82C0)           ; HL=pointer
  INC HL                  ; Move to the next slot
  INC HL                  ;
  LD ($82C0),HL           ; Store the pointer
  POP BC                  ; Restore the counter
  DJNZ $91D5              ; Loop back for all four slots
  RET                     ; Return

; Action points left after an action
;
; Set by the routine at 9202.
  DEFB $00

; Check whether the current unit can afford an action
;
; Used by many routines. If the unit has fewer action points than the cost, the
; message 'NOT ENOUGH ACTION POINTS' is shown for a moment. Note that the
; action points are not taken away here: the caller does that afterwards with
; the value left in 9201.
;
;   B Cost in action points
;   IX Address of the unit's record
; O:#R37377 Action points left after paying the cost
; O:F Zero flag set if the unit cannot afford it
  LD A,(IX+$07)           ; A=unit's action points
  CP B                    ; Has it enough?
  JR NC,$922D             ; Jump if so
  CALL $874C              ; Clear the side panel
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,$01                ; Message 1 ("NOT ENOUGH ACTION POINTS")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $921D              ; Loop back
  XOR A                   ; Set the zero flag (no)
  RET                     ; Return
  SUB B                   ; A=action points left
  LD ($9201),A            ; Store them
  LD A,$01                ; A=1
  OR A                    ; Reset the zero flag (yes)
  RET                     ; Return

; Check whether there is room to drop an object
;
; Used by the routine at 9136. There is room if the cell holds fewer than ten
; objects and their total bulk (byte 9 of each object's record), including the
; object being dropped, is less than 21.
;
; I:#R37116 Object being dropped
; O:F Zero flag reset if there is room
  CALL $8BE3              ; Collect the objects in the cell
  LD HL,$8BAE             ; Point at the list
  LD ($82C0),HL           ; Set the pointer
  LD A,$00                ; A=0
  LD ($8F16),A            ; Total bulk 0
  LD ($8F18),A            ; Number of objects 0
  LD B,$0A                ; B=10 (list entries)
  PUSH BC                 ; Save the counter
  LD HL,($82C0)           ; HL=pointer
  LD A,(HL)               ; A=object code
  OR A                    ; Is the entry empty?
  JR Z,$925F              ; Jump if so
  LD HL,$8F18             ; HL=number of objects
  INC (HL)                ; Count this one
  CALL $87FB              ; Point IX at the object's record
  LD A,(IX+$09)           ; A=its bulk
  LD HL,$8F16             ; HL=total bulk
  ADD A,(HL)              ; Add it
  LD (HL),A               ; Store the total
  LD HL,($82C0)           ; HL=pointer
  INC HL                  ; Move to the next pair
  INC HL                  ;
  LD ($82C0),HL           ; Store the pointer
  POP BC                  ; Restore the counter
  DJNZ $9248              ; Loop back for all ten entries
  LD A,($8F18)            ; A=number of objects
  CP $0A                  ; Are there ten already?
  JR NC,$9286             ; Jump if so (no room)
  LD A,($90FC)            ; A=object being dropped
  CALL $87FB              ; Point IX at its record
  LD A,(IX+$09)           ; A=its bulk
  LD HL,$8F16             ; HL=total bulk
  ADD A,(HL)              ; Add it
  CP $15                  ; Is the total 21 or more?
  JR NC,$9286             ; Jump if so (no room)
  LD A,$FF                ; A=255
  OR A                    ; Reset the zero flag (room)
  RET                     ; Return
  LD A,$00                ; A=0
  OR A                    ; Set the zero flag (no room)
  RET                     ; Return

; Pick-up list variables
;
; Used by the routines at 928D and 944D.
  DEFB $00                ; Number of the next object in the list (1 up)
  DEFW $0000              ; List pointer

; List the objects that can be picked up
;
; Used by the routine at 944D. Shows up to seven of the objects in the unit's
; cell, numbered from 1, each with its ammunition, and then 'Press1-n' where n
; is the number of objects.
  CALL $843C              ; Draw the map window
  LD A,$45                ; Attribute: bright cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$18                ; Message 24 ("Press1- K=Return")
  CALL $8829              ; Print it
  LD HL,$8BAE             ; Point at the list of objects in the cell
  LD ($928B),HL           ; Set the list pointer
  LD A,$01                ; A=1
  LD ($928A),A            ; Start numbering at 1
  LD HL,$1803             ; Print position: row 3, column 24
  LD ($8F18),HL           ; Store it
  LD B,$07                ; B=7 (at most seven objects)
  PUSH BC                 ; Save the counter
  LD HL,($928B)           ; HL=list pointer
  LD A,(HL)               ; A=object code
  OR A                    ; Is the list finished?
  JR Z,$9319              ; Jump if so
  CALL $87FB              ; Point IX at the object's record
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,($8F18)           ; HL=print position
  LD ($8822),HL           ; Set the message print position
  LD A,$17                ; Message 23 ("( ):")
  CALL $8829              ; Print it
  LD HL,($8F18)           ; HL=print position
  LD DE,$0100             ; One column right (inside the brackets)
  ADD HL,DE               ; Move the print position one column right
  LD ($82BC),HL           ; Set the print position
  LD HL,$928A             ; HL=number of the object
  LD A,(HL)               ; A=number
  INC (HL)                ; Count it
  ADD A,$30               ; A=digit
  CALL $82F2              ; Print it
  LD HL,($928B)           ; HL=list pointer
  INC HL                  ; Move to the ammunition
  LD A,(HL)               ; A=ammunition
  LD HL,($8F18)           ; HL=print position
  LD DE,$0400             ; Four columns right
  ADD HL,DE               ; Move the print position four columns right
  LD ($82BC),HL           ; Set the print position
  CALL $8DBA              ; Print the ammunition
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,($928B)           ; HL=list pointer
  LD A,(HL)               ; A=object code
  INC HL                  ; Move to the next pair
  INC HL                  ;
  LD ($928B),HL           ; Store the list pointer
  LD HL,($8F18)           ; HL=print position
  INC L                   ; Move down a row
  LD ($8822),HL           ; Set the message print position
  INC L                   ; Move down two more rows
  INC L                   ;
  LD ($8F18),HL           ; Store the print position
  LD HL,($8822)           ; HL=message print position
  CALL $87CF              ; Print the object's name
  POP BC                  ; Restore the counter
  DJNZ $92B3              ; Loop back for up to seven objects
  JR $931A                ; Jump forward
  POP BC                  ; Discard the counter
  LD A,$45                ; Attribute: bright cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1F00             ; Print position: row 0, column 31 (after 'Press1-')
  LD ($82BC),HL           ; Set the print position
  LD A,($928A)            ; A=number of the next object
  ADD A,$2F               ; A=digit of the last object's number
  CALL $82F2              ; Print it
  RET                     ; Return

; Take an object out of the object table
;
; Used by the routine at 944D. Removes the first entry for the object in 90FC
; with the ammunition in 90FD at the target cell.
  LD HL,$F99C             ; Point at the object table
  LD ($82C0),HL           ; Set the table pointer
  LD B,$C8                ; B=200 (entries)
  PUSH BC                 ; Save the counter
  LD HL,($82C0)           ; HL=table pointer
  LD A,($90FC)            ; A=object code wanted
  CP (HL)                 ; Is this it?
  JR NZ,$935D             ; Jump if not
  INC HL                  ; Move to the row
  LD A,($8BDC)            ; A=target row
  CP (HL)                 ; Does it match?
  JR NZ,$935D             ; Jump if not
  INC HL                  ; Move to the column
  LD A,($8BDD)            ; A=target column
  CP (HL)                 ; Does it match?
  JR NZ,$935D             ; Jump if not
  INC HL                  ; Move to the ammunition
  INC HL                  ;
  LD A,($90FD)            ; A=ammunition wanted
  CP (HL)                 ; Does it match?
  JR NZ,$935D             ; Jump if not
  LD HL,($82C0)           ; HL=table pointer
  LD (HL),$00             ; Free the entry
  POP BC                  ; Restore the counter
  RET                     ; Return
  POP BC                  ; Restore the counter
  LD HL,($82C0)           ; HL=table pointer
  LD DE,$0005             ; Move to the next entry
  ADD HL,DE               ; Point at the next entry
  LD ($82C0),HL           ; Store the table pointer
  DJNZ $9336              ; Loop back for all 200 entries
  RET                     ; Return

; Total weight carried
;
; Set by the routine at 93AC.
  DEFB $00

; Check whether the current unit has a free inventory slot
;
; Used by the routine at 944D. If all four slots are full, the message 'YOU
; ALREADY CARRY FOUR THINGS' is shown for a moment.
;
; O:F Zero flag set if all four slots are full
  LD HL,($93AA)           ; HL=address of the unit's record
  LD IX,($93AA)           ; IX=same
  LD DE,$0015             ; Point at the first slot
  ADD HL,DE               ;
  LD B,$04                ; B=4 (slots)
  LD A,(HL)               ; A=object in the slot
  OR A                    ; Is the slot empty?
  JR Z,$93A6              ; Jump if so
  INC HL                  ; Move to the next slot
  INC HL                  ;
  DJNZ $9379              ; Loop back for all four slots
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$19                ; Message 25 ("YOU ALREADY CARRY FOUR THINGS")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $9396              ; Loop back
  XOR A                   ; Set the zero flag (no free slot)
  RET                     ; Return
  LD A,$FF                ; A=255
  OR A                    ; Reset the zero flag (a free slot)
  RET                     ; Return

; Address of the current unit's record
;
; Used by many routines.
  DEFW $0000

; Work out the total weight the current unit carries
;
; Used by the routines at 93DD and 9400. Adds up the weights (byte 8 of each
; object's record) of the four carried objects. The object in use is one of
; them, so it is not counted twice.
;
; O:#R37739 Total weight
; O:IX Address of the unit's record
  LD A,$00                ; A=0
  LD ($936B),A            ; Start the total at 0
  LD HL,($93AA)           ; HL=address of the unit's record
  LD DE,$0015             ; Point at the first slot
  ADD HL,DE               ;
  LD ($82C0),HL           ; Store the pointer
  LD B,$04                ; B=4 (slots)
  PUSH BC                 ; Save the counter
  LD HL,($82C0)           ; HL=pointer
  LD A,(HL)               ; A=object in the slot
  INC HL                  ; Move to the next slot
  INC HL                  ;
  LD ($82C0),HL           ; Store the pointer
  OR A                    ; Is the slot empty?
  JR Z,$93D5              ; Jump if so
  CALL $87FB              ; Point IX at the object's record
  LD A,(IX+$08)           ; A=its weight
  LD HL,$936B             ; HL=total weight
  ADD A,(HL)              ; Add it
  LD (HL),A               ; Store the total
  POP BC                  ; Restore the counter
  DJNZ $93BD              ; Loop back for all four slots
  LD IX,($93AA)           ; IX=address of the unit's record
  RET                     ; Return

; Check whether the current unit can lift an object
;
; Used by the routine at 944D. A unit can pick up an object if the total weight
; it would then carry is less than twice its strength (byte 17 of its record).
; Above its strength it is burdened (9400) but can still carry the load.
;
; I:#R37116 Object to pick up
; O:F Zero flag set if the unit can lift it
  CALL $93AC              ; Work out the total weight carried
  LD A,($90FC)            ; A=object to pick up
  CALL $87FB              ; Point IX at its record
  LD A,(IX+$08)           ; A=its weight
  LD HL,$936B             ; HL=total weight carried
  ADD A,(HL)              ; Add it
  LD IX,($93AA)           ; IX=address of the unit's record
  LD B,(IX+$11)           ; B=unit's strength
  SLA B                   ; Double it
  CP B                    ; Is the new total less than twice the strength?
  JR C,$93FD              ; Jump if so
  LD A,$01                ; A=1
  OR A                    ; Reset the zero flag (too heavy)
  RET                     ; Return
  XOR A                   ; Set the zero flag (it can be lifted)
  RET                     ; Return

; Burdened flag
;
; Set by the routine at 9400. A burdened unit pays double for every move
; (789C).
  DEFB $00

; Check whether the current unit is burdened
;
; Used by many routines. A unit is burdened if the total weight it carries is
; at least its strength (byte 17 of its record).
;
; O:#R37887 1 if the unit is burdened, 0 if not
  CALL $93AC              ; Work out the total weight carried
  LD A,($936B)            ; A=total weight
  CP (IX+$11)             ; Is it less than the unit's strength?
  JR NC,$9410             ; Jump if not
  XOR A                   ; A=0
  LD ($93FF),A            ; Not burdened
  RET                     ; Return
  LD A,$01                ; A=1
  LD ($93FF),A            ; Burdened
  RET                     ; Return

; Put the object being picked up into a free inventory slot
;
; Used by the routine at 944D. The object (and its ammunition) goes into the
; first empty slot and also becomes the object in use.
  LD HL,($93AA)           ; HL=address of the unit's record
  LD IX,($93AA)           ; IX=same
  LD DE,$0015             ; Point at the first slot
  ADD HL,DE               ;
  LD ($82C0),HL           ; Store the pointer
  LD B,$04                ; B=4 (slots)
  PUSH BC                 ; Save the counter
  LD HL,($82C0)           ; HL=pointer
  LD A,(HL)               ; A=object in the slot
  INC HL                  ; Move to the next slot
  INC HL                  ;
  LD ($82C0),HL           ; Store the pointer
  OR A                    ; Is the slot empty?
  JR NZ,$9448             ; Jump if not
  LD HL,($82C0)           ; HL=pointer
  DEC HL                  ; Back to the empty slot's ammunition byte
  LD A,($90FD)            ; A=ammunition of the object
  LD (HL),A               ; Store it in the slot
  LD (IX+$01),A           ; Make it the ammunition in use
  DEC HL                  ; Back to the empty slot's object byte
  LD A,($90FC)            ; A=object code
  LD (HL),A               ; Store it in the slot
  LD (IX+$13),A           ; Make it the object in use
  POP BC                  ; Restore the counter
  RET                     ; Return
  POP BC                  ; Restore the counter
  DJNZ $9426              ; Loop back for all four slots
  RET                     ; Return

; Terrain under the objects being picked up
;
; Used by the routine at 944D.
  DEFB $00

; Pick up an object
;
; Used by the routine at 9653 when P is pressed. Lists the objects in the
; unit's cell (928D) and waits for a number key (or K to cancel). Picking up an
; object:
;
; * needs a free inventory slot (936C),
; * costs a quarter of the unit's maximum action points (rounded),
; * and is refused with 'OBJECT IS TOO HEAVY TO CARRY' if the total weight
;   would reach twice the unit's strength (93DD).
;
; The object goes into the inventory and becomes the object in use (9416), and
; leaves the object table (932E). The cell then shows the next object chosen by
; 90B9, or the terrain if no objects are left. Units with bit 1 of their flags
; set (all the droids) cannot pick up objects.
  LD IX,($93AA)           ; IX=address of the unit's record
  BIT 1,(IX+$27)          ; Can the unit pick up objects (bit 1 of its flags)?
  RET NZ                  ; Return if not
  CALL $8BE3              ; Collect the objects in the cell
  LD A,($8BAD)            ; A=terrain under them
  LD ($944C),A            ; Store it
  LD A,($8BAE)            ; A=first object
  OR A                    ; Are there any?
  RET Z                   ; Return if not
  CALL $874C              ; Clear the side panel
  CALL $928D              ; List the objects
  CALL $02BF              ; Read the keyboard (ROM KEYBOARD routine): A=key
                          ; code
  CP $4B                  ; Is it 'K'?
  JP Z,$9502              ; Jump if so
  CP $31                  ; Is it below '1'?
  JR C,$946A              ; Jump back if so
  LD HL,$928A             ; HL=number after the last object listed
  SUB $30                 ; A=number pressed
  CP (HL)                 ; Is it one of the numbers listed?
  JR NC,$946A             ; Jump back if not
  DEC A                   ; A=list entry (0 up)
  SLA A                   ; DE=2*entry
  LD D,$00                ;
  LD E,A                  ;
  LD HL,$8BAE             ; Point at the list
  ADD HL,DE               ; Point at the chosen pair
  LD A,(HL)               ; A=object code
  LD ($90FC),A            ; It is the object to pick up
  INC HL                  ; Move to the ammunition
  LD A,(HL)               ; A=ammunition
  LD ($90FD),A            ; Store it
  CALL $936C              ; Has the unit a free slot?
  JP Z,$9502              ; Jump if not
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD B,$04                ; B=4
  CALL $8F04              ; C=a quarter of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JP Z,$9502              ; Jump if not
  CALL $93DD              ; Can the unit lift the object?
  LD IX,($93AA)           ; IX=address of the unit's record
  JR Z,$94D4              ; Jump if so
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$1A                ; Message 26 ("OBJECT IS TOO HEAVY TO CARRY")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $94C4              ; Loop back
  JR $9502                ; Jump forward
  CALL $9416              ; Put the object in a free slot and in use
  CALL $9400              ; Check whether the unit is now burdened
  CALL $932E              ; Take the object out of the object table
  CALL $8BE3              ; Collect the objects left in the cell
  CALL $90B9              ; Choose the object to show
  LD HL,$A64D             ; Make the 'object picked up' sound (A64D)
  CALL $A70F              ; Play a sound effect
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,($90B8)            ; A=object to show
  LD (IX+$14),A           ; Make it the map code under the unit
  OR A                    ; Are there any objects left?
  JR NZ,$94FC             ; Jump if so
  LD A,($944C)            ; A=terrain under the objects
  LD (IX+$14),A           ; Make it the map code under the unit
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  CALL $8E26              ; Show the unit's panel
  CALL $904B              ; Change the unit's tile to show the object
  CALL $79B3              ; Wait until no key is pressed
  LD A,$FF                ; A=255
  RET                     ; Return

; Check whether the current unit is wounded
;
; Used by many routines. A unit is wounded if its constitution (byte 9) is
; below its wound threshold (byte 10). A wounded unit gets half its action
; points at the start of each turn (617C).
;
; O:#R38182 1 if the unit is wounded, 0 if not
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$09)           ; A=unit's constitution
  CP (IX+$0A)             ; Is it below the wound threshold?
  JR C,$9520              ; Jump if so
  LD A,$00                ; A=0
  LD ($9526),A            ; Not wounded
  RET                     ; Return
  LD A,$01                ; A=1
  LD ($9526),A            ; Wounded
  RET                     ; Return

; Wounded flag
;
; Set by the routine at 950E.
  DEFB $00

; Messages 34 to 41 (table B)
;
; Used by the routine at 8829. The fire mode panel and its messages.
  DEFM "        /        /% Chance/OnTarget/        /" ; Message 34
  DEFM "AMMO:   /        /ACTION  /POINTS: /        /" ;
  DEFM "        /        /        /"                   ;
  DEFM "1=AIMED /  SHOT  //2=SNAP  /  SHOT  //U=OPPOR-/" ; Message 35
  DEFM "  TUNITY/  FIRE  /K=CANCEL/I=INFO  "             ;
  DEFM "Cost=   ///Cost=   " ; Message 36
  DEFM "***ON***/*TARGET*" ; Message 37
  DEFM "**OFF***/*TARGET*" ; Message 38
  DEFM "NO/AMMO/IN/WEAPON" ; Message 39
  DEFM "NO/AMMO/TO/LOAD"  ; Message 40
  DEFM "WEAPON/IS/LOADED" ; Message 41

; Carry out one key press for the selected unit
;
; Used by the routine at 77E6 while a unit is selected. The keys are:
;
; +-----------------+----------------------------------------------------------+
; | Key             | Action                                                   |
; +-----------------+----------------------------------------------------------+
; | O               | Change the object in use (8F1B)                          |
; | M               | Drop the object in use (9136)                            |
; | P               | Pick up an object (944D)                                 |
; | F               | Fire mode (991C)                                         |
; | L               | Load the weapon (9DB2)                                   |
; | I               | Show the unit's details (A45C)                           |
; | K               | End the unit's control                                   |
; | Q W E A D Z X C | Move, open a door, attack or use a special object (A310) |
; +-----------------+----------------------------------------------------------+
;
; None of the first six works while the unit is passing through (standing on)
; another unit. If K is pressed then, the unit is first put back where it
; started its move (8D62).
;
; O:F Zero flag reset if the unit's control should end
  CALL $028E              ; Scan the keyboard (ROM KEY-SCAN)
  LD A,E                  ; A=key number
  LD ($84E4),A            ; Store it
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  LD A,($84E4)            ; A=key number
  JR NC,$9686             ; Jump if so (only K and the direction keys work)
  CP $1A                  ; Is it O (key 26)?
  CALL Z,$8F1B            ; Change the object in use if so
  CP $10                  ; Is it M (key 16)?
  CALL Z,$9136            ; Drop the object in use if so
  CP $22                  ; Is it P (key 34)?
  CALL Z,$944D            ; Pick up an object if so
  CP $0E                  ; Is it F (key 14)?
  CALL Z,$991C            ; Enter fire mode if so
  CP $19                  ; Is it L (key 25)?
  CALL Z,$9DB2            ; Load the weapon if so
  CP $12                  ; Is it I (key 18)?
  CALL Z,$A45C            ; Show the unit's details if so
  CP $11                  ; Is it K (key 17)?
  JR NZ,$969A             ; Jump if not
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  JP NC,$8D62             ; Put it back where it started its move if so
  LD A,$01                ; A=1
  OR A                    ; Reset the zero flag (end the unit's control)
  RET                     ; Return
  LD A,($84E4)            ; A=key number
  CALL $85A1              ; Move the cursor if it is a direction key
  LD A,($858F)            ; A='cursor moved' flag
  OR A                    ; Was it a direction key?
  JP Z,$974A              ; Jump if not
  CALL $8C51              ; Set the target cell (the cell the cursor has moved
                          ; to)
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD ($82C0),HL           ; Store it
  JP $A310                ; Check for a special object in use, then try to move

; Open a door or try to move into the target cell
;
; Used by the routines at 9653, 9832 and A310 (the first two jump to the shared
; endings at 9707, 9735 and 974A). Some terrain can be opened with an object:
; if the target cell's terrain record names an object (byte 8) and the unit's
; object in use is that object, the terrain is replaced by the map code in byte
; 9 (an open door) for a quarter of the unit's maximum action points. See the
; objects page for the doors and keys.
;
; Otherwise the move is checked (789C): an enemy in the cell is attacked
; (9797), impassable terrain is attacked (9832), a possible move is made
; (794D), and anything else shows a message for a moment.
  LD HL,($82C0)           ; HL=map address of the target cell
  LD A,(HL)               ; A=map code there
  CP $92                  ; Is it a unit or an object?
  JR NC,$96F4             ; Jump if so
  CALL $880C              ; Point IY at its terrain record
  LD A,(IY+$08)           ; A=object that opens the terrain
  OR A                    ; Can it be opened?
  JR Z,$96F4              ; Jump if not
  LD IX,($93AA)           ; IX=address of the unit's record
  CP (IX+$13)             ; Is the unit holding the right object?
  JR NZ,$96F4             ; Jump if not
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD B,$04                ; B=4
  CALL $8F04              ; C=a quarter of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JR Z,$9735              ; Jump if not
  LD A,(IY+$09)           ; A=map code of the opened terrain
  LD HL,($82C0)           ; HL=map address of the cell
  LD (HL),A               ; Open it
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  CALL $843C              ; Draw the map window
  CALL $79B3              ; Wait until no key is pressed
  JR $9735                ; Jump forward
  CALL $789C              ; Check whether the unit can move there
  LD A,($8BE1)            ; A=movement status
  OR A                    ; Is there an enemy in the cell?
  JP Z,$9797              ; Attack it if so
  CP $05                  ; Is the move possible?
  JR Z,$973E              ; Jump if so
  CP $01                  ; Is the terrain impassable?
  JP Z,$9832              ; Attack the terrain if so
; This entry point is used by the routine at 9832.
  DEC A                   ; A=message number (status-1)
  LD ($84E4),A            ; Store it
  CALL $874C              ; Clear the side panel
  CALL $843C              ; Draw the map window
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD A,($84E4)            ; A=message number: 0 ("YOU CANT MOVE THERE!"), 1
                          ; ("NOT ENOUGH ACTION POINTS"), 2 ("NO COMBAT, YOU
                          ; ARE MOVING PAST A FRIENDLY UNIT") or 3 ("YOU ARE
                          ; TOO LARGE TO SQUEEZE PAST")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $9724              ; Loop back
  CALL $79B3              ; Wait until no key is pressed
; This entry point is used by the routines at 9832 and A310.
  CALL $8E26              ; Show the unit's panel
  CALL $8CF5              ; Put the cursor back on the unit
  XOR A                   ; Set the zero flag (carry on controlling the unit)
  JR $974A                ; Jump forward
  CALL $794D              ; Move the unit
  PUSH AF                 ; Save the result
  CALL $8EC8              ; Show the unit's action points and protection
  CALL $79B3              ; Wait until no key is pressed
  POP AF                  ; Restore the result
  RET                     ; Return
; This entry point is used by the routine at 9653.
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  CALL C,$8DA3            ; If not, note the unit's position and action points
  LD A,$00                ; A=0
  OR A                    ; Set the zero flag (carry on controlling the unit)
  RET                     ; Return

; Get the current unit's melee figures
;
; Used by the routines at 9797 and 9832. A unit fights with its object in use
; if it has one that can be used in melee (bit 0 of the object's use flags),
; and otherwise with its bare hands.
;
; +-------------------------------------------+-------------------------------------------------------+---------------------------------+
; |                                           | With an object                                        | Unarmed                         |
; +-------------------------------------------+-------------------------------------------------------+---------------------------------+
; | Damage row                                | object's melee damage (byte 11)                       | unit's unarmed damage (byte 15) |
; | Rate (attacks per 8 turns' action points) | object's melee rate (byte 13)                         | 40                              |
; | Chance to hit (per cent)                  | object's base accuracy (byte 3) + unit's weapon skill | 20 + 2 x unit's weapon skill    |
; +-------------------------------------------+-------------------------------------------------------+---------------------------------+
;
; O:A Damage row
; O:B Melee rate
; O:#R38961 Chance to hit
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  JR Z,$9782              ; Jump if not
  CALL $87FB              ; Point IX at the object's record
  BIT 0,(IX+$00)          ; Can it be used in melee?
  JR Z,$9782              ; Jump if not
  LD E,(IX+$0B)           ; E=object's melee damage
  LD B,(IX+$0D)           ; B=object's melee rate
  LD A,(IX+$03)           ; A=object's base accuracy
  LD IX,($93AA)           ; IX=address of the unit's record
  ADD A,(IX+$10)          ; Add the unit's weapon skill
  LD ($9831),A            ; That is the chance to hit
  LD A,E                  ; A=damage row
  RET                     ; Return
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,$14                ; A=20
  ADD A,(IX+$10)          ; Add the unit's weapon skill
  ADD A,(IX+$10)          ; Add it again
  LD ($9831),A            ; That is the chance to hit
  LD A,(IX+$0F)           ; A=unit's unarmed damage
  LD B,$28                ; B=40 (melee rate)
  RET                     ; Return

; Attack an enemy unit in melee
;
; Used by the routine at 96B7 when the unit moves into an enemy. The attack
; costs 8 x maximum action points / melee rate. A random number from 0 to 99
; below the chance to hit (975A) means a hit, which deals the damage from the
; damage table for the melee damage row and the target's damage class (7AA2).
;
; O:F Zero flag reset if the unit has no action points left (its control ends)
  CALL $843C              ; Draw the map window
  CALL $975A              ; Get the melee figures
  PUSH AF                 ; Save the damage row
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$06)           ; A=unit's maximum action points
  CALL $7A8A              ; C=attack cost
  LD A,(IX+$07)           ; A=unit's action points
  CP C                    ; Has it enough?
  JR NC,$97DF             ; Jump if so
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$01                ; Message 1 ("NOT ENOUGH ACTION POINTS")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $97C3              ; Loop back
  CALL $8CF5              ; Put the cursor back on the unit
  CALL $8E26              ; Show the unit's panel
  CALL $79B3              ; Wait until no key is pressed
  POP AF                  ; Discard the damage row
  LD A,$00                ; A=0
  OR A                    ; Set the zero flag (carry on)
  RET                     ; Return
  SUB C                   ; Pay the cost
  LD (IX+$07),A           ; Store the action points left
  LD A,(IX+$22)           ; A=action points spent this turn
  ADD A,C                 ; Add the cost
  LD (IX+$22),A           ; Store it
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=enemy's code
  LD ($7A9C),A            ; Store it
  CALL $87DE              ; Point IX at the enemy's record
  LD ($7A9D),IX           ; Store the address of its record
  LD A,$64                ; A=100
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number from 0 to 99
  LD HL,$9831             ; HL=chance to hit
  CP (HL)                 ; Is it a hit?
  JR C,$980C              ; Jump if so
  JR $97D1                ; Jump back (a miss)
  POP AF                  ; Restore the damage row
  LD B,(IX+$0E)           ; B=enemy's damage class
  CALL $7A7A              ; A=base damage
  CALL $7AA2              ; Deal the damage
  CALL $8CF5              ; Put the cursor back on the unit
  CALL $8E26              ; Show the unit's panel
  CALL $79B3              ; Wait until no key is pressed
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$07)           ; A=unit's action points
  OR A                    ; Has it any left?
  JR Z,$982D              ; Jump if not
  LD A,$00                ; A=0
  OR A                    ; Set the zero flag (carry on)
  RET                     ; Return
  LD A,$FF                ; A=255
  OR A                    ; Reset the zero flag (end the unit's control)
  RET                     ; Return

; Melee chance to hit
;
; Set by the routine at 975A.
  DEFB $00

; Attack a piece of terrain
;
; Used by the routine at 96B7 when the terrain in the target cell is
; impassable. Terrain with a toughness (byte 4 of its record) of 255 cannot be
; damaged, and a unit standing on another unit cannot attack; both give 'YOU
; CANT MOVE THERE!'.
;
; The attack costs the same as a melee attack (975A). The terrain is destroyed
; (replaced by floor, map code 0) if the sum of two random numbers from 0 to
; the base damage (the damage table entry for the melee damage row and the
; terrain's damage class) is at least its toughness. The attacker then gains
; the terrain's value (byte 5) in morale, and the side is meant to score it
; too; see the bugs page.
  LD A,(IX+$14)           ; A=map code under the unit
  CP $C8                  ; Is the unit standing on another unit?
  JR NC,$9845             ; Jump if so
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code there
  CP $92                  ; Is it terrain?
  JR C,$984A              ; Jump if so
  LD A,$01                ; A=1 (message 0: "YOU CANT MOVE THERE!")
  JP $9707                ; Show it
  LD ($7A9F),HL           ; Store the map address
  CALL $880C              ; Point IY at the terrain's record
  LD A,(IY+$04)           ; A=terrain's toughness
  CP $FF                  ; Can it be damaged?
  JR Z,$9845              ; Jump if not
  CALL $975A              ; Get the melee figures
  PUSH AF                 ; Save the damage row
  LD A,(IX+$06)           ; A=unit's maximum action points
  CALL $7A8A              ; C=attack cost
  LD A,(IX+$07)           ; A=unit's action points
  CP C                    ; Has it enough?
  JR NC,$986D             ; Jump if so
  POP AF                  ; Discard the damage row
  LD A,$02                ; A=2 (message 1: "NOT ENOUGH ACTION POINTS")
  JP $9707                ; Show it
  SUB C                   ; Pay the cost
  LD (IX+$07),A           ; Store the action points left
  LD A,(IX+$22)           ; A=action points spent this turn
  ADD A,C                 ; Add the cost
  LD (IX+$22),A           ; Store it
  POP AF                  ; Restore the damage row
  LD B,(IY+$03)           ; B=terrain's damage class
  CALL $7A7A              ; A=base damage
  INC A                   ; Add 1
  LD ($7A47),A            ; Set the random number range (0 to the base damage)
  CALL $7A48              ; First random number
  LD C,A                  ; C=first number
  CALL $7A48              ; Second random number
  ADD A,C                 ; Add them
  CP (IY+$04)             ; Is the total below the terrain's toughness?
  JP C,$98B3              ; Jump if so (the terrain survives)
  LD A,(IY+$05)           ; A=terrain's value (but this is overwritten at once)
  LD A,($8C5D)            ; A=side whose turn it is
  LD ($9D65),A            ; Score for this side
  CALL $9D66              ; Add A (the side number, not the value) to the
                          ; side's score
  LD A,(IX+$0C)           ; A=unit's morale
  ADD A,(IY+$05)          ; Add the terrain's value
  CP (IX+$0B)             ; Is it more than the unit's maximum morale?
  JR C,$98AB              ; Jump if not
  LD A,(IX+$0B)           ; Otherwise use the maximum
  LD (IX+$0C),A           ; Store the morale
  LD HL,($7A9F)           ; HL=map address of the terrain
  LD (HL),$00             ; Replace it with floor
  CALL $8268              ; Draw the 'hit' animation
  CALL $843C              ; Draw the map window
  JP $9735                ; Jump back to finish

; Enter fire mode
;
; Used by the routines at 64D3, 991C and A215. In fire mode the cursor moves a
; pixel at a time within the map window, and the map is drawn with the
; fire-mode tile graphic table (D5F0). The fire-mode cursor starts at the
; middle of the firer's tile.
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,$01                ; A=1
  LD ($80FF),A            ; Set the fire mode flag
  LD HL,($82B8)           ; HL=window origin
  LD ($8102),HL           ; Save it
  LD HL,($84DE)           ; HL=cursor position
  LD ($8106),HL           ; Save it
  LD A,($84DF)            ; A=cursor column
  SLA A                   ; A=16*column+8 (pixel column of the middle of the
  SLA A                   ; tile)
  SLA A                   ;
  SLA A                   ;
  ADD A,$08               ;
  LD ($8104),A            ; Store it as the firer's pixel column
  LD ($84DF),A            ; Make it the cursor column
  LD A,($84DE)            ; A=cursor row
  SLA A                   ; A=16*row+8 (pixel row of the middle of the tile)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  ADD A,$08               ;
  LD ($8105),A            ; Store it as the firer's pixel row
  LD ($84DE),A            ; Make it the cursor row
  CALL $810F              ; Work out the map pixel position
  LD HL,($8138)           ; HL=map pixel column
  LD ($7D70),HL           ; Make it the start of the line of fire
  LD HL,($813A)           ; HL=map pixel row
  LD ($7D72),HL           ; Make it the start of the line of fire
  LD A,$A7                ; A=167
  LD ($863E),A            ; Highest cursor position (pixels)
  LD A,$08                ; A=8
  LD ($863F),A            ; Lowest cursor position (pixels)
  LD A,$00                ; A=0
  LD ($8089),A            ; Clear the flash phase
  LD HL,$D5F0             ; Use the fire-mode tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  RET                     ; Return

; Fire mode
;
; Used by the routine at 9653 when F is pressed. The unit's object in use must
; be a weapon that can fire (bits 0 and 1 of its use flags). The player moves
; the box cursor with the direction keys and presses:
;
; +-----+------------------------------------------------------------------------------------+
; | Key | Action                                                                             |
; +-----+------------------------------------------------------------------------------------+
; | 1   | Aimed shot (99A2)                                                                  |
; | 2   | Snap shot (99B4): half the chance to hit                                           |
; | U   | Opportunity fire (9998): fire at any enemy that moves along the line to the cursor |
; | I   | Show the details of the unit under the cursor (A442)                               |
; | K   | Leave fire mode                                                                    |
; +-----+------------------------------------------------------------------------------------+
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$10)           ; A=unit's weapon skill
  CP $FF                  ; Is it 255 (cannot fire)?
  RET Z                   ; Return if so
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  RET Z                   ; Return if not
  CALL $87FB              ; Point IX at the object's record
  LD ($8108),IX           ; Store the address of the weapon's record
  BIT 0,(IX+$00)          ; Is it a weapon (bit 0)?
  RET Z                   ; Return if not
  BIT 1,(IX+$00)          ; Can it fire (bit 1)?
  RET Z                   ; Return if not
  CALL $98BC              ; Enter fire mode
  CALL $843C              ; Draw the map window
  CALL $813F              ; Show the fire panel
  CALL $84E8              ; Read the keyboard once and handle the cursor
  CALL $028E              ; Scan the keyboard (ROM KEY-SCAN)
  LD A,E                  ; A=key number
  CP $1C                  ; Is it '2' (key 28)?
  JR Z,$9968              ; Jump if so
  CP $24                  ; Is it '1' (key 36)?
  JR Z,$9963              ; Jump if so
  CP $0A                  ; Is it 'U' (key 10)?
  JR Z,$9998              ; Jump if so
  CP $12                  ; Is it 'I' (key 18)?
  CALL Z,$A442            ; Show the details of the unit under the cursor if so
  CP $11                  ; Is it 'K' (key 17)?
  JR Z,$996D              ; Jump if so
  JR $9945                ; Jump back for the next key
  CALL $99A2              ; Fire an aimed shot
  JR $9942                ; Jump back
  CALL $99B4              ; Fire a snap shot
  JR $9942                ; Jump back
  LD A,$00                ; A=0
  LD ($80FF),A            ; Leave fire mode
  LD A,$0A                ; Restore the normal cursor limits
  LD ($863E),A            ;
  LD A,$00                ;
  LD ($863F),A            ;
  LD HL,($8102)           ; HL=saved window origin
  LD ($82B8),HL           ; Restore it
  LD HL,($8106)           ; HL=saved cursor position
  LD ($84DE),HL           ; Restore it
  LD HL,$D2F0             ; Use the normal tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  CALL $843C              ; Draw the map window
  CALL $8E26              ; Show the unit's panel
  CALL $79B3              ; Wait until no key is pressed
  RET                     ; Return
  CALL $8292              ; Is the cursor on the firer?
  JR Z,$9945              ; Jump back if so
  CALL $A0AC              ; Set opportunity fire along the line to the cursor
  JR $996D                ; Leave fire mode

; Fire an aimed shot
;
; Used by the routine at 991C.
  CALL $8292              ; Is the cursor on the firer?
  RET Z                   ; Return if so
  LD A,($813D)            ; A=aimed shot cost
  LD B,A                  ; B=cost
  LD IX,($93AA)           ; IX=address of the unit's record
  CALL $9202              ; Can the unit afford it?
  RET Z                   ; Return if not
  JR $99CC                ; Fire

; Fire a snap shot
;
; Used by the routines at 64D3, 991C, 99A2 and A215. A snap shot has half the
; chance to hit of an aimed shot. The entry point at 99CC fires a shot whose
; cost has already been checked.
;
; One round of ammunition is used. A random number from 0 to 99 below the
; chance to hit means the shot goes where the cursor is; otherwise the end
; point is moved (81E9) by an amount that grows with the length of the shot and
; with how badly the roll missed. The shot then travels pixel by pixel (7E55)
; and stops at the first pixel already set on the screen (the firer's own tile
; is blanked first), at the edge of the map, or at the end of the weapon's
; range (16 x byte 2 of its record, where a straight pixel counts 2 and a
; diagonal one 3).
;
; If it stops on a unit, that unit takes the damage table entry for the
; weapon's fire damage row and the unit's damage class, less one point for
; every 8 x (byte 1 of the weapon's record) of distance (7AA2). If it stops on
; terrain, the terrain is destroyed if two random numbers from 0 to one less
; than that damage add up to at least its toughness. Objects are not harmed.
; The action points are taken only after the shot.
  CALL $8292              ; Is the cursor on the firer?
  RET Z                   ; Return if so
  LD A,($813E)            ; A=snap shot cost
  LD B,A                  ; B=cost
  LD IX,($93AA)           ; IX=address of the unit's record
  CALL $9202              ; Can the unit afford it?
  RET Z                   ; Return if not
  LD A,($813C)            ; A=chance to hit
  SRL A                   ; Halve it for a snap shot
  LD ($813C),A            ; Store it
; This entry point is used by the routine at 99A2.
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$01)           ; A=ammunition in the weapon
  OR A                    ; Is there any?
  JR NZ,$99FC             ; Jump if so
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$27                ; Message 39 ("NO AMMO IN WEAPON")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  PUSH BC                 ; Save the counter
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  POP BC                  ; Restore the counter
  DJNZ $99EB              ; Loop back
  RET                     ; Return
  LD HL,($84DE)           ; HL=cursor position (the target)
  LD ($810D),HL           ; Save it
  LD HL,($82B8)           ; HL=window origin
  LD ($810B),HL           ; Save it
  LD HL,($93AA)           ; HL=address of the unit's record
  LD DE,$0013             ; Point HL at byte 19
  ADD HL,DE               ;
  INC HL                  ; Move to the next object byte
  INC HL                  ; Move to the next object byte (slots at bytes 21,
                          ; 23, 25, 27)
  LD A,(HL)               ; A=object in the slot
  CP (IX+$13)             ; Is it the object in use?
  JR NZ,$9A0F             ; Jump back if not
  INC HL                  ; Move to its ammunition
  LD A,(HL)               ; A=ammunition
  CP (IX+$01)             ; Does it match?
  JR NZ,$9A10             ; Jump back if not
  DEC (HL)                ; Use a round from the slot
  DEC (IX+$01)            ; And from the object in use
  LD IX,($8108)           ; IX=address of the weapon's record
  LD A,(IX+$02)           ; A=weapon's range
  LD H,$00                ; HL=16*range
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  LD ($7D8E),HL           ; Store the range of the shot
  CALL $810F              ; Work out the map pixel position of the cursor
  LD HL,($8138)           ; HL=map pixel column
  LD ($7D74),HL           ; Make it the end of the line of fire
  LD HL,($813A)           ; HL=map pixel row
  LD ($7D76),HL           ; Make it the end of the line of fire
  LD HL,($8102)           ; HL=window origin when fire mode was entered
  LD ($82B8),HL           ; Put the window back there (on the firer)
  LD A,($8104)            ; A=firer's pixel column
  LD ($7D78),A            ; Start the shot there
  LD A,($8105)            ; A=firer's pixel row
  LD ($7D7A),A            ; Start the shot there
  CALL $843C              ; Draw the map window
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,($8106)           ; HL=firer's cursor position
  LD ($82BA),HL           ; Make it the tile position
  LD HL,$D8EF             ; Point CHARS at the blank floor tile
  LD ($5C36),HL           ;
  CALL $83F6              ; Blank out the firer (so the shot does not hit it)
  LD A,$64                ; A=100
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number from 0 to 99
  LD HL,$813C             ; HL=chance to hit
  CP (HL)                 ; Is it below the chance to hit?
  JP C,$9B1F              ; Jump if so (on target)
  SUB (HL)                ; Take away the chance
  INC A                   ; Add 1
  LD ($8240),A            ; That is how badly the shot missed
  LD HL,($7D70)           ; HL=start column
  LD DE,($7D74)           ; DE=end column
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; HL=start column-end column
  JR C,$9A90              ; Jump if negative
  LD ($7D7C),HL           ; Store the column distance
  JR $9A9D                ; Jump forward
  LD HL,($7D74)           ; Column distance=end column-start column
  LD DE,($7D70)           ;
  OR A                    ;
  SBC HL,DE               ;
  LD ($7D7C),HL           ; Store it
  LD HL,($7D72)           ; HL=start row
  LD DE,($7D76)           ; DE=end row
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; HL=start row-end row
  JR C,$9AAE              ; Jump if negative
  LD ($7D7E),HL           ; Store the row distance
  JR $9ABB                ; Jump forward
  LD HL,($7D76)           ; Row distance=end row-start row
  LD DE,($7D72)           ;
  OR A                    ;
  SBC HL,DE               ;
  LD ($7D7E),HL           ; Store it
  LD HL,($7D7E)           ; HL=row distance
  LD DE,($7D7C)           ; DE=column distance
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Is the row distance the smaller?
  JR C,$9AD5              ; Jump if so
  LD HL,($7D7E)           ; HL=row distance
  LD DE,($7D7C)           ; DE=column distance
  ADD HL,HL               ; HL=2*row distance
  ADD HL,DE               ; Add the column distance
  LD ($823A),HL           ; Store the length of the shot
  JR $9AE1                ; Jump forward
  LD HL,($7D7C)           ; HL=column distance
  LD DE,($7D7E)           ; DE=row distance
  ADD HL,HL               ; HL=2*column distance
  ADD HL,DE               ; Add the row distance
  LD ($823A),HL           ; Store the length of the shot
  LD A,($8240)            ; A=how badly the shot missed
  SRL A                   ; Halve it
  INC A                   ; Add 1
  LD B,A                  ; B=multiplier
  LD DE,($823A)           ; DE=length of the shot
  LD HL,$0000             ; HL=0
  ADD HL,DE               ; HL=length*multiplier
  DJNZ $9AEF              ; Loop back
  LD ($823C),HL           ; That is the maximum deviation
  LD HL,($7D74)           ; HL=end column
  LD ($823E),HL           ; Make it the coordinate to deviate
  CALL $81E9              ; Deviate it
  LD ($7D74),HL           ; Store the new end column
  LD HL,($7D76)           ; HL=end row
  LD ($823E),HL           ; Make it the coordinate to deviate
  CALL $81E9              ; Deviate it
  LD ($7D76),HL           ; Store the new end row
  LD A,$D6                ; Attribute: flashing bright yellow ink on red
  LD ($82BF),A            ; Set the print attribute
  LD HL,$180A             ; Print position: row 10, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$26                ; Message 38 ("**OFF*** *TARGET*")
  CALL $8829              ; Print it
  JR $9B2F                ; Jump forward
  LD A,$CD                ; Attribute: flashing bright cyan ink on blue
  LD ($82BF),A            ; Set the print attribute
  LD HL,$180A             ; Print position: row 10, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$25                ; Message 37 ("***ON*** *TARGET*")
  CALL $8829              ; Print it
  CALL $7E55              ; Draw the shot
  LD A,($7C90)            ; A=non-zero if it hit something
  OR A                    ; Did it?
  JP Z,$9BDB              ; Jump if not
  LD HL,$D2F0             ; Use the normal tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  LD IX,($8108)           ; IX=address of the weapon's record
  LD A,(IX+$01)           ; A=weapon's damage drop-off distance
  LD H,$00                ; HL=8*drop-off distance
  LD L,A                  ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  ADD HL,HL               ;
  EX DE,HL                ; DE=same
  LD HL,($7D90)           ; HL=distance travelled
  LD C,$00                ; C=0
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Take away 8*drop-off distance
  JR C,$9B5A              ; Jump if the result went below 0
  INC C                   ; Count it
  JR $9B52                ; Jump back
  LD A,C                  ; A=damage lost
  LD ($810A),A            ; Store it
  CALL $8241              ; HL=map address of the cell where the shot stopped
  PUSH HL                 ; Save it
  CALL $9D25              ; Draw the 'shot hits' animation
  POP HL                  ; Restore the map address
  LD A,(HL)               ; A=map code there
  CP $C8                  ; Is it a unit?
  JP NC,$9BBF             ; Jump if so
  CP $92                  ; Is it an object?
  JR NC,$9BDB             ; Jump if so (objects are not harmed)
  CALL $880C              ; Point IY at the terrain's record
  LD IX,($8108)           ; IX=address of the weapon's record
  LD A,(IX+$0C)           ; A=weapon's fire damage row
  LD B,(IY+$03)           ; B=terrain's damage class
  CALL $7A7A              ; A=base damage
  LD HL,$810A             ; HL=damage lost
  SUB (HL)                ; Take it away
  JR C,$9BDB              ; Jump if nothing is left
  LD ($7A47),A            ; Set the random number range (0 to damage-1)
  CALL $7A48              ; First random number
  LD B,A                  ; B=first number
  CALL $7A48              ; Second random number
  ADD A,B                 ; Add them
  CP (IY+$04)             ; Is the total below the terrain's toughness?
  JR C,$9BDB              ; Jump if so (the terrain survives)
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD (HL),$00             ; Replace the terrain with floor
  LD IX,($93AA)           ; IX=address of the firer's record
  LD A,(IY+$05)           ; A=terrain's value
  LD ($9D7F),A            ; Store it as the amount to add
  LD A,$0B                ; Offset 11: morale
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add the value to the firer's morale
  LD A,(IY+$05)           ; A=terrain's value (but this is overwritten at once)
  LD A,(IX+$12)           ; A=firer's side
  LD ($9D65),A            ; Score for this side
  CALL $9D66              ; Add A (the side number, not the value) to the
                          ; side's score
  JR $9BDB                ; Jump forward
  LD ($7A9C),A            ; Store the target unit's code
  CALL $87DE              ; Point IX at the target's record
  LD IY,($8108)           ; IY=address of the weapon's record
  LD A,(IY+$0C)           ; A=weapon's fire damage row
  LD B,(IX+$0E)           ; B=target's damage class
  CALL $7A7A              ; A=base damage
  LD HL,$810A             ; HL=damage lost
  SUB (HL)                ; Take it away
  JR C,$9BDB              ; Jump if nothing is left
  CALL $7AA2              ; Deal the damage
  CALL $843C              ; Draw the map window
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $9BE0              ; Loop back
  LD A,($9201)            ; A=action points left after the shot
  LD IX,($93AA)           ; IX=address of the firer's record
  LD (IX+$07),A           ; Pay for the shot
  LD A,$00                ; A=0
  LD ($8089),A            ; Clear the flash phase
  LD A,($9C26)            ; A='computer is firing' flag
  OR A                    ; Is the computer firing?
  JR NZ,$9C1C             ; Jump if so
  LD HL,($810D)           ; HL=saved cursor position (the target)
  LD ($84DE),HL           ; Restore it
  LD HL,($810B)           ; HL=saved window origin
  LD ($82B8),HL           ; Restore it
  LD HL,$D5F0             ; Use the fire-mode tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  CALL $843C              ; Draw the map window
  CALL $813F              ; Show the fire panel
  RET                     ; Return
  LD HL,$D5F0             ; Use the fire-mode tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  CALL $813F              ; Show the fire panel
  RET                     ; Return

; 'Computer is firing' flag
;
; Set by the routine at 64D3 while an Operative fires, and checked by 99B4.
  DEFB $00

; 'Shot hits' animation graphics
;
; Used by the routine at 9D25. Six frames of four characters each, a blank
; tile, and the table of thirteen frames that makes up the animation.
  DEFB $00,$00,$00,$00,$01,$05,$03,$0F ; Frame 1
  DEFB $00,$00,$00,$00,$00,$40,$80,$E0 ;
  DEFB $03,$05,$01,$00,$00,$00,$00,$00 ;
  DEFB $80,$40,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$01,$09,$05,$00,$1C ; Frame 2
  DEFB $00,$00,$00,$00,$20,$40,$00,$70 ;
  DEFB $00,$05,$09,$01,$00,$00,$00,$00 ;
  DEFB $00,$40,$20,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$01,$11,$08,$00,$00,$31 ; Frame 3
  DEFB $00,$00,$00,$10,$20,$00,$00,$18 ;
  DEFB $00,$00,$08,$11,$01,$00,$00,$00 ;
  DEFB $00,$00,$20,$10,$00,$00,$00,$00 ;
  DEFB $00,$01,$21,$10,$00,$00,$00,$61 ; Frame 4
  DEFB $00,$00,$08,$10,$00,$00,$00,$0C ;
  DEFB $00,$00,$00,$10,$21,$01,$00,$00 ;
  DEFB $00,$00,$00,$10,$08,$00,$00,$00 ;
  DEFB $01,$00,$20,$00,$01,$05,$03,$8F ; Frame 5
  DEFB $00,$00,$08,$00,$00,$40,$80,$E2 ;
  DEFB $03,$05,$01,$00,$20,$00,$01,$00 ;
  DEFB $80,$40,$00,$00,$08,$00,$00,$00 ;
  DEFB $01,$00,$20,$00,$00,$00,$00,$80 ; Frame 6
  DEFB $00,$00,$08,$00,$00,$00,$00,$02 ;
  DEFB $00,$00,$00,$00,$20,$00,$01,$00 ;
  DEFB $00,$00,$00,$00,$08,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Blank tile (drawn last)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00            ; Unused
  DEFW $9C27              ; The frames in order: 1, 2, 3, 4, 5, then 2, 3, 4, 5
  DEFW $9C47              ; twice more, then 6
  DEFW $9C67              ;
  DEFW $9C87              ;
  DEFW $9CA7              ;
  DEFW $9C47              ;
  DEFW $9C67              ;
  DEFW $9C87              ;
  DEFW $9CA7              ;
  DEFW $9C47              ;
  DEFW $9C67              ;
  DEFW $9C87              ;
  DEFW $9CC7              ;
  DEFW $0000              ; Frame pointer

; Draw the 'shot hits' animation
;
; Used by the routine at 99B4. Draws the thirteen frames at the cursor, each
; with a burst of the sound at A5FB, and finishes with a blank tile (the map is
; redrawn afterwards).
  CALL $843C              ; Draw the map window
  LD HL,($84DE)           ; HL=cursor position
  LD ($82BA),HL           ; Make it the tile position
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$9D09             ; Point at the frame table
  LD ($9D23),HL           ; Set the frame pointer
  LD HL,$A5FB             ; HL=sound effect data at A5FB
  CALL $A706              ; Copy it to the sound workspace
  LD B,$0D                ; B=13 (frames)
  PUSH BC                 ; Save the counter
  LD HL,($9D23)           ; HL=frame pointer
  LD A,(HL)               ; A=low byte of the frame's address
  LD ($5C36),A            ; Put it in CHARS
  INC HL                  ; Move to the high byte
  LD A,(HL)               ; A=high byte
  LD ($5C37),A            ; Put it in CHARS
  INC HL                  ; Move to the next frame
  LD ($9D23),HL           ; Store the frame pointer
  CALL $83F6              ; Draw the frame
  CALL $A712              ; Play the sound
  POP BC                  ; Restore the counter
  DJNZ $9D41              ; Loop back for all thirteen frames
  LD HL,$9CE7             ; Point CHARS at the blank tile
  LD ($5C36),HL           ;
  CALL $83F6              ; Draw it
  RET                     ; Return

; Side to score
;
; Used by the routine at 9D66.
  DEFB $00

; Add to a side's score
;
; Used by the routines at 7AA2, 9832 and 99B4. Adds A to the word at 778E
; (Raiders) or 7790 (Operatives). Nothing reads the scores.
;
;   A Points to add
; I:#R40293 Side
  LD HL,$9D65             ; HL=side
  LD D,$00                ; DE=side
  LD E,(HL)               ;
  LD HL,$778E             ; Point at the scores
  ADD HL,DE               ; Point at the side's score
  ADD HL,DE               ; HL=30606+2*side
  PUSH HL                 ; Save the address
  LD E,(HL)               ; E=low byte of the score
  INC HL                  ; Move to the high byte
  LD D,(HL)               ; D=high byte
  LD H,$00                ; HL=points
  LD L,A                  ;
  ADD HL,DE               ; Add the score
  EX DE,HL                ; DE=new score
  POP HL                  ; Restore the address
  LD (HL),E               ; Store the low byte
  INC HL                  ; Move to the high byte
  LD (HL),D               ; Store the high byte
  RET                     ; Return

; Figure adjustment variables
;
; Used by the routine at 9D81.
  DEFB $00                ; Amount to add (signed)
  DEFB $00                ; Offset of the maximum in the unit's record (the
                          ; current value is the next byte)

; Adjust one of a unit's figures
;
; Used by many routines. Adds a signed amount to one of a unit's figures,
; keeping the result between 0 and the maximum stored in the byte before it.
; The offset in 9D80 is 8 for constitution, 11 for morale and 32 for stamina.
;
;   IX Address of the unit's record
; I:#R40319 Amount to add (-128 to 127)
; I:#R40320 Offset of the maximum
  LD ($8F16),IX           ; Store the record address
  LD HL,($8F16)           ; HL=same
  LD D,$00                ; DE=offset
  LD A,($9D80)            ;
  LD E,A                  ;
  ADD HL,DE               ; Point at the maximum
  LD A,($9D7F)            ; A=amount
  OR A                    ; Is it negative?
  JP M,$9DA6              ; Jump if so
  INC HL                  ; Point at the current value
  ADD A,(HL)              ; Add the amount
  JR NC,$9D9E             ; Jump unless the total went past 255
  DEC HL                  ; Back to the maximum
  LD A,(HL)               ; A=maximum
  JR $9DA3                ; Jump forward
  DEC HL                  ; Back to the maximum
  CP (HL)                 ; Is the total more than the maximum?
  JR C,$9DA3              ; Jump if not
  LD A,(HL)               ; Otherwise use the maximum
  INC HL                  ; Move to the current value
  LD (HL),A               ; Store it
  RET                     ; Return
  NEG                     ; A=amount to take away
  INC HL                  ; Move to the current value
  LD B,A                  ; B=amount
  LD A,(HL)               ; A=current value
  SUB B                   ; Take the amount away
  JR NC,$9DB0             ; Jump unless it went below 0
  LD A,$00                ; Otherwise use 0
  LD (HL),A               ; Store it
  RET                     ; Return

; Load the weapon
;
; Used by the routine at 9653 when L is pressed. Loading costs half the unit's
; maximum action points (rounded). The unit must carry a clip of the right
; ammunition type (byte 5 of the weapon's record): the clip is used up and the
; weapon's ammunition is set to the clip's size (byte 1 of the clip's record),
; whatever was left in it before. See the objects page.
;
; O:A 0
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  OR A                    ; Is there one?
  RET Z                   ; Return if not
  CALL $87FB              ; Point IX at the object's record
  LD ($8108),IX           ; Store the address of the weapon's record
  BIT 1,(IX+$00)          ; Can it fire (bit 1)?
  RET Z                   ; Return if not
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD B,$02                ; B=2
  CALL $8F04              ; C=half of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JR NZ,$9DDF             ; Jump if so
  CALL $8E26              ; Show the unit's panel
  LD A,$00                ; A=0
  RET                     ; Return
  LD IY,($8108)           ; IY=address of the weapon's record
  LD HL,($93AA)           ; HL=address of the unit's record
  LD DE,$0013             ; Point HL at byte 19
  ADD HL,DE               ;
  LD B,$04                ; B=4 (slots)
  INC HL                  ; Move to the next slot
  INC HL                  ; Point at the next slot's object
  LD A,(HL)               ; A=object in the slot
  OR A                    ; Is the slot empty?
  JR Z,$9DF7              ; Jump if so
  CP (IY+$05)             ; Is it the weapon's ammunition type?
  JR Z,$9E18              ; Jump if so
  DJNZ $9DEC              ; Loop back for all four slots
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$28                ; Message 40 ("NO AMMO TO LOAD")
  CALL $8829              ; Print it
  LD HL,$A66B             ; Make the 'no ammunition' sound (A66B)
  CALL $A70F              ; Play a sound effect
  CALL $8E26              ; Show the unit's panel
  LD A,$00                ; A=0
  RET                     ; Return
  LD (HL),$00             ; Use up the clip (empty the slot)
  CALL $87FB              ; Point IX at the clip's record
  LD C,(IX+$01)           ; C=clip's size
  LD IX,($93AA)           ; IX=address of the unit's record
  LD HL,($93AA)           ; HL=same
  LD DE,$0013             ; Point HL at byte 19
  ADD HL,DE               ;
  INC HL                  ; Move to the next object byte
  INC HL                  ; Move to the next object byte
  LD A,(HL)               ; A=object in the slot
  CP (IX+$13)             ; Is it the object in use?
  JR NZ,$9E2B             ; Jump back if not
  INC HL                  ; Move to its ammunition
  LD A,(HL)               ; A=ammunition
  CP (IX+$01)             ; Does it match?
  JR NZ,$9E2C             ; Jump back if not
  LD (HL),C               ; Load the weapon in the slot
  LD (IX+$01),C           ; Load the object in use
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$29                ; Message 41 ("WEAPON IS LOADED")
  CALL $8829              ; Print it
  LD HL,$A6DD             ; Make the 'weapon loaded' sound (A6DD)
  CALL $A70F              ; Play a sound effect
  CALL $8E26              ; Show the unit's panel
  LD A,$00                ; A=0
  RET                     ; Return

; Put the units that arrive this turn onto the map
;
; Used by the routines at 6144 and 617C. Every unit of the current side whose
; arrival turn (byte 29) is the current turn is placed at a random cell in its
; arrival area: row = top row (byte 30) + a random number below the height
; (byte 37), column = left column (byte 31) + a random number below the width
; (byte 38).
;
; The cell must not hold a unit, and its terrain must be passable for the
; unit's movement class. A cell holding an object is tested with whatever the
; object table happens to hold where its terrain record would be. If all 255
; tries fail, the routine returns with the unit counter still on the stack, so
; the RET jumps to a nonsense address; see the bugs page.
  LD A,$C8                ; A=200 (first unit)
  LD ($8BDE),A            ; Set the current unit
  LD B,$37                ; B=55 (units)
  PUSH BC                 ; Save the counter
  LD A,($8BDE)            ; A=unit code
  CALL $87DE              ; Point IX at the unit's record
  LD A,(IX+$12)           ; A=unit's side
  LD HL,$8C5D             ; HL=side whose turn it is
  CP (HL)                 ; Is the unit on the current side?
  JR NZ,$9ECF             ; Jump if not
  LD A,(IX+$1D)           ; A=unit's arrival turn
  LD HL,$77B5             ; HL=turn number
  CP (HL)                 ; Does it arrive this turn?
  JR NZ,$9ECF             ; Jump if not
  LD B,$FF                ; B=255 (tries)
  PUSH BC                 ; Save the counter
  LD A,(IX+$25)           ; A=height of the arrival area
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number below the height
  ADD A,(IX+$1E)          ; Add the top row
  LD ($82C0),A            ; Store the row
  LD A,(IX+$26)           ; A=width of the arrival area
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number below the width
  ADD A,(IX+$1F)          ; Add the left column
  LD ($82C1),A            ; Store the column
  LD DE,($82C0)           ; DE=chosen cell
  CALL $8424              ; HL=its map address
  LD A,(HL)               ; A=map code there
  LD ($8F16),HL           ; Store the map address
  LD (IX+$14),A           ; Remember the map code as the one under the unit
  CP $C8                  ; Is there a unit there?
  JR NC,$9ED7             ; Jump if so (try again)
  CALL $880C              ; Point IY at the terrain's record
  LD D,$00                ; DE=unit's movement class
  LD E,(IX+$05)           ;
  ADD IY,DE               ; Point IY at the movement cost
  LD A,(IY+$00)           ; A=movement cost
  CP $FF                  ; Is the terrain impassable?
  JR Z,$9ED7              ; Jump if so (try again)
  POP BC                  ; Discard the counter
  LD HL,($8F16)           ; HL=map address of the cell
  LD A,($8BDE)            ; A=unit code
  LD (HL),A               ; Put the unit there
  LD HL,$8BDE             ; Move to the next unit
  INC (HL)                ; Increment code of the current unit
  POP BC                  ; Restore the counter
  DJNZ $9E6A              ; Loop back for all 55 units
  RET                     ; Return
  POP BC                  ; Restore the try counter
  DJNZ $9E85              ; Try again (up to 255 times)
  RET                     ; Return with the unit counter still on the stack (a
                          ; bug)

; Message table B
;
; Used by the routine at 8829. 47 entries of four bytes: the address of the
; text, its length and an unused 0. Messages 31 to 33 are empty.
;
; Julian Gollop's own label for this table was MDATA2 (see his names).
  DEFW $8872              ; Message 0: "YOU / CANT / MOVE / THERE!"
  DEFB $14,$00
  DEFW $8886              ; Message 1: "NOT / ENOUGH / ACTION / POINTS  "
  DEFB $1A,$00
  DEFW $88A0              ; Message 2: "NO / COMBAT, / YOU / ARE / MOVING /
                          ; PAST / A / FRIENDLY / UN"
  DEFB $2E,$00
  DEFW $88CE              ; Message 3: "YOU / ARE / TOO / LARGE / TO / SQUEEZE
                          ; / PAST"
  DEFB $21,$00
  DEFW $88EF              ; Message 4: "S=SELECT / 0=END    /   TURN   / N=NEXT
                          ; /   UNIT   / I=INF..."
  DEFB $3E,$00
  DEFW $892D              ; Message 5: "         /          / MORALE:  /
                          ; / STAMINA: /      ..."
  DEFB $62,$00
  DEFW $898F              ; Message 6: "         /          / K=CANCEL / I=INFO
                          ; / F=FIRE   /   MOD..."
  DEFB $74,$00
  DEFW $8A03              ; Message 7: "PANICKED"
  DEFB $08,$00
  DEFW $8A0B              ; Message 8: "SCARED"
  DEFB $06,$00
  DEFW $8A11              ; Message 9: "AFRAID"
  DEFB $06,$00
  DEFW $8A17              ; Message 10: "NERVOUS"
  DEFB $07,$00
  DEFW $8A1E              ; Message 11: "OK"
  DEFB $02,$00
  DEFW $8A20              ; Message 12: "GREAT"
  DEFB $05,$00
  DEFW $8A25              ; Message 13: "FEEBLE"
  DEFB $06,$00
  DEFW $8A2B              ; Message 14: "WEAK"
  DEFB $04,$00
  DEFW $8A2F              ; Message 15: "TIRED"
  DEFB $05,$00
  DEFW $8A34              ; Message 16: "TIRING"
  DEFB $06,$00
  DEFW $8A3A              ; Message 17: "OK"
  DEFB $02,$00
  DEFW $8A3C              ; Message 18: "GREAT"
  DEFB $05,$00
  DEFW $8A41              ; Message 19: "OBJECT   / IN USE:  /          /
                          ; / Ammo:    /      "
  DEFB $36,$00
  DEFW $8A77              ; Message 20: "Which do / you want / to use?  /
                          ; Press1-4 / 0=None   / K=Ret"
  DEFB $36,$00
  DEFW $8AAD              ; Message 21: "(1)      /          /          / (2)
                          ; /          /      ..."
  DEFB $6B,$00
  DEFW $8B18              ; Message 22: "NO / ROOM / TO / DROP / OBJECT"
  DEFB $16,$00
  DEFW $8B2E              ; Message 23: "( ):    "
  DEFB $08,$00
  DEFW $8B36              ; Message 24: "Press1-  / K=Return"
  DEFB $11,$00
  DEFW $8B47              ; Message 25: "YOU / ALREADY / CARRY / FOUR / THINGS"
  DEFB $1D,$00
  DEFW $8B64              ; Message 26: "OBJECT / IS / TOO / HEAVY / TO /
                          ; CARRY"
  DEFB $1C,$00
  DEFW $8B80              ; Message 27: "WOUNDED!"
  DEFB $08,$00
  DEFW $8B88              ; Message 28: "BURDENED"
  DEFB $08,$00
  DEFW $8B90              ; Message 29: "THE  / RAIDERS"
  DEFB $0C,$00
  DEFW $8B9C              ; Message 30: "THE  / OPERA- / TIVES"
  DEFB $11,$00
  DEFW $0000              ; Message 31: empty
  DEFB $00,$00
  DEFW $0000              ; Message 32: empty
  DEFB $00,$00
  DEFW $0000              ; Message 33: empty
  DEFB $00,$00
  DEFW $9527              ; Message 34: "         /          / % Chance /
                          ; OnTarget /          / AMMO:..."
  DEFB $75,$00
  DEFW $959C              ; Message 35: "1=AIMED  /   SHOT   /  / 2=SNAP   /
                          ; SHOT   /  / U=OPPOR- /..."
  DEFB $52,$00
  DEFW $95EE              ; Message 36: "Cost=    /  /  / Cost=   "
  DEFB $13,$00
  DEFW $9601              ; Message 37: "***ON*** / *TARGET*"
  DEFB $11,$00
  DEFW $9612              ; Message 38: "**OFF*** / *TARGET*"
  DEFB $11,$00
  DEFW $9623              ; Message 39: "NO / AMMO / IN / WEAPON"
  DEFB $11,$00
  DEFW $9634              ; Message 40: "NO / AMMO / TO / LOAD"
  DEFB $0F,$00
  DEFW $9643              ; Message 41: "WEAPON / IS / LOADED"
  DEFB $10,$00
  DEFW $9F97              ; Message 42: "NO MORE / OPPOR- / TUNITY / FIRE /
                          ; AVAIL- / ABLE"
  DEFB $26,$00
  DEFW $9FBD              ; Message 43: "MORALE: /    (   ) / STAMINA: /    (
                          ; ) / CONSTI- / TUTION:..."
  DEFB $6A,$00
  DEFW $A027              ; Message 44: "Press    / Any Key"
  DEFB $10,$00
  DEFW $A038              ; Message 45: "YOU / DRINK / THE / COFFEE"
  DEFB $14,$00
  DEFW $A04C              ; Message 46: "DO / YOU / WANT / TO / DRINK / THE /
                          ; COFFEE? /  / (Press / Y"
  DEFB $35,$00

; Messages 42 to 46 (table B)
;
; Used by the routine at 8829. Opportunity fire, unit information and coffee
; messages.
  DEFM "NO MORE/OPPOR-/TUNITY/FIRE/AVAIL-/ABLE" ; Message 42
  DEFM "MORALE:/   (   )/STAMINA:/   (   )/CONSTI-/" ; Message 43
  DEFM "TUTION:/   (   )/ARMOUR://ACTION/POINTS:/"   ;
  DEFM "   (   )/WEAPON/SKILL:"                      ;
  DEFM "Press   /Any Key" ; Message 44
  DEFM " "
  DEFM "YOU/DRINK/THE/COFFEE" ; Message 45
  DEFM "DO/YOU/WANT/TO/DRINK/THE/COFFEE?//(Press/Y=Yes,/" ; Message 46
  DEFM "N=No)"                                            ;

; Opportunity fire and morale variables
;
; Used by the routines at 7AA2, A0AC and A19E.
  DEFB $00                ; Morale change when a unit dies
  DEFW $0000              ; Opportunity fire buffer pointer
  DEFB $00                ; Opportunity fire cells left in the buffer
  DEFB $00                ; Row of the cell under the fire-mode cursor
  DEFB $00                ; Column of the cell under the fire-mode cursor

; Find the cell under the fire-mode cursor
;
; Used by the routines at A0AC and A442.
;
; O:#R41093 Row and column of the cell
  LD A,($84DE)            ; A=pixel row of the cursor
  SRL A                   ; A=row/16
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  LD HL,$82B8             ; HL=top row of the window
  ADD A,(HL)              ; Add it
  LD ($A085),A            ; Store the row
  LD A,($84DF)            ; A=pixel column of the cursor
  SRL A                   ; A=column/16
  SRL A                   ;
  SRL A                   ;
  SRL A                   ;
  LD HL,$82B9             ; HL=left column of the window
  ADD A,(HL)              ; Add it
  LD ($A086),A            ; Store the column
  RET                     ; Return

; Set opportunity fire
;
; Used by the routine at 991C when U is pressed. The cells along a line from
; the firer to the cell under the cursor (the line stops there; tested, log
; ai17.txt) are added to the Raiders' opportunity fire buffer at B414, three
; bytes each (row, column, firer's code), and the unit's 'opportunity fire'
; flag (bit 7 of its flags) is set, which ends its control for the turn. When
; an Operative later moves into one of those cells, the firer takes a snap shot
; at it (A19E).
;
; The buffer has room for 166 cells a turn for the whole side. When it is full,
; 'NO MORE OPPORTUNITY FIRE AVAILABLE' is shown. The line also stops when it
; goes off the map.
;
; IX Address of the unit's record
  LD A,($A084)            ; A=cells left in the buffer
  OR A                    ; Is the buffer full?
  JP Z,$A154              ; Jump if so
  LD HL,$0000             ; Clear the line variables
  LD ($7D70),HL           ;
  LD ($7D72),HL           ;
  LD ($7D74),HL           ;
  LD ($7D76),HL           ;
  SET 7,(IX+$27)          ; Set the unit's opportunity fire flag
  CALL $A087              ; Find the cell under the cursor
  LD HL,($8102)           ; HL=window origin when fire mode was entered
  LD DE,($8106)           ; DE=firer's cursor position
  ADD HL,DE               ; HL=firer's cell
  LD ($8BDC),HL           ; Make it the target cell
  LD A,($8BDC)            ; A=firer's row
  LD ($7D72),A            ; Line starts at the firer's row
  LD ($7D7A),A            ; Also the current row
  LD A,($8BDD)            ; A=firer's column
  LD ($7D70),A            ; Line starts at the firer's column
  LD ($7D78),A            ; Also the current column
  LD A,($A085)            ; A=row of the cell under the cursor
  LD ($7D76),A            ; Line ends there
  LD A,($A086)            ; A=column of the cell under the cursor
  LD ($7D74),A            ; Line ends there
  CALL $7DA9              ; Set up the line
  LD HL,($7D8A)           ; HL=length along the long axis
  ADD HL,HL               ; Double it
  LD DE,($7D8C)           ; DE=length along the short axis
  ADD HL,DE               ; Add it
  LD ($7D8E),HL           ; That is the length of the line: it ends at the
                          ; cursor cell and does not go beyond it (tested, log
                          ; ai17.txt)
  CALL $7D92              ; Update the error term
  JR NC,$A124             ; Jump if this is a diagonal step
  LD A,($7D7A)            ; A=current row
  LD HL,$7D84             ; Add the straight row step
  ADD A,(HL)              ; A=A+row step for a straight step
  LD ($7D7A),A            ; Store it
  LD A,($7D78)            ; A=current column
  LD HL,$7D86             ; Add the straight column step
  ADD A,(HL)              ; A=A+column step for a straight step
  LD ($7D78),A            ; Store it
  LD HL,($7D90)           ; Add 2 to the distance
  INC HL                  ;
  INC HL                  ;
  LD ($7D90),HL           ;
  JR $A146                ; Jump forward
  LD HL,($7D90)           ; Add 3 to the distance
  INC HL                  ;
  INC HL                  ;
  INC HL                  ;
  LD ($7D90),HL           ;
  LD A,($7D7A)            ; A=current row
  LD HL,$7D80             ; Add the diagonal row step
  ADD A,(HL)              ; A=A+row step for a diagonal step
  LD ($7D7A),A            ; Store it
  CALL $A17B              ; Add the cell (with the new row and the old column)
                          ; to the buffer
  JR Z,$A154              ; Jump if the buffer is now full
  LD A,($7D78)            ; A=current column
  LD HL,$7D82             ; Add the diagonal column step
  ADD A,(HL)              ; A=A+column step for a diagonal step
  LD ($7D78),A            ; Store it
  CALL $A17B              ; Add the cell to the buffer
  JR Z,$A154              ; Jump if the buffer is now full
  CALL $7EF2              ; Is the line still within its length?
  JR C,$A101              ; Jump back if so
  CALL $79B3              ; Wait until no key is pressed
  RET                     ; Return
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$2A                ; Message 42 ("NO MORE OPPORTUNITY FIRE AVAILABLE")
  CALL $8829              ; Print it
  LD B,$FF                ; B=255
  CALL $8587              ; Pause
  CALL $8587              ;
  CALL $8587              ;
  CALL $8587              ;
  DJNZ $A169              ; Loop back
  CALL $813F              ; Show the fire panel
  RET                     ; Return

; Add a cell to the opportunity fire buffer
;
; Used by the routine at A0AC.
;
; O:F Zero flag set if the buffer is now full
  LD HL,($A082)           ; HL=buffer pointer
  LD A,($7D7A)            ; A=current row
  LD (HL),A               ; Store it
  INC HL                  ; Move to the next byte
  LD A,($7D78)            ; A=current column
  LD (HL),A               ; Store it
  INC HL                  ; Move to the next byte
  LD A,($8BDE)            ; A=firer's code
  LD (HL),A               ; Store it
  INC HL                  ; Move to the next entry
  LD ($A082),HL           ; Store the buffer pointer
  LD HL,$A084             ; One cell fewer left
  DEC (HL)                ;
  RET                     ; Return

; Saved state for opportunity fire
;
; Used by the routines at A19E and A215.
  DEFB $00                ; Code of the moving unit
  DEFW $0000              ; Address of the moving unit's record
  DEFW $0000              ; Moving unit's position
  DEFW $0000              ; Window origin
  DEFW $0000              ; Cursor position

; Check for opportunity fire at a moving unit
;
; Used by the routine at 6692 each time an Operative moves. Every entry in the
; opportunity fire buffers of the other sides is compared with the unit's new
; cell, and each firer whose line covers the cell gets a chance to shoot
; (A215).
;
; In practice only the Raiders have a buffer (B414). The buffer for side n is
; at 45600+500*(n+1), so the routine would look for an Operatives' buffer at
; B608, where the unit records are; it never does, because only the Operatives'
; moves are checked.
  CALL $8C51              ; Set the target cell from the cursor (the unit's new
                          ; cell)
  LD A,($8BDE)            ; A=moving unit's code
  LD ($A195),A            ; Save it
  LD HL,($93AA)           ; HL=address of its record
  LD ($A196),HL           ; Save it
  LD HL,($8BDC)           ; HL=its position
  LD ($A198),HL           ; Save it
  LD HL,($82B8)           ; HL=window origin
  LD ($A19A),HL           ; Save it
  LD HL,($84DE)           ; HL=cursor position
  LD ($A19C),HL           ; Save it
  LD A,($8C64)            ; A=number of sides
  LD B,A                  ; B=number of sides
  LD A,$00                ; A=0
  LD ($A30D),A            ; Start with side 0
  PUSH BC                 ; Save the counter
  LD A,($A30D)            ; A=side to check
  LD HL,$8C5D             ; HL=side whose turn it is
  CP (HL)                 ; Is it the moving unit's own side?
  JR Z,$A20A              ; Jump if so
  LD B,A                  ; B=side
  INC B                   ; B=side+1
  LD DE,$01F4             ; DE=500
  LD HL,$B220             ; HL=45600
  ADD HL,DE               ; HL=45600+500*(side+1)
  DJNZ $A1DA              ; Loop back
  LD ($A30E),HL           ; Store the buffer pointer
  LD B,$A6                ; B=166 (entries)
  PUSH BC                 ; Save the counter
  LD HL,($A30E)           ; HL=buffer pointer
  LD A,(HL)               ; A=row of the entry
  CP $FF                  ; Is it the end of the entries in use?
  JR Z,$A212              ; Jump if so
  LD C,(HL)               ; C=row
  LD A,($8BDC)            ; A=row of the moving unit
  CP C                    ; Do they match?
  JR NZ,$A1FD             ; Jump if not
  INC HL                  ; Move to the column
  LD C,(HL)               ; C=column
  LD A,($8BDD)            ; A=column of the moving unit
  CP C                    ; Do they match?
  JR NZ,$A1FD             ; Jump if not
  CALL $A215              ; Let the firer shoot
  LD HL,($A30E)           ; HL=buffer pointer
  LD DE,$0003             ; Move to the next entry
  ADD HL,DE               ; Point at the next entry
  LD ($A30E),HL           ; Store the buffer pointer
  POP BC                  ; Restore the counter
  DJNZ $A1E2              ; Loop back for all 166 entries
  LD HL,$A30D             ; Move to the next side
  INC (HL)                ; Increment side being checked
  POP BC                  ; Restore the counter
  DJNZ $A1C8              ; Loop back for each side
  RET                     ; Return
  POP BC                  ; Discard the counter
  JR $A20A                ; Jump back to the next side

; Take an opportunity shot
;
; Used by the routine at A19E. The firer named in the buffer entry shoots a
; snap shot at the moving unit if it is alive, its weapon has ammunition, and
; it has enough action points for a snap shot. If it fires, it pays the snap
; shot cost as usual (99B4) and keeps the rest, so it fires again each time the
; moving unit steps into another cell of its line while it can afford a shot.
; If it is dead, has no ammunition or cannot afford the shot, it loses all its
; remaining action points (tested, log oppfire_ap.txt: with 30 action points
; and a snap cost of 9 Leon Trotsky fired three times as a droid walked three
; cells of his line and kept 3; with 19 he fired twice and the third cell took
; his last action point away).
;
; The view moves to the firer, the shot is fired as if the player had aimed a
; snap shot at the moving unit (99B4), and then everything is put back as it
; was for the computer's move.
  LD HL,($A30E)           ; HL=buffer pointer
  INC HL                  ; Move to the firer's code
  INC HL                  ;
  LD A,(HL)               ; A=firer's code
  LD ($8BDE),A            ; Make it the current unit
  CALL $87DE              ; Point IX at its record
  LD ($93AA),IX           ; Store the address of its record
  LD A,(IX+$09)           ; A=firer's constitution
  OR A                    ; Is the firer dead?
  JR Z,$A252              ; Jump if so
  LD A,(IX+$01)           ; A=ammunition in its weapon
  OR A                    ; Is there any?
  JR Z,$A252              ; Jump if not
  LD A,(IX+$13)           ; A=firer's object in use
  CALL $87FB              ; Point IX at its record
  LD ($8108),IX           ; Store the address of the weapon's record
  LD IX,($93AA)           ; IX=address of the firer's record
  LD IY,($8108)           ; IY=address of the weapon's record
  LD A,(IX+$06)           ; A=firer's maximum action points
  LD B,(IY+$07)           ; B=weapon's snap shot rate
  CALL $7A8A              ; C=snap shot cost
  LD A,(IX+$07)           ; A=firer's action points
  SUB C                   ; Take away the cost
  JR NC,$A268             ; Jump if the firer can afford it
  LD A,$00                ; A=0
  LD (IX+$07),A           ; Take away all the firer's action points
  LD A,($A195)            ; A=moving unit's code
  LD ($8BDE),A            ; Make it the current unit again
  LD HL,($A196)           ; HL=address of its record
  LD ($93AA),HL           ; Make it current again
  LD IX,($93AA)           ; IX=same
  RET                     ; Return
  LD HL,$C350             ; Point at the map
  LD BC,$0FA0             ; BC=4000 (cells)
  LD D,(HL)               ; D=map code
  LD A,($8BDE)            ; A=firer's code
  CP D                    ; Is the firer here?
  JR Z,$A27F              ; Jump if so
  INC HL                  ; Move to the next cell
  DEC BC                  ; Count down
  LD A,B                  ; Jump back until the whole map has been searched
  OR A                    ;
  JR NZ,$A26E             ;
  LD A,C
  OR A
  JR NZ,$A26E
  LD DE,$C350             ; DE=50000
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; HL=offset into the map
  LD DE,$0050             ; DE=80
  LD C,$00                ; C=0 (rows)
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Take away a row
  JR C,$A292              ; Jump if the result went below 0
  INC C                   ; Count the row
  JR $A28A                ; Jump back
  ADD HL,DE               ; HL=column
  LD A,C                  ; A=row
  LD ($82B8),A            ; Put it in the window origin
  LD A,L                  ; A=column
  LD ($82B9),A            ; Put it in the window origin
  LD HL,$0000             ; Cursor at the top left of the window
  LD ($84DE),HL           ; Set the cursor position
  CALL $8D19              ; Centre the window on the firer
  CALL $98BC              ; Enter fire mode
  LD HL,($A19A)           ; HL=saved window origin (showing the moving unit)
  LD ($82B8),HL           ; Restore it
  LD A,($A19C)            ; A=saved cursor row
  SLA A                   ; A=16*row+8 (the middle of the moving unit's tile)
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  ADD A,$08               ;
  LD ($84DE),A            ; Make it the cursor row
  LD A,($A19D)            ; A=saved cursor column
  SLA A                   ; A=16*column+8
  SLA A                   ;
  SLA A                   ;
  SLA A                   ;
  ADD A,$08               ;
  LD ($84DF),A            ; Make it the cursor column
  CALL $813F              ; Show the fire panel
  CALL $99B4              ; Fire a snap shot
  LD A,($A195)            ; A=moving unit's code
  LD ($8BDE),A            ; Make it the current unit again
  LD HL,($A196)           ; HL=address of its record
  LD ($93AA),HL           ; Make it current again
  LD HL,($A198)           ; HL=its position
  LD ($8BDC),HL           ; Restore it
  LD HL,($A19A)           ; HL=saved window origin
  LD ($82B8),HL           ; Restore it
  LD HL,($A19C)           ; HL=saved cursor position
  LD ($84DE),HL           ; Restore it
  LD A,$00                ; A=0
  LD ($80FF),A            ; Leave fire mode
  LD A,$0A                ; Restore the normal cursor limits
  LD ($863E),A            ;
  LD A,$00                ;
  LD ($863F),A            ;
  LD HL,$D2F0             ; Use the normal tile graphic table
  LD ($779A),HL           ; Set the tile graphic table
  CALL $843C              ; Draw the map window
  CALL $8E26              ; Show the moving unit's panel
  RET                     ; Return

; Opportunity fire check variables
;
; Used by the routine at A19E.
  DEFB $00                ; Side being checked
  DEFW $0000              ; Buffer pointer

; Use a special object or move
;
; Used by the routines at 9653 (when a direction key is pressed) and A410
; (which jumps back to the ending at A3FF). Some objects do something when the
; unit holding them moves into a cell:
;
; +--------------------+---------------------------------------------------------------------------------------------------------------------------------------------------------------+
; | Object in use      | Effect                                                                                                                                                        |
; +--------------------+---------------------------------------------------------------------------------------------------------------------------------------------------------------+
; | MEDI-PROBE (164)   | Moving into a unit that is not a droid heals it (A410)                                                                                                        |
; | DROID PROBE (163)  | Moving into a droid repairs it (A410)                                                                                                                         |
; | DROID KEY (165)    | Moving into a droid switches it off, or on again if it is off, for a fifth of the unit's maximum action points                                                |
; | LAWN MOWER (166)   | Mows the flower or grass the unit is standing on (map codes 121 to 124), which becomes floor, and then the move goes ahead as usual. The mowing costs nothing |
; | COFFEE TOKEN (161) | Moving into a coffee machine (map code 77) turns the token into a cup of COFFEE, for a third of the unit's maximum action points                              |
; +--------------------+---------------------------------------------------------------------------------------------------------------------------------------------------------------+
;
; In every other case the move goes ahead as usual (96B7). A droid here means a
; unit with bit 0 of its flags set. See the objects page.
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$13)           ; A=unit's object in use
  CP $A4                  ; Is it the MEDI-PROBE?
  JR NZ,$A334             ; Jump if not
  LD HL,($82C0)           ; HL=map address of the target cell
  LD A,(HL)               ; A=map code there
  CP $C8                  ; Is it a unit?
  JP C,$A409              ; Jump if not (an ordinary move)
  LD ($7A9C),A            ; Store the patient's code
  CALL $87DE              ; Point IX at its record
  BIT 0,(IX+$27)          ; Is it a droid?
  JP NZ,$A409             ; Jump if so (an ordinary move, which means an attack
                          ; if it is an enemy)
  JP $A410                ; Heal it
  CP $A3                  ; Is it the DROID PROBE?
  JR NZ,$A351             ; Jump if not
  LD HL,($82C0)           ; HL=map address of the target cell
  LD A,(HL)               ; A=map code there
  CP $C8                  ; Is it a unit?
  JP C,$A409              ; Jump if not
  LD ($7A9C),A            ; Store the droid's code
  CALL $87DE              ; Point IX at its record
  BIT 0,(IX+$27)          ; Is it a droid?
  JP Z,$A409              ; Jump if not
  JP $A410                ; Repair it
  CP $A5                  ; Is it the DROID KEY?
  JR NZ,$A3A1             ; Jump if not
  LD HL,($82C0)           ; HL=map address of the target cell
  LD A,(HL)               ; A=map code there
  CP $C8                  ; Is it a unit?
  JP C,$A409              ; Jump if not
  CALL $87DE              ; Point IX at its record
  LD ($7A9D),IX           ; Store the address of its record
  BIT 0,(IX+$27)          ; Is it a droid?
  JP Z,$A409              ; Jump if not
  LD IX,($93AA)           ; IX=address of the unit's record
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD B,$05                ; B=5
  CALL $8F04              ; C=a fifth of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JP Z,$A3FF              ; Jump if not
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  LD IX,($7A9D)           ; IX=address of the droid's record
  BIT 4,(IX+$27)          ; Is the droid switched off (bit 4 of its flags)?
  JR NZ,$A395             ; Jump if so
  SET 4,(IX+$27)          ; Switch it off
  JR $A3FF                ; Jump forward
  RES 4,(IX+$27)          ; Switch it on again
  LD HL,$A68D             ; Make the 'droid switched on' sound (A68D)
  CALL $A70F              ; Play a sound effect
  JR $A3FF                ; Jump forward
  CP $A6                  ; Is it the LAWN MOWER?
  JR NZ,$A3BF             ; Jump if not
  LD A,(IX+$14)           ; A=map code under the unit
  CP $79                  ; Is it below 121?
  JP C,$A409              ; Jump if so (an ordinary move)
  CP $7D                  ; Is it 125 or more?
  JP NC,$A409             ; Jump if so (an ordinary move)
  LD A,$00                ; A=0
  LD (IX+$14),A           ; Mow it: the unit now stands on floor
  LD HL,$A697             ; Make the mowing sound (A697)
  CALL $A70F              ; Play a sound effect
  JR $A409                ; Jump forward to an ordinary move
  CP $A1                  ; Is it the COFFEE TOKEN?
  JR NZ,$A409             ; Jump if not
  LD HL,($82C0)           ; HL=map address of the target cell
  LD A,(HL)               ; A=map code there
  CP $4D                  ; Is it a coffee machine (77)?
  JR NZ,$A409             ; Jump if not
  LD A,(IX+$06)           ; A=unit's maximum action points
  LD B,$03                ; B=3
  CALL $8F04              ; C=a third of them
  LD B,C                  ; B=cost
  CALL $9202              ; Can the unit afford it?
  JR Z,$A3FF              ; Jump if not
  LD A,($9201)            ; A=action points left
  LD (IX+$07),A           ; Set the unit's action points
  LD A,$AD                ; A=173 (COFFEE)
  LD (IX+$13),A           ; It becomes the object in use
  LD HL,($93AA)           ; HL=address of the unit's record
  LD DE,$0013             ; Point HL at byte 19
  ADD HL,DE               ;
  LD DE,$0002             ; DE=2
  ADD HL,DE               ; Move to the next slot
  LD A,(HL)               ; A=object in the slot
  CP $A1                  ; Is it the COFFEE TOKEN?
  JR NZ,$A3EE             ; Jump back if not
  LD (HL),$AD             ; Turn it into COFFEE
  CALL $904B              ; Change the unit's tile
  LD HL,$A6AF             ; Make the coffee machine sound (A6AF)
  CALL $A70F              ; Play a sound effect
; This entry point is used by the routine at A410.
  CALL $79B3              ; Wait until no key is pressed
  LD IX,($93AA)           ; IX=address of the unit's record
  JP $9735                ; Finish (show the panel, put the cursor back)
  LD IX,($93AA)           ; IX=address of the unit's record
  JP $96B7                ; Open a door or move as usual

; Heal or repair a unit with a probe
;
; Used by the routine at A310. Using a MEDI-PROBE or DROID PROBE takes all the
; unit's action points, so it can only be done when the unit has its full
; maximum. The patient gains a random amount of constitution from 0 to 8, up to
; its maximum.
  LD IX,($93AA)           ; IX=address of the unit's record
  LD B,(IX+$06)           ; B=unit's maximum action points (the cost)
  CALL $9202              ; Can the unit afford it?
  JR Z,$A3FF              ; Jump if not
  LD A,$00                ; A=0
  LD (IX+$07),A           ; The unit has no action points left
  LD A,($7A9C)            ; A=patient's code
  CALL $87DE              ; Point IX at its record
  LD A,$09                ; A=9
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number from 0 to 8
  LD ($9D7F),A            ; Store it as the amount to add
  LD A,$08                ; Offset 8: constitution
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add it to the patient's constitution
  LD HL,$A67D             ; Make the healing sound (A67D)
  CALL $A70F              ; Play a sound effect
  JR $A3FF                ; Jump back to finish

; Show the details of the unit under the fire-mode cursor
;
; Used by the routine at 991C when I is pressed.
  CALL $A087              ; Find the cell under the fire-mode cursor
  LD HL,($A085)           ; HL=that cell
  LD ($8BDC),HL           ; Make it the target cell
  CALL $A466              ; Show the details of the unit there
  CALL $813F              ; Show the fire panel again
  RET                     ; Return

; Show the details of the unit under the cursor
;
; Used by the routine at 77B6 when I is pressed.
  CALL $8C51              ; Set the target cell from the cursor
  CALL $A466              ; Show the details of the unit there
  CALL $7885              ; Show the cursor cell information again
  RET                     ; Return

; Show the selected unit's details
;
; Used by the routine at 9653 when I is pressed.
  CALL $8C51              ; Set the target cell from the cursor (the unit's
                          ; cell)
  CALL $A466              ; Show the details of the unit there
  CALL $8E26              ; Show the unit's panel again
  RET                     ; Return

; Show the details of a unit
;
; Used by the routines at A442, A452 and A45C. If the target cell holds a unit,
; its name and side are shown with its morale, stamina and constitution (each
; as current and maximum), armour, action points (current and maximum) and
; weapon skill. The panel stays until every key has been released and then a
; key is pressed and released. This works for enemy units too.
  CALL $843C              ; Draw the map window
  LD DE,($8BDC)           ; DE=target cell
  CALL $8424              ; HL=its map address
  LD ($82C0),HL           ; Store it
  LD A,(HL)               ; A=map code there
  CP $C8                  ; Is it a unit?
  JR NC,$A479             ; Jump if so
  RET                     ; Return
  CALL $87DE              ; Point IX at the unit's record
  CALL $874C              ; Clear the side panel
  LD A,$44                ; Attribute: bright green ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1806             ; Print position: row 6, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$2B                ; Message 43 (the labels)
  CALL $8829              ; Print it
  LD A,$43                ; Attribute: bright magenta ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1816             ; Print position: row 22, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$2C                ; Message 44 ("Press Any Key")
  CALL $8829              ; Print it
  LD A,$45                ; Attribute: bright cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,($82C0)           ; HL=map address of the unit
  LD A,(HL)               ; A=unit code
  LD HL,$1800             ; Print position: row 0, column 24
  CALL $87CF              ; Print the unit's name
  LD A,$06                ; Attribute: yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1802             ; Print position: row 2, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,(IX+$12)           ; A=unit's side
  ADD A,$1D               ; Message 29 or 30 ("THE RAIDERS" or "THE
                          ; OPERATIVES")
  CALL $8829              ; Print it
  LD A,$46                ; Attribute: bright yellow ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1807             ; Print position: row 7, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$0C)           ; A=morale
  CALL $8DBA              ; Print it
  LD HL,$1C07             ; Print position: row 7, column 28
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$0B)           ; A=maximum morale
  CALL $8DBA              ; Print it
  LD HL,$1809             ; Print position: row 9, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$21)           ; A=stamina
  CALL $8DBA              ; Print it
  LD HL,$1C09             ; Print position: row 9, column 28
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$20)           ; A=maximum stamina
  CALL $8DBA              ; Print it
  LD HL,$180C             ; Print position: row 12, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$09)           ; A=constitution
  CALL $8DBA              ; Print it
  LD HL,$1C0C             ; Print position: row 12, column 28
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$08)           ; A=maximum constitution
  CALL $8DBA              ; Print it
  LD HL,$180E             ; Print position: row 14, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$0D)           ; A=armour
  CALL $8DBA              ; Print it
  LD HL,$1811             ; Print position: row 17, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$07)           ; A=action points
  CALL $8DBA              ; Print them
  LD HL,$1C11             ; Print position: row 17, column 28
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$06)           ; A=maximum action points
  CALL $8DBA              ; Print them
  LD HL,$1814             ; Print position: row 20, column 24
  LD ($82BC),HL           ; Set the print position
  LD A,(IX+$10)           ; A=weapon skill
  CALL $8DBA              ; Print it
  CALL $79B3              ; Wait until no key is pressed
  CALL $79CB              ; Wait for a key press
  CALL $79B3              ; Wait until it is released
  LD A,$00                ; A=0
  LD ($8089),A            ; Clear the flash phase
  LD IX,($93AA)           ; IX=address of the current unit's record
  RET                     ; Return

; Offer the selected unit a drink of coffee
;
; Used by the routine at 77E6. A unit holding COFFEE that still has all its
; action points is asked 'DO YOU WANT TO DRINK THE COFFEE?'. Pressing Y drinks
; it: morale goes up by a random amount from 0 to 19 and stamina by a random
; amount from 0 to 9 (each up to its maximum), the coffee is gone, and the unit
; has no action points left. N leaves the coffee for later.
  CALL $843C              ; Draw the map window
  LD A,(IX+$07)           ; A=unit's action points
  CP (IX+$06)             ; Has it all its action points?
  RET NZ                  ; Return if not
  LD A,(IX+$13)           ; A=unit's object in use
  CP $AD                  ; Is it COFFEE (173)?
  RET NZ                  ; Return if not
  CALL $874C              ; Clear the side panel
  LD A,$45                ; Attribute: bright cyan ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$2E                ; Message 46 ("DO YOU WANT TO DRINK THE COFFEE?
                          ; (Press Y=Yes, N=No)")
  CALL $8829              ; Print it
  CALL $028E              ; Scan the keyboard (ROM KEY-SCAN)
  LD A,E                  ; A=key number
  CP $08                  ; Is it N (key 8)?
  JR Z,$A5DF              ; Jump if so
  CP $02                  ; Is it Y (key 2)?
  JR NZ,$A574             ; Jump back if not
  CALL $874C              ; Clear the side panel
  LD A,$47                ; Attribute: bright white ink on black
  LD ($82BF),A            ; Set the print attribute
  LD HL,$1800             ; Print position: row 0, column 24
  LD ($8822),HL           ; Set the message print position
  LD A,$2D                ; Message 45 ("YOU DRINK THE COFFEE")
  CALL $8829              ; Print it
  LD A,$14                ; A=20
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number from 0 to 19
  LD ($9D7F),A            ; Store it as the amount to add
  LD A,$0B                ; Offset 11: morale
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add it to the unit's morale
  LD A,$0A                ; A=10
  LD ($7A47),A            ; Set the random number range
  CALL $7A48              ; A=random number from 0 to 9
  LD ($9D7F),A            ; Store it as the amount to add
  LD A,$20                ; Offset 32: stamina
  LD ($9D80),A            ; Set offset of the field to adjust
  CALL $9D81              ; Add it to the unit's stamina
  LD A,$00                ; A=0
  LD (IX+$13),$00         ; No object in use
  LD HL,($93AA)           ; HL=address of the unit's record
  LD DE,$0013             ; Point HL at byte 19
  ADD HL,DE               ;
  LD DE,$0002             ; DE=2
  ADD HL,DE               ; Move to the next slot
  LD A,(HL)               ; A=object in the slot
  CP $AD                  ; Is it the COFFEE?
  JR NZ,$A5C9             ; Jump back if not
  LD (HL),$00             ; Empty the slot
  LD A,$00                ; A=0
  LD (IX+$07),A           ; The unit has no action points left
  LD HL,$A6A3             ; Make the drinking sound (A6A3)
  CALL $A70F              ; Play a sound effect
  CALL $904B              ; Change the unit's tile
  CALL $8E26              ; Show the unit's panel
  RET                     ; Return

; Leftover code
;
; Nothing uses these 16 bytes, which are code: a CALL to 8C51 followed by a JP
; into the middle of the unit selection routine (7822), and the stump of a
; routine that would have followed a line across the map: it fetches the target
; cell, stores HL at its own address, calls the next instruction and returns.
; The 2 Players tape keeps a longer version of it; see the page of Julian
; Gollop's own names. See the trivia page.
  DEFB $CD,$51,$8C,$C3,$22,$78,$2A,$DC
  DEFB $8B,$22,$EC,$A5,$CD,$F2,$A5,$C9

; Sound effects
;
; Used by the routine at A70F. Each sound effect is: the number of steps, the
; number of sweeps in each step, a delay scale, the number of half-cycles n,
; and then n pairs of (delay, change). In each sweep the speaker is toggled n
; times, after delay x scale loops each time; after each step every delay has
; its change added to it. The routine always copies 20 bytes, so a definition
; can run on into the next one.
  DEFB $14,$01,$02,$02,$01,$08,$01,$08 ; Footstep (794D)
  DEFB $09,$01,$01,$05,$01,$02,$00,$20 ; Shot hits (9D25) and the end-of-game
  DEFB $32,$0F,$50,$56,$1E,$32         ; tune
  DEFB $06,$01,$02,$05,$01,$0C,$00,$22 ; Explosion (7C3E)
  DEFB $01,$0C,$00,$DE,$01,$0C         ;
  DEFB $FF,$01,$01,$07,$00,$03,$1E,$03 ; Unused sound effect
  DEFB $3C,$03,$5A,$03,$78,$03,$96,$03 ;
  DEFB $B4,$03                         ;
  DEFB $0C,$01,$01,$05,$01,$04,$00,$14 ; Terrain hit (8268)
  DEFB $01,$04,$00,$32,$01,$04         ;
  DEFB $28,$01,$01,$04,$00,$08,$00,$24 ; Key accepted (607C, 77B6)
  DEFB $00,$F8,$00,$DC                 ;
  DEFB $3F,$01,$01,$03,$01,$04,$00,$01 ; Object dropped (9136)
  DEFB $00,$FF                         ;
  DEFB $3F,$01,$01,$03,$FF,$FD,$00,$03 ; Object picked up (944D)
  DEFB $00,$FD                         ;
  DEFB $46,$01,$01,$08,$01,$03,$00,$14 ; Unit dies (7AA2)
  DEFB $01,$03,$00,$28,$01,$03,$00,$50 ;
  DEFB $01,$03,$00,$A0                 ;
  DEFB $7E,$01,$01,$05,$00,$04,$00,$14 ; No ammunition to load (9DB2): its
  DEFB $00,$FC,$00,$EC                 ; fifth pair is the first two bytes of
                                       ; the next sound
  DEFB $7F,$01,$05,$01,$01,$08 ; Object changed (8F1B)
  DEFB $FF,$01,$01,$06,$00,$04,$00,$08 ; Probe used (A410)
  DEFB $00,$10,$00,$FC,$00,$F8,$00,$F0 ;
  DEFB $FF,$01,$02,$03,$01,$06,$1E,$01 ; Droid switched on (A310)
  DEFB $F0,$FF                         ;
  DEFB $1E,$01,$05,$04,$FF,$FD,$01,$03 ; Lawn mower (A310)
  DEFB $00,$06,$00,$FA                 ;
  DEFB $FF,$01,$03,$04,$80,$FF,$00,$FE ; Coffee drunk (A551)
  DEFB $00,$1E,$00,$32                 ;
  DEFB $FF,$01,$01,$06,$00,$0A,$00,$F6 ; Coffee machine (A310)
  DEFB $00,$0B,$00,$F5,$01,$FF,$00,$FF ;
  DEFB $50,$01,$02,$05,$00,$01,$00,$FF ; End-of-game tune only (75A4)
  DEFB $00,$03,$00,$FD,$00,$F3         ;
  DEFB $7F,$01,$02,$06,$00,$01,$00,$FF ; New turn (617C)
  DEFB $00,$03,$00,$FC,$00,$0C,$00,$F5 ;
  DEFB $FF,$01,$02,$04,$00,$03,$00,$FD ; Weapon loaded (9DB2)
  DEFB $00,$07,$00,$F8                 ;
  DEFB $78,$01,$01,$02,$00,$FB,$00,$FB ; Unit selected (77E6)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Sound workspace (a copy of the effect
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; being played)
  DEFB $00,$00,$00,$00                 ;
  DEFB $00                ; Speaker state (bit 4)

; Copy a sound effect to the workspace
;
; Used by the routines at 8268, 9D25 and A70F.
;
; HL Address of the sound effect
  LD DE,$A6F1             ; DE=sound workspace
  LD BC,$0014             ; BC=20 (bytes)
  LDIR                    ; Copy the definition
  RET                     ; Return

; Play a sound effect
;
; Used by many routines. The entry point at A712 plays the sound already in the
; workspace again.
;
; HL Address of the sound effect
  CALL $A706              ; Copy the sound effect to the workspace
; This entry point is used by the routines at 7C3E, 8268 and 9D25.
  LD A,($A6F1)            ; A=number of steps
  LD B,A                  ; B=steps
  PUSH BC                 ; Save the step counter
  LD A,($A6F2)            ; A=number of sweeps
  LD B,A                  ; B=sweeps
  PUSH BC                 ; Save the sweep counter
  LD A,($A6F4)            ; A=number of half-cycles
  LD B,A                  ; B=half-cycles
  LD HL,$A6F5             ; Point at the first (delay, change) pair
  LD DE,$0002             ; DE=2
  PUSH BC                 ; Save the half-cycle counter
  LD B,(HL)               ; B=delay
  LD A,($A6F3)            ; A=delay scale
  LD C,A                  ; C=scale
  DEC C                   ; Count down
  JR NZ,$A72C             ; Loop back
  DJNZ $A72B              ; Loop back delay times
  LD A,($A705)            ; A=speaker state
  XOR $10                 ; Toggle the speaker bit
  LD ($A705),A            ; Store it
  OUT ($FE),A             ; Send it to the speaker
  POP BC                  ; Restore the half-cycle counter
  ADD HL,DE               ; Move to the next pair
  DJNZ $A726              ; Loop back for all the half-cycles
  POP BC                  ; Restore the sweep counter
  DJNZ $A71B              ; Loop back for all the sweeps
  LD HL,$A6F5             ; Point at the first pair
  LD A,($A6F4)            ; A=number of half-cycles
  LD B,A                  ; B=half-cycles
  LD DE,$0002             ; DE=2
  LD A,(HL)               ; A=delay
  INC HL                  ; Move to the change
  ADD A,(HL)              ; Add it
  DEC HL                  ; Back to the delay
  LD (HL),A               ; Store the new delay
  ADD HL,DE               ; Move to the next pair
  DJNZ $A74C              ; Loop back for all the pairs
  POP BC                  ; Restore the step counter
  DJNZ $A716              ; Loop back for all the steps
  RET                     ; Return

; Shot sound variables
;
; Used by the routines at 7E55 and A75B.
  DEFB $00                ; Pitch (the delay grows by 1 each tick, from 1 to
                          ; 131)
  DEFW $0000              ; Timer

; Make a tick of the shot sound
;
; Used by the routines at 7E55 and 7EFD. Each tick plays cycles of the shot's
; whine, each one slightly lower than the last, until their delays add up to
; 130. The pitch carries on from one tick to the next, so the whine falls as
; the shot travels; once the delay reaches 131 it stays there, and each tick
; then ends with a short pause.
  LD HL,$0000             ; HL=0
  LD ($A759),HL           ; Reset the timer
  LD A,$10                ; A=16 (speaker bit on)
  OUT ($FE),A             ; Send it to the speaker
  LD A,($A758)            ; A=pitch
  LD B,A                  ; B=delay
  NOP                     ; Wait
  DJNZ $A769              ; Loop back
  LD A,($A758)            ; A=pitch
  LD D,$00                ; DE=pitch
  LD E,A                  ;
  LD HL,($A759)           ; HL=timer
  ADD HL,DE               ; Add the pitch
  LD ($A759),HL           ; Store the timer
  LD DE,$0082             ; DE=130
  OR A                    ; Clear the carry flag
  SBC HL,DE               ; Has the timer reached 130?
  JR NC,$A79C             ; Jump if so
  LD A,$00                ; A=0 (speaker bit off)
  OUT ($FE),A             ; Send it to the speaker
  LD A,($A758)            ; A=pitch
  LD B,A                  ; B=delay
  NOP                     ; Wait
  DJNZ $A789              ; Loop back
  LD HL,$A758             ; HL=pitch
  INC (HL)                ; Lower the pitch
  LD A,(HL)               ; A=new pitch
  CP $84                  ; Has it reached 132?
  JR NZ,$A761             ; Jump back if not
  LD A,$83                ; A=131
  LD ($A758),A            ; Keep it at 131
  JR $A761                ; Jump back
  LD A,($A758)            ; A=pitch
  CP $83                  ; Is it 131?
  RET NZ                  ; Return if not
  LD B,$FF                ; B=255
  NOP                     ; Pause
  NOP                     ;
  NOP                     ;
  NOP                     ;
  DJNZ $A7A4              ; Loop back
  RET                     ; Return

; Message table A
;
; Used by the routine at 8824. 112 entries of four bytes: the address of the
; text, its length and an unused 0.
  DEFW $A96B              ; Message 0: three blank lines
  DEFB $1A,$00
  DEFW $A985              ; Message 1: "WALL"
  DEFB $04,$00
  DEFW $A989              ; Message 2: "DROID / BAY"
  DEFB $09,$00
  DEFW $A992              ; Message 3: "DROID / MEND"
  DEFB $0A,$00
  DEFW $A99C              ; Message 4: "PILLAR"
  DEFB $06,$00
  DEFW $A9A2              ; Message 5: "DEFENCE / LASER"
  DEFB $0D,$00
  DEFW $A9AF              ; Message 6: "SUIT / RACK"
  DEFB $09,$00
  DEFW $A9B8              ; Message 7: "GAS / CANNIS- / TERS"
  DEFB $10,$00
  DEFW $A9C8              ; Message 8: "FUEL / DRUMS"
  DEFB $0A,$00
  DEFW $A9D2              ; Message 9: "MOON / ROVER"
  DEFB $0A,$00
  DEFW $A9DC              ; Message 10: "LOO"
  DEFB $03,$00
  DEFW $A9DF              ; Message 11: "SPARE / ENGINE"
  DEFB $0C,$00
  DEFW $A9EB              ; Message 12: "SPARE / TYRES"
  DEFB $0B,$00
  DEFW $A9F6              ; Message 13: "WALL / CONTROLS"
  DEFB $0D,$00
  DEFW $AA03              ; Message 14: "SMALL / CRATER"
  DEFB $0C,$00
  DEFW $AA0F              ; Message 15: "LARGE / CRATER"
  DEFB $0C,$00
  DEFW $AA1B              ; Message 16: "AIRLOCK / DOOR"
  DEFB $0C,$00
  DEFW $AA27              ; Message 17: "SLIDING / DOOR"
  DEFB $0C,$00
  DEFW $AA33              ; Message 18: "SECURITY / DOOR"
  DEFB $0D,$00
  DEFW $AA40              ; Message 19: "DESK"
  DEFB $04,$00
  DEFW $AA44              ; Message 20: "CHAIR"
  DEFB $05,$00
  DEFW $AA49              ; Message 21: "WORK / BENCH"
  DEFB $0A,$00
  DEFW $AA53              ; Message 22: "ANALYSER"
  DEFB $08,$00
  DEFW $AA5B              ; Message 23: "CHAIRS"
  DEFB $06,$00
  DEFW $AA61              ; Message 24: "COFFEE / MACHINE"
  DEFB $0E,$00
  DEFW $AA6F              ; Message 25: "WINDOW"
  DEFB $06,$00
  DEFW $AA75              ; Message 26: "WATER / TANK"
  DEFB $0A,$00
  DEFW $AA7F              ; Message 27: "WATER / PUMP"
  DEFB $0A,$00
  DEFW $AA89              ; Message 28: "PROCESS / REDUCER"
  DEFB $0F,$00
  DEFW $AA98              ; Message 29: "CONVEYOR / BELT"
  DEFB $0D,$00
  DEFW $AAA5              ; Message 30: "EXTRACT / MACHINE"
  DEFB $0F,$00
  DEFW $AAB4              ; Message 31: "ALGAE / TANK"
  DEFB $0A,$00
  DEFW $AABE              ; Message 32: "CONTROL / SYSTEM"
  DEFB $0E,$00
  DEFW $AACC              ; Message 33: "VID- / SCREEN"
  DEFB $0B,$00
  DEFW $AAD7              ; Message 34: "ISAAC / COMP"
  DEFB $0A,$00
  DEFW $AAE1              ; Message 35: "BUSH"
  DEFB $04,$00
  DEFW $AAE5              ; Message 36: "TREE"
  DEFB $04,$00
  DEFW $AAE9              ; Message 37: "FOUNTAIN"
  DEFB $08,$00
  DEFW $AAF1              ; Message 38: "FLOWER"
  DEFB $06,$00
  DEFW $AAF7              ; Message 39: "GRASS"
  DEFB $05,$00
  DEFW $AAFC              ; Message 40: "REACTOR"
  DEFB $07,$00
  DEFW $AB03              ; Message 41: "ACCESS / WAY"
  DEFB $0A,$00
  DEFW $AB0D              ; Message 42: "GENERA- / TOR"
  DEFB $0B,$00
  DEFW $AB18              ; Message 43: "BED"
  DEFB $03,$00
  DEFW $AB1B              ; Message 44: "SHOWER"
  DEFB $06,$00
  DEFW $AB21              ; Message 45: "BATH"
  DEFB $04,$00
  DEFW $AB25              ; Message 46: "TABLE"
  DEFB $05,$00
  DEFW $AB2A              ; Message 47: "LOCKERS"
  DEFB $07,$00
  DEFW $AB31              ; Message 48: "FOOD / MACHINE"
  DEFB $0C,$00
  DEFW $AB3D              ; Message 49: "MEDI- / BE"
  DEFB $08,$00
  DEFW $AB46              ; Message 50: "LIFE / MONITORS"
  DEFB $0D,$00
  DEFW $AB53              ; Message 51: "CUPBOARD"
  DEFB $08,$00
  DEFW $AB5B              ; Message 52: "PILE OF / RUBBLE"
  DEFB $0E,$00
  DEFW $AB69              ; Message 53: the cursor information panel labels
  DEFB $99,$00
  DEFW $AC02              ; Message 54: 24 blank lines
  DEFB $D7,$00
  DEFW $ACE2              ; Message 55: "OPEN / DOOR"
  DEFB $09,$00
  DEFW $ACEB              ; Message 56: "LASER / GUN"
  DEFB $09,$00
  DEFW $ACF4              ; Message 57: "LASER / PISTOL"
  DEFB $0C,$00
  DEFW $AD00              ; Message 58: "LASER / HEAD"
  DEFB $0A,$00
  DEFW $AD0A              ; Message 59: "PISTOL"
  DEFB $06,$00
  DEFW $AD10              ; Message 60: "AUTO- / RIFLE"
  DEFB $0B,$00
  DEFW $AD1B              ; Message 61: "ZEEKER"
  DEFB $06,$00
  DEFW $AD21              ; Message 62: "BLAST / TORCH"
  DEFB $0B,$00
  DEFW $AD2C              ; Message 63: "LIGHT / SABRE"
  DEFB $0B,$00
  DEFW $AD37              ; Message 64: "PHOTON"
  DEFB $06,$00
  DEFW $AD3D              ; Message 65: "DEAD / BODY"
  DEFB $09,$00
  DEFW $AD46              ; Message 66: "SENTRY / DROID"
  DEFB $0C,$00
  DEFW $AD52              ; Message 67: "ANDROID"
  DEFB $07,$00
  DEFW $AD59              ; Message 68: "MASTER / DROID"
  DEFB $0C,$00
  DEFW $AD65              ; Message 69: "PATROL / DROID"
  DEFB $0C,$00
  DEFW $AD71              ; Message 70: "COMBAT / DROID"
  DEFB $0C,$00
  DEFW $AD7D              ; Message 71: "COFFEE / TOKEN"
  DEFB $0C,$00
  DEFW $AD89              ; Message 72: "CRATES"
  DEFB $06,$00
  DEFW $AD8F              ; Message 73: "DROID / PROBE"
  DEFB $0B,$00
  DEFW $AD9A              ; Message 74: "MEDI- / PROBE"
  DEFB $0B,$00
  DEFW $ADA5              ; Message 75: "DROID / KEY"
  DEFB $09,$00
  DEFW $ADAE              ; Message 76: "LAWN / MOWER"
  DEFB $0A,$00
  DEFW $ADB8              ; Message 77: "LASER / PACK-1"
  DEFB $0C,$00
  DEFW $ADC4              ; Message 78: "LASER / PACK-2"
  DEFB $0C,$00
  DEFW $ADD0              ; Message 79: "PISTOL / CLIP"
  DEFB $0B,$00
  DEFW $ADDB              ; Message 80: "RIFLE / CLIP"
  DEFB $0A,$00
  DEFW $ADE5              ; Message 81: "KEY"
  DEFB $03,$00
  DEFW $ADE8              ; Message 82: "LASER / PACK-3"
  DEFB $0C,$00
  DEFW $ADF4              ; Message 83: "COFFEE"
  DEFB $06,$00
  DEFW $ADFA              ; Message 84: "LEEDER / KRENON"
  DEFB $0D,$00
  DEFW $AE07              ; Message 85: "LEON / TROTSKY"
  DEFB $0C,$00
  DEFW $AE13              ; Message 86: "BILLY / BRAGG"
  DEFB $0B,$00
  DEFW $AE1E              ; Message 87: "ELANE / FREUYH"
  DEFB $0C,$00
  DEFW $AE2A              ; Message 88: "JIM / DIGRIZ"
  DEFB $0A,$00
  DEFW $AE34              ; Message 89: "JILL"
  DEFB $04,$00
  DEFW $AE38              ; Message 90: "KURT / LEVINE"
  DEFB $0B,$00
  DEFW $AE43              ; Message 91: "JOEY"
  DEFB $04,$00
  DEFW $AE47              ; Message 92: "TOPPER / HENLEY"
  DEFB $0D,$00
  DEFW $AE54              ; Message 93: "OBIWAN / KENOBI"
  DEFB $0D,$00
  DEFW $AE61              ; Message 94: "JASPER / PRUNE"
  DEFB $0C,$00
  DEFW $AE6D              ; Message 95: "NELSON / SMITH"
  DEFB $0C,$00
  DEFW $AE79              ; Message 96: "ZEERA / CAMAY"
  DEFB $0B,$00
  DEFW $AE84              ; Message 97: "SLARTY / BARTFAST"
  DEFB $0F,$00
  DEFW $AE93              ; Message 98: "DON / CALONI"
  DEFB $0A,$00
  DEFW $AE9D              ; Message 99: "RITA / RUMPOLE"
  DEFB $0C,$00
  DEFW $AEA9              ; Message 100: "NED / NARKEY"
  DEFB $0A,$00
  DEFW $AEB3              ; Message 101: "ZAC / DOLITTLE"
  DEFB $0C,$00
  DEFW $AEBF              ; Message 102: "LUKE / SOLO"
  DEFB $09,$00
  DEFW $AEC8              ; Message 103: "RATFACE / FLANIGAN"
  DEFB $10,$00
  DEFW $AED8              ; Message 104: "BASIL / MCNEE"
  DEFB $0B,$00
  DEFW $AEE3              ; Message 105: "SHONA / SPARK"
  DEFB $0B,$00
  DEFW $AEEE              ; Message 106: "DICK / TURVEY"
  DEFB $0B,$00
  DEFW $AEF9              ; Message 107: "CRIMSON / PLUCK"
  DEFB $0D,$00
  DEFW $AF06              ; Message 108: "STIKE / VOMIT"
  DEFB $0B,$00
  DEFW $AF11              ; Message 109: "SID / VICIOUS"
  DEFB $0B,$00
  DEFW $AF1C              ; Message 110: "WHAT DIFFICULTY LEVEL / DO YOU WANT?"
  DEFB $22,$00
  DEFW $AF3E              ; Message 111: "(PRESS 1 TO 8)"
  DEFB $0E,$00

; Messages 0 to 111 (table A)
;
; Used by the routine at 8824. The names of the terrain (1 to 52), the panel
; labels (53 and 54), the names of the objects (55 to 83) and the units (84 to
; 109), and the difficulty prompt (110 and 111). Names 100 to 109 are never
; used: see the trivia page.
  DEFM "        /        /        " ; Message 0
  DEFM "WALL"             ; Message 1
  DEFM "DROID/BAY"        ; Message 2
  DEFM "DROID/MEND"       ; Message 3
  DEFM "PILLAR"           ; Message 4
  DEFM "DEFENCE/LASER"    ; Message 5
  DEFM "SUIT/RACK"        ; Message 6
  DEFM "GAS/CANNIS-/TERS" ; Message 7
  DEFM "FUEL/DRUMS"       ; Message 8
  DEFM "MOON/ROVER"       ; Message 9
  DEFM "LOO"              ; Message 10
  DEFM "SPARE/ENGINE"     ; Message 11
  DEFM "SPARE/TYRES"      ; Message 12
  DEFM "WALL/CONTROLS"    ; Message 13
  DEFM "SMALL/CRATER"     ; Message 14
  DEFM "LARGE/CRATER"     ; Message 15
  DEFM "AIRLOCK/DOOR"     ; Message 16
  DEFM "SLIDING/DOOR"     ; Message 17
  DEFM "SECURITY/DOOR"    ; Message 18
  DEFM "DESK"             ; Message 19
  DEFM "CHAIR"            ; Message 20
  DEFM "WORK/BENCH"       ; Message 21
  DEFM "ANALYSER"         ; Message 22
  DEFM "CHAIRS"           ; Message 23
  DEFM "COFFEE/MACHINE"   ; Message 24
  DEFM "WINDOW"           ; Message 25
  DEFM "WATER/TANK"       ; Message 26
  DEFM "WATER/PUMP"       ; Message 27
  DEFM "PROCESS/REDUCER"  ; Message 28
  DEFM "CONVEYOR/BELT"    ; Message 29
  DEFM "EXTRACT/MACHINE"  ; Message 30
  DEFM "ALGAE/TANK"       ; Message 31
  DEFM "CONTROL/SYSTEM"   ; Message 32
  DEFM "VID-/SCREEN"      ; Message 33
  DEFM "ISAAC/COMP"       ; Message 34
  DEFM "BUSH"             ; Message 35
  DEFM "TREE"             ; Message 36
  DEFM "FOUNTAIN"         ; Message 37
  DEFM "FLOWER"           ; Message 38
  DEFM "GRASS"            ; Message 39
  DEFM "REACTOR"          ; Message 40
  DEFM "ACCESS/WAY"       ; Message 41
  DEFM "GENERA-/TOR"      ; Message 42
  DEFM "BED"              ; Message 43
  DEFM "SHOWER"           ; Message 44
  DEFM "BATH"             ; Message 45
  DEFM "TABLE"            ; Message 46
  DEFM "LOCKERS"          ; Message 47
  DEFM "FOOD/MACHINE"     ; Message 48
  DEFM "MEDI-/BE"         ; Message 49
  DEFM "D"
  DEFM "LIFE/MONITORS"    ; Message 50
  DEFM "CUPBOARD"         ; Message 51
  DEFM "PILE OF/RUBBLE"   ; Message 52
  DEFM "MAP:    /        /        /        /OBJECT: /" ; Message 53
  DEFM "        /        /        /UNIT:   /        /" ;
  DEFM "        /        /OBJECT  /IN USE: /        /" ;
  DEFM "        /        /"                            ;
  DEFM "        /        /        /        /        /" ; Message 54
  DEFM "        /        /        /        /        /" ;
  DEFM "        /        /        /        /        /" ;
  DEFM "        /        /        /        /        /" ;
  DEFM "        /        /        /        "           ;
  DEFM "/        "        ; Unused (a 25th blank line)
  DEFM "OPEN/DOOR"        ; Message 55
  DEFM "LASER/GUN"        ; Message 56
  DEFM "LASER/PISTOL"     ; Message 57
  DEFM "LASER/HEAD"       ; Message 58
  DEFM "PISTOL"           ; Message 59
  DEFM "AUTO-/RIFLE"      ; Message 60
  DEFM "ZEEKER"           ; Message 61
  DEFM "BLAST/TORCH"      ; Message 62
  DEFM "LIGHT/SABRE"      ; Message 63
  DEFM "PHOTON"           ; Message 64
  DEFM "DEAD/BODY"        ; Message 65
  DEFM "SENTRY/DROID"     ; Message 66
  DEFM "ANDROID"          ; Message 67
  DEFM "MASTER/DROID"     ; Message 68
  DEFM "PATROL/DROID"     ; Message 69
  DEFM "COMBAT/DROID"     ; Message 70
  DEFM "COFFEE/TOKEN"     ; Message 71
  DEFM "CRATES"           ; Message 72
  DEFM "DROID/PROBE"      ; Message 73
  DEFM "MEDI-/PROBE"      ; Message 74
  DEFM "DROID/KEY"        ; Message 75
  DEFM "LAWN/MOWER"       ; Message 76
  DEFM "LASER/PACK-1"     ; Message 77
  DEFM "LASER/PACK-2"     ; Message 78
  DEFM "PISTOL/CLIP"      ; Message 79
  DEFM "RIFLE/CLIP"       ; Message 80
  DEFM "KEY"              ; Message 81
  DEFM "LASER/PACK-3"     ; Message 82
  DEFM "COFFEE"           ; Message 83
  DEFM "LEEDER/KRENON"    ; Message 84
  DEFM "LEON/TROTSKY"     ; Message 85
  DEFM "BILLY/BRAGG"      ; Message 86
  DEFM "ELANE/FREUYH"     ; Message 87
  DEFM "JIM/DIGRIZ"       ; Message 88
  DEFM "JILL"             ; Message 89
  DEFM "KURT/LEVINE"      ; Message 90
  DEFM "JOEY"             ; Message 91
  DEFM "TOPPER/HENLEY"    ; Message 92
  DEFM "OBIWAN/KENOBI"    ; Message 93
  DEFM "JASPER/PRUNE"     ; Message 94
  DEFM "NELSON/SMITH"     ; Message 95
  DEFM "ZEERA/CAMAY"      ; Message 96
  DEFM "SLARTY/BARTFAST"  ; Message 97
  DEFM "DON/CALONI"       ; Message 98
  DEFM "RITA/RUMPOLE"     ; Message 99
  DEFM "NED/NARKEY"       ; Message 100
  DEFM "ZAC/DOLITTLE"     ; Message 101
  DEFM "LUKE/SOLO"        ; Message 102
  DEFM "RATFACE/FLANIGAN" ; Message 103
  DEFM "BASIL/MCNEE"      ; Message 104
  DEFM "SHONA/SPARK"      ; Message 105
  DEFM "DICK/TURVEY"      ; Message 106
  DEFM "CRIMSON/PLUCK"    ; Message 107
  DEFM "STIKE/VOMIT"      ; Message 108
  DEFM "SID/VICIOUS"      ; Message 109
  DEFM "WHAT DIFFICULTY LEVEL/DO YOU WANT?" ; Message 110
  DEFM "(PRESS 1 TO 8)"   ; Message 111

; Name table
;
; Used by the routine at 87CF. For each map code, the number of the message in
; table A that names it. Codes with no name point at message 0 (blank).
;
; Julian Gollop's own label for this table was NAMDAT (see his names).
  DEFB $00                ; Map code 0: message 0 ((blank))
  DEFB $01                ; Map code 1: message 1 (WALL)
  DEFB $01                ; Map code 2: message 1 (WALL)
  DEFB $01                ; Map code 3: message 1 (WALL)
  DEFB $01                ; Map code 4: message 1 (WALL)
  DEFB $01                ; Map code 5: message 1 (WALL)
  DEFB $01                ; Map code 6: message 1 (WALL)
  DEFB $01                ; Map code 7: message 1 (WALL)
  DEFB $01                ; Map code 8: message 1 (WALL)
  DEFB $01                ; Map code 9: message 1 (WALL)
  DEFB $01                ; Map code 10: message 1 (WALL)
  DEFB $01                ; Map code 11: message 1 (WALL)
  DEFB $01                ; Map code 12: message 1 (WALL)
  DEFB $01                ; Map code 13: message 1 (WALL)
  DEFB $01                ; Map code 14: message 1 (WALL)
  DEFB $01                ; Map code 15: message 1 (WALL)
  DEFB $01                ; Map code 16: message 1 (WALL)
  DEFB $01                ; Map code 17: message 1 (WALL)
  DEFB $01                ; Map code 18: message 1 (WALL)
  DEFB $01                ; Map code 19: message 1 (WALL)
  DEFB $01                ; Map code 20: message 1 (WALL)
  DEFB $01                ; Map code 21: message 1 (WALL)
  DEFB $01                ; Map code 22: message 1 (WALL)
  DEFB $01                ; Map code 23: message 1 (WALL)
  DEFB $01                ; Map code 24: message 1 (WALL)
  DEFB $01                ; Map code 25: message 1 (WALL)
  DEFB $01                ; Map code 26: message 1 (WALL)
  DEFB $01                ; Map code 27: message 1 (WALL)
  DEFB $01                ; Map code 28: message 1 (WALL)
  DEFB $01                ; Map code 29: message 1 (WALL)
  DEFB $01                ; Map code 30: message 1 (WALL)
  DEFB $01                ; Map code 31: message 1 (WALL)
  DEFB $01                ; Map code 32: message 1 (WALL)
  DEFB $01                ; Map code 33: message 1 (WALL)
  DEFB $01                ; Map code 34: message 1 (WALL)
  DEFB $01                ; Map code 35: message 1 (WALL)
  DEFB $01                ; Map code 36: message 1 (WALL)
  DEFB $01                ; Map code 37: message 1 (WALL)
  DEFB $02                ; Map code 38: message 2 (DROID / BAY)
  DEFB $02                ; Map code 39: message 2 (DROID / BAY)
  DEFB $03                ; Map code 40: message 3 (DROID / MEND)
  DEFB $04                ; Map code 41: message 4 (PILLAR)
  DEFB $05                ; Map code 42: message 5 (DEFENCE / LASER)
  DEFB $06                ; Map code 43: message 6 (SUIT / RACK)
  DEFB $07                ; Map code 44: message 7 (GAS / CANNIS- / TERS)
  DEFB $08                ; Map code 45: message 8 (FUEL / DRUMS)
  DEFB $09                ; Map code 46: message 9 (MOON / ROVER)
  DEFB $09                ; Map code 47: message 9 (MOON / ROVER)
  DEFB $09                ; Map code 48: message 9 (MOON / ROVER)
  DEFB $09                ; Map code 49: message 9 (MOON / ROVER)
  DEFB $0A                ; Map code 50: message 10 (LOO)
  DEFB $0B                ; Map code 51: message 11 (SPARE / ENGINE)
  DEFB $0D                ; Map code 52: message 13 (WALL / CONTROLS)
  DEFB $0D                ; Map code 53: message 13 (WALL / CONTROLS)
  DEFB $0D                ; Map code 54: message 13 (WALL / CONTROLS)
  DEFB $0D                ; Map code 55: message 13 (WALL / CONTROLS)
  DEFB $0E                ; Map code 56: message 14 (SMALL / CRATER)
  DEFB $0F                ; Map code 57: message 15 (LARGE / CRATER)
  DEFB $0F                ; Map code 58: message 15 (LARGE / CRATER)
  DEFB $0F                ; Map code 59: message 15 (LARGE / CRATER)
  DEFB $0F                ; Map code 60: message 15 (LARGE / CRATER)
  DEFB $10                ; Map code 61: message 16 (AIRLOCK / DOOR)
  DEFB $10                ; Map code 62: message 16 (AIRLOCK / DOOR)
  DEFB $0C                ; Map code 63: message 12 (SPARE / TYRES)
  DEFB $11                ; Map code 64: message 17 (SLIDING / DOOR)
  DEFB $11                ; Map code 65: message 17 (SLIDING / DOOR)
  DEFB $12                ; Map code 66: message 18 (SECURITY / DOOR)
  DEFB $12                ; Map code 67: message 18 (SECURITY / DOOR)
  DEFB $13                ; Map code 68: message 19 (DESK)
  DEFB $13                ; Map code 69: message 19 (DESK)
  DEFB $14                ; Map code 70: message 20 (CHAIR)
  DEFB $14                ; Map code 71: message 20 (CHAIR)
  DEFB $14                ; Map code 72: message 20 (CHAIR)
  DEFB $14                ; Map code 73: message 20 (CHAIR)
  DEFB $15                ; Map code 74: message 21 (WORK / BENCH)
  DEFB $16                ; Map code 75: message 22 (ANALYSER)
  DEFB $17                ; Map code 76: message 23 (CHAIRS)
  DEFB $18                ; Map code 77: message 24 (COFFEE / MACHINE)
  DEFB $19                ; Map code 78: message 25 (WINDOW)
  DEFB $1A                ; Map code 79: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 80: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 81: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 82: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 83: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 84: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 85: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 86: message 26 (WATER / TANK)
  DEFB $1A                ; Map code 87: message 26 (WATER / TANK)
  DEFB $1B                ; Map code 88: message 27 (WATER / PUMP)
  DEFB $1C                ; Map code 89: message 28 (PROCESS / REDUCER)
  DEFB $1D                ; Map code 90: message 29 (CONVEYOR / BELT)
  DEFB $1C                ; Map code 91: message 28 (PROCESS / REDUCER)
  DEFB $1C                ; Map code 92: message 28 (PROCESS / REDUCER)
  DEFB $1C                ; Map code 93: message 28 (PROCESS / REDUCER)
  DEFB $1D                ; Map code 94: message 29 (CONVEYOR / BELT)
  DEFB $1C                ; Map code 95: message 28 (PROCESS / REDUCER)
  DEFB $1C                ; Map code 96: message 28 (PROCESS / REDUCER)
  DEFB $1C                ; Map code 97: message 28 (PROCESS / REDUCER)
  DEFB $1C                ; Map code 98: message 28 (PROCESS / REDUCER)
  DEFB $1E                ; Map code 99: message 30 (EXTRACT / MACHINE)
  DEFB $1C                ; Map code 100: message 28 (PROCESS / REDUCER)
  DEFB $34                ; Map code 101: message 52 (PILE OF / RUBBLE)
  DEFB $1F                ; Map code 102: message 31 (ALGAE / TANK)
  DEFB $1F                ; Map code 103: message 31 (ALGAE / TANK)
  DEFB $1F                ; Map code 104: message 31 (ALGAE / TANK)
  DEFB $20                ; Map code 105: message 32 (CONTROL / SYSTEM)
  DEFB $20                ; Map code 106: message 32 (CONTROL / SYSTEM)
  DEFB $20                ; Map code 107: message 32 (CONTROL / SYSTEM)
  DEFB $20                ; Map code 108: message 32 (CONTROL / SYSTEM)
  DEFB $21                ; Map code 109: message 33 (VID- / SCREEN)
  DEFB $20                ; Map code 110: message 32 (CONTROL / SYSTEM)
  DEFB $20                ; Map code 111: message 32 (CONTROL / SYSTEM)
  DEFB $20                ; Map code 112: message 32 (CONTROL / SYSTEM)
  DEFB $20                ; Map code 113: message 32 (CONTROL / SYSTEM)
  DEFB $22                ; Map code 114: message 34 (ISAAC / COMP)
  DEFB $23                ; Map code 115: message 35 (BUSH)
  DEFB $24                ; Map code 116: message 36 (TREE)
  DEFB $24                ; Map code 117: message 36 (TREE)
  DEFB $24                ; Map code 118: message 36 (TREE)
  DEFB $24                ; Map code 119: message 36 (TREE)
  DEFB $25                ; Map code 120: message 37 (FOUNTAIN)
  DEFB $26                ; Map code 121: message 38 (FLOWER)
  DEFB $26                ; Map code 122: message 38 (FLOWER)
  DEFB $26                ; Map code 123: message 38 (FLOWER)
  DEFB $27                ; Map code 124: message 39 (GRASS)
  DEFB $28                ; Map code 125: message 40 (REACTOR)
  DEFB $29                ; Map code 126: message 41 (ACCESS / WAY)
  DEFB $2A                ; Map code 127: message 42 (GENERA- / TOR)
  DEFB $2A                ; Map code 128: message 42 (GENERA- / TOR)
  DEFB $2B                ; Map code 129: message 43 (BED)
  DEFB $2B                ; Map code 130: message 43 (BED)
  DEFB $2C                ; Map code 131: message 44 (SHOWER)
  DEFB $2D                ; Map code 132: message 45 (BATH)
  DEFB $2E                ; Map code 133: message 46 (TABLE)
  DEFB $2F                ; Map code 134: message 47 (LOCKERS)
  DEFB $2F                ; Map code 135: message 47 (LOCKERS)
  DEFB $30                ; Map code 136: message 48 (FOOD / MACHINE)
  DEFB $31                ; Map code 137: message 49 (MEDI- / BE)
  DEFB $32                ; Map code 138: message 50 (LIFE / MONITORS)
  DEFB $33                ; Map code 139: message 51 (CUPBOARD)
  DEFB $37                ; Map code 140: message 55 (OPEN / DOOR)
  DEFB $37                ; Map code 141: message 55 (OPEN / DOOR)
  DEFB $00                ; Map code 142: message 0 ((blank))
  DEFB $00                ; Map code 143: message 0 ((blank))
  DEFB $00                ; Map code 144: message 0 ((blank))
  DEFB $00                ; Map code 145: message 0 ((blank))
  DEFB $38                ; [QQ_OBJ] Map code 146: message 56 (LASER / GUN)
  DEFB $39                ; Map code 147: message 57 (LASER / PISTOL)
  DEFB $3A                ; Map code 148: message 58 (LASER / HEAD)
  DEFB $3B                ; Map code 149: message 59 (PISTOL)
  DEFB $3C                ; Map code 150: message 60 (AUTO- / RIFLE)
  DEFB $3D                ; Map code 151: message 61 (ZEEKER)
  DEFB $3E                ; Map code 152: message 62 (BLAST / TORCH)
  DEFB $3F                ; Map code 153: message 63 (LIGHT / SABRE)
  DEFB $40                ; Map code 154: message 64 (PHOTON)
  DEFB $41                ; Map code 155: message 65 (DEAD / BODY)
  DEFB $42                ; Map code 156: message 66 (SENTRY / DROID)
  DEFB $43                ; Map code 157: message 67 (ANDROID)
  DEFB $44                ; Map code 158: message 68 (MASTER / DROID)
  DEFB $45                ; Map code 159: message 69 (PATROL / DROID)
  DEFB $46                ; Map code 160: message 70 (COMBAT / DROID)
  DEFB $47                ; Map code 161: message 71 (COFFEE / TOKEN)
  DEFB $48                ; Map code 162: message 72 (CRATES)
  DEFB $49                ; Map code 163: message 73 (DROID / PROBE)
  DEFB $4A                ; Map code 164: message 74 (MEDI- / PROBE)
  DEFB $4B                ; Map code 165: message 75 (DROID / KEY)
  DEFB $4C                ; Map code 166: message 76 (LAWN / MOWER)
  DEFB $4D                ; Map code 167: message 77 (LASER / PACK-1)
  DEFB $4E                ; Map code 168: message 78 (LASER / PACK-2)
  DEFB $4F                ; Map code 169: message 79 (PISTOL / CLIP)
  DEFB $50                ; Map code 170: message 80 (RIFLE / CLIP)
  DEFB $51                ; Map code 171: message 81 (KEY)
  DEFB $52                ; Map code 172: message 82 (LASER / PACK-3)
  DEFB $53                ; Map code 173: message 83 (COFFEE)
  DEFB $41                ; Map code 174: message 65 (DEAD / BODY)
  DEFB $00                ; Map code 175: message 0 ((blank))
  DEFB $00                ; Map code 176: message 0 ((blank))
  DEFB $00                ; Map code 177: message 0 ((blank))
  DEFB $00                ; Map code 178: message 0 ((blank))
  DEFB $00                ; Map code 179: message 0 ((blank))
  DEFB $00                ; Map code 180: message 0 ((blank))
  DEFB $00                ; Map code 181: message 0 ((blank))
  DEFB $00                ; Map code 182: message 0 ((blank))
  DEFB $00                ; Map code 183: message 0 ((blank))
  DEFB $00                ; Map code 184: message 0 ((blank))
  DEFB $00                ; Map code 185: message 0 ((blank))
  DEFB $00                ; Map code 186: message 0 ((blank))
  DEFB $00                ; Map code 187: message 0 ((blank))
  DEFB $00                ; Map code 188: message 0 ((blank))
  DEFB $00                ; Map code 189: message 0 ((blank))
  DEFB $00                ; Map code 190: message 0 ((blank))
  DEFB $00                ; Map code 191: message 0 ((blank))
  DEFB $00                ; Map code 192: message 0 ((blank))
  DEFB $00                ; Map code 193: message 0 ((blank))
  DEFB $00                ; Map code 194: message 0 ((blank))
  DEFB $00                ; Map code 195: message 0 ((blank))
  DEFB $00                ; Map code 196: message 0 ((blank))
  DEFB $00                ; Map code 197: message 0 ((blank))
  DEFB $00                ; Map code 198: message 0 ((blank))
  DEFB $00                ; Map code 199: message 0 ((blank))
  DEFB $54                ; [QQ_CHR] Map code 200: message 84 (LEEDER / KRENON)
  DEFB $55                ; Map code 201: message 85 (LEON / TROTSKY)
  DEFB $56                ; Map code 202: message 86 (BILLY / BRAGG)
  DEFB $57                ; Map code 203: message 87 (ELANE / FREUYH)
  DEFB $58                ; Map code 204: message 88 (JIM / DIGRIZ)
  DEFB $59                ; Map code 205: message 89 (JILL)
  DEFB $5A                ; Map code 206: message 90 (KURT / LEVINE)
  DEFB $5B                ; Map code 207: message 91 (JOEY)
  DEFB $46                ; Map code 208: message 70 (COMBAT / DROID)
  DEFB $46                ; Map code 209: message 70 (COMBAT / DROID)
  DEFB $5C                ; Map code 210: message 92 (TOPPER / HENLEY)
  DEFB $5D                ; Map code 211: message 93 (OBIWAN / KENOBI)
  DEFB $5E                ; Map code 212: message 94 (JASPER / PRUNE)
  DEFB $5F                ; Map code 213: message 95 (NELSON / SMITH)
  DEFB $46                ; Map code 214: message 70 (COMBAT / DROID)
  DEFB $60                ; Map code 215: message 96 (ZEERA / CAMAY)
  DEFB $61                ; Map code 216: message 97 (SLARTY / BARTFAST)
  DEFB $62                ; Map code 217: message 98 (DON / CALONI)
  DEFB $63                ; Map code 218: message 99 (RITA / RUMPOLE)
  DEFB $46                ; Map code 219: message 70 (COMBAT / DROID)
  DEFB $42                ; Map code 220: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 221: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 222: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 223: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 224: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 225: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 226: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 227: message 66 (SENTRY / DROID)
  DEFB $42                ; Map code 228: message 66 (SENTRY / DROID)
  DEFB $43                ; Map code 229: message 67 (ANDROID)
  DEFB $43                ; Map code 230: message 67 (ANDROID)
  DEFB $43                ; Map code 231: message 67 (ANDROID)
  DEFB $43                ; Map code 232: message 67 (ANDROID)
  DEFB $43                ; Map code 233: message 67 (ANDROID)
  DEFB $43                ; Map code 234: message 67 (ANDROID)
  DEFB $43                ; Map code 235: message 67 (ANDROID)
  DEFB $43                ; Map code 236: message 67 (ANDROID)
  DEFB $43                ; Map code 237: message 67 (ANDROID)
  DEFB $43                ; Map code 238: message 67 (ANDROID)
  DEFB $43                ; Map code 239: message 67 (ANDROID)
  DEFB $43                ; Map code 240: message 67 (ANDROID)
  DEFB $45                ; Map code 241: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 242: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 243: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 244: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 245: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 246: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 247: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 248: message 69 (PATROL / DROID)
  DEFB $45                ; Map code 249: message 69 (PATROL / DROID)
  DEFB $44                ; Map code 250: message 68 (MASTER / DROID)
  DEFB $44                ; Map code 251: message 68 (MASTER / DROID)
  DEFB $44                ; Map code 252: message 68 (MASTER / DROID)
  DEFB $44                ; Map code 253: message 68 (MASTER / DROID)
  DEFB $44                ; Map code 254: message 68 (MASTER / DROID)
  DEFB $44                ; Map code 255: message 68 (MASTER / DROID)

; Unit graphics table
;
; Used by the routine at 904B. For each unit type, 32 two-byte entries: the
; address of the unit's tile graphic with nothing in use, then with each object
; from code 146 up. Only humans can change their object, so only the first row
; matters; the rows for types 1 to 3 are partly filled, and the rows for types
; 4 and 5 would lie in the damage table that follows.
;
; Julian Gollop's own label for this table was PUTDAT (see his names).
;
; Type 0 (human).
  DEFW $EB2F              ; With nothing in use:
  DEFW $EB8F              ; With LASER GUN (146):
  DEFW $EBAF              ; With LASER PISTOL (147):
  DEFW $EB2F              ; With LASER HEAD (148):
  DEFW $EC8F              ; With PISTOL (149):
  DEFW $ECAF              ; With AUTO- RIFLE (150):
  DEFW $EB2F              ; With ZEEKER (151):
  DEFW $EB2F              ; With BLAST TORCH (152):
  DEFW $EB6F              ; With LIGHT SABRE (153):
  DEFW $ECCF              ; With PHOTON (154):
  DEFW $EBCF              ; With DEAD BODY (155):
  DEFW $EB2F              ; With SENTRY DROID (156):
  DEFW $EB2F              ; With ANDROID (157):
  DEFW $EB2F              ; With MASTER DROID (158):
  DEFW $EB2F              ; With PATROL DROID (159):
  DEFW $EB2F              ; With COMBAT DROID (160):
  DEFW $EB4F              ; With COFFEE TOKEN (161):
  DEFW $EB2F              ; With CRATES (162):
  DEFW $ECEF              ; With DROID PROBE (163):
  DEFW $ECEF              ; With MEDI- PROBE (164):
  DEFW $EB4F              ; With DROID KEY (165):
  DEFW $ED0F              ; With LAWN MOWER (166):
  DEFW $EB4F              ; With LASER PACK-1 (167):
  DEFW $EB4F              ; With LASER PACK-2 (168):
  DEFW $EB4F              ; With PISTOL CLIP (169):
  DEFW $EB4F              ; With RIFLE CLIP (170):
  DEFW $EB4F              ; With KEY (171):
  DEFW $EB4F              ; With LASER PACK-3 (172):
  DEFW $ED2F              ; With COFFEE (173):
  DEFW $EBCF              ; With DEAD BODY (174):
  DEFW $0000              ; With ? (175)
  DEFW $0000              ; With ? (176)
; Type 1 (sentry droid).
  DEFW $F04F              ; With nothing in use
  DEFW $0000              ; With LASER GUN (146)
  DEFW $0000              ; With LASER PISTOL (147)
  DEFW $0000              ; With LASER HEAD (148)
  DEFW $0000              ; With PISTOL (149)
  DEFW $0000              ; With AUTO- RIFLE (150)
  DEFW $0000              ; With ZEEKER (151)
  DEFW $0000              ; With BLAST TORCH (152)
  DEFW $0000              ; With LIGHT SABRE (153)
  DEFW $0000              ; With PHOTON (154)
  DEFW $0000              ; With DEAD BODY (155)
  DEFW $0000              ; With SENTRY DROID (156)
  DEFW $0000              ; With ANDROID (157)
  DEFW $0000              ; With MASTER DROID (158)
  DEFW $0000              ; With PATROL DROID (159)
  DEFW $0000              ; With COMBAT DROID (160)
  DEFW $0000              ; With COFFEE TOKEN (161)
  DEFW $0000              ; With CRATES (162)
  DEFW $0000              ; With DROID PROBE (163)
  DEFW $0000              ; With MEDI- PROBE (164)
  DEFW $0000              ; With DROID KEY (165)
  DEFW $0000              ; With LAWN MOWER (166)
  DEFW $0000              ; With LASER PACK-1 (167)
  DEFW $0000              ; With LASER PACK-2 (168)
  DEFW $0000              ; With PISTOL CLIP (169)
  DEFW $0000              ; With RIFLE CLIP (170)
  DEFW $0000              ; With KEY (171)
  DEFW $0000              ; With LASER PACK-3 (172)
  DEFW $0000              ; With COFFEE (173)
  DEFW $0000              ; With DEAD BODY (174)
  DEFW $0000              ; With ? (175)
  DEFW $0000              ; With ? (176)
; Type 2 (android).
  DEFW $F06F              ; With nothing in use
  DEFW $F0EF              ; With LASER GUN (146)
  DEFW $F0EF              ; With LASER PISTOL (147)
  DEFW $F0EF              ; With LASER HEAD (148)
  DEFW $F0EF              ; With PISTOL (149)
  DEFW $F0EF              ; With AUTO- RIFLE (150)
  DEFW $F0EF              ; With ZEEKER (151)
  DEFW $F0EF              ; With BLAST TORCH (152)
  DEFW $F0EF              ; With LIGHT SABRE (153)
  DEFW $F0EF              ; With PHOTON (154)
  DEFW $F0EF              ; With DEAD BODY (155)
  DEFW $F0EF              ; With SENTRY DROID (156)
  DEFW $F0EF              ; With ANDROID (157)
  DEFW $F0EF              ; With MASTER DROID (158)
  DEFW $F0EF              ; With PATROL DROID (159)
  DEFW $F0EF              ; With COMBAT DROID (160)
  DEFW $F0EF              ; With COFFEE TOKEN (161)
  DEFW $F0EF              ; With CRATES (162)
  DEFW $F0EF              ; With DROID PROBE (163)
  DEFW $F0EF              ; With MEDI- PROBE (164)
  DEFW $F0EF              ; With DROID KEY (165)
  DEFW $F0EF              ; With LAWN MOWER (166)
  DEFW $F0EF              ; With LASER PACK-1 (167)
  DEFW $F0EF              ; With LASER PACK-2 (168)
  DEFW $F0EF              ; With PISTOL CLIP (169)
  DEFW $F0EF              ; With RIFLE CLIP (170)
  DEFW $F0EF              ; With KEY (171)
  DEFW $F0EF              ; With LASER PACK-3 (172)
  DEFW $F0EF              ; With COFFEE (173)
  DEFW $F0EF              ; With DEAD BODY (174)
  DEFW $F0EF              ; With ? (175)
  DEFW $F0EF              ; With ? (176)
; Type 3 (master droid).
  DEFW $F08F              ; With nothing in use
  DEFW $F08F              ; With LASER GUN (146)
  DEFW $F08F              ; With LASER PISTOL (147)
  DEFW $F08F              ; With LASER HEAD (148)
  DEFW $F08F              ; With PISTOL (149)
  DEFW $F08F              ; With AUTO- RIFLE (150)
  DEFW $F08F              ; With ZEEKER (151)
  DEFW $F08F              ; With BLAST TORCH (152)
  DEFW $F08F              ; With LIGHT SABRE (153)
  DEFW $F08F              ; With PHOTON (154)
  DEFW $F08F              ; With DEAD BODY (155)
  DEFW $F08F              ; With SENTRY DROID (156)
  DEFW $F08F              ; With ANDROID (157)
  DEFW $F08F              ; With MASTER DROID (158)
  DEFW $F08F              ; With PATROL DROID (159)
  DEFW $F08F              ; With COMBAT DROID (160)
  DEFW $F08F              ; With COFFEE TOKEN (161)
  DEFW $F10F              ; With CRATES (162)
  DEFW $F08F              ; With DROID PROBE (163)
  DEFW $F08F              ; With MEDI- PROBE (164)
  DEFW $F08F              ; With DROID KEY (165)
  DEFW $F08F              ; With LAWN MOWER (166)
  DEFW $F08F              ; With LASER PACK-1 (167)
  DEFW $F08F              ; With LASER PACK-2 (168)
  DEFW $F08F              ; With PISTOL CLIP (169)
  DEFW $F08F              ; With RIFLE CLIP (170)
  DEFW $F08F              ; With KEY (171)
  DEFW $F08F              ; With LASER PACK-3 (172)
  DEFW $F08F              ; With COFFEE (173)
  DEFW $F08F              ; With DEAD BODY (174)
  DEFW $0000              ; With ? (175)
  DEFW $0000              ; With ? (176)

; Damage table
;
; Used by the routine at 7A7A. One row of eight bytes for each damage row (from
; a weapon's melee or fire damage, or a unit's unarmed damage), giving the base
; damage against each damage class. Units have damage class 0 (humans) or 1
; (droids); terrain uses classes 0 to 7. Only the first three columns hold
; anything, so terrain of damage class 3 or more cannot be harmed.
  DEFB $05,$04,$00,$00,$00,$00,$00,$00 ; Row 0: class 0 5, class 1 4, class 2 0
  DEFB $14,$0E,$14,$00,$00,$00,$00,$00 ; Row 1: class 0 20, class 1 14, class 2
                                       ; 20
  DEFB $16,$11,$0C,$00,$00,$00,$00,$00 ; Row 2: class 0 22, class 1 17, class 2
                                       ; 12
  DEFB $10,$0E,$0A,$00,$00,$00,$00,$00 ; Row 3: class 0 16, class 1 14, class 2
                                       ; 10
  DEFB $1A,$14,$0E,$00,$00,$00,$00,$00 ; Row 4: class 0 26, class 1 20, class 2
                                       ; 14
  DEFB $12,$12,$0C,$00,$00,$00,$00,$00 ; Row 5: class 0 18, class 1 18, class 2
                                       ; 12
  DEFB $18,$18,$0E,$00,$00,$00,$00,$00 ; Row 6: class 0 24, class 1 24, class 2
                                       ; 14
  DEFB $08,$07,$06,$00,$00,$00,$00,$00 ; Row 7: class 0 8, class 1 7, class 2 6
  DEFB $3C,$46,$5A,$00,$00,$00,$00,$00 ; Row 8: class 0 60, class 1 70, class 2
                                       ; 90
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Row 9: class 0 0, class 1 0, class 2 0
  DEFB $1A,$16,$10,$00,$00,$00,$00,$00 ; Row 10: class 0 26, class 1 22, class
                                       ; 2 16
  DEFB $06,$02,$00,$00,$00,$00,$00,$00 ; Row 11: class 0 6, class 1 2, class 2
                                       ; 0
  DEFB $1E,$12,$10,$00,$00,$00,$00,$00 ; Row 12: class 0 30, class 1 18, class
                                       ; 2 16
  DEFB $0A,$07,$05,$00,$00,$00,$00,$00 ; Row 13: class 0 10, class 1 7, class 2
                                       ; 5
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Row 14: class 0 0, class 1 0, class 2
                                       ; 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Row 15: class 0 0, class 1 0, class 2
                                       ; 0
  DEFS $54

; Unused opportunity fire buffer
;
; The opportunity fire buffers are at 45600+500*(side+1); this block would
; belong to side -1, so it is never used.
  DEFS $1F4

; Raiders' opportunity fire buffer
;
; Used by the routines at 617C, A0AC and A19E. Up to 166 entries of (row,
; column, firer's code), filled with 255 at the start of each Raiders' turn.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$F3,$0D,$CE,$0B
  DEFB $E4,$50,$CE,$0B,$E5,$50,$1C,$17
  DEFB $DC,$0A,$CE,$0B,$EB,$50,$16,$17
  DEFB $DC,$0A,$D7,$18,$B1,$33,$DE,$5C
  DEFB $05,$00,$DB,$02,$DB,$02,$4D,$00
  DEFB $C8,$52,$38,$00,$C7,$52,$0C,$02
  DEFB $5C,$0E,$C0,$57,$71,$0E,$F3,$0D
  DEFB $21,$17,$C6,$1E,$7B,$60,$76,$1B
  DEFB $03,$13,$00,$3E

; Unit records
;
; Used by many routines (87DE finds a record). One record of 40 bytes for each
; of the 55 units, codes 200 to 254. The values here are those at load time.
; See the units page for a table of them all and an explanation of each byte.
;
; Julian Gollop's own label for this table was UNITS (see his names).
;
; Unit 200: LEEDER KRENON (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $16,$16,$24,$24,$0C ; Action points 22/22, constitution 36/36, wound
                           ; threshold 12
  DEFB $FA,$FA,$00,$00,$0B,$06,$16 ; Morale 250/250, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 6,
                                   ; strength 22
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $9A,$12,$99,$00,$00,$00,$00,$00 ; Carries: PHOTON (154) x18, LIGHT SABRE
                                       ; (153)
  DEFB $00,$19,$00        ; Arrives turn 0, area top row 25, left column 0
  DEFB $FA,$FA,$00,$02,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $0B,$03,$00        ; Arrival area 11 rows by 3 columns, flags 00000000
; Unit 201: LEON TROTSKY (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $13,$13,$20,$20,$0A ; Action points 19/19, constitution 32/32, wound
                           ; threshold 10
  DEFB $E6,$E6,$00,$00,$0B,$02,$14 ; Morale 230/230, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 2,
                                   ; strength 20
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$99,$00,$A7,$00,$00,$00 ; Carries: LASER GUN (146) x6, LIGHT
                                       ; SABRE (153), LASER PACK-1 (167)
  DEFB $00,$19,$00        ; Arrives turn 0, area top row 25, left column 0
  DEFB $B4,$B4,$00,$02,$01 ; Stamina 180/180, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $0B,$03,$00        ; Arrival area 11 rows by 3 columns, flags 00000000
; Unit 202: BILLY BRAGG (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $11,$11,$1D,$1D,$0A ; Action points 17/17, constitution 29/29, wound
                           ; threshold 10
  DEFB $DC,$DC,$00,$00,$0B,$01,$15 ; Morale 220/220, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 1,
                                   ; strength 21
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$93,$0A,$00,$00,$00,$00 ; Carries: LASER GUN (146) x6, LASER
                                       ; PISTOL (147) x10
  DEFB $00,$19,$00        ; Arrives turn 0, area top row 25, left column 0
  DEFB $DC,$DC,$00,$02,$01 ; Stamina 220/220, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $0B,$03,$00        ; Arrival area 11 rows by 3 columns, flags 00000000
; Unit 203: ELANE FREUYH (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $12,$12,$1A,$1A,$09 ; Action points 18/18, constitution 26/26, wound
                           ; threshold 9
  DEFB $FA,$FA,$00,$00,$0B,$04,$10 ; Morale 250/250, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 4,
                                   ; strength 16
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$99,$00,$A4,$00,$00,$00 ; Carries: LASER GUN (146) x6, LIGHT
                                       ; SABRE (153), MEDI- PROBE (164)
  DEFB $00,$19,$00        ; Arrives turn 0, area top row 25, left column 0
  DEFB $AF,$AF,$00,$02,$01 ; Stamina 175/175, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $0B,$03,$00        ; Arrival area 11 rows by 3 columns, flags 00000000
; Unit 204: JIM DIGRIZ (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $14,$14,$1B,$1B,$09 ; Action points 20/20, constitution 27/27, wound
                           ; threshold 9
  DEFB $C8,$C8,$00,$00,$0B,$03,$15 ; Morale 200/200, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 3,
                                   ; strength 21
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$99,$00,$00,$00,$00,$00 ; Carries: LASER GUN (146) x6, LIGHT
                                       ; SABRE (153)
  DEFB $00,$28,$04        ; Arrives turn 0, area top row 40, left column 4
  DEFB $BE,$BE,$00,$02,$01 ; Stamina 190/190, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$06,$00        ; Arrival area 5 rows by 6 columns, flags 00000000
; Unit 205: JILL (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $15,$15,$1A,$1A,$09 ; Action points 21/21, constitution 26/26, wound
                           ; threshold 9
  DEFB $B4,$B4,$00,$00,$0B,$01,$11 ; Morale 180/180, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 1,
                                   ; strength 17
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$A7,$00,$00,$00,$00,$00 ; Carries: LASER GUN (146) x6, LASER
                                       ; PACK-1 (167)
  DEFB $00,$28,$04        ; Arrives turn 0, area top row 40, left column 4
  DEFB $AA,$AA,$00,$02,$01 ; Stamina 170/170, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$06,$00        ; Arrival area 5 rows by 6 columns, flags 00000000
; Unit 206: KURT LEVINE (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $12,$12,$21,$21,$0B ; Action points 18/18, constitution 33/33, wound
                           ; threshold 11
  DEFB $FA,$FA,$00,$00,$0B,$05,$16 ; Morale 250/250, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 5,
                                   ; strength 22
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $9A,$12,$99,$00,$00,$00,$00,$00 ; Carries: PHOTON (154) x18, LIGHT SABRE
                                       ; (153)
  DEFB $00,$28,$04        ; Arrives turn 0, area top row 40, left column 4
  DEFB $F0,$F0,$00,$02,$01 ; Stamina 240/240, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$06,$00        ; Arrival area 5 rows by 6 columns, flags 00000000
; Unit 207: JOEY (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $11,$11,$19,$19,$08 ; Action points 17/17, constitution 25/25, wound
                           ; threshold 8
  DEFB $F0,$F0,$00,$00,$0B,$01,$14 ; Morale 240/240, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 1,
                                   ; strength 20
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$A7,$00,$A7,$00,$00,$00 ; Carries: LASER GUN (146) x6, LASER
                                       ; PACK-1 (167), LASER PACK-1 (167)
  DEFB $00,$28,$04        ; Arrives turn 0, area top row 40, left column 4
  DEFB $C8,$C8,$00,$02,$01 ; Stamina 200/200, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$06,$00        ; Arrival area 5 rows by 6 columns, flags 00000000
; Unit 208: COMBAT DROID (Raider, combat droid).
  DEFB $05,$04,$08,$11,$A0,$01 ; Type 5, ammunition in use 4, value 8, size 17,
                               ; leaves COMBAT DROID (160), movement class 1
  DEFB $14,$14,$32,$32,$0A ; Action points 20/20, constitution 50/50, wound
                           ; threshold 10
  DEFB $FF,$FF,$0C,$01,$0B,$00,$6E ; Morale 255/255, armour 12, damage class 1,
                                   ; unarmed damage 11, weapon skill 0,
                                   ; strength 110
  DEFB $00,$98,$00        ; Side 0, object in use BLAST TORCH (152), map code
                          ; under it 0
  DEFB $98,$04,$00,$00,$00,$00,$00,$00 ; Carries: BLAST TORCH (152) x4
  DEFB $00,$19,$00        ; Arrives turn 0, area top row 25, left column 0
  DEFB $BE,$BE,$00,$04,$FF ; Stamina 190/190, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0B,$03,$0F        ; Arrival area 11 rows by 3 columns, flags 00001111
; Unit 209: COMBAT DROID (Raider, combat droid).
  DEFB $05,$04,$08,$11,$A0,$01 ; Type 5, ammunition in use 4, value 8, size 17,
                               ; leaves COMBAT DROID (160), movement class 1
  DEFB $14,$14,$32,$32,$0A ; Action points 20/20, constitution 50/50, wound
                           ; threshold 10
  DEFB $FF,$FF,$0C,$01,$0B,$00,$6E ; Morale 255/255, armour 12, damage class 1,
                                   ; unarmed damage 11, weapon skill 0,
                                   ; strength 110
  DEFB $00,$98,$00        ; Side 0, object in use BLAST TORCH (152), map code
                          ; under it 0
  DEFB $98,$04,$00,$00,$00,$00,$00,$00 ; Carries: BLAST TORCH (152) x4
  DEFB $00,$28,$04        ; Arrives turn 0, area top row 40, left column 4
  DEFB $BE,$BE,$00,$04,$FF ; Stamina 190/190, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $05,$06,$0F        ; Arrival area 5 rows by 6 columns, flags 00001111
; Unit 210: TOPPER HENLEY (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $14,$14,$1E,$1E,$0A ; Action points 20/20, constitution 30/30, wound
                           ; threshold 10
  DEFB $DC,$DC,$00,$00,$0B,$04,$17 ; Morale 220/220, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 4,
                                   ; strength 23
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $9A,$12,$99,$00,$AC,$00,$00,$00 ; Carries: PHOTON (154) x18, LIGHT SABRE
                                       ; (153), LASER PACK-3 (172)
  DEFB $66,$04,$00        ; Arrives 2 turns after the defence lasers fall
                          ; (102), area top row 4, left column 0
  DEFB $F0,$F0,$00,$02,$01 ; Stamina 240/240, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $09,$04,$00        ; Arrival area 9 rows by 4 columns, flags 00000000
; Unit 211: OBIWAN KENOBI (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $10,$10,$22,$22,$0B ; Action points 16/16, constitution 34/34, wound
                           ; threshold 11
  DEFB $AA,$AA,$00,$00,$0B,$01,$18 ; Morale 170/170, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 1,
                                   ; strength 24
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$93,$0A,$A7,$00,$00,$00 ; Carries: LASER GUN (146) x6, LASER
                                       ; PISTOL (147) x10, LASER PACK-1 (167)
  DEFB $66,$04,$00        ; Arrives 2 turns after the defence lasers fall
                          ; (102), area top row 4, left column 0
  DEFB $B9,$B9,$00,$02,$01 ; Stamina 185/185, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $09,$04,$00        ; Arrival area 9 rows by 4 columns, flags 00000000
; Unit 212: JASPER PRUNE (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $13,$13,$1B,$1B,$09 ; Action points 19/19, constitution 27/27, wound
                           ; threshold 9
  DEFB $E6,$E6,$00,$00,$0B,$02,$11 ; Morale 230/230, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 2,
                                   ; strength 17
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$A4,$00,$00,$00,$00,$00 ; Carries: LASER GUN (146) x6, MEDI-
                                       ; PROBE (164)
  DEFB $00,$04,$00        ; Arrives turn 0, area top row 4, left column 0
  DEFB $AA,$AA,$00,$02,$01 ; Stamina 170/170, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $09,$04,$00        ; Arrival area 9 rows by 4 columns, flags 00000000
; Unit 213: NELSON SMITH (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $15,$15,$18,$18,$08 ; Action points 21/21, constitution 24/24, wound
                           ; threshold 8
  DEFB $C8,$C8,$00,$00,$0B,$00,$10 ; Morale 200/200, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 0,
                                   ; strength 16
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$A7,$00,$00,$00,$00,$00 ; Carries: LASER GUN (146) x6, LASER
                                       ; PACK-1 (167)
  DEFB $00,$04,$00        ; Arrives turn 0, area top row 4, left column 0
  DEFB $BE,$BE,$00,$02,$01 ; Stamina 190/190, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $09,$04,$00        ; Arrival area 9 rows by 4 columns, flags 00000000
; Unit 214: COMBAT DROID (Raider, combat droid).
  DEFB $05,$04,$08,$11,$A0,$01 ; Type 5, ammunition in use 4, value 8, size 17,
                               ; leaves COMBAT DROID (160), movement class 1
  DEFB $14,$14,$32,$32,$0A ; Action points 20/20, constitution 50/50, wound
                           ; threshold 10
  DEFB $FF,$FF,$0C,$01,$0B,$00,$6E ; Morale 255/255, armour 12, damage class 1,
                                   ; unarmed damage 11, weapon skill 0,
                                   ; strength 110
  DEFB $00,$98,$00        ; Side 0, object in use BLAST TORCH (152), map code
                          ; under it 0
  DEFB $98,$04,$00,$00,$00,$00,$00,$00 ; Carries: BLAST TORCH (152) x4
  DEFB $00,$04,$00        ; Arrives turn 0, area top row 4, left column 0
  DEFB $BE,$BE,$00,$04,$FF ; Stamina 190/190, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $09,$04,$0F        ; Arrival area 9 rows by 4 columns, flags 00001111
; Unit 215: ZEERA CAMAY (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $13,$13,$1C,$1C,$0A ; Action points 19/19, constitution 28/28, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$00,$0B,$07,$13 ; Morale 250/250, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 7,
                                   ; strength 19
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $9A,$12,$AC,$00,$99,$00,$00,$00 ; Carries: PHOTON (154) x18, LASER
                                       ; PACK-3 (172), LIGHT SABRE (153)
  DEFB $68,$26,$33        ; Arrives 4 turns after the defence lasers fall
                          ; (104), area top row 38, left column 51
  DEFB $C8,$C8,$00,$02,$01 ; Stamina 200/200, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$09,$00        ; Arrival area 5 rows by 9 columns, flags 00000000
; Unit 216: SLARTY BARTFAST (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $11,$11,$1D,$1D,$0A ; Action points 17/17, constitution 29/29, wound
                           ; threshold 10
  DEFB $AF,$AF,$00,$00,$0B,$00,$15 ; Morale 175/175, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 0,
                                   ; strength 21
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$A7,$00,$A7,$00,$00,$00 ; Carries: LASER GUN (146) x6, LASER
                                       ; PACK-1 (167), LASER PACK-1 (167)
  DEFB $00,$26,$33        ; Arrives turn 0, area top row 38, left column 51
  DEFB $A5,$A5,$00,$02,$01 ; Stamina 165/165, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$09,$00        ; Arrival area 5 rows by 9 columns, flags 00000000
; Unit 217: DON CALONI (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $17,$17,$1B,$1B,$09 ; Action points 23/23, constitution 27/27, wound
                           ; threshold 9
  DEFB $E6,$E6,$00,$00,$0B,$01,$14 ; Morale 230/230, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 1,
                                   ; strength 20
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$99,$00,$A7,$00,$00,$00 ; Carries: LASER GUN (146) x6, LIGHT
                                       ; SABRE (153), LASER PACK-1 (167)
  DEFB $00,$26,$33        ; Arrives turn 0, area top row 38, left column 51
  DEFB $C3,$C3,$00,$02,$01 ; Stamina 195/195, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$09,$00        ; Arrival area 5 rows by 9 columns, flags 00000000
; Unit 218: RITA RUMPOLE (Raider, human).
  DEFB $00,$00,$0C,$08,$9B,$00 ; Type 0, ammunition in use 0, value 12, size 8,
                               ; leaves DEAD BODY (155), movement class 0
  DEFB $18,$18,$1A,$1A,$08 ; Action points 24/24, constitution 26/26, wound
                           ; threshold 8
  DEFB $CD,$CD,$00,$00,$0B,$02,$12 ; Morale 205/205, armour 0, damage class 0,
                                   ; unarmed damage 11, weapon skill 2,
                                   ; strength 18
  DEFB $00,$00,$00        ; Side 0, object in use nothing, map code under it 0
  DEFB $92,$06,$99,$00,$A7,$00,$00,$00 ; Carries: LASER GUN (146) x6, LIGHT
                                       ; SABRE (153), LASER PACK-1 (167)
  DEFB $00,$26,$33        ; Arrives turn 0, area top row 38, left column 51
  DEFB $C3,$C3,$00,$02,$01 ; Stamina 195/195, action points spent 0, stamina
                           ; cost divisor 2, recovery divisor 1
  DEFB $05,$09,$00        ; Arrival area 5 rows by 9 columns, flags 00000000
; Unit 219: COMBAT DROID (Raider, combat droid).
  DEFB $05,$04,$08,$11,$A0,$01 ; Type 5, ammunition in use 4, value 8, size 17,
                               ; leaves COMBAT DROID (160), movement class 1
  DEFB $14,$14,$32,$32,$0A ; Action points 20/20, constitution 50/50, wound
                           ; threshold 10
  DEFB $FF,$FF,$0C,$01,$0B,$00,$6E ; Morale 255/255, armour 12, damage class 1,
                                   ; unarmed damage 11, weapon skill 0,
                                   ; strength 110
  DEFB $00,$98,$00        ; Side 0, object in use BLAST TORCH (152), map code
                          ; under it 0
  DEFB $98,$04,$00,$00,$00,$00,$00,$00 ; Carries: BLAST TORCH (152) x4
  DEFB $00,$26,$33        ; Arrives turn 0, area top row 38, left column 51
  DEFB $BE,$BE,$00,$04,$FF ; Stamina 190/190, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $05,$09,$0F        ; Arrival area 5 rows by 9 columns, flags 00001111
; Unit 220: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$C9 ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 1
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$05,$10        ; Arrives turn 0, area top row 5, left column 16
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $01,$0D,$0F        ; Arrival area 1 rows by 13 columns, flags 00001111
; Unit 221: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$C9 ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 1
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 222: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$C9 ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 1
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$1E,$13        ; Arrives turn 0, area top row 30, left column 19
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $02,$12,$0F        ; Arrival area 2 rows by 18 columns, flags 00001111
; Unit 223: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CB ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 3
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$1E,$1C        ; Arrives turn 0, area top row 30, left column 28
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $10,$13,$0F        ; Arrival area 16 rows by 19 columns, flags 00001111
; Unit 224: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CA ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 2
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0E,$20,$0F        ; Arrival area 14 rows by 32 columns, flags 00001111
; Unit 225: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CA ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 2
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$03,$3D        ; Arrives turn 0, area top row 3, left column 61
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $2B,$11,$0F        ; Arrival area 43 rows by 17 columns, flags 00001111
; Unit 226: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CC ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 227: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CC ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$03,$34        ; Arrives turn 0, area top row 3, left column 52
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $01,$18,$0F        ; Arrival area 1 rows by 24 columns, flags 00001111
; Unit 228: SENTRY DROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CD ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 5
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$08,$22        ; Arrives turn 0, area top row 8, left column 34
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $08,$0A,$0F        ; Arrival area 8 rows by 10 columns, flags 00001111
; Unit 229: ANDROID (Operative, sentry droid).
  DEFB $01,$FF,$08,$0F,$9C,$01 ; Type 1, ammunition in use 255, value 8, size
                               ; 15, leaves SENTRY DROID (156), movement class
                               ; 1
  DEFB $0C,$0C,$32,$32,$08 ; Action points 12/12, constitution 50/50, wound
                           ; threshold 8
  DEFB $FF,$FF,$04,$01,$00,$00,$CD ; Morale 255/255, armour 4, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 5
  DEFB $01,$94,$00        ; Side 1, object in use LASER HEAD (148), map code
                          ; under it 0
  DEFB $94,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER HEAD (148) x255
  DEFB $00,$15,$1D        ; Arrives turn 0, area top row 21, left column 29
  DEFB $C8,$C5,$00,$04,$FF ; Stamina 197/200, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $05,$0C,$0F        ; Arrival area 5 rows by 12 columns, flags 00001111
; Unit 230: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$C9 ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 1
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 231: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$C9 ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 1
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$0B,$10        ; Arrives turn 0, area top row 11, left column 16
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $01,$0D,$0F        ; Arrival area 1 rows by 13 columns, flags 00001111
; Unit 232: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$C9 ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 1
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$22,$17        ; Arrives turn 0, area top row 34, left column 23
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $01,$05,$0F        ; Arrival area 1 rows by 5 columns, flags 00001111
; Unit 233: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$C9 ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 1
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$1E,$13        ; Arrives turn 0, area top row 30, left column 19
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $02,$12,$0F        ; Arrival area 2 rows by 18 columns, flags 00001111
; Unit 234: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$CB ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 3
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$1E,$1C        ; Arrives turn 0, area top row 30, left column 28
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $10,$13,$0F        ; Arrival area 16 rows by 19 columns, flags 00001111
; Unit 235: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$CA ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 2
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $0E,$20,$0F        ; Arrival area 14 rows by 32 columns, flags 00001111
; Unit 236: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$CA ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 2
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $0E,$20,$0F        ; Arrival area 14 rows by 32 columns, flags 00001111
; Unit 237: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$CC ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 4
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 238: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$CC ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 4
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $01,$1F,$0F        ; Arrival area 1 rows by 31 columns, flags 00001111
; Unit 239: ANDROID (Operative, android).
  DEFB $02,$FF,$0C,$05,$9D,$01 ; Type 2, ammunition in use 255, value 12, size
                               ; 5, leaves ANDROID (157), movement class 1
  DEFB $12,$12,$24,$24,$0A ; Action points 18/18, constitution 36/36, wound
                           ; threshold 10
  DEFB $FA,$FA,$00,$01,$00,$03,$CD ; Morale 250/250, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 3, AI group
                                   ; 5
  DEFB $01,$93,$00        ; Side 1, object in use LASER PISTOL (147), map code
                          ; under it 0
  DEFB $93,$FF,$00,$00,$00,$00,$00,$00 ; Carries: LASER PISTOL (147) x255
  DEFB $00,$08,$22        ; Arrives turn 0, area top row 8, left column 34
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $08,$0A,$0F        ; Arrival area 8 rows by 10 columns, flags 00001111
; Unit 240: ANDROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$C9 ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 1
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 241: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$1E,$13        ; Arrives turn 0, area top row 30, left column 19
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $02,$12,$0F        ; Arrival area 2 rows by 18 columns, flags 00001111
; Unit 242: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$07,$1A        ; Arrives turn 0, area top row 7, left column 26
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $03,$05,$0F        ; Arrival area 3 rows by 5 columns, flags 00001111
; Unit 243: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CB ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 3
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$1E,$1C        ; Arrives turn 0, area top row 30, left column 28
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $10,$13,$0F        ; Arrival area 16 rows by 19 columns, flags 00001111
; Unit 244: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CA ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 2
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0E,$20,$0F        ; Arrival area 14 rows by 32 columns, flags 00001111
; Unit 245: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$03,$3D        ; Arrives turn 0, area top row 3, left column 61
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $2B,$11,$0F        ; Arrival area 43 rows by 17 columns, flags 00001111
; Unit 246: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 247: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$03,$34        ; Arrives turn 0, area top row 3, left column 52
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $01,$18,$0F        ; Arrival area 1 rows by 24 columns, flags 00001111
; Unit 248: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$1F,$2D        ; Arrives turn 0, area top row 31, left column 45
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $01,$1F,$0F        ; Arrival area 1 rows by 31 columns, flags 00001111
; Unit 249: PATROL DROID (Operative, patrol droid).
  DEFB $04,$FF,$08,$03,$9F,$02 ; Type 4, ammunition in use 255, value 8, size
                               ; 3, leaves PATROL DROID (159), movement class 2
  DEFB $18,$18,$08,$08,$02 ; Action points 24/24, constitution 8/8, wound
                           ; threshold 2
  DEFB $FF,$FF,$00,$01,$00,$00,$CC ; Morale 255/255, armour 0, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$97,$00        ; Side 1, object in use ZEEKER (151), map code under
                          ; it 0
  DEFB $97,$FF,$00,$00,$00,$00,$00,$00 ; Carries: ZEEKER (151) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $DC,$CE,$00,$04,$FF ; Stamina 206/220, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 255
  DEFB $01,$1F,$0F        ; Arrival area 1 rows by 31 columns, flags 00001111
; Unit 250: MASTER DROID (Operative, master droid).
  DEFB $03,$FF,$18,$05,$9E,$01 ; Type 3, ammunition in use 255, value 24, size
                               ; 5, leaves MASTER DROID (158), movement class 1
  DEFB $0A,$0A,$78,$78,$28 ; Action points 10/10, constitution 120/120, wound
                           ; threshold 40
  DEFB $FA,$FA,$08,$01,$00,$00,$C9 ; Morale 250/250, armour 8, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 1
  DEFB $01,$95,$00        ; Side 1, object in use PISTOL (149), map code under
                          ; it 0
  DEFB $95,$FF,$00,$00,$00,$00,$00,$00 ; Carries: PISTOL (149) x255
  DEFB $00,$0D,$0B        ; Arrives turn 0, area top row 13, left column 11
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $0B,$12,$0F        ; Arrival area 11 rows by 18 columns, flags 00001111
; Unit 251: MASTER DROID (Operative, master droid).
  DEFB $03,$FF,$18,$05,$9E,$01 ; Type 3, ammunition in use 255, value 24, size
                               ; 5, leaves MASTER DROID (158), movement class 1
  DEFB $0A,$0A,$78,$78,$28 ; Action points 10/10, constitution 120/120, wound
                           ; threshold 40
  DEFB $FA,$FA,$08,$01,$00,$00,$CA ; Morale 250/250, armour 8, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 2
  DEFB $01,$95,$00        ; Side 1, object in use PISTOL (149), map code under
                          ; it 0
  DEFB $95,$FF,$00,$00,$00,$00,$00,$00 ; Carries: PISTOL (149) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $0E,$20,$0F        ; Arrival area 14 rows by 32 columns, flags 00001111
; Unit 252: MASTER DROID (Operative, master droid).
  DEFB $03,$FF,$18,$05,$9E,$01 ; Type 3, ammunition in use 255, value 24, size
                               ; 5, leaves MASTER DROID (158), movement class 1
  DEFB $0A,$0A,$78,$78,$28 ; Action points 10/10, constitution 120/120, wound
                           ; threshold 40
  DEFB $FA,$FA,$08,$01,$00,$00,$CC ; Morale 250/250, armour 8, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 4
  DEFB $01,$95,$00        ; Side 1, object in use PISTOL (149), map code under
                          ; it 0
  DEFB $95,$FF,$00,$00,$00,$00,$00,$00 ; Carries: PISTOL (149) x255
  DEFB $00,$0D,$2D        ; Arrives turn 0, area top row 13, left column 45
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $01,$1F,$0F        ; Arrival area 1 rows by 31 columns, flags 00001111
; Unit 253: MASTER DROID (Operative, master droid).
  DEFB $03,$FF,$18,$05,$9E,$01 ; Type 3, ammunition in use 255, value 24, size
                               ; 5, leaves MASTER DROID (158), movement class 1
  DEFB $0A,$0A,$78,$78,$28 ; Action points 10/10, constitution 120/120, wound
                           ; threshold 40
  DEFB $FA,$FA,$08,$01,$00,$00,$CD ; Morale 250/250, armour 8, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 5
  DEFB $01,$95,$00        ; Side 1, object in use PISTOL (149), map code under
                          ; it 0
  DEFB $95,$FF,$00,$00,$00,$00,$00,$00 ; Carries: PISTOL (149) x255
  DEFB $00,$08,$22        ; Arrives turn 0, area top row 8, left column 34
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $08,$0A,$0F        ; Arrival area 8 rows by 10 columns, flags 00001111
; Unit 254: MASTER DROID (Operative, master droid).
  DEFB $03,$FF,$18,$05,$9E,$01 ; Type 3, ammunition in use 255, value 24, size
                               ; 5, leaves MASTER DROID (158), movement class 1
  DEFB $0A,$0A,$78,$78,$28 ; Action points 10/10, constitution 120/120, wound
                           ; threshold 40
  DEFB $FA,$FA,$08,$01,$00,$00,$CD ; Morale 250/250, armour 8, damage class 1,
                                   ; unarmed damage 0, weapon skill 0, AI group
                                   ; 5
  DEFB $01,$95,$00        ; Side 1, object in use PISTOL (149), map code under
                          ; it 0
  DEFB $95,$FF,$00,$00,$00,$00,$00,$00 ; Carries: PISTOL (149) x255
  DEFB $00,$08,$22        ; Arrives turn 0, area top row 8, left column 34
  DEFB $FA,$FA,$00,$04,$01 ; Stamina 250/250, action points spent 0, stamina
                           ; cost divisor 4, recovery divisor 1
  DEFB $08,$0A,$0F        ; Arrival area 8 rows by 10 columns, flags 00001111

; Leftover bytes
;
; Nothing uses these 40 bytes, where a record for unit 255 would go. The second
; half is a piece of code from another version of the program: the stamina
; routine at 6211, assembled for other addresses; see the page of Julian
; Gollop's own names.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$22,$DD,$7E,$22
  DEFB $DD,$46,$23,$CD,$F2,$F5,$79,$ED
  DEFB $44,$32,$CC,$9C,$3A,$CA,$9C,$DD

; Screen line address table
;
; Used by the routine at 7C92. The screen address of the first byte inside the
; border on each of the 176 pixel rows of the map window.
  DEFW $4021,$4121,$4221,$4321
  DEFW $4421,$4521,$4621,$4721
  DEFW $4041,$4141,$4241,$4341
  DEFW $4441,$4541,$4641,$4741
  DEFW $4061,$4161,$4261,$4361
  DEFW $4461,$4561,$4661,$4761
  DEFW $4081,$4181,$4281,$4381
  DEFW $4481,$4581,$4681,$4781
  DEFW $40A1,$41A1,$42A1,$43A1
  DEFW $44A1,$45A1,$46A1,$47A1
  DEFW $40C1,$41C1,$42C1,$43C1
  DEFW $44C1,$45C1,$46C1,$47C1
  DEFW $40E1,$41E1,$42E1,$43E1
  DEFW $44E1,$45E1,$46E1,$47E1
  DEFW $4801,$4901,$4A01,$4B01
  DEFW $4C01,$4D01,$4E01,$4F01
  DEFW $4821,$4921,$4A21,$4B21
  DEFW $4C21,$4D21,$4E21,$4F21
  DEFW $4841,$4941,$4A41,$4B41
  DEFW $4C41,$4D41,$4E41,$4F41
  DEFW $4861,$4961,$4A61,$4B61
  DEFW $4C61,$4D61,$4E61,$4F61
  DEFW $4881,$4981,$4A81,$4B81
  DEFW $4C81,$4D81,$4E81,$4F81
  DEFW $48A1,$49A1,$4AA1,$4BA1
  DEFW $4CA1,$4DA1,$4EA1,$4FA1
  DEFW $48C1,$49C1,$4AC1,$4BC1
  DEFW $4CC1,$4DC1,$4EC1,$4FC1
  DEFW $48E1,$49E1,$4AE1,$4BE1
  DEFW $4CE1,$4DE1,$4EE1,$4FE1
  DEFW $5001,$5101,$5201,$5301
  DEFW $5401,$5501,$5601,$5701
  DEFW $5021,$5121,$5221,$5321
  DEFW $5421,$5521,$5621,$5721
  DEFW $5041,$5141,$5241,$5341
  DEFW $5441,$5541,$5641,$5741
  DEFW $5061,$5161,$5261,$5361
  DEFW $5461,$5561,$5661,$5761
  DEFW $5081,$5181,$5281,$5381
  DEFW $5481,$5581,$5681,$5781
  DEFW $50A1,$51A1,$52A1,$53A1
  DEFW $54A1,$55A1,$56A1,$57A1
  DEFW $50C1,$51C1,$52C1,$53C1
  DEFW $54C1,$55C1,$56C1,$57C1
  DEFS $08

; Font
;
; Used by the routine at 8824 (CHARS is set to BF30, 256 bytes before this
; block). Characters 32 to 127.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; space
  DEFB $00,$18,$18,$18,$00,$18,$18,$00 ; '!'
  DEFB $00,$66,$66,$66,$00,$00,$00,$00 ; '"'
  DEFB $00,$24,$7E,$24,$24,$7E,$24,$00 ; '#'
  DEFB $00,$08,$7E,$68,$7E,$0A,$7E,$08 ; '$'
  DEFB $00,$62,$64,$08,$10,$26,$46,$00 ; '%'
  DEFB $00,$10,$28,$10,$2A,$44,$3A,$00 ; '&'
  DEFB $00,$08,$10,$00,$00,$00,$00,$00 ; '''
  DEFB $00,$06,$0C,$0C,$0C,$0C,$06,$00 ; '('
  DEFB $00,$60,$30,$30,$30,$30,$60,$00 ; ')'
  DEFB $00,$00,$24,$18,$7E,$18,$24,$00 ; '*'
  DEFB $00,$00,$18,$18,$7E,$18,$18,$00 ; '+'
  DEFB $00,$00,$00,$00,$00,$18,$18,$30 ; ','
  DEFB $00,$00,$00,$00,$7E,$00,$00,$00 ; '-'
  DEFB $00,$00,$00,$00,$00,$18,$18,$00 ; '.'
  DEFB $01,$03,$06,$0C,$18,$30,$60,$40 ; '/'
  DEFB $00,$3C,$66,$6E,$76,$66,$3C,$00 ; '0'
  DEFB $00,$18,$38,$18,$18,$18,$3C,$00 ; '1'
  DEFB $00,$3C,$66,$06,$3C,$60,$7E,$00 ; '2'
  DEFB $00,$3C,$66,$0C,$06,$66,$3C,$00 ; '3'
  DEFB $00,$0C,$1C,$2C,$4C,$7E,$0C,$00 ; '4'
  DEFB $00,$7E,$60,$7C,$06,$66,$3C,$00 ; '5'
  DEFB $00,$3C,$60,$7C,$66,$66,$3C,$00 ; '6'
  DEFB $00,$7E,$06,$04,$08,$18,$18,$00 ; '7'
  DEFB $00,$3C,$66,$3C,$66,$66,$3C,$00 ; '8'
  DEFB $00,$3C,$66,$66,$3E,$06,$3C,$00 ; '9'
  DEFB $00,$18,$18,$00,$00,$18,$18,$00 ; ':'
  DEFB $00,$18,$18,$00,$00,$18,$18,$30 ; ';'
  DEFB $00,$04,$0C,$18,$30,$18,$0C,$04 ; '<'
  DEFB $00,$00,$00,$7E,$00,$7E,$00,$00 ; '='
  DEFB $00,$20,$30,$18,$0C,$18,$30,$20 ; '>'
  DEFB $00,$3C,$66,$0C,$18,$00,$18,$00 ; '?'
  DEFB $00,$3C,$4A,$56,$5E,$40,$3C,$00 ; '@'
  DEFB $00,$3C,$66,$66,$7E,$66,$66,$00 ; 'A'
  DEFB $00,$7C,$66,$7C,$66,$66,$7C,$00 ; 'B'
  DEFB $00,$3C,$66,$60,$60,$66,$3C,$00 ; 'C'
  DEFB $00,$78,$6C,$66,$66,$6C,$78,$00 ; 'D'
  DEFB $00,$7E,$60,$7C,$60,$60,$7E,$00 ; 'E'
  DEFB $00,$7E,$60,$7C,$60,$60,$60,$00 ; 'F'
  DEFB $00,$3C,$66,$60,$6E,$66,$3C,$00 ; 'G'
  DEFB $00,$66,$66,$7E,$66,$66,$66,$00 ; 'H'
  DEFB $00,$3C,$18,$18,$18,$18,$3C,$00 ; 'I'
  DEFB $00,$06,$06,$06,$06,$66,$3C,$00 ; 'J'
  DEFB $00,$64,$68,$70,$68,$64,$62,$00 ; 'K'
  DEFB $00,$60,$60,$60,$60,$60,$7E,$00 ; 'L'
  DEFB $00,$66,$7E,$66,$66,$66,$66,$00 ; 'M'
  DEFB $00,$46,$66,$76,$6E,$66,$62,$00 ; 'N'
  DEFB $00,$3C,$66,$66,$66,$66,$3C,$00 ; 'O'
  DEFB $00,$7C,$66,$66,$7C,$60,$60,$00 ; 'P'
  DEFB $00,$3C,$66,$66,$66,$66,$3C,$06 ; 'Q'
  DEFB $00,$7C,$66,$66,$7C,$6C,$66,$00 ; 'R'
  DEFB $00,$3C,$60,$3C,$06,$66,$3C,$00 ; 'S'
  DEFB $00,$7E,$18,$18,$18,$18,$18,$00 ; 'T'
  DEFB $00,$66,$66,$66,$66,$66,$3C,$00 ; 'U'
  DEFB $00,$66,$66,$66,$66,$24,$18,$00 ; 'V'
  DEFB $00,$66,$66,$66,$66,$7E,$66,$00 ; 'W'
  DEFB $00,$C6,$6C,$38,$38,$6C,$C6,$00 ; 'X'
  DEFB $00,$42,$24,$18,$18,$18,$18,$00 ; 'Y'
  DEFB $00,$7E,$0C,$08,$10,$30,$7E,$00 ; 'Z'
  DEFB $00,$0E,$0C,$0C,$0C,$0C,$0E,$00 ; '['
  DEFB $80,$C0,$60,$30,$18,$0C,$06,$02 ; '\'
  DEFB $00,$70,$30,$30,$30,$30,$70,$00 ; ']'
  DEFB $00,$18,$3C,$5A,$18,$18,$18,$00 ; '^'
  DEFB $00,$00,$00,$00,$00,$00,$00,$FF ; '_'
  DEFB $00,$1C,$32,$78,$30,$30,$7E,$00 ; '`'
  DEFB $00,$00,$38,$0C,$3C,$6C,$3C,$00 ; 'a'
  DEFB $00,$60,$60,$78,$6C,$6C,$78,$00 ; 'b'
  DEFB $00,$00,$3C,$60,$60,$60,$3C,$00 ; 'c'
  DEFB $00,$0C,$0C,$3C,$6C,$6C,$3C,$00 ; 'd'
  DEFB $00,$00,$38,$6C,$78,$60,$38,$00 ; 'e'
  DEFB $00,$1C,$30,$38,$30,$30,$30,$00 ; 'f'
  DEFB $00,$00,$38,$6C,$6C,$3C,$0C,$38 ; 'g'
  DEFB $00,$60,$60,$78,$6C,$6C,$6C,$00 ; 'h'
  DEFB $00,$18,$00,$38,$18,$18,$3C,$00 ; 'i'
  DEFB $00,$0C,$00,$0C,$0C,$0C,$6C,$38 ; 'j'
  DEFB $00,$60,$64,$68,$70,$68,$64,$00 ; 'k'
  DEFB $00,$30,$30,$30,$30,$30,$18,$00 ; 'l'
  DEFB $00,$00,$EC,$D6,$D6,$D6,$D6,$00 ; 'm'
  DEFB $00,$00,$78,$6C,$6C,$6C,$6C,$00 ; 'n'
  DEFB $00,$00,$38,$6C,$6C,$6C,$38,$00 ; 'o'
  DEFB $00,$00,$78,$6C,$6C,$78,$60,$60 ; 'p'
  DEFB $00,$00,$3C,$6C,$6C,$3C,$0C,$0C ; 'q'
  DEFB $00,$00,$78,$64,$60,$60,$60,$00 ; 'r'
  DEFB $00,$00,$38,$60,$38,$0C,$78,$00 ; 's'
  DEFB $00,$30,$7C,$30,$30,$30,$1C,$00 ; 't'
  DEFB $00,$00,$6C,$6C,$6C,$6C,$38,$00 ; 'u'
  DEFB $00,$00,$6C,$6C,$6C,$28,$10,$00 ; 'v'
  DEFB $00,$00,$D6,$D6,$D6,$D6,$6C,$00 ; 'w'
  DEFB $00,$00,$44,$28,$10,$28,$44,$00 ; 'x'
  DEFB $00,$00,$6C,$6C,$6C,$3C,$0C,$38 ; 'y'
  DEFB $00,$00,$7C,$18,$10,$30,$7C,$00 ; 'z'
  DEFB $00,$06,$0C,$0C,$18,$0C,$0C,$06 ; '{'
  DEFB $00,$18,$18,$18,$18,$18,$18,$00 ; '|'
  DEFB $00,$60,$30,$30,$18,$30,$30,$60 ; '}'
  DEFB $00,$14,$28,$00,$00,$00,$00,$00 ; '~'
  DEFB $3C,$42,$99,$A1,$A1,$99,$42,$3C ; copyright sign
  DEFS $20

; Map
;
; Used by many routines (8424 finds a cell). 50 rows of 80 cells, one map code
; per cell: 0 floor, 1 to 141 terrain, 146 to 174 objects, 200 to 254 units. At
; load time the map holds no units; they are placed when they arrive (9E63).
;
; Julian Gollop's own label for this table was MAP (see his names).
;
; Row 0.
  DEFB $00,$00,$00,$00,$00,$39,$3A,$00
  DEFB $00,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$00,$00,$39,$3A,$00,$00,$00
  DEFB $00,$3B,$3C,$00,$00,$00,$00,$38
  DEFB $39,$3A,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$38,$00,$00,$00,$00
  DEFB $00,$00,$39,$3A,$00,$00,$00,$38
  DEFB $00,$00,$00,$00,$39,$3A,$3B,$3C
  DEFB $00,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
; Row 1.
  DEFB $00,$00,$00,$00,$65,$00,$00,$00
  DEFB $65,$00,$00,$00,$38,$00,$00,$00
  DEFB $00,$38,$00,$00,$00,$00,$00,$00
  DEFB $00,$39,$3A,$00,$38,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$00,$00,$00,$3B,$3C,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$38,$00,$00,$00,$00,$39,$3A
  DEFB $00,$00,$3B,$3C,$00,$00,$00,$00
  DEFB $38,$00,$00,$00,$00,$00,$38,$00
; Row 2.
  DEFB $00,$3B,$3C,$00,$00,$00,$65,$00
  DEFB $00,$00,$0A,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$02,$02,$02,$02
  DEFB $0B,$00,$00,$3B,$3C,$00,$00,$00
  DEFB $00,$00,$00,$00,$39,$3A,$00,$00
  DEFB $00,$00,$00,$0A,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$0B,$00,$00,$00
; Row 3.
  DEFB $00,$39,$3A,$00,$38,$00,$00,$00
  DEFB $65,$00,$01,$00,$00,$00,$00,$00
  DEFB $00,$65,$00,$00,$00,$00,$65,$00
  DEFB $00,$65,$00,$00,$00,$00,$00,$00
  DEFB $01,$00,$00,$39,$3A,$00,$00,$00
  DEFB $00,$3B,$3C,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$01,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$01,$00,$00,$00
; Row 4.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$00,$65,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$65,$00,$00
  DEFB $01,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$39,$3A,$00,$00,$00,$38,$00
  DEFB $3B,$3C,$00,$01,$00,$1C,$21,$41
  DEFB $21,$19,$19,$19,$19,$19,$19,$19
  DEFB $19,$19,$19,$19,$21,$19,$19,$41
  DEFB $19,$19,$1D,$00,$01,$00,$3B,$3C
; Row 5.
  DEFB $00,$00,$38,$00,$00,$00,$00,$3B
  DEFB $3C,$00,$01,$00,$00,$00,$00,$00
  DEFB $00,$64,$00,$64,$00,$64,$00,$64
  DEFB $00,$00,$00,$65,$00,$00,$00,$00
  DEFB $03,$02,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$05,$00,$20,$1E,$00
  DEFB $34,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$86,$89,$00,$00
  DEFB $00,$8B,$1A,$00,$01,$00,$39,$3A
; Row 6.
  DEFB $00,$00,$00,$00,$00,$04,$02,$02
  DEFB $02,$07,$0C,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$35,$00,$00
  DEFB $34,$00,$80,$7F,$00,$00,$1C,$19
  DEFB $21,$19,$29,$00,$1A,$00,$00,$00
  DEFB $00,$A4,$1A,$00,$01,$00,$00,$00
; Row 7.
  DEFB $00,$00,$00,$00,$00,$3D,$00,$00
  DEFB $00,$3D,$00,$00,$00,$00,$00,$59
  DEFB $5C,$5C,$5C,$5C,$5C,$5C,$5C,$5C
  DEFB $5C,$5F,$00,$60,$00,$00,$00,$00
  DEFB $1C,$19,$19,$19,$19,$19,$19,$19
  DEFB $19,$19,$19,$43,$21,$19,$19,$19
  DEFB $43,$19,$19,$1D,$00,$35,$00,$00
  DEFB $40,$00,$00,$00,$00,$1C,$1F,$16
  DEFB $0D,$0B,$1A,$00,$86,$89,$00,$00
  DEFB $00,$44,$1A,$00,$03,$0B,$00,$00
; Row 8.
  DEFB $00,$00,$00,$00,$00,$3D,$00,$00
  DEFB $00,$3D,$00,$00,$00,$00,$00,$5A
  DEFB $5E,$5E,$5E,$5E,$5E,$5E,$5E,$5E
  DEFB $5E,$5E,$63,$00,$00,$00,$00,$65
  DEFB $1A,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$45,$48,$00
  DEFB $00,$00,$49,$1A,$00,$35,$00,$00
  DEFB $34,$00,$80,$7F,$00,$40,$00,$7E
  DEFB $7D,$0F,$22,$00,$20,$19,$8A,$8A
  DEFB $8A,$8A,$22,$00,$00,$4E,$00,$00
; Row 9.
  DEFB $00,$00,$00,$00,$00,$3D,$00,$00
  DEFB $00,$3D,$00,$00,$00,$00,$00,$5B
  DEFB $5D,$5D,$5D,$5D,$5D,$5D,$5D,$5D
  DEFB $5D,$62,$00,$61,$00,$00,$00,$00
  DEFB $1A,$00,$1C,$19,$19,$19,$41,$19
  DEFB $19,$19,$1D,$00,$00,$00,$00,$00
  DEFB $00,$00,$49,$1A,$00,$35,$00,$00
  DEFB $40,$00,$00,$00,$00,$1B,$21,$11
  DEFB $0E,$0C,$1A,$00,$1A,$44,$00,$00
  DEFB $00,$45,$1A,$00,$00,$01,$00,$00
; Row 10.
  DEFB $00,$00,$00,$00,$00,$03,$02,$02
  DEFB $02,$08,$0B,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $1A,$00,$1A,$45,$00,$00,$00,$00
  DEFB $00,$45,$1A,$00,$1A,$00,$00,$00
  DEFB $00,$00,$49,$1A,$00,$35,$00,$00
  DEFB $34,$00,$80,$7F,$00,$00,$1B,$19
  DEFB $1F,$19,$29,$00,$1A,$00,$00,$00
  DEFB $00,$00,$1A,$00,$00,$4E,$00,$00
; Row 11.
  DEFB $3C,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$00,$65,$00,$00
  DEFB $00,$64,$00,$64,$00,$64,$00,$64
  DEFB $00,$00,$00,$00,$65,$00,$00,$00
  DEFB $1A,$00,$1A,$00,$00,$00,$00,$00
  DEFB $00,$00,$1A,$00,$1A,$69,$6B,$6D
  DEFB $00,$6A,$6C,$1A,$00,$20,$1D,$00
  DEFB $34,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$69,$00,$00
  DEFB $00,$6C,$1A,$00,$04,$0C,$00,$00
; Row 12.
  DEFB $3A,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$00,$00,$00,$00
  DEFB $65,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $1A,$00,$1A,$00,$00,$00,$6F,$00
  DEFB $00,$00,$1A,$00,$20,$19,$19,$19
  DEFB $43,$19,$19,$1E,$00,$1B,$1F,$41
  DEFB $1F,$19,$19,$19,$19,$19,$19,$19
  DEFB $19,$19,$19,$19,$1F,$19,$19,$41
  DEFB $19,$19,$1E,$00,$01,$00,$00,$38
; Row 13.
  DEFB $00,$38,$00,$00,$00,$00,$00,$38
  DEFB $00,$00,$01,$00,$1C,$19,$19,$19
  DEFB $19,$19,$00,$19,$21,$19,$19,$19
  DEFB $1D,$00,$00,$00,$1C,$19,$19,$19
  DEFB $1E,$00,$40,$00,$00,$6E
  DEFB $72                ; Column 38: ISAAC computer (the Raiders win when it
                          ; is destroyed)
  DEFB $70
  DEFB $00,$00,$40,$00,$1A,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$03,$0B,$00,$00
; Row 14.
  DEFB $00,$00,$38,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$1A,$33,$00,$3F
  DEFB $00,$00,$00,$3F,$1A,$2D,$2D,$2D
  DEFB $1A,$00,$00,$00,$1A,$00,$00,$00
  DEFB $00,$00,$1A,$00,$00,$00,$71,$00
  DEFB $00,$00,$1A,$00,$20,$19,$19,$41
  DEFB $19,$21,$19,$19,$19,$19,$21,$19
  DEFB $41,$19,$19,$21,$19,$19,$19,$19
  DEFB $19,$19,$41,$19,$19,$19,$19,$19
  DEFB $19,$1D,$00,$00,$00,$4E,$00,$00
; Row 15.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$1A,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$2D
  DEFB $1A,$00,$00,$00,$1A,$00,$1C,$19
  DEFB $19,$19,$22,$00,$00,$00,$00,$00
  DEFB $00,$00,$1A,$00,$86,$81,$00,$00
  DEFB $82,$87,$83,$00,$00,$84,$24,$26
  DEFB $00,$00,$27,$25,$74,$75,$7C,$7C
  DEFB $7C,$7C,$7C,$7C,$7C,$7C,$7C,$74
  DEFB $75,$40,$00,$00,$00,$01,$00,$00
; Row 16.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$1A,$3F,$00,$00
  DEFB $00,$00,$A1,$00,$1A,$2D,$00,$00
  DEFB $00,$00,$00,$00,$1A,$00,$1A,$48
  DEFB $45,$00,$1A,$69,$6B,$6A,$6D,$6A
  DEFB $6B,$6C,$20,$41,$22,$00,$00,$00
  DEFB $00,$20,$19,$41,$19,$19,$22,$00
  DEFB $00,$00,$00,$1A,$76,$77,$7C,$7C
  DEFB $7C,$7C,$7C,$7C,$7C,$7C,$7C,$76
  DEFB $77,$1A,$00,$00,$00,$4E,$00,$00
; Row 17.
  DEFB $00,$00,$3B,$3C,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$1A,$33,$00,$00
  DEFB $2C,$00,$00,$33,$1A,$2D,$00,$2D
  DEFB $1A,$65,$00,$00,$1A,$00,$1A,$48
  DEFB $00,$46,$20,$19,$19,$19,$19,$19
  DEFB $21,$19,$1E,$00,$86,$81,$00,$00
  DEFB $82,$87,$4D,$00,$A1,$88,$24,$26
  DEFB $00,$00,$27,$25,$7C,$7C,$7B,$7B
  DEFB $73,$7A,$7C,$7A,$73,$7B,$7B,$7C
  DEFB $1C,$1F,$1D,$00,$04,$0C,$38,$00
; Row 18.
  DEFB $00,$00,$39,$3A,$00,$3B,$3C,$00
  DEFB $00,$00,$0F,$00,$1F,$19,$00,$19
  DEFB $19,$19,$00,$19,$1F,$19,$00,$19
  DEFB $1F,$19,$19,$00,$22,$00,$40,$00
  DEFB $00,$00,$1A,$00,$00,$00,$00,$00
  DEFB $1A,$4D,$00,$00,$1A,$00,$00,$00
  DEFB $00,$40,$00,$00,$00,$00,$40,$00
  DEFB $00,$00,$00,$1A,$7C,$7C,$7A,$7C
  DEFB $7C,$7C,$7C,$7C,$7C,$7C,$7A,$7C
  DEFB $40,$00,$1A,$00,$01,$38,$00,$00
; Row 19.
  DEFB $00,$00,$00,$00,$00,$39,$3A,$00
  DEFB $00,$00,$01,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$00,$1A,$47
  DEFB $00,$44,$1A,$00,$00,$00,$00,$00
  DEFB $42,$00,$00,$46,$86,$81,$00,$00
  DEFB $82,$87,$47,$47,$85,$46,$24,$26
  DEFB $00,$00,$27,$25,$7C,$7C,$73,$7C
  DEFB $7C,$79,$7C,$79,$7C,$7C,$73,$7C
  DEFB $1B,$21,$1E,$00,$03,$0B,$00,$00
; Row 20.
  DEFB $00,$00,$00,$00,$00,$00,$00,$38
  DEFB $00,$00,$0F,$00,$21,$19,$00,$19
  DEFB $21,$19,$00,$19,$21,$19,$00,$19
  DEFB $21,$00,$21,$00,$23,$41,$1F,$19
  DEFB $19,$19,$1F,$21,$19,$19,$19,$19
  DEFB $1F,$21,$19,$19,$1F,$19,$19,$41
  DEFB $19,$1F,$19,$19,$19,$19,$1F,$19
  DEFB $41,$19,$19,$22,$7C,$7C,$7B,$7C
  DEFB $79,$7C,$7C,$7C,$79,$7C,$7B,$7C
  DEFB $7C,$1A,$00,$00,$00,$4E,$00,$00
; Row 21.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$01,$00,$1A,$00,$00,$00
  DEFB $1A,$00,$00,$00,$1A,$00,$00,$00
  DEFB $24,$28,$00,$00,$1A,$00,$4C,$4C
  DEFB $4C,$4C,$00,$40,$00,$00,$00,$00
  DEFB $00,$42,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$1A,$7C,$7C,$7C,$7C
  DEFB $7C,$7C,$78,$7C,$7C,$7C,$7C,$7C
  DEFB $7C,$40,$00,$00,$00,$01,$00,$00
; Row 22.
  DEFB $00,$3B,$3C,$00,$00,$00,$00,$00
  DEFB $04,$02,$05,$00,$1A,$30,$31,$00
  DEFB $1A,$00,$00,$00,$1A,$30,$31,$00
  DEFB $20,$19,$22,$00,$1A,$00,$4C,$4C
  DEFB $4C,$4C,$00,$20,$19,$19,$41,$19
  DEFB $19,$22,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$40,$7C,$7C,$7B,$7C
  DEFB $79,$7C,$7C,$7C,$79,$7C,$7B,$7C
  DEFB $7C,$1A,$00,$00,$00,$4E,$00,$00
; Row 23.
  DEFB $00,$39,$3A,$00,$00,$00,$00,$00
  DEFB $01,$29,$00,$00,$1A,$2E,$2F,$00
  DEFB $1A,$00,$30,$31,$1A,$2E,$2F,$00
  DEFB $24,$28,$00,$00,$1A,$00,$00,$00
  DEFB $00,$00,$00,$1A,$44,$00,$00,$00
  DEFB $49,$1A,$00,$00,$4F,$50,$51,$00
  DEFB $00,$4F,$50,$51,$00,$00,$4F,$50
  DEFB $51,$00,$00,$1A,$7C,$7C,$73,$7C
  DEFB $7C,$79,$7C,$79,$7C,$7C,$73,$7C
  DEFB $1C,$1F,$1D,$00,$04,$0C,$00,$3B
; Row 24.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $03,$06,$00,$00,$1A,$00,$00,$00
  DEFB $1A,$00,$2E,$2F,$1A,$00,$00,$00
  DEFB $20,$00,$1E,$00,$1A,$00,$4C,$4C
  DEFB $4C,$4C,$4C,$1A,$44,$00,$00,$00
  DEFB $00,$1A,$00,$00,$56,$57,$52,$58
  DEFB $00,$56,$57,$52,$58,$00,$56,$57
  DEFB $52,$58,$00,$1A,$7C,$7C,$7A,$7C
  DEFB $7C,$7C,$7C,$7C,$7C,$7C,$7A,$7C
  DEFB $40,$A6,$1A,$00,$01,$00,$00,$39
; Row 25.
  DEFB $00,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$01,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$00,$4C,$4C
  DEFB $4C,$4C,$4C,$1A,$00,$4B,$4B,$4B
  DEFB $4B,$1A,$00,$00,$55,$54,$53,$00
  DEFB $00,$55,$54,$53,$00,$00,$55,$54
  DEFB $53,$00,$00,$1A,$7C,$7C,$7B,$7B
  DEFB $73,$7A,$7C,$7A,$73,$7B,$7B,$7C
  DEFB $1B,$21,$1E,$00,$03,$0B,$00,$00
; Row 26.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$01,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1B,$19,$19,$19
  DEFB $19,$19,$19,$1F,$19,$19,$19,$19
  DEFB $19,$29,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$1A,$74,$75,$7C,$7C
  DEFB $7C,$7C,$7C,$7C,$7C,$7C,$7C,$74
  DEFB $75,$1A,$00,$00,$00,$4E,$00,$00
; Row 27.
  DEFB $00,$00,$00,$04,$02,$02,$02,$02
  DEFB $02,$08,$06,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$1A,$76,$77,$7C,$7C
  DEFB $7C,$7C,$7C,$7C,$7C,$7C,$7C,$76
  DEFB $77,$40,$00,$00,$00,$01,$00,$00
; Row 28.
  DEFB $00,$00,$00,$3D,$00,$00,$00,$00
  DEFB $00,$00,$3D,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$1B,$19,$19,$19,$21
  DEFB $19,$19,$41,$19,$19,$19,$41,$19
  DEFB $19,$22,$00,$00,$00,$4E,$00,$00
; Row 29.
  DEFB $00,$00,$00,$3D,$00,$00,$00,$00
  DEFB $00,$00,$3D,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$40
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$1B,$1D,$00,$04,$0C,$00,$00
; Row 30.
  DEFB $00,$00,$00,$3D,$00,$00,$00,$00
  DEFB $00,$00,$3D,$00,$00,$00,$00,$00
  DEFB $00,$30,$31,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1C,$19,$00,$19
  DEFB $21,$19,$00,$00,$00,$19,$1D,$00
  DEFB $00,$29,$00,$00,$00,$29,$00,$00
  DEFB $00,$29,$00,$00,$00,$29,$19,$19
  DEFB $41,$19,$19,$1D,$00,$00,$00,$1A
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$1A,$00,$01,$00,$00,$00
; Row 31.
  DEFB $00,$00,$00,$3D,$00,$00,$00,$00
  DEFB $00,$00,$3D,$00,$00,$00,$00,$00
  DEFB $00,$2E,$2F,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$1A,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$1A,$00,$00
  DEFB $00,$00,$2B,$20,$00,$1D,$00,$1A
  DEFB $00,$66,$00,$66,$00,$66,$00,$66
  DEFB $00,$1C,$1E,$00,$03,$0B,$00,$38
; Row 32.
  DEFB $00,$00,$00,$3D,$00,$00,$00,$00
  DEFB $00,$00,$3D,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$2D,$2D,$2C
  DEFB $1A,$00,$00,$00,$00,$2C,$20,$19
  DEFB $19,$1D,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$40,$00,$00
  DEFB $00,$00,$2B,$1A,$28,$00,$00,$1A
  DEFB $00,$67,$00,$67,$00,$67,$00,$67
  DEFB $00,$1A,$00,$00,$00,$4E,$00,$00
; Row 33.
  DEFB $00,$00,$00,$03,$02,$02,$02,$02
  DEFB $02,$07,$05,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$1A,$2D,$2D,$2C
  DEFB $1A,$2C,$00,$2D,$2D,$2D,$1A,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$1A,$2C,$00
  DEFB $00,$00,$2B,$20,$00,$22,$00,$1A
  DEFB $00,$68,$00,$68,$00,$68,$00,$68
  DEFB $00,$40,$00,$00,$00,$01,$00,$00
; Row 34.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$0F,$37,$1D,$2C,$00,$00,$00
  DEFB $2C,$2C,$00,$00,$00,$2C,$2C,$00
  DEFB $1A,$00,$2C,$00,$20,$19,$19,$19
  DEFB $1F,$19,$19,$19,$19,$19,$1F,$1D
  DEFB $00,$1A,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$4D,$00,$1A,$2C,$A1
  DEFB $00,$00,$2B,$1A,$28,$1A,$00,$1A
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$1A,$00,$00,$00,$4E,$00,$00
; Row 35.
  DEFB $00,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$01,$A1,$1B,$19,$00,$19,$19
  DEFB $19,$19,$19,$00,$19,$19,$19,$19
  DEFB $1F,$19,$19,$19,$1E,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$20
  DEFB $19,$1F,$19,$1D,$00,$4F,$50,$51
  DEFB $00,$29,$02,$02,$02,$0D,$02,$07
  DEFB $3E,$07,$02,$0D,$02,$13,$00,$1A
  DEFB $00,$66,$00,$66,$00,$66,$00,$66
  DEFB $00,$1B,$1D,$00,$04,$0C,$00,$00
; Row 36.
  DEFB $00,$00,$00,$38,$00,$00,$00,$00
  DEFB $04,$05,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$1C,$37
  DEFB $19,$19,$1D,$00,$00,$00,$00,$1A
  DEFB $44,$00,$49,$1A,$00,$56,$57,$52
  DEFB $00,$01,$00,$3B,$3C,$00,$00,$01
  DEFB $00,$01,$00,$00,$00,$01,$00,$1A
  DEFB $00,$67,$00,$67,$00,$67,$00,$67
  DEFB $00,$00,$1A,$00,$01,$00,$38,$00
; Row 37.
  DEFB $3C,$00,$00,$00,$00,$00,$00,$00
  DEFB $01,$29,$04,$02,$02,$02,$02,$0B
  DEFB $00,$0A,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$0B,$00,$00,$1A,$00
  DEFB $00,$27,$25,$00,$19,$1D,$00,$1A
  DEFB $A1,$00,$00,$00,$00,$55,$54,$53
  DEFB $00,$01,$00,$39,$3A,$00,$00,$03
  DEFB $3E,$05,$00,$00,$00,$01,$00,$1A
  DEFB $00,$68,$00,$68,$00,$68,$00,$68
  DEFB $00,$1C,$1E,$00,$03,$0B,$00,$00
; Row 38.
  DEFB $3A,$00,$00,$00,$00,$00,$00,$00
  DEFB $03,$02,$05,$00,$00,$00,$00,$01
  DEFB $00,$01,$00,$38,$00,$00,$00,$00
  DEFB $3B,$3C,$00,$01,$00,$00,$00,$00
  DEFB $00,$19,$22,$00,$28,$25,$00,$34
  DEFB $44,$00,$46,$1A,$00,$00,$00,$00
  DEFB $00,$01,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$01,$00,$1A
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$1A,$00,$00,$00,$4E,$00,$00
; Row 39.
  DEFB $00,$00,$00,$00,$00,$38,$00,$00
  DEFB $00,$00,$00,$00,$38,$00,$00,$01
  DEFB $00,$01,$00,$00,$00,$00,$38,$00
  DEFB $39,$3A,$00,$01,$00,$00,$20,$19
  DEFB $00,$27,$25,$00,$19,$22,$00,$20
  DEFB $19,$00,$19,$22,$00,$00,$0A,$02
  DEFB $02,$0C,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$01,$00,$1A
  DEFB $00,$66,$00,$66,$00,$66,$00,$66
  DEFB $00,$40,$00,$00,$00,$01,$00,$00
; Row 40.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$0A,$02,$0C
  DEFB $00,$09,$02,$0B,$3B,$3C,$00,$00
  DEFB $00,$00,$3B,$01,$00,$00,$24,$26
  DEFB $00,$19,$22,$00,$28,$25,$00,$34
  DEFB $4A,$00,$00,$1A,$00,$00,$01,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$01,$00,$1A
  DEFB $00,$67,$00,$67,$00,$67,$00,$67
  DEFB $00,$1A,$00,$00,$00,$4E,$00,$00
; Row 41.
  DEFB $00,$00,$3B,$3C,$00,$00,$00,$00
  DEFB $00,$00,$04,$02,$07,$0C,$00,$00
  DEFB $00,$00,$2B,$01,$39,$3A,$00,$00
  DEFB $00,$00,$39,$01,$00,$00,$20,$19
  DEFB $00,$00,$1A,$00,$19,$1E,$00,$1A
  DEFB $00,$00,$00,$1A,$00,$00,$01,$00
  DEFB $00,$3B,$3C,$38,$00,$00,$00,$00
  DEFB $00,$00,$00,$38,$00,$01,$00,$40
  DEFB $00,$68,$00,$68,$00,$68,$00,$68
  DEFB $00,$1B,$1D,$00,$04,$0C,$00,$00
; Row 42.
  DEFB $00,$00,$39,$3A,$00,$00,$00,$00
  DEFB $00,$00,$3D,$00,$3D,$00,$00,$00
  DEFB $00,$00,$2B,$01,$00,$00,$00,$00
  DEFB $00,$00,$00,$01,$00,$00,$24,$26
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$4A,$1A,$00,$00,$01,$00
  DEFB $00,$39,$3A,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$01,$00,$1A
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$1A,$00,$01,$00,$00,$00
; Row 43.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$03,$02,$08,$0B,$2C,$00
  DEFB $00,$00,$2B,$01,$00,$00,$38,$00
  DEFB $00,$0A,$02,$08,$00,$00,$1F,$19
  DEFB $19,$36,$1F,$19,$19,$19,$19,$1F
  DEFB $19,$19,$19,$1F,$00,$00,$08,$02
  DEFB $0B,$00,$38,$00,$00,$00,$00,$00
  DEFB $00,$38,$38,$0A,$02,$14,$00,$23
  DEFB $19,$19,$19,$19,$41,$19,$19,$19
  DEFB $19,$19,$1E,$00,$01,$00,$3B,$3C
; Row 44.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$09,$02,$02
  DEFB $02,$02,$02,$0C,$00,$00,$00,$00
  DEFB $00,$01,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $01,$00,$00,$00,$00,$00,$38,$00
  DEFB $3B,$3C,$00,$01,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$01,$00,$39,$3A
; Row 45.
  DEFB $3C,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$01,$00
  DEFB $2A                ; Column 27: Defence laser
  DEFB $00,$04,$02,$02
  DEFB $06,$04,$06,$04,$06,$04,$06,$04
  DEFB $06,$04,$02,$02,$06,$00
  DEFB $2A                ; Column 46: Defence laser
  DEFB $00
  DEFB $01,$00,$00,$00,$00,$00,$00,$00
  DEFB $39,$3A,$00,$01,$00
  DEFB $2A                ; Column 61: Defence laser
  DEFB $00,$12
  DEFB $02,$02,$02,$02,$02,$02,$02,$02
  DEFB $02,$02,$02,$02,$0C,$00,$00,$00
; Row 46.
  DEFB $3A,$00,$00,$00,$3B,$3C,$00,$38
  DEFB $00,$00,$00,$00,$00,$00,$3B,$3C
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$01,$00,$00,$00,$01,$00,$00
  DEFB $09,$0C,$09,$0C,$09,$0C,$09,$0C
  DEFB $09,$0C,$00,$00,$01,$00,$00,$00
  DEFB $01,$00,$00,$00,$00,$00,$38,$00
  DEFB $00,$00,$00,$01,$00,$00,$00,$01
  DEFB $00,$00,$00,$00,$00,$00,$00,$39
  DEFB $3A,$00,$00,$00,$00,$00,$38,$00
; Row 47.
  DEFB $00,$00,$38,$00,$39,$3A,$00,$00
  DEFB $00,$00,$38,$00,$00,$00,$39,$3A
  DEFB $00,$00,$00,$00,$00,$00,$3B,$3C
  DEFB $00,$09,$02,$02,$02,$0C,$00,$00
  DEFB $00,$00,$00,$00,$38,$00,$00,$00
  DEFB $00,$00,$3B,$3C,$09,$02,$02,$02
  DEFB $0C,$00,$00,$38,$00,$00,$00,$00
  DEFB $00,$00,$00,$09,$02,$02,$02,$0C
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$38,$00,$3B,$3C,$00,$00,$00
; Row 48.
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$38,$00,$00,$39,$3A
  DEFB $00,$00,$00,$00,$00,$38,$00,$38
  DEFB $00,$00,$00,$00,$00,$00,$3B,$3C
  DEFB $00,$00,$39,$3A,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$38,$00,$00,$00
  DEFB $00,$00,$00,$39,$3A,$00,$00,$00
; Row 49.
  DEFB $00,$3B,$3C,$00,$00,$00,$00,$00
  DEFB $38,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$38,$38,$3B,$3C,$00
  DEFB $00,$00,$00,$00,$00,$00,$39,$3A
  DEFB $00,$00,$00,$00,$00,$38,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$3B,$3C,$00,$00,$00,$00,$00
  DEFB $38,$00,$00,$00,$00,$38,$00,$3B

; Tile graphic table
;
; Used by the routine at 779C. For each map code, the address of its tile
; graphic (four characters) and its attribute. The entries for the units are
; changed by 904B when a human changes its object in use.
  DEFW $D8EF              ; Map code 0 (floor):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D90F              ; Map code 1 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D92F              ; Map code 2 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D94F              ; Map code 3 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D96F              ; Map code 4 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D98F              ; Map code 5 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D9AF              ; Map code 6 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D9CF              ; Map code 7 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D9EF              ; Map code 8 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA0F              ; Map code 9 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA2F              ; Map code 10 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA4F              ; Map code 11 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA6F              ; Map code 12 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA8F              ; Map code 13 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DAAF              ; Map code 14 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DACF              ; Map code 15 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DAEF              ; Map code 16 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB0F              ; Map code 17 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB2F              ; Map code 18 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB4F              ; Map code 19 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB6F              ; Map code 20 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB8F              ; Map code 21 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DBAF              ; Map code 22 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DBCF              ; Map code 23 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DBEF              ; Map code 24 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC0F              ; Map code 25 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC2F              ; Map code 26 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC4F              ; Map code 27 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC6F              ; Map code 28 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC8F              ; Map code 29 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DCAF              ; Map code 30 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DCCF              ; Map code 31 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DCEF              ; Map code 32 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD0F              ; Map code 33 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD2F              ; Map code 34 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD4F              ; Map code 35 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD6F              ; Map code 36 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD8F              ; Map code 37 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DDAF              ; Map code 38 (DROID BAY):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $DDCF              ; Map code 39 (DROID BAY):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $DDEF              ; Map code 40 (DROID MEND):
  DEFB $7A                ; Attribute 122 (bright red on white)
  DEFW $DE0F              ; Map code 41 (PILLAR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DE2F              ; Map code 42 (DEFENCE LASER):
  DEFB $56                ; Attribute 86 (bright yellow on red)
  DEFW $DE4F              ; Map code 43 (SUIT RACK):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $DE6F              ; Map code 44 (GAS CANNIS- TERS):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $DE8F              ; Map code 45 (FUEL DRUMS):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $DEAF              ; Map code 46 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DECF              ; Map code 47 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DEEF              ; Map code 48 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DF0F              ; Map code 49 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DF2F              ; Map code 50 (LOO):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DF4F              ; Map code 51 (SPARE ENGINE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $DF6F              ; Map code 52 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DF8F              ; Map code 53 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DFAF              ; Map code 54 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DFCF              ; Map code 55 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DFEF              ; Map code 56 (SMALL CRATER):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E00F              ; Map code 57 (LARGE CRATER):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E02F              ; Map code 58 (LARGE CRATER):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E04F              ; Map code 59 (LARGE CRATER):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E06F              ; Map code 60 (LARGE CRATER):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E08F              ; Map code 61 (AIRLOCK DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E0AF              ; Map code 62 (AIRLOCK DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E0CF              ; Map code 63 (SPARE TYRES):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E0EF              ; Map code 64 (SLIDING DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E10F              ; Map code 65 (SLIDING DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E12F              ; Map code 66 (SECURITY DOOR):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E14F              ; Map code 67 (SECURITY DOOR):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E16F              ; Map code 68 (DESK):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E18F              ; Map code 69 (DESK):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E1AF              ; Map code 70 (CHAIR):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E1CF              ; Map code 71 (CHAIR):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E1EF              ; Map code 72 (CHAIR):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E20F              ; Map code 73 (CHAIR):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E22F              ; Map code 74 (WORK BENCH):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E24F              ; Map code 75 (ANALYSER):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E26F              ; Map code 76 (CHAIRS):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E28F              ; Map code 77 (COFFEE MACHINE):
  DEFB $53                ; Attribute 83 (bright magenta on red)
  DEFW $E2AF              ; Map code 78 (WINDOW):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E2CF              ; Map code 79 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E2EF              ; Map code 80 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E30F              ; Map code 81 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E32F              ; Map code 82 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E34F              ; Map code 83 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E36F              ; Map code 84 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E38F              ; Map code 85 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E3AF              ; Map code 86 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E3CF              ; Map code 87 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E3EF              ; Map code 88 (WATER PUMP):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E40F              ; Map code 89 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E42F              ; Map code 90 (CONVEYOR BELT):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E44F              ; Map code 91 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E46F              ; Map code 92 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E48F              ; Map code 93 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E4AF              ; Map code 94 (CONVEYOR BELT):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E4CF              ; Map code 95 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E4EF              ; Map code 96 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E50F              ; Map code 97 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E52F              ; Map code 98 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E54F              ; Map code 99 (EXTRACT MACHINE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E56F              ; Map code 100 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E58F              ; Map code 101 (PILE OF RUBBLE):
  DEFB $42                ; Attribute 66 (bright red on black)
  DEFW $E5AF              ; Map code 102 (ALGAE TANK):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E5CF              ; Map code 103 (ALGAE TANK):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E5EF              ; Map code 104 (ALGAE TANK):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E60F              ; Map code 105 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E62F              ; Map code 106 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E64F              ; Map code 107 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E66F              ; Map code 108 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E68F              ; Map code 109 (VID- SCREEN):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E6AF              ; Map code 110 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E6CF              ; Map code 111 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E6EF              ; Map code 112 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E70F              ; Map code 113 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E72F              ; Map code 114 (ISAAC COMP):
  DEFB $D6                ; Attribute 214 (flashing bright yellow on red)
  DEFW $E74F              ; Map code 115 (BUSH):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E76F              ; Map code 116 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E78F              ; Map code 117 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E7AF              ; Map code 118 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E7CF              ; Map code 119 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E7EF              ; Map code 120 (FOUNTAIN):
  DEFB $05                ; Attribute 5 (cyan on black)
  DEFW $E80F              ; Map code 121 (FLOWER):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E82F              ; Map code 122 (FLOWER):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $E84F              ; Map code 123 (FLOWER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E86F              ; Map code 124 (GRASS):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E88F              ; Map code 125 (REACTOR):
  DEFB $D6                ; Attribute 214 (flashing bright yellow on red)
  DEFW $E8AF              ; Map code 126 (ACCESS WAY):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E8CF              ; Map code 127 (GENERA- TOR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E8EF              ; Map code 128 (GENERA- TOR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E90F              ; Map code 129 (BED):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $E92F              ; Map code 130 (BED):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $E94F              ; Map code 131 (SHOWER):
  DEFB $05                ; Attribute 5 (cyan on black)
  DEFW $E96F              ; Map code 132 (BATH):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E98F              ; Map code 133 (TABLE):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E9AF              ; Map code 134 (LOCKERS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E9CF              ; Map code 135 (LOCKERS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E9EF              ; Map code 136 (FOOD MACHINE):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EA0F              ; Map code 137 (MEDI- BE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EA2F              ; Map code 138 (LIFE MONITORS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EA4F              ; Map code 139 (CUPBOARD):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EA6F              ; Map code 140 (OPEN DOOR):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EA8F              ; Map code 141 (OPEN DOOR):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EAAF              ; Map code 142 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EACF              ; Map code 143 (?):
  DEFB $42                ; Attribute 66 (bright red on black)
  DEFW $EAEF              ; Map code 144 (?):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $EB0F              ; Map code 145 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EAAF              ; Map code 146 (LASER GUN):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EBEF              ; Map code 147 (LASER PISTOL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 148 (LASER HEAD):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $ED4F              ; Map code 149 (PISTOL):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED6F              ; Map code 150 (AUTO- RIFLE):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $D8EF              ; Map code 151 (ZEEKER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 152 (BLAST TORCH):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $EAEF              ; Map code 153 (LIGHT SABRE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $EDEF              ; Map code 154 (PHOTON):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB0F              ; Map code 155 (DEAD BODY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EE0F              ; Map code 156 (SENTRY DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EE2F              ; Map code 157 (ANDROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EE4F              ; Map code 158 (MASTER DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EE6F              ; Map code 159 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EE8F              ; Map code 160 (COMBAT DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EEAF              ; Map code 161 (COFFEE TOKEN):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $EECF              ; Map code 162 (CRATES):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EEEF              ; Map code 163 (DROID PROBE):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EF0F              ; Map code 164 (MEDI- PROBE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF2F              ; Map code 165 (DROID KEY):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F02F              ; Map code 166 (LAWN MOWER):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EF6F              ; Map code 167 (LASER PACK-1):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF8F              ; Map code 168 (LASER PACK-2):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EFCF              ; Map code 169 (PISTOL CLIP):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EFEF              ; Map code 170 (RIFLE CLIP):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EACF              ; Map code 171 (KEY):
  DEFB $42                ; Attribute 66 (bright red on black)
  DEFW $EFAF              ; Map code 172 (LASER PACK-3):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F00F              ; Map code 173 (COFFEE):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EB0F              ; Map code 174 (DEAD BODY):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EECF              ; Map code 175 (?):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EEEF              ; Map code 176 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EF0F              ; Map code 177 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF2F              ; Map code 178 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EF4F              ; Map code 179 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EF6F              ; Map code 180 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF8F              ; Map code 181 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EFAF              ; Map code 182 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EFCF              ; Map code 183 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EFEF              ; Map code 184 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $F00F              ; Map code 185 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $F02F              ; Map code 186 (?):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $F04F              ; Map code 187 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F06F              ; Map code 188 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F08F              ; Map code 189 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 190 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0CF              ; Map code 191 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0EF              ; Map code 192 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F10F              ; Map code 193 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F12F              ; Map code 194 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $F14F              ; Map code 195 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F16F              ; Map code 196 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F18F              ; Map code 197 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F1AF              ; Map code 198 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F1CF              ; Map code 199 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EB2F              ; Map code 200 (LEEDER KRENON):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 201 (LEON TROTSKY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 202 (BILLY BRAGG):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 203 (ELANE FREUYH):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 204 (JIM DIGRIZ):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 205 (JILL):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 206 (KURT LEVINE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 207 (JOEY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F0CF              ; Map code 208 (COMBAT DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0CF              ; Map code 209 (COMBAT DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EB2F              ; Map code 210 (TOPPER HENLEY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 211 (OBIWAN KENOBI):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 212 (JASPER PRUNE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 213 (NELSON SMITH):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F0CF              ; Map code 214 (COMBAT DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EB2F              ; Map code 215 (ZEERA CAMAY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 216 (SLARTY BARTFAST):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 217 (DON CALONI):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EB2F              ; Map code 218 (RITA RUMPOLE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F0CF              ; Map code 219 (COMBAT DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F04F              ; Map code 220 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F04F              ; Map code 221 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F04F              ; Map code 222 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F04F              ; Map code 223 (SENTRY DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F04F              ; Map code 224 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F04F              ; Map code 225 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $F04F              ; Map code 226 (SENTRY DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F04F              ; Map code 227 (SENTRY DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F04F              ; Map code 228 (SENTRY DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F04F              ; Map code 229 (ANDROID on the panel, but a sentry
                          ; droid):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 230 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 231 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 232 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 233 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 234 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 235 (ANDROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F06F              ; Map code 236 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 237 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F06F              ; Map code 238 (ANDROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F06F              ; Map code 239 (ANDROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 240 (ANDROID on the panel, but a patrol
                          ; droid):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 241 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 242 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 243 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 244 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 245 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 246 (PATROL DROID):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 247 (PATROL DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F0AF              ; Map code 248 (PATROL DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F0AF              ; Map code 249 (PATROL DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F10F              ; Map code 250 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F10F              ; Map code 251 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F10F              ; Map code 252 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F10F              ; Map code 253 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F10F              ; Map code 254 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EB2F              ; Map code 255 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)

; Fire-mode tile graphic table
;
; Used by the routine at 779C in fire mode (98BC). The same layout as D2F0; see
; the graphics page for the map codes whose tiles differ. Because a shot stops
; at the first pixel already set on the screen, these tiles decide what blocks
; a shot.
  DEFW $D8EF              ; Map code 0 (floor):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D90F              ; Map code 1 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D92F              ; Map code 2 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D94F              ; Map code 3 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D96F              ; Map code 4 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D98F              ; Map code 5 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D9AF              ; Map code 6 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D9CF              ; Map code 7 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D9EF              ; Map code 8 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA0F              ; Map code 9 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA2F              ; Map code 10 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA4F              ; Map code 11 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA6F              ; Map code 12 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DA8F              ; Map code 13 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DAAF              ; Map code 14 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DACF              ; Map code 15 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DAEF              ; Map code 16 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB0F              ; Map code 17 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB2F              ; Map code 18 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB4F              ; Map code 19 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB6F              ; Map code 20 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DB8F              ; Map code 21 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DBAF              ; Map code 22 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DBCF              ; Map code 23 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DBEF              ; Map code 24 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC0F              ; Map code 25 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC2F              ; Map code 26 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC4F              ; Map code 27 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC6F              ; Map code 28 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DC8F              ; Map code 29 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DCAF              ; Map code 30 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DCCF              ; Map code 31 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DCEF              ; Map code 32 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD0F              ; Map code 33 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD2F              ; Map code 34 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD4F              ; Map code 35 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD6F              ; Map code 36 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DD8F              ; Map code 37 (WALL):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 38 (DROID BAY):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 39 (DROID BAY):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 40 (DROID MEND):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $DE0F              ; Map code 41 (PILLAR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DE2F              ; Map code 42 (DEFENCE LASER):
  DEFB $56                ; Attribute 86 (bright yellow on red)
  DEFW $DE4F              ; Map code 43 (SUIT RACK):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $DE6F              ; Map code 44 (GAS CANNIS- TERS):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $DE8F              ; Map code 45 (FUEL DRUMS):
  DEFB $43                ; Attribute 67 (bright magenta on black)
  DEFW $DEAF              ; Map code 46 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DECF              ; Map code 47 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DEEF              ; Map code 48 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $DF0F              ; Map code 49 (MOON ROVER):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $D8EF              ; Map code 50 (LOO):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $DF4F              ; Map code 51 (SPARE ENGINE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $DF6F              ; Map code 52 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DF8F              ; Map code 53 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DFAF              ; Map code 54 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $DFCF              ; Map code 55 (WALL CONTROLS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 56 (SMALL CRATER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 57 (LARGE CRATER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 58 (LARGE CRATER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 59 (LARGE CRATER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 60 (LARGE CRATER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E08F              ; Map code 61 (AIRLOCK DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E0AF              ; Map code 62 (AIRLOCK DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E0CF              ; Map code 63 (SPARE TYRES):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E0EF              ; Map code 64 (SLIDING DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E10F              ; Map code 65 (SLIDING DOOR):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $E12F              ; Map code 66 (SECURITY DOOR):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E14F              ; Map code 67 (SECURITY DOOR):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $D8EF              ; Map code 68 (DESK):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 69 (DESK):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 70 (CHAIR):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 71 (CHAIR):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 72 (CHAIR):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 73 (CHAIR):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 74 (WORK BENCH):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E24F              ; Map code 75 (ANALYSER):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $D8EF              ; Map code 76 (CHAIRS):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E28F              ; Map code 77 (COFFEE MACHINE):
  DEFB $53                ; Attribute 83 (bright magenta on red)
  DEFW $E2AF              ; Map code 78 (WINDOW):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E2CF              ; Map code 79 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E2EF              ; Map code 80 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E30F              ; Map code 81 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E32F              ; Map code 82 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E34F              ; Map code 83 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E36F              ; Map code 84 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E38F              ; Map code 85 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E3AF              ; Map code 86 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E3CF              ; Map code 87 (WATER TANK):
  DEFB $4D                ; Attribute 77 (bright cyan on blue)
  DEFW $E3EF              ; Map code 88 (WATER PUMP):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E40F              ; Map code 89 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 90 (CONVEYOR BELT):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E44F              ; Map code 91 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E46F              ; Map code 92 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E48F              ; Map code 93 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 94 (CONVEYOR BELT):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E4CF              ; Map code 95 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E4EF              ; Map code 96 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E50F              ; Map code 97 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E52F              ; Map code 98 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E54F              ; Map code 99 (EXTRACT MACHINE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E56F              ; Map code 100 (PROCESS REDUCER):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 101 (PILE OF RUBBLE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E5AF              ; Map code 102 (ALGAE TANK):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E5CF              ; Map code 103 (ALGAE TANK):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E5EF              ; Map code 104 (ALGAE TANK):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $E60F              ; Map code 105 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E62F              ; Map code 106 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E64F              ; Map code 107 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E66F              ; Map code 108 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E68F              ; Map code 109 (VID- SCREEN):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E6AF              ; Map code 110 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E6CF              ; Map code 111 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E6EF              ; Map code 112 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E70F              ; Map code 113 (CONTROL SYSTEM):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $E72F              ; Map code 114 (ISAAC COMP):
  DEFB $D6                ; Attribute 214 (flashing bright yellow on red)
  DEFW $F1CF              ; Map code 115 (BUSH):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F1AF              ; Map code 116 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F18F              ; Map code 117 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F14F              ; Map code 118 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F16F              ; Map code 119 (TREE):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $D8EF              ; Map code 120 (FOUNTAIN):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 121 (FLOWER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 122 (FLOWER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 123 (FLOWER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 124 (GRASS):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E88F              ; Map code 125 (REACTOR):
  DEFB $D6                ; Attribute 214 (flashing bright yellow on red)
  DEFW $E8AF              ; Map code 126 (ACCESS WAY):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E8CF              ; Map code 127 (GENERA- TOR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E8EF              ; Map code 128 (GENERA- TOR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 129 (BED):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 130 (BED):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E94F              ; Map code 131 (SHOWER):
  DEFB $05                ; Attribute 5 (cyan on black)
  DEFW $D8EF              ; Map code 132 (BATH):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 133 (TABLE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $E9AF              ; Map code 134 (LOCKERS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E9CF              ; Map code 135 (LOCKERS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $E9EF              ; Map code 136 (FOOD MACHINE):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $D8EF              ; Map code 137 (MEDI- BE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $EA2F              ; Map code 138 (LIFE MONITORS):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EA4F              ; Map code 139 (CUPBOARD):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EA6F              ; Map code 140 (OPEN DOOR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EA8F              ; Map code 141 (OPEN DOOR):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EAAF              ; Map code 142 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EACF              ; Map code 143 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EAEF              ; Map code 144 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EB0F              ; Map code 145 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $D8EF              ; Map code 146 (LASER GUN):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 147 (LASER PISTOL):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 148 (LASER HEAD):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 149 (PISTOL):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 150 (AUTO- RIFLE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 151 (ZEEKER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 152 (BLAST TORCH):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 153 (LIGHT SABRE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 154 (PHOTON):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 155 (DEAD BODY):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 156 (SENTRY DROID):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 157 (ANDROID):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 158 (MASTER DROID):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 159 (PATROL DROID):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 160 (COMBAT DROID):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 161 (COFFEE TOKEN):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $EECF              ; Map code 162 (CRATES):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $D8EF              ; Map code 163 (DROID PROBE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 164 (MEDI- PROBE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 165 (DROID KEY):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 166 (LAWN MOWER):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 167 (LASER PACK-1):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 168 (LASER PACK-2):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 169 (PISTOL CLIP):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 170 (RIFLE CLIP):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 171 (KEY):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 172 (LASER PACK-3):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 173 (COFFEE):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $D8EF              ; Map code 174 (DEAD BODY):
  DEFB $47                ; Attribute 71 (bright white on black)
  DEFW $EECF              ; Map code 175 (?):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EEEF              ; Map code 176 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EF0F              ; Map code 177 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF2F              ; Map code 178 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $EF4F              ; Map code 179 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EF6F              ; Map code 180 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF8F              ; Map code 181 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EFAF              ; Map code 182 (?):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EFCF              ; Map code 183 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EFEF              ; Map code 184 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $F00F              ; Map code 185 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $F02F              ; Map code 186 (?):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $F04F              ; Map code 187 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F06F              ; Map code 188 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F08F              ; Map code 189 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0AF              ; Map code 190 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0CF              ; Map code 191 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F0EF              ; Map code 192 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F10F              ; Map code 193 (?):
  DEFB $45                ; Attribute 69 (bright cyan on black)
  DEFW $F12F              ; Map code 194 (?):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $F14F              ; Map code 195 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F16F              ; Map code 196 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F18F              ; Map code 197 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F1AF              ; Map code 198 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F1CF              ; Map code 199 (?):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 200 (LEEDER KRENON):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 201 (LEON TROTSKY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 202 (BILLY BRAGG):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 203 (ELANE FREUYH):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 204 (JIM DIGRIZ):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 205 (JILL):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 206 (KURT LEVINE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 207 (JOEY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF4F              ; Map code 208 (COMBAT DROID):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EF4F              ; Map code 209 (COMBAT DROID):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EDAF              ; Map code 210 (TOPPER HENLEY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 211 (OBIWAN KENOBI):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 212 (JASPER PRUNE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 213 (NELSON SMITH):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF4F              ; Map code 214 (COMBAT DROID):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EDAF              ; Map code 215 (ZEERA CAMAY):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 216 (SLARTY BARTFAST):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 217 (DON CALONI):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDAF              ; Map code 218 (RITA RUMPOLE):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EF4F              ; Map code 219 (COMBAT DROID):
  DEFB $06                ; Attribute 6 (yellow on black)
  DEFW $EDCF              ; Map code 220 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDCF              ; Map code 221 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDCF              ; Map code 222 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDCF              ; Map code 223 (SENTRY DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EDCF              ; Map code 224 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDCF              ; Map code 225 (SENTRY DROID):
  DEFB $46                ; Attribute 70 (bright yellow on black)
  DEFW $EDCF              ; Map code 226 (SENTRY DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EDCF              ; Map code 227 (SENTRY DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDCF              ; Map code 228 (SENTRY DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDCF              ; Map code 229 (ANDROID on the panel, but a sentry
                          ; droid):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 230 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 231 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 232 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 233 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 234 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 235 (ANDROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EDAF              ; Map code 236 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 237 (ANDROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 238 (ANDROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $EDAF              ; Map code 239 (ANDROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 240 (ANDROID on the panel, but a patrol
                          ; droid):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 241 (PATROL DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 242 (PATROL DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 243 (PATROL DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 244 (PATROL DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 245 (PATROL DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 246 (PATROL DROID):
  DEFB $07                ; Attribute 7 (white on black)
  DEFW $ED8F              ; Map code 247 (PATROL DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $ED8F              ; Map code 248 (PATROL DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $ED8F              ; Map code 249 (PATROL DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F12F              ; Map code 250 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F12F              ; Map code 251 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F12F              ; Map code 252 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F12F              ; Map code 253 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $F12F              ; Map code 254 (MASTER DROID):
  DEFB $44                ; Attribute 68 (bright green on black)
  DEFW $EDAF              ; Map code 255 (MASTER DROID):

; Tile graphics
;
; Used by the routine at 779C and others. Four characters (32 bytes) for each
; tile graphic, drawn as a 2x2 block (top left, top right, bottom left, bottom
; right). The first one is the blank floor tile.
  DEFB $00                ; map codes 0, 38 to 40, 50, 56 to 60, 68 to 74, 76,
                          ; 90, 94, 101, 120 to 124, 129 to 130, 132 to 133,
                          ; 137, 146 to 161, 163 to 174 (floor, DROID BAY,
                          ; DROID MEND, LOO, SMALL CRATER, LARGE CRATER, DESK,
                          ; CHAIR, WORK BENCH, CHAIRS, CONVEYOR BELT, PILE OF
                          ; RUBBLE, FOUNTAIN, FLOWER, GRASS, BED, BATH, TABLE,
                          ; MEDI- BE, LASER GUN, LASER PISTOL, LASER HEAD,
                          ; PISTOL, AUTO- RIFLE, ZEEKER, BLAST TORCH, LIGHT
                          ; SABRE, PHOTON, DEAD BODY, SENTRY DROID, ANDROID,
                          ; MASTER DROID, PATROL DROID, COMBAT DROID, COFFEE
                          ; TOKEN, DROID PROBE, MEDI- PROBE, DROID KEY, LAWN
                          ; MOWER, LASER PACK-1, LASER PACK-2, PISTOL CLIP,
                          ; RIFLE CLIP, KEY, LASER PACK-3, COFFEE)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00,$00
  DEFB $00,$00,$00,$00,$00,$00,$00
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ; map code 1 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; map code 2 (WALL)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ; map code 3 (WALL)
  DEFB $F8,$F8,$F8,$FF,$FF,$FF,$FF,$FF ;
  DEFB $1F,$1F,$1F,$1F,$1F,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $00,$00,$00,$1F,$1F,$1F,$1F,$1F ; map code 4 (WALL)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $FF,$FF,$FF,$FF,$FF,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$FF,$FF,$FF,$FF,$FF ; map code 5 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $F8,$F8,$F8,$F8,$F8,$00,$00,$00 ;
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; map code 6 (WALL)
  DEFB $00,$00,$00,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$1F,$1F,$1F ;
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; map code 7 (WALL)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$1F,$1F,$1F ;
  DEFB $FF,$FF,$FF,$FF,$FF,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$FF,$FF,$FF,$FF,$FF ; map code 8 (WALL)
  DEFB $F8,$F8,$F8,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$0F,$0F,$07 ; map code 9 (WALL)
  DEFB $F8,$F8,$FC,$FF,$FF,$FF,$FF,$FF ;
  DEFB $07,$03,$01,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$7F,$1F,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$01,$03,$07 ; map code 10 (WALL)
  DEFB $00,$00,$00,$1F,$7F,$FF,$FF,$FF ;
  DEFB $07,$0F,$0F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $FF,$FF,$FF,$FF,$FF,$FC,$F8,$F8 ;
  DEFB $00,$00,$00,$F8,$FE,$FF,$FF,$FF ; map code 11 (WALL)
  DEFB $00,$00,$00,$00,$00,$80,$C0,$E0 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$3F,$1F,$1F ;
  DEFB $E0,$F0,$F0,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$3F,$FF,$FF,$FF,$FF,$FF ; map code 12 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F0,$F0,$E0 ;
  DEFB $FF,$FF,$FF,$FE,$F8,$00,$00,$00 ;
  DEFB $E0,$C0,$80,$00,$00,$00,$00,$00 ;
  DEFB $03,$03,$03,$FF,$FF,$FF,$FF,$FF ; map code 13 (WALL)
  DEFB $C0,$C0,$C0,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; map code 14 (WALL)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$03,$03,$03 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$C0,$C0,$C0 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ; map code 15 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$FF,$FF ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $FF,$FF,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$FF,$FF ; map code 16 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $FF,$FF,$1F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$FF,$FF ; map code 17 (WALL)
  DEFB $F8,$F8,$F8,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$1F,$1F,$1F,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $03,$03,$03,$1F,$1F,$1F,$1F,$1F ; map code 18 (WALL)
  DEFB $C0,$C0,$C0,$FF,$FF,$FF,$FF,$FF ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $FF,$FF,$FF,$FF,$FF,$F8,$F8,$F8 ;
  DEFB $03,$03,$03,$FF,$FF,$FF,$FF,$FF ; map code 19 (WALL)
  DEFB $C0,$C0,$C0,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$1F,$1F,$1F ;
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$FF,$FF,$FF,$FF,$FF ; map code 20 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $FF,$FF,$F8,$F8,$F8,$00,$00,$00 ;
  DEFB $1F,$1F,$1F,$1F,$1F,$1F,$1F,$1F ; map code 21 (WALL)
  DEFB $C0,$C0,$C0,$FF,$FF,$FF,$FF,$FF ;
  DEFB $1F,$1F,$1F,$1F,$1F,$03,$03,$03 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$C0,$C0,$C0 ;
  DEFB $00,$00,$00,$1F,$1F,$1F,$FF,$FF ; map code 22 (WALL)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$1F,$1F,$1F,$1F,$1F,$1F ;
  DEFB $FF,$FF,$FF,$FF,$FF,$F8,$F8,$F8 ;
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; map code 23 (WALL)
  DEFB $00,$00,$00,$F8,$F8,$F8,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$1F,$1F,$1F ;
  DEFB $FF,$FF,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $1F,$1F,$1F,$FF,$FF,$FF,$FF,$FF ; map code 24 (WALL)
  DEFB $F8,$F8,$F8,$F8,$F8,$F8,$F8,$F8 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$03,$03,$03 ;
  DEFB $F8,$F8,$F8,$F8,$F8,$C0,$C0,$C0 ;
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ; map code 25 (WALL)
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ; map code 26 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ;
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ; map code 27 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$FF,$FF ;
  DEFB $03,$03,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$03,$03 ; map code 28 (WALL)
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ;
  DEFB $FF,$FF,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ; map code 29 (WALL)
  DEFB $00,$00,$00,$00,$00,$00,$C0,$C0 ;
  DEFB $FF,$FF,$03,$03,$03,$03,$03,$03 ;
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$FF,$FF ; map code 30 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$C0,$00,$00,$00,$00,$00,$00 ;
  DEFB $03,$03,$03,$03,$03,$03,$FF,$FF ; map code 31 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$FF,$FF ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ; map code 32 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$FF,$FF ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ;
  DEFB $FF,$FF,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ; map code 33 (WALL)
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ;
  DEFB $FF,$FF,$03,$03,$03,$03,$03,$03 ;
  DEFB $FF,$FF,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$FF,$FF ; map code 34 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $FF,$FF,$03,$03,$03,$03,$03,$03 ;
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$FF,$FF ; map code 35 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$FF,$FF ;
  DEFB $FF,$FF,$03,$03,$03,$03,$03,$03 ;
  DEFB $FF,$FF,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ; map code 36 (WALL)
  DEFB $C0,$C0,$C0,$C0,$FF,$C0,$FF,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ;
  DEFB $C0,$FF,$C0,$FF,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$FF,$03,$FF,$03 ; map code 37 (WALL)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$FF,$03,$FF,$03,$03,$03,$03 ;
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $FF,$80,$9F,$95,$F5,$15,$F5,$95 ; map code 38 (DROID BAY)
  DEFB $FF,$01,$FD,$55,$55,$55,$55,$55 ;
  DEFB $95,$F5,$15,$F5,$95,$9F,$80,$FF ;
  DEFB $55,$55,$55,$55,$55,$FD,$01,$FF ;
  DEFB $FF,$80,$BF,$AA,$AA,$AA,$AA,$AA ; map code 39 (DROID BAY)
  DEFB $FF,$01,$F9,$A9,$AF,$A0,$AF,$A8 ;
  DEFB $AA,$AA,$AA,$AA,$AA,$BF,$80,$FF ;
  DEFB $A8,$AF,$A0,$AF,$A9,$F9,$01,$FF ;
  DEFB $FF,$F9,$E1,$C1,$C1,$81,$81,$FF ; map code 40 (DROID MEND)
  DEFB $FF,$9F,$87,$83,$83,$81,$81,$FF ;
  DEFB $FF,$81,$81,$C1,$C1,$E1,$F9,$FF ;
  DEFB $FF,$81,$81,$83,$83,$87,$9F,$FF ;
  DEFB $1F,$3F,$7C,$FD,$F0,$F7,$C4,$D5 ; map code 41 (PILLAR)
  DEFB $F8,$FC,$3E,$BF,$0F,$EF,$23,$AB ;
  DEFB $D5,$C4,$F7,$F0,$FD,$7C,$3F,$1F ;
  DEFB $AB,$23,$EF,$0F,$BF,$3E,$FC,$F8 ;
  DEFB $23,$5E,$8D,$44,$69,$70,$C1,$AB ; map code 42 (DEFENCE LASER)
  DEFB $C4,$7A,$B1,$22,$96,$0E,$83,$D5 ;
  DEFB $AB,$C1,$70,$69,$44,$8D,$5E,$23 ;
  DEFB $D5,$83,$0E,$96,$22,$B1,$7A,$C4 ;
  DEFB $00,$1F,$10,$07,$07,$00,$00,$07 ; map code 43 (SUIT RACK)
  DEFB $00,$FF,$01,$FD,$FD,$E1,$01,$FD ;
  DEFB $07,$00,$00,$07,$07,$00,$10,$1F ;
  DEFB $FD,$E1,$01,$FD,$FD,$E1,$01,$FF ;
  DEFB $01,$03,$07,$06,$04,$04,$02,$01 ; map code 44 (GAS CANNIS- TERS)
  DEFB $E0,$F0,$F8,$78,$38,$38,$70,$E0 ;
  DEFB $38,$7C,$CE,$86,$86,$4C,$38,$00 ;
  DEFB $00,$00,$18,$3C,$6E,$46,$2C,$18 ;
  DEFB $00,$38,$7C,$FE,$FE,$FE,$7C,$38 ; map code 45 (FUEL DRUMS)
  DEFB $00,$38,$7C,$FE,$FE,$FE,$7C,$38 ;
  DEFB $00,$38,$7C,$FE,$FE,$FE,$7C,$38 ;
  DEFB $00,$38,$7C,$FE,$FE,$FE,$7C,$38 ;
  DEFB $03,$03,$03,$00,$00,$3E,$77,$55 ; map code 46 (MOON ROVER)
  DEFB $FF,$FF,$FF,$70,$37,$34,$35,$35 ;
  DEFB $55,$55,$55,$55,$55,$77,$3E,$00 ;
  DEFB $34,$F5,$F5,$34,$35,$05,$04,$07 ;
  DEFB $FF,$FF,$FF,$0E,$EC,$2C,$AC,$AC ; map code 47 (MOON ROVER)
  DEFB $C0,$C0,$C0,$00,$00,$7C,$EE,$AA ;
  DEFB $2C,$AF,$AF,$2C,$AC,$A0,$20,$E0 ;
  DEFB $AA,$AA,$AA,$AA,$AA,$EE,$7C,$00 ;
  DEFB $18,$3C,$3C,$3E,$3F,$3D,$3D,$19 ; map code 48 (MOON ROVER)
  DEFB $00,$01,$07,$0F,$9F,$FF,$7C,$70 ;
  DEFB $01,$01,$01,$01,$03,$03,$03,$03 ;
  DEFB $E0,$C0,$C0,$E0,$F0,$F9,$FF,$FF ;
  DEFB $00,$80,$E0,$F0,$F8,$FF,$3E,$0E ; map code 49 (MOON ROVER)
  DEFB $18,$3C,$3C,$7C,$FC,$BC,$BC,$98 ;
  DEFB $07,$03,$03,$07,$0F,$9F,$FF,$FF ;
  DEFB $80,$80,$80,$80,$C0,$C0,$C0,$C0 ;
  DEFB $04,$04,$EC,$30,$D9,$D7,$D6,$DC ; map code 50 (LOO)
  DEFB $00,$00,$00,$00,$F0,$F8,$1C,$0C ;
  DEFB $DC,$D6,$D7,$D9,$30,$E0,$00,$00 ;
  DEFB $0C,$1C,$F8,$F0,$00,$00,$00,$00 ;
  DEFB $00,$03,$1E,$52,$37,$14,$55,$35 ; map code 51 (SPARE ENGINE)
  DEFB $00,$C0,$78,$48,$EA,$2C,$A8,$A8 ;
  DEFB $14,$F5,$15,$14,$1D,$05,$04,$07 ;
  DEFB $2C,$A8,$AC,$2A,$B8,$A0,$20,$E0 ;
  DEFB $1F,$31,$1F,$0B,$0B,$7F,$21,$61 ; map code 52 (WALL CONTROLS)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $3F,$0B,$0B,$1F,$31,$17,$31,$1F ;
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ; map code 53 (WALL CONTROLS)
  DEFB $F8,$8E,$88,$8C,$F8,$A0,$A0,$FC ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ;
  DEFB $88,$8C,$F8,$90,$90,$F8,$8E,$F8 ;
  DEFB $00,$50,$F9,$8B,$AF,$A8,$AC,$8F ; map code 54 (WALL CONTROLS)
  DEFB $00,$0A,$5F,$51,$F5,$95,$B5,$F1 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ; map code 55 (WALL CONTROLS)
  DEFB $00,$00,$00,$00,$00,$00,$FF,$FF ;
  DEFB $FF,$E4,$64,$FF,$92,$FF,$26,$00 ;
  DEFB $FF,$27,$26,$FF,$52,$FF,$96,$00 ;
  DEFB $00,$04,$03,$2F,$10,$90,$20,$60 ; map code 56 (SMALL CRATER)
  DEFB $00,$20,$C4,$F0,$F8,$78,$3E,$1C ;
  DEFB $A0,$20,$70,$90,$1C,$27,$04,$04 ;
  DEFB $1C,$1C,$18,$18,$34,$D0,$88,$80 ;
  DEFB $02,$06,$1E,$43,$01,$07,$08,$40 ; map code 57 (LARGE CRATER)
  DEFB $00,$00,$00,$00,$00,$80,$80,$E0 ;
  DEFB $09,$02,$00,$08,$10,$00,$01,$00 ;
  DEFB $B8,$2F,$67,$4A,$88,$82,$00,$02 ;
  DEFB $07,$07,$03,$02,$02,$01,$01,$06 ; map code 58 (LARGE CRATER)
  DEFB $40,$40,$50,$80,$80,$40,$10,$00 ;
  DEFB $19,$F0,$C8,$42,$48,$40,$02,$90 ;
  DEFB $00,$00,$40,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$02,$20,$00,$08,$00 ; map code 59 (LARGE CRATER)
  DEFB $00,$22,$00,$10,$80,$8A,$47,$58 ;
  DEFB $02,$21,$10,$05,$03,$02,$2E,$02 ;
  DEFB $67,$9F,$83,$00,$00,$00,$00,$00 ;
  DEFB $10,$00,$00,$44,$00,$48,$E0,$19 ; map code 60 (LARGE CRATER)
  DEFB $00,$00,$00,$00,$20,$00,$00,$00 ;
  DEFB $E6,$F9,$FD,$7E,$3E,$1F,$0F,$07 ;
  DEFB $10,$00,$40,$80,$88,$60,$42,$40 ;
  DEFB $0F,$0C,$0C,$0D,$0F,$0C,$0D,$0E ; map code 61 (AIRLOCK DOOR)
  DEFB $F0,$70,$B0,$30,$F0,$B0,$30,$30 ;
  DEFB $0F,$0C,$0C,$0D,$0F,$0C,$0D,$0E ;
  DEFB $F0,$70,$B0,$30,$F0,$B0,$30,$30 ;
  DEFB $00,$00,$00,$00,$FF,$FF,$19,$95 ; map code 62 (AIRLOCK DOOR)
  DEFB $00,$00,$00,$00,$FF,$FF,$19,$95 ;
  DEFB $53,$31,$FF,$FF,$00,$00,$00,$00 ;
  DEFB $53,$31,$FF,$FF,$00,$00,$00,$00 ;
  DEFB $00,$1F,$35,$35,$1F,$00,$7C,$EE ; map code 63 (SPARE TYRES)
  DEFB $00,$8E,$4D,$42,$84,$00,$3E,$44 ;
  DEFB $AA,$AA,$AA,$AA,$AA,$AA,$EE,$7C ;
  DEFB $55,$55,$55,$55,$55,$55,$75,$3E ;
  DEFB $07,$04,$07,$01,$01,$01,$01,$01 ; map code 64 (SLIDING DOOR)
  DEFB $E0,$20,$E0,$80,$80,$80,$80,$80 ;
  DEFB $01,$01,$01,$01,$01,$07,$04,$07 ;
  DEFB $80,$80,$80,$80,$80,$E0,$20,$E0 ;
  DEFB $00,$00,$00,$00,$00,$E0,$A0,$BF ; map code 65 (SLIDING DOOR)
  DEFB $00,$00,$00,$00,$00,$07,$05,$FD ;
  DEFB $BF,$A0,$E0,$00,$00,$00,$00,$00 ;
  DEFB $FD,$05,$07,$00,$00,$00,$00,$00 ;
  DEFB $07,$07,$03,$01,$01,$01,$01,$01 ; map code 66 (SECURITY DOOR)
  DEFB $E0,$E0,$C0,$80,$80,$80,$80,$80 ;
  DEFB $01,$01,$01,$01,$01,$03,$07,$07 ;
  DEFB $80,$80,$80,$80,$80,$C0,$E0,$E0 ;
  DEFB $00,$00,$00,$00,$00,$C0,$E0,$FF ; map code 67 (SECURITY DOOR)
  DEFB $00,$00,$00,$00,$00,$03,$07,$FF ;
  DEFB $FF,$E0,$C0,$00,$00,$00,$00,$00 ;
  DEFB $FF,$07,$03,$00,$00,$00,$00,$00 ;
  DEFB $FF,$F9,$FF,$CF,$B1,$15,$D1,$D5 ; map code 68 (DESK)
  DEFB $00,$00,$00,$00,$7C,$7F,$23,$23 ;
  DEFB $D5,$D1,$15,$F1,$FF,$FF,$FB,$FF ;
  DEFB $23,$23,$7F,$7C,$00,$00,$00,$00 ;
  DEFB $07,$07,$0C,$0C,$0C,$0F,$0C,$00 ; map code 69 (DESK)
  DEFB $E0,$E0,$30,$30,$30,$F0,$30,$00 ;
  DEFB $FF,$D0,$F5,$E0,$EF,$F0,$FB,$FB ;
  DEFB $FF,$0F,$AB,$0F,$FF,$1F,$DF,$DF ;
  DEFB $00,$00,$00,$00,$00,$01,$03,$07 ; map code 70 (CHAIR)
  DEFB $00,$00,$00,$C0,$E0,$70,$B8,$D8 ;
  DEFB $1B,$1D,$0E,$07,$03,$00,$00,$00 ;
  DEFB $E0,$D8,$B8,$70,$60,$00,$00,$00 ;
  DEFB $00,$00,$00,$03,$07,$0E,$1D,$1B ; map code 71 (CHAIR)
  DEFB $00,$00,$00,$00,$00,$80,$C0,$E0 ;
  DEFB $07,$1B,$1D,$0E,$06,$00,$00,$00 ;
  DEFB $D8,$B8,$70,$E0,$C0,$00,$00,$00 ;
  DEFB $00,$00,$00,$06,$0E,$1D,$1B,$07 ; map code 72 (CHAIR)
  DEFB $00,$00,$00,$C0,$E0,$70,$B8,$D8 ;
  DEFB $1B,$1D,$0E,$07,$03,$00,$00,$00 ;
  DEFB $E0,$C0,$80,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$03,$07,$0E,$1D,$1B ; map code 73 (CHAIR)
  DEFB $00,$00,$00,$60,$70,$B8,$D8,$E0 ;
  DEFB $07,$03,$01,$00,$00,$00,$00,$00 ;
  DEFB $D8,$B8,$70,$E0,$C0,$00,$00,$00 ;
  DEFB $1F,$1C,$19,$1B,$1F,$1F,$1F,$13 ; map code 74 (WORK BENCH)
  DEFB $F8,$78,$F8,$B8,$A8,$78,$F8,$D8 ;
  DEFB $18,$13,$1F,$1B,$1E,$1D,$1B,$1F ;
  DEFB $38,$F8,$F8,$38,$D8,$E8,$F8,$F8 ;
  DEFB $00,$10,$38,$38,$D7,$6C,$BC,$84 ; map code 75 (ANALYSER)
  DEFB $00,$00,$00,$90,$FE,$38,$3A,$22 ;
  DEFB $B7,$B7,$CF,$FF,$18,$1F,$00,$00 ;
  DEFB $62,$8A,$EA,$FE,$18,$F8,$00,$00 ;
  DEFB $00,$07,$02,$03,$03,$03,$02,$07 ; map code 76 (CHAIRS)
  DEFB $00,$E0,$30,$B0,$B0,$B0,$30,$E0 ;
  DEFB $00,$07,$02,$03,$03,$03,$02,$07 ;
  DEFB $00,$E0,$30,$B0,$B0,$B0,$30,$E0 ;
  DEFB $3F,$6C,$C4,$84,$CC,$FF,$84,$84 ; map code 77 (COFFEE MACHINE)
  DEFB $FC,$C6,$C7,$C5,$C5,$FF,$20,$2F ;
  DEFB $FC,$84,$87,$FC,$85,$C5,$65,$3D ;
  DEFB $2F,$20,$FF,$27,$A3,$B3,$BE,$BC ;
  DEFB $1F,$1F,$1F,$0A,$0A,$0A,$0A,$0A ; map code 78 (WINDOW)
  DEFB $F8,$E0,$80,$00,$00,$00,$00,$00 ;
  DEFB $0A,$0A,$0A,$0A,$0A,$1F,$1F,$1F ;
  DEFB $00,$00,$00,$00,$00,$80,$E0,$F8 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; map code 79 (WATER TANK)
  DEFB $FF,$FF,$FF,$FF,$F8,$E0,$80,$00 ;
  DEFB $FE,$FC,$FC,$F8,$F8,$F0,$F0,$F0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$F0,$00,$00,$00,$00,$00 ; map code 80 (WATER TANK)
  DEFB $FF,$FF,$0F,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$1F,$07,$01,$00 ; map code 81 (WATER TANK)
  DEFB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $7F,$3F,$3F,$1F,$1F,$0F,$0F,$0F ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map code 82 (WATER TANK)
  DEFB $07,$07,$07,$07,$03,$03,$03,$03 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $03,$03,$03,$03,$07,$07,$07,$07 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map code 83 (WATER TANK)
  DEFB $0F,$0F,$0F,$1F,$1F,$3F,$3F,$7F ;
  DEFB $00,$01,$07,$1F,$FF,$FF,$FF,$FF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map code 84 (WATER TANK)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$F0,$FF,$FF ;
  DEFB $00,$00,$00,$00,$00,$0F,$FF,$FF ;
  DEFB $F0,$F0,$F0,$F8,$F8,$FC,$FC,$FE ; map code 85 (WATER TANK)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ;
  DEFB $00,$80,$E0,$F8,$FF,$FF,$FF,$FF ;
  DEFB $E0,$E0,$E0,$E0,$C0,$C0,$C0,$C0 ; map code 86 (WATER TANK)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$C0,$C0,$C0,$E0,$E0,$E0,$E0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map code 87 (WATER TANK)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$07,$FB,$85,$FD,$FA,$04,$F8 ; map code 88 (WATER PUMP)
  DEFB $00,$80,$C0,$4C,$4A,$79,$49,$49 ;
  DEFB $FF,$07,$FB,$85,$FD,$FB,$07,$FF ;
  DEFB $CB,$FF,$7F,$4E,$CC,$C0,$80,$00 ;
  DEFB $E0,$F0,$78,$3C,$1E,$0F,$07,$03 ; map code 89 (PROCESS REDUCER)
  DEFB $00,$00,$00,$00,$00,$00,$80,$C0 ;
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $E0,$F0,$78,$3C,$1E,$0F,$07,$03 ;
  DEFB $0F,$07,$0F,$0A,$0A,$0A,$0A,$0A ; map code 90 (CONVEYOR BELT)
  DEFB $C0,$80,$FF,$AA,$AA,$AA,$AA,$AA ;
  DEFB $0A,$0A,$0A,$0A,$0A,$0F,$07,$0F ;
  DEFB $AA,$AA,$AA,$AA,$AA,$FF,$80,$C0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$01 ; map code 91 (PROCESS REDUCER)
  DEFB $03,$07,$0F,$1E,$3C,$78,$F0,$E0 ;
  DEFB $03,$07,$0F,$1E,$3C,$78,$F0,$E0 ;
  DEFB $C0,$80,$00,$00,$00,$00,$00,$00 ;
  DEFB $07,$08,$08,$1F,$10,$1F,$0A,$0A ; map code 92 (PROCESS REDUCER)
  DEFB $E0,$70,$30,$F8,$B8,$F8,$D0,$D0 ;
  DEFB $0A,$0A,$3E,$22,$22,$FE,$FE,$FE ;
  DEFB $D0,$D0,$FC,$C4,$C4,$FF,$FF,$FF ;
  DEFB $FE,$FE,$FE,$22,$22,$3E,$0A,$0A ; map code 93 (PROCESS REDUCER)
  DEFB $FF,$FF,$FF,$C4,$C4,$FC,$D0,$D0 ;
  DEFB $0A,$0A,$1F,$10,$1F,$08,$08,$07 ;
  DEFB $D0,$D0,$F8,$B8,$F8,$30,$70,$E0 ;
  DEFB $00,$00,$FF,$AA,$AA,$AA,$AA,$AA ; map code 94 (CONVEYOR BELT)
  DEFB $00,$00,$FF,$AA,$AA,$AA,$AA,$AA ;
  DEFB $AA,$AA,$AA,$AA,$AA,$FF,$00,$00 ;
  DEFB $AA,$AA,$AA,$AA,$AA,$FF,$00,$00 ;
  DEFB $00,$00,$03,$07,$0F,$1F,$3F,$3F ; map code 95 (PROCESS REDUCER)
  DEFB $1F,$FF,$FF,$FF,$FF,$FF,$F0,$C0 ;
  DEFB $7F,$7F,$7E,$FE,$FC,$FC,$FC,$FC ;
  DEFB $80,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $F8,$FF,$FF,$FF,$FF,$FF,$0F,$03 ; map code 96 (PROCESS REDUCER)
  DEFB $00,$00,$C0,$E0,$F0,$F8,$FC,$FC ;
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $FE,$FE,$7E,$7F,$3F,$3F,$3F,$3F ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$01 ; map code 97 (PROCESS REDUCER)
  DEFB $3F,$3F,$3F,$3F,$7F,$7E,$FE,$FE ;
  DEFB $03,$0F,$FF,$FF,$FF,$FF,$FF,$F8 ;
  DEFB $FC,$FC,$F8,$F0,$E0,$C0,$00,$00 ;
  DEFB $FC,$FC,$FC,$FC,$FE,$7E,$7F,$7F ; map code 98 (PROCESS REDUCER)
  DEFB $00,$00,$00,$00,$00,$00,$00,$80 ;
  DEFB $3F,$3F,$1F,$0F,$07,$03,$00,$00 ;
  DEFB $C0,$F0,$FF,$FF,$FF,$FF,$FF,$1F ;
  DEFB $FC,$C4,$DF,$D0,$DF,$C4,$DF,$D0 ; map code 99 (EXTRACT MACHINE)
  DEFB $7C,$BE,$DF,$2F,$97,$4B,$EF,$29 ;
  DEFB $D0,$DF,$C4,$DF,$D0,$DF,$C4,$FC ;
  DEFB $29,$EF,$49,$97,$2F,$DF,$BE,$7C ;
  DEFB $03,$1E,$22,$1E,$0A,$0A,$7E,$56 ; map code 100 (PROCESS REDUCER)
  DEFB $C0,$F8,$F4,$F8,$D0,$D0,$FE,$FA ;
  DEFB $56,$7E,$0A,$0A,$1E,$22,$1E,$03 ;
  DEFB $FA,$FE,$D0,$D0,$F8,$F4,$F8,$C0 ;
  DEFB $01,$73,$FC,$FB,$CB,$B4,$B7,$49 ; map code 101 (PILE OF RUBBLE)
  DEFB $C0,$E0,$FE,$7F,$4F,$B7,$7A,$7A ;
  DEFB $3B,$63,$59,$BC,$BC,$73,$1F,$01 ;
  DEFB $B6,$C6,$3A,$DB,$D7,$3F,$EF,$86 ;
  DEFB $00,$00,$3F,$3F,$3A,$35,$3A,$35 ; map code 102 (ALGAE TANK)
  DEFB $00,$00,$FC,$FC,$AC,$5C,$AC,$5C ;
  DEFB $3A,$35,$3A,$35,$3A,$35,$3A,$35 ;
  DEFB $AC,$5C,$AC,$5C,$AC,$5C,$AC,$5C ;
  DEFB $3A,$35,$3A,$35,$3A,$35,$3A,$35 ; map code 103 (ALGAE TANK)
  DEFB $AC,$5C,$AC,$5C,$AC,$5C,$AC,$5C ;
  DEFB $3A,$35,$3A,$35,$3A,$35,$3A,$35 ;
  DEFB $AC,$5C,$AC,$5C,$AC,$5C,$AC,$5C ;
  DEFB $3A,$35,$3A,$35,$3A,$35,$3A,$35 ; map code 104 (ALGAE TANK)
  DEFB $AC,$5C,$AC,$5C,$AC,$5C,$AC,$5C ;
  DEFB $3A,$35,$3A,$35,$3F,$3F,$00,$00 ;
  DEFB $AC,$5C,$AC,$5C,$FC,$FC,$00,$00 ;
  DEFB $10,$38,$6C,$C6,$63,$31,$58,$8C ; map code 105 (CONTROL SYSTEM)
  DEFB $00,$00,$00,$00,$00,$80,$C0,$60 ;
  DEFB $56,$23,$61,$F0,$79,$3E,$1D,$08 ;
  DEFB $30,$18,$8C,$C6,$63,$37,$5F,$8F ;
  DEFB $00,$00,$00,$00,$0A,$0F,$1A,$0F ; map code 106 (CONTROL SYSTEM)
  DEFB $00,$00,$00,$00,$50,$F0,$A8,$F0 ;
  DEFB $0D,$3F,$25,$25,$E5,$FF,$FF,$FF ;
  DEFB $B0,$FC,$A4,$A4,$A7,$FF,$FF,$FF ;
  DEFB $00,$00,$00,$00,$00,$0A,$1F,$26 ; map code 107 (CONTROL SYSTEM)
  DEFB $00,$00,$00,$00,$00,$50,$F8,$64 ;
  DEFB $1E,$7E,$4F,$46,$FF,$FE,$FF,$FF ;
  DEFB $78,$7E,$F2,$62,$FF,$7F,$FF,$FF ;
  DEFB $00,$00,$00,$00,$00,$01,$03,$06 ; map code 108 (CONTROL SYSTEM)
  DEFB $08,$1C,$36,$63,$C6,$8C,$1A,$31 ;
  DEFB $0C,$18,$31,$63,$C6,$EC,$FA,$F1 ;
  DEFB $6A,$C4,$82,$07,$8E,$5C,$B8,$10 ;
  DEFB $FF,$80,$FF,$43,$21,$11,$09,$05 ; map code 109 (VID- SCREEN)
  DEFB $FF,$01,$FF,$CE,$9C,$B8,$B0,$A0 ;
  DEFB $3D,$25,$25,$E5,$A5,$A7,$BC,$F3 ;
  DEFB $BC,$A4,$A4,$A7,$A5,$E5,$3D,$CF ;
  DEFB $00,$00,$30,$48,$CF,$C8,$FA,$AA ; map code 110 (CONTROL SYSTEM)
  DEFB $01,$01,$07,$05,$FD,$05,$AD,$AD ;
  DEFB $AA,$FF,$CD,$FF,$78,$30,$00,$00 ;
  DEFB $AD,$FD,$57,$FF,$07,$07,$01,$01 ;
  DEFB $0F,$1E,$2B,$2A,$1F,$08,$0B,$08 ; map code 111 (CONTROL SYSTEM)
  DEFB $F0,$78,$DC,$5C,$F8,$70,$D0,$70 ;
  DEFB $0B,$08,$0B,$08,$0B,$3F,$20,$FF ;
  DEFB $D0,$70,$D0,$70,$D0,$FC,$1C,$FF ;
  DEFB $80,$80,$E0,$A0,$BF,$A0,$B5,$B5 ; map code 112 (CONTROL SYSTEM)
  DEFB $00,$00,$0C,$12,$FF,$13,$5F,$55 ;
  DEFB $B5,$BF,$EA,$FF,$E0,$E0,$80,$80 ;
  DEFB $55,$DF,$B3,$FF,$1E,$0C,$00,$00 ;
  DEFB $FF,$20,$3F,$0B,$08,$0B,$08,$0B ; map code 113 (CONTROL SYSTEM)
  DEFB $FF,$1C,$FC,$D0,$70,$D0,$70,$D0 ;
  DEFB $08,$0B,$08,$1F,$2A,$2B,$1E,$0F ;
  DEFB $70,$D0,$30,$F8,$5C,$DC,$78,$F0 ;
  DEFB $FF,$81,$81,$FF,$00,$7E,$7E,$00 ; map code 114 (ISAAC COMP)
  DEFB $00,$7E,$7E,$00,$FF,$81,$81,$FF ;
  DEFB $FF,$81,$81,$FF,$00,$7E,$7E,$00 ;
  DEFB $00,$7E,$7E,$00,$FF,$81,$81,$FF ;
  DEFB $02,$09,$38,$0A,$95,$4D,$33,$4F ; map code 115 (BUSH)
  DEFB $40,$64,$88,$AE,$30,$4D,$F2,$8C ;
  DEFB $93,$05,$DA,$22,$54,$0D,$14,$02 ;
  DEFB $CB,$B0,$AE,$89,$C4,$72,$40,$A0 ;
  DEFB $00,$00,$00,$02,$0A,$19,$09,$24 ; map code 116 (TREE)
  DEFB $02,$09,$2A,$A4,$4E,$48,$2A,$9A ;
  DEFB $1B,$48,$25,$D2,$4F,$51,$AA,$05 ;
  DEFB $94,$79,$0D,$D6,$26,$FF,$3F,$57 ;
  DEFB $2A,$13,$4A,$84,$46,$E8,$11,$9C ; map code 117 (TREE)
  DEFB $80,$00,$A0,$44,$C8,$4C,$70,$C2 ;
  DEFB $70,$25,$B5,$6F,$7E,$F9,$F4,$E1 ;
  DEFB $8C,$B2,$44,$EB,$5C,$2A,$C9,$20 ;
  DEFB $09,$18,$06,$63,$9F,$23,$45,$39 ; map code 118 (TREE)
  DEFB $27,$9F,$7F,$C6,$4E,$15,$6C,$2D ;
  DEFB $0A,$12,$05,$01,$00,$01,$00,$00 ;
  DEFB $8A,$BA,$55,$28,$CA,$44,$44,$0A ;
  DEFB $E4,$F8,$FF,$65,$A4,$3B,$52,$98 ; map code 119 (TREE)
  DEFB $40,$84,$25,$CE,$79,$14,$8B,$2A ;
  DEFB $29,$CE,$57,$54,$AD,$54,$0A,$12 ;
  DEFB $C0,$20,$10,$C0,$20,$80,$00,$00 ;
  DEFB $07,$18,$23,$4E,$55,$9A,$B7,$AA ; map code 120 (FOUNTAIN)
  DEFB $E0,$18,$C4,$B2,$5A,$A9,$D5,$6D ;
  DEFB $B6,$AB,$95,$5A,$4D,$23,$18,$07 ;
  DEFB $55,$ED,$59,$AA,$72,$C4,$18,$E0 ;
  DEFB $01,$04,$03,$0F,$02,$0E,$03,$07 ; map code 121 (FLOWER)
  DEFB $50,$E0,$F8,$30,$DC,$D0,$38,$F4 ;
  DEFB $01,$02,$00,$0C,$12,$01,$17,$00 ;
  DEFB $D0,$40,$40,$98,$A0,$C0,$F2,$00 ;
  DEFB $00,$06,$01,$0F,$12,$05,$04,$02 ; map code 122 (FLOWER)
  DEFB $40,$80,$F0,$88,$E0,$50,$50,$40 ;
  DEFB $00,$00,$01,$19,$25,$05,$14,$00 ;
  DEFB $40,$80,$0C,$12,$10,$24,$A8,$00 ;
  DEFB $00,$00,$00,$00,$02,$01,$07,$01 ; map code 123 (FLOWER)
  DEFB $00,$00,$00,$80,$A0,$C0,$70,$C0 ;
  DEFB $53,$22,$52,$09,$08,$0A,$12,$00 ;
  DEFB $A0,$80,$0A,$04,$8A,$90,$94,$00 ;
  DEFB $00,$20,$00,$04,$12,$4A,$00,$00 ; map code 124 (GRASS)
  DEFB $01,$05,$00,$00,$80,$A0,$00,$00 ;
  DEFB $04,$14,$00,$00,$05,$15,$00,$00 ;
  DEFB $04,$15,$00,$80,$00,$48,$00,$00 ;
  DEFB $47,$98,$23,$4C,$51,$96,$A4,$A9 ; map code 125 (REACTOR)
  DEFB $E2,$19,$C4,$32,$8A,$69,$25,$95 ;
  DEFB $A9,$A4,$96,$51,$4C,$23,$98,$47 ;
  DEFB $95,$25,$69,$8A,$32,$C4,$19,$E2 ;
  DEFB $1F,$DF,$9F,$BC,$89,$C6,$84,$8C ; map code 126 (ACCESS WAY)
  DEFB $F8,$F8,$F8,$38,$90,$60,$3F,$30 ;
  DEFB $8E,$87,$C7,$89,$BC,$9F,$DF,$1F ;
  DEFB $7F,$FF,$E0,$90,$38,$F8,$F8,$F8 ;
  DEFB $F8,$89,$89,$8F,$89,$B9,$89,$BF ; map code 127 (GENERA- TOR)
  DEFB $00,$F8,$08,$7E,$41,$7F,$7E,$08 ;
  DEFB $B9,$8F,$BF,$BF,$BF,$B9,$B9,$F8 ;
  DEFB $08,$7E,$41,$7F,$7E,$08,$F8,$00 ;
  DEFB $00,$01,$71,$99,$94,$93,$92,$F2 ; map code 128 (GENERA- TOR)
  DEFB $7C,$C4,$44,$C4,$44,$C7,$5C,$44 ;
  DEFB $93,$F7,$FF,$FC,$F9,$71,$01,$00 ;
  DEFB $DF,$DF,$C7,$5C,$DC,$5C,$DC,$7C ;
  DEFB $00,$00,$00,$FF,$87,$F7,$F7,$F7 ; map code 129 (BED)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $F7,$F7,$F7,$87,$FF,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; map code 130 (BED)
  DEFB $00,$00,$00,$FF,$E1,$EF,$EF,$EF ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $EF,$EF,$EF,$E1,$FF,$00,$00,$00 ;
  DEFB $00,$7F,$FF,$E0,$C0,$C0,$E0,$C4 ; map code 131 (SHOWER)
  DEFB $00,$FF,$FF,$07,$00,$00,$02,$01 ;
  DEFB $FE,$C4,$E0,$C0,$C0,$E0,$FF,$7F ;
  DEFB $02,$04,$02,$01,$02,$07,$FF,$FE ;
  DEFB $03,$03,$00,$FF,$FF,$C0,$80,$80 ; map code 132 (BATH)
  DEFB $3F,$3F,$00,$FF,$FF,$03,$05,$03 ;
  DEFB $80,$80,$C0,$FF,$FF,$00,$00,$00 ;
  DEFB $03,$05,$03,$FF,$FF,$00,$00,$00 ;
  DEFB $00,$00,$7F,$43,$44,$44,$5C,$62 ; map code 133 (TABLE)
  DEFB $00,$00,$FE,$02,$82,$42,$22,$42 ;
  DEFB $61,$50,$4B,$44,$40,$7F,$00,$00 ;
  DEFB $42,$8A,$12,$02,$02,$FE,$00,$00 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ; map code 134 (LOCKERS)
  DEFB $FE,$C2,$C2,$F2,$92,$9E,$94,$94 ;
  DEFB $03,$03,$03,$03,$03,$03,$03,$03 ;
  DEFB $94,$94,$9E,$92,$F2,$C2,$C2,$FE ;
  DEFB $7F,$41,$41,$4F,$49,$79,$29,$29 ; map code 135 (LOCKERS)
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $29,$29,$79,$49,$4F,$43,$43,$7F ;
  DEFB $C0,$C0,$C0,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $00,$07,$08,$17,$2F,$FF,$80,$BF ; map code 136 (FOOD MACHINE)
  DEFB $00,$E0,$10,$E8,$F4,$FF,$01,$FD ;
  DEFB $BF,$BF,$80,$FF,$55,$55,$55,$77 ;
  DEFB $FD,$FD,$01,$FF,$55,$57,$50,$70 ;
  DEFB $00,$00,$00,$FF,$87,$F7,$F7,$F7 ; map code 137 (MEDI- BE)
  DEFB $00,$00,$00,$FF,$FF,$FF,$FF,$FF ;
  DEFB $F7,$F7,$F7,$87,$FF,$00,$00,$00 ;
  DEFB $FF,$FF,$FF,$FF,$FF,$00,$00,$00 ;
  DEFB $00,$00,$00,$24,$7E,$42,$DB,$FF ; map code 138 (LIFE MONITORS)
  DEFB $00,$00,$00,$24,$7E,$42,$DB,$FF ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $FF,$FF,$00,$00,$00,$00,$00,$00 ;
  DEFB $08,$1C,$36,$73,$C9,$64,$B2,$99 ; map code 139 (CUPBOARD)
  DEFB $00,$00,$00,$00,$80,$C0,$60,$30 ;
  DEFB $8C,$86,$83,$81,$00,$00,$00,$0F ;
  DEFB $98,$4C,$26,$93,$CE,$6C,$38,$D0 ;
  DEFB $00,$00,$00,$00,$00,$C0,$E0,$E0 ; map code 140 (OPEN DOOR)
  DEFB $00,$00,$00,$00,$00,$03,$07,$07 ;
  DEFB $E0,$E0,$C0,$00,$00,$00,$00,$00 ;
  DEFB $07,$07,$03,$00,$00,$00,$00,$00 ;
  DEFB $07,$07,$03,$00,$00,$00,$00,$00 ; map code 141 (OPEN DOOR)
  DEFB $E0,$E0,$C0,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$03,$07,$07 ;
  DEFB $00,$00,$00,$00,$00,$C0,$E0,$E0 ;
  DEFB $00,$00,$00,$00,$00,$00,$01,$03 ; map codes 142, 146 (LASER GUN)
  DEFB $00,$08,$10,$20,$40,$C0,$80,$00 ;
  DEFB $03,$03,$06,$0E,$06,$02,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$07,$07 ; map codes 143, 171 (KEY)
  DEFB $00,$00,$00,$00,$00,$00,$E0,$E0 ;
  DEFB $07,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $E0,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map codes 144, 153 (LIGHT SABRE)
  DEFB $00,$02,$04,$08,$10,$20,$40,$80 ;
  DEFB $01,$0E,$06,$0A,$10,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$60,$33 ; map codes 145, 155, 174 (DEAD BODY)
  DEFB $00,$00,$00,$00,$00,$00,$00,$07 ;
  DEFB $1F,$CF,$7C,$31,$03,$02,$00,$00 ;
  DEFB $CC,$F8,$70,$EC,$0C,$00,$00,$00 ;
  DEFB $00,$01,$01,$02,$07,$07,$0B,$0B ; map codes 200 to 207, 210 to 213, 215
  DEFB $00,$80,$80,$40,$E0,$E0,$D0,$D0 ; to 218, 255 (Raider human); human
  DEFB $13,$16,$04,$0C,$08,$08,$18,$00 ; holding nothing, LASER HEAD, ZEEKER,
  DEFB $C8,$68,$20,$30,$10,$10,$18,$00 ; BLAST TORCH
  DEFB $00,$01,$01,$00,$01,$03,$67,$1D ; human holding COFFEE TOKEN, DROID KEY,
  DEFB $00,$80,$80,$40,$E0,$F0,$D0,$D0 ; LASER PACK-1, LASER PACK-2
  DEFB $01,$03,$02,$06,$04,$04,$0C,$00 ;
  DEFB $E0,$C0,$60,$20,$30,$10,$30,$00 ;
  DEFB $00,$00,$80,$40,$20,$10,$09,$07 ; human holding LIGHT SABRE
  DEFB $00,$60,$60,$10,$78,$FC,$F4,$74 ;
  DEFB $00,$00,$00,$01,$01,$01,$03,$00 ;
  DEFB $72,$F2,$D8,$88,$0C,$04,$0C,$00 ;
  DEFB $00,$01,$01,$06,$0F,$13,$13,$0E ; human holding LASER GUN
  DEFB $00,$80,$82,$4C,$F4,$C8,$00,$C0 ;
  DEFB $1D,$0B,$06,$04,$0C,$08,$18,$00 ;
  DEFB $C0,$C0,$60,$20,$30,$10,$18,$00 ;
  DEFB $00,$01,$01,$40,$21,$33,$1F,$11 ; human holding LASER PISTOL
  DEFB $00,$80,$80,$40,$E0,$F0,$D0,$D0 ;
  DEFB $01,$03,$03,$06,$04,$04,$0C,$00 ;
  DEFB $C8,$E8,$60,$20,$30,$10,$30,$00 ;
  DEFB $00,$01,$01,$03,$07,$18,$A7,$5B ; human holding DEAD BODY, DEAD BODY
  DEFB $00,$80,$80,$C0,$D8,$18,$F4,$E8 ;
  DEFB $00,$03,$06,$04,$0C,$08,$18,$00 ;
  DEFB $04,$C4,$64,$20,$30,$10,$18,$00 ;
  DEFB $00,$00,$00,$00,$04,$02,$01,$01 ; map code 147 (LASER PISTOL)
  DEFB $00,$00,$00,$00,$00,$00,$00,$80 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$80,$80,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$03,$07,$0E,$0C ; terrain hit animation frame 1 (8268)
  DEFB $00,$00,$00,$00,$C0,$E0,$70,$30 ;
  DEFB $0C,$0E,$07,$03,$00,$00,$00,$00 ;
  DEFB $30,$70,$E0,$C0,$00,$00,$00,$00 ;
  DEFB $00,$00,$03,$0F,$1C,$18,$30,$30 ; terrain hit animation frame 2 (8268)
  DEFB $00,$00,$C0,$F0,$38,$18,$0C,$0C ;
  DEFB $30,$30,$18,$1C,$0F,$03,$00,$00 ;
  DEFB $0C,$0C,$18,$38,$F0,$C0,$00,$00 ;
  DEFB $00,$07,$1F,$3C,$30,$70,$60,$60 ; terrain hit animation frame 3 (8268)
  DEFB $00,$E0,$F8,$3C,$0C,$0E,$06,$06 ;
  DEFB $60,$60,$70,$30,$3C,$1F,$07,$00 ;
  DEFB $06,$06,$0E,$0C,$3C,$F8,$E0,$00 ;
  DEFB $07,$1F,$3C,$70,$60,$E0,$C0,$C0 ; terrain hit animation frame 4 (8268)
  DEFB $E0,$F8,$3C,$0E,$06,$07,$03,$03 ;
  DEFB $C0,$C0,$E0,$60,$70,$3C,$1F,$07 ;
  DEFB $03,$03,$07,$06,$0E,$3C,$F8,$E0 ;
  DEFB $00,$00,$00,$00,$00,$1D,$07,$00 ; human holding PISTOL
  DEFB $00,$60,$60,$10,$F0,$70,$D0,$30 ;
  DEFB $00,$00,$00,$01,$01,$01,$03,$00 ;
  DEFB $F0,$F0,$98,$88,$0C,$04,$0C,$00 ;
  DEFB $00,$00,$00,$7F,$07,$02,$01,$00 ; human holding AUTO- RIFLE
  DEFB $00,$60,$60,$10,$F8,$78,$F0,$70 ;
  DEFB $00,$00,$00,$01,$01,$01,$03,$00 ;
  DEFB $F0,$F0,$98,$88,$0C,$04,$0C,$00 ;
  DEFB $00,$01,$05,$06,$0F,$2B,$48,$4F ; human holding PHOTON
  DEFB $00,$80,$80,$40,$E0,$E0,$2A,$FF ;
  DEFB $5C,$2B,$06,$04,$0C,$08,$18,$00 ;
  DEFB $2A,$C0,$60,$20,$30,$10,$18,$00 ;
  DEFB $00,$01,$01,$00,$01,$33,$3F,$11 ; human holding DROID PROBE, MEDI- PROBE
  DEFB $00,$80,$80,$40,$E0,$D0,$D0,$E0 ;
  DEFB $13,$03,$02,$06,$04,$04,$0C,$00 ;
  DEFB $C0,$E0,$60,$20,$30,$10,$30,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; human holding LAWN MOWER
  DEFB $00,$00,$00,$C0,$C0,$30,$78,$B8 ;
  DEFB $03,$04,$08,$10,$12,$27,$7F,$EE ;
  DEFB $1C,$1C,$1C,$36,$22,$23,$21,$63 ;
  DEFB $00,$01,$01,$00,$09,$09,$07,$01 ; human holding COFFEE
  DEFB $00,$80,$80,$40,$E0,$D0,$D0,$D0 ;
  DEFB $01,$03,$02,$06,$04,$04,$0C,$00 ;
  DEFB $E0,$C0,$40,$60,$20,$20,$60,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$07 ; map code 149 (PISTOL)
  DEFB $00,$00,$00,$00,$00,$00,$00,$C0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$60,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$10,$08,$04,$06,$03,$03 ; map code 150 (AUTO- RIFLE)
  DEFB $00,$00,$00,$00,$00,$00,$00,$80 ;
  DEFB $06,$04,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$40,$60,$30,$20,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$01,$03 ; map codes 240 to 249 (Operative patrol
  DEFB $00,$00,$00,$00,$00,$00,$80,$C0 ; droid)
  DEFB $03,$01,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$80,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$03,$07,$0F,$0F ; map codes 200 to 207, 210 to 213, 215
  DEFB $00,$00,$00,$00,$C0,$E0,$F0,$F0 ; to 218, 230 to 239, 255 (Raider human,
  DEFB $0F,$0F,$07,$03,$00,$00,$00,$00 ; Operative android)
  DEFB $F0,$F0,$E0,$C0,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$03,$0F,$0F,$1F,$1F ; map codes 220 to 229 (Operative sentry
  DEFB $00,$00,$00,$C0,$F0,$F0,$F8,$F8 ; droid)
  DEFB $1F,$1F,$0F,$0F,$03,$00,$00,$00 ;
  DEFB $F8,$F8,$F0,$F0,$C0,$00,$00,$00 ;
  DEFB $00,$00,$03,$03,$03,$1F,$23,$41 ; map code 154 (PHOTON)
  DEFB $00,$00,$80,$C0,$C0,$C0,$C0,$C0 ;
  DEFB $40,$40,$40,$27,$1C,$18,$00,$00 ;
  DEFB $00,$00,$14,$FE,$14,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$01,$08,$07 ; map code 156 (SENTRY DROID)
  DEFB $00,$00,$00,$00,$00,$00,$E2,$F4 ;
  DEFB $0B,$33,$98,$53,$24,$33,$79,$00 ;
  DEFB $CD,$39,$CA,$3E,$F4,$CC,$1E,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$20 ; map code 157 (ANDROID)
  DEFB $00,$00,$00,$00,$00,$00,$00,$02 ;
  DEFB $04,$83,$D8,$40,$1D,$7B,$C1,$04 ;
  DEFB $04,$90,$C0,$48,$DE,$DC,$41,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$0C,$42 ; map code 158 (MASTER DROID)
  DEFB $00,$00,$00,$00,$10,$20,$20,$FB ;
  DEFB $61,$55,$35,$7D,$FD,$71,$3A,$0C ;
  DEFB $9C,$BE,$BE,$F2,$F2,$ED,$F3,$44 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map code 159 (PATROL DROID)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$08,$44,$01,$09,$20,$00 ;
  DEFB $00,$00,$C0,$02,$90,$08,$20,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$14 ; map code 160 (COMBAT DROID)
  DEFB $00,$00,$00,$00,$00,$80,$40,$44 ;
  DEFB $0C,$3D,$1A,$56,$93,$31,$78,$00 ;
  DEFB $C8,$5B,$AC,$C8,$E8,$EC,$DE,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$03 ; map code 161 (COFFEE TOKEN)
  DEFB $00,$00,$00,$00,$00,$00,$00,$C0 ;
  DEFB $03,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$78,$48,$78,$01,$03,$01,$00 ; map codes 162, 175 (CRATES)
  DEFB $00,$00,$40,$E0,$B0,$18,$8C,$D8 ;
  DEFB $3E,$22,$3E,$22,$3E,$22,$3E,$00 ;
  DEFB $70,$20,$00,$7E,$42,$5E,$5E,$7E ;
  DEFB $00,$00,$00,$00,$00,$00,$01,$01 ; map codes 163, 176 (DROID PROBE)
  DEFB $00,$00,$00,$00,$00,$00,$80,$C0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $80,$80,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$01,$01 ; map codes 164, 177 (MEDI- PROBE)
  DEFB $00,$00,$00,$00,$00,$40,$80,$E0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $80,$80,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$04,$03 ; map codes 165, 178 (DROID KEY)
  DEFB $00,$00,$00,$00,$00,$00,$60,$E0 ;
  DEFB $04,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $60,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$03,$0F,$1F,$1F,$3F,$3F ; map codes 179, 208 to 209, 214, 219
  DEFB $00,$00,$C0,$F0,$F8,$F8,$FC,$FC ; (Raider combat droid)
  DEFB $3F,$3F,$1F,$1F,$0F,$03,$00,$00 ;
  DEFB $FC,$FC,$F8,$F8,$F0,$C0,$00,$00 ;
  DEFB $00,$00,$00,$00,$02,$07,$07,$03 ; map codes 167, 180 (LASER PACK-1)
  DEFB $00,$00,$00,$00,$00,$00,$80,$C0 ;
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $E0,$E0,$40,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$02,$07,$03 ; map codes 168, 181 (LASER PACK-2)
  DEFB $00,$00,$00,$00,$00,$00,$00,$80 ;
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$80,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$01,$03,$07,$07 ; map codes 172, 182 (LASER PACK-3)
  DEFB $00,$00,$00,$00,$00,$80,$C0,$E0 ;
  DEFB $03,$01,$00,$00,$00,$00,$00,$00 ;
  DEFB $E0,$C0,$80,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$01 ; map codes 169, 183 (PISTOL CLIP)
  DEFB $00,$00,$00,$00,$00,$00,$00,$80 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $C0,$60,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$01 ; map codes 170, 184 (RIFLE CLIP)
  DEFB $00,$00,$00,$00,$00,$80,$C0,$C0 ;
  DEFB $03,$07,$06,$00,$00,$00,$00,$00 ;
  DEFB $80,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$01 ; map codes 173, 185 (COFFEE)
  DEFB $00,$00,$00,$00,$00,$00,$00,$80 ;
  DEFB $01,$01,$00,$00,$00,$00,$00,$00 ;
  DEFB $80,$80,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$01 ; map codes 166, 186 (LAWN MOWER)
  DEFB $00,$00,$00,$00,$30,$40,$80,$00 ;
  DEFB $01,$02,$07,$0E,$00,$00,$00,$00 ;
  DEFB $20,$70,$F0,$E0,$00,$00,$00,$00 ;
  DEFB $03,$06,$0D,$7D,$0D,$06,$03,$0A ; map codes 187, 220 to 229 (Operative
  DEFB $C0,$E0,$F0,$F0,$F0,$E0,$C0,$D0 ; sentry droid)
  DEFB $1E,$36,$22,$22,$23,$30,$78,$00 ;
  DEFB $F8,$EC,$C4,$C4,$C4,$0C,$1E,$00 ;
  DEFB $40,$20,$31,$30,$28,$07,$01,$01 ; map codes 188, 230 to 239 (Operative
  DEFB $00,$A0,$E0,$E0,$40,$F8,$E4,$E2 ; android)
  DEFB $01,$02,$07,$06,$04,$0C,$1C,$00 ;
  DEFB $82,$67,$65,$30,$18,$0C,$1C,$00 ;
  DEFB $07,$CF,$79,$CD,$1F,$17,$15,$37 ; map code 189
  DEFB $E0,$F3,$9E,$B3,$F8,$F8,$F8,$FC ;
  DEFB $25,$27,$6D,$4D,$49,$FF,$89,$FF ;
  DEFB $FC,$7C,$FE,$7E,$6E,$FF,$6F,$FF ;
  DEFB $00,$00,$00,$00,$03,$05,$03,$01 ; map codes 190, 240 to 249 (Operative
  DEFB $00,$00,$00,$00,$C0,$A0,$C0,$80 ; patrol droid)
  DEFB $02,$04,$00,$00,$00,$00,$00,$00 ;
  DEFB $40,$20,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$07,$0B,$19,$0F,$07,$35,$3D ; map codes 191, 208 to 209, 214, 219
  DEFB $00,$E0,$D0,$98,$F0,$E0,$EC,$FC ; (Raider combat droid)
  DEFB $35,$15,$15,$15,$17,$30,$78,$00 ;
  DEFB $EC,$E8,$E8,$E8,$E8,$0C,$1E,$00 ;
  DEFB $07,$09,$07,$03,$01,$0F,$05,$03 ; map code 192
  DEFB $E0,$90,$E0,$C0,$80,$F0,$A0,$C0 ;
  DEFB $05,$07,$05,$04,$04,$0C,$1E,$00 ;
  DEFB $A0,$E0,$A0,$20,$20,$30,$78,$00 ;
  DEFB $0F,$1B,$31,$79,$9D,$8F,$54,$19 ; map codes 193, 250 to 254 (Operative
  DEFB $F0,$D8,$8C,$9E,$B9,$F1,$2A,$98 ; master droid)
  DEFB $3C,$3D,$7D,$79,$FB,$FB,$77,$17 ;
  DEFB $3C,$BC,$BE,$9E,$DF,$DF,$EE,$E8 ;
  DEFB $07,$1F,$3F,$7F,$7F,$FF,$FF,$FF ; map codes 194, 250 to 254 (Operative
  DEFB $E0,$F8,$FC,$FE,$FE,$FF,$FF,$FF ; master droid)
  DEFB $FF,$FF,$FF,$7F,$7F,$3F,$1F,$07 ;
  DEFB $FF,$FF,$FF,$FE,$FE,$FC,$F8,$E0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map codes 118, 195 (TREE)
  DEFB $07,$03,$01,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $E0,$C0,$80,$00,$00,$00,$00,$00 ; map codes 119, 196 (TREE)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map codes 117, 197 (TREE)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$80,$C0,$E0 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; map codes 116, 198 (TREE)
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$01,$03,$07 ;
  DEFB $01,$10,$00,$00,$88,$00,$00,$00 ; map codes 115, 199 (BUSH)
  DEFB $00,$04,$80,$00,$00,$88,$00,$00 ;
  DEFB $22,$00,$00,$44,$00,$10,$01,$00 ;
  DEFB $00,$20,$02,$00,$00,$10,$00,$00 ;
  DEFB $00,$00,$00,$00,$00,$00,$01,$02 ; Unused
  DEFB $00,$00,$00,$00,$00,$00,$80     ;

; Object type records
;
; Used by many routines (87FB finds a record). 16 bytes for each object code
; from 146: use flags, damage drop-off (or, for a clip, its size), range, base
; accuracy, accuracy per skill point, ammunition type, aimed and snap shot
; rates, weight, bulk, obstruction, melee damage row, fire damage row, melee
; rate, and two unused bytes. See the objects page for what each byte does and
; a table of them all.
;
; Julian Gollop's own label for this table was OBJECT (see his names).
  DEFB $03,$FF,$FF,$18,$04,$A7,$08,$10 ; Object 146 (LASER GUN): flags 3,
  DEFB $05,$02,$01,$00,$02,$30,$00,$00 ; drop-off/size 255, range 255, accuracy
                                       ; 24+4/skill, ammo LASER PACK-1 (167),
                                       ; rates 8/16, weight 5, bulk 2,
                                       ; obstruction 1, melee row 0, fire row
                                       ; 2, melee rate 48
  DEFB $03,$FF,$FF,$10,$02,$A8,$10,$20 ; Object 147 (LASER PISTOL): flags 3,
  DEFB $02,$01,$01,$00,$03,$28,$00,$00 ; drop-off/size 255, range 255, accuracy
                                       ; 16+2/skill, ammo LASER PACK-2 (168),
                                       ; rates 16/32, weight 2, bulk 1,
                                       ; obstruction 1, melee row 0, fire row
                                       ; 3, melee rate 40
  DEFB $03,$FF,$FF,$23,$00,$A7,$08,$10 ; Object 148 (LASER HEAD): flags 3,
  DEFB $18,$05,$03,$00,$04,$10,$00,$00 ; drop-off/size 255, range 255, accuracy
                                       ; 35+0/skill, ammo LASER PACK-1 (167),
                                       ; rates 8/16, weight 24, bulk 5,
                                       ; obstruction 3, melee row 0, fire row
                                       ; 4, melee rate 16
  DEFB $03,$FF,$FF,$37,$00,$A9,$14,$28 ; Object 149 (PISTOL): flags 3,
  DEFB $1E,$02,$01,$00,$03,$28,$00,$00 ; drop-off/size 255, range 255, accuracy
                                       ; 55+0/skill, ammo PISTOL CLIP (169),
                                       ; rates 20/40, weight 30, bulk 2,
                                       ; obstruction 1, melee row 0, fire row
                                       ; 3, melee rate 40
  DEFB $03,$06,$FF,$1B,$03,$AA,$0A,$10 ; Object 150 (AUTO- RIFLE): flags 3,
  DEFB $04,$02,$01,$00,$06,$28,$00,$00 ; drop-off/size 6, range 255, accuracy
                                       ; 27+3/skill, ammo RIFLE CLIP (170),
                                       ; rates 10/16, weight 4, bulk 2,
                                       ; obstruction 1, melee row 0, fire row
                                       ; 6, melee rate 40
  DEFB $03,$FF,$FF,$28,$00,$A8,$10,$20 ; Object 151 (ZEEKER): flags 3,
  DEFB $06,$01,$00,$00,$07,$14,$00,$00 ; drop-off/size 255, range 255, accuracy
                                       ; 40+0/skill, ammo LASER PACK-2 (168),
                                       ; rates 16/32, weight 6, bulk 1,
                                       ; obstruction 0, melee row 0, fire row
                                       ; 7, melee rate 20
  DEFB $03,$FF,$05,$55,$00,$00,$0B,$10 ; Object 152 (BLAST TORCH): flags 3,
  DEFB $34,$06,$02,$00,$08,$18,$00,$00 ; drop-off/size 255, range 5, accuracy
                                       ; 85+0/skill, ammo nothing, rates 11/16,
                                       ; weight 52, bulk 6, obstruction 2,
                                       ; melee row 0, fire row 8, melee rate 24
  DEFB $01,$00,$00,$14,$07,$00,$00,$00 ; Object 153 (LIGHT SABRE): flags 1,
  DEFB $03,$01,$00,$01,$09,$28,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 20+7/skill, ammo nothing, rates 0/0,
                                       ; weight 3, bulk 1, obstruction 0, melee
                                       ; row 1, fire row 9, melee rate 40
  DEFB $03,$FF,$FF,$04,$02,$AC,$20,$40 ; Object 154 (PHOTON): flags 3,
  DEFB $0A,$08,$02,$00,$0A,$28,$00,$00 ; drop-off/size 255, range 255, accuracy
                                       ; 4+2/skill, ammo LASER PACK-3 (172),
                                       ; rates 32/64, weight 10, bulk 8,
                                       ; obstruction 2, melee row 0, fire row
                                       ; 10, melee rate 40
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 155 (DEAD BODY): flags 0,
  DEFB $23,$0A,$04,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 35, bulk 10, obstruction 4,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 156 (SENTRY DROID): flags 0,
  DEFB $50,$0A,$05,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 80, bulk 10, obstruction 5,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 157 (ANDROID): flags 0,
  DEFB $47,$0F,$04,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 71, bulk 15, obstruction 4,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 158 (MASTER DROID): flags 0,
  DEFB $D2,$12,$07,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 210, bulk 18, obstruction 7,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 159 (PATROL DROID): flags 0,
  DEFB $0A,$04,$02,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 10, bulk 4, obstruction 2,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 160 (COMBAT DROID): flags 0,
  DEFB $6E,$0E,$06,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 110, bulk 14, obstruction 6,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 161 (COFFEE TOKEN): flags 0,
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 0, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 162 (CRATES): flags 0,
  DEFB $32,$14,$06,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 50, bulk 20, obstruction 6,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 163 (DROID PROBE): flags 0,
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 1, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 164 (MEDI- PROBE): flags 0,
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 1, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 165 (DROID KEY): flags 0,
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 1, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 166 (LAWN MOWER): flags 0,
  DEFB $02,$02,$01,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 2, bulk 2, obstruction 1, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$06,$00,$00,$00,$00,$00,$00 ; Object 167 (LASER PACK-1): flags 0,
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 6, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 1, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$0A,$00,$00,$00,$00,$00,$00 ; Object 168 (LASER PACK-2): flags 0,
  DEFB $01,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 10, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 1, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$08,$00,$00,$00,$00,$00,$00 ; Object 169 (PISTOL CLIP): flags 0,
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 8, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 0, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$0E,$00,$00,$00,$00,$00,$00 ; Object 170 (RIFLE CLIP): flags 0,
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 14, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 0, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 171 (KEY): flags 0,
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 0, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$12,$00,$00,$00,$00,$00,$00 ; Object 172 (LASER PACK-3): flags 0,
  DEFB $02,$01,$00,$00,$00,$00,$00,$00 ; drop-off/size 18, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 2, bulk 1, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 173 (COFFEE): flags 0,
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 0, bulk 0, obstruction 0, melee
                                       ; row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 174 (DEAD BODY): flags 0,
  DEFB $23,$0A,$04,$00,$00,$00,$00,$00 ; drop-off/size 0, range 0, accuracy
                                       ; 0+0/skill, ammo nothing, rates 0/0,
                                       ; weight 35, bulk 10, obstruction 4,
                                       ; melee row 0, fire row 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 175 (?): flags 0, drop-off/size
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; 0, range 0, accuracy 0+0/skill, ammo
                                       ; nothing, rates 0/0, weight 0, bulk 0,
                                       ; obstruction 0, melee row 0, fire row
                                       ; 0, melee rate 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Object 176 (no name): use flags 0, all
  DEFB $00,$00                         ; zero

; Terrain records
;
; Used by many routines (880C finds a record). Ten bytes for each map code from
; 0 to 145: the movement costs for movement classes 0, 1 and 2 (255 means
; impassable), damage class, toughness (255 means indestructible), value,
; line-of-sight flag (0 blocks the view), protection, the object that opens it,
; and the map code it becomes when opened. The record for map code 0 (floor)
; starts six bytes into the record of object 176. See the terrain page.
;
; Julian Gollop's own label for this table was TERAIN (see his names).
  DEFB $02,$02,$02,$02,$00,$00 ; Map code 0 (floor): costs 2/2/2, class 2,
                               ; toughness 0, value 0 (these six bytes are also
                               ; the end of the record for object 176)
  DEFB $01,$00,$00,$BD    ; Floor continued: sight 1, protection 0, opened by
                          ; 0, becomes 189
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 1 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 2 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 3 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 4 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 5 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 6 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 7 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 8 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 9 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 10 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 11 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 12 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 13 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 14 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 15 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 16 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 17 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 18 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 19 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 20 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 21 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 22 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 23 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 24 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 25 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 26 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 27 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 28 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 29 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 30 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 31 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 32 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 33 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 34 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 35 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 36 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 37 (WALL): costs X/X/X, class
  DEFB $00,$00                         ; 2, toughness 255, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$02,$02,$02,$FF,$00,$01,$C8 ; Map code 38 (DROID BAY): costs X/2/2,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 1, protection 200
  DEFB $FF,$02,$02,$02,$FF,$00,$01,$C8 ; Map code 39 (DROID BAY): costs X/2/2,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 1, protection 200
  DEFB $FF,$02,$02,$02,$FF,$00,$01,$32 ; Map code 40 (DROID MEND): costs X/2/2,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 1, protection 50
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 41 (PILLAR): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$07,$08,$00,$00 ; Map code 42 (DEFENCE LASER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 7, value 8,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$12,$00,$00,$00 ; Map code 43 (SUIT RACK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 18, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0A,$00,$00,$00 ; Map code 44 (GAS CANNIS- TERS): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 10, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 45 (FUEL DRUMS): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 8, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 46 (MOON ROVER): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 47 (MOON ROVER): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 48 (MOON ROVER): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 49 (MOON ROVER): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $02,$FF,$02,$02,$14,$00,$01,$00 ; Map code 50 (LOO): costs 2/X/2, class
  DEFB $00,$00                         ; 2, toughness 20, value 0, sight 1,
                                       ; protection 0
  DEFB $FF,$FF,$FF,$02,$1C,$00,$00,$00 ; Map code 51 (SPARE ENGINE): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 28, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 52 (WALL CONTROLS): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 53 (WALL CONTROLS): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 54 (WALL CONTROLS): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 55 (WALL CONTROLS): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $04,$FF,$02,$02,$FF,$00,$01,$02 ; Map code 56 (SMALL CRATER): costs
  DEFB $00,$00                         ; 4/X/2, class 2, toughness 255, value
                                       ; 0, sight 1, protection 2
  DEFB $04,$FF,$02,$02,$FF,$00,$01,$02 ; Map code 57 (LARGE CRATER): costs
  DEFB $00,$00                         ; 4/X/2, class 2, toughness 255, value
                                       ; 0, sight 1, protection 2
  DEFB $04,$FF,$02,$02,$FF,$00,$01,$02 ; Map code 58 (LARGE CRATER): costs
  DEFB $00,$00                         ; 4/X/2, class 2, toughness 255, value
                                       ; 0, sight 1, protection 2
  DEFB $04,$FF,$02,$02,$FF,$00,$01,$02 ; Map code 59 (LARGE CRATER): costs
  DEFB $00,$00                         ; 4/X/2, class 2, toughness 255, value
                                       ; 0, sight 1, protection 2
  DEFB $04,$FF,$02,$02,$FF,$00,$01,$02 ; Map code 60 (LARGE CRATER): costs
  DEFB $00,$00                         ; 4/X/2, class 2, toughness 255, value
                                       ; 0, sight 1, protection 2
  DEFB $FF,$FF,$FF,$02,$1E,$00,$00,$00 ; Map code 61 (AIRLOCK DOOR): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 30, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$28,$00,$00,$00 ; Map code 62 (AIRLOCK DOOR): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 40, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 63 (SPARE TYRES): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 8, value 0,
                                       ; sight 0, protection 0
  DEFB $04,$04,$04,$02,$14,$00,$00,$00 ; Map code 64 (SLIDING DOOR): costs
  DEFB $00,$00                         ; 4/4/4, class 2, toughness 20, value 0,
                                       ; sight 0, protection 0
  DEFB $04,$04,$04,$02,$14,$00,$00,$00 ; Map code 65 (SLIDING DOOR): costs
  DEFB $00,$00                         ; 4/4/4, class 2, toughness 20, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$28,$00,$00,$00 ; Map code 66 (SECURITY DOOR): costs
  DEFB $AB,$8D                         ; X/X/X, class 2, toughness 40, value 0,
                                       ; sight 0, protection 0, opened by KEY
                                       ; (171) into 141
  DEFB $FF,$FF,$FF,$02,$28,$00,$00,$00 ; Map code 67 (SECURITY DOOR): costs
  DEFB $AB,$8C                         ; X/X/X, class 2, toughness 40, value 0,
                                       ; sight 0, protection 0, opened by KEY
                                       ; (171) into 140
  DEFB $04,$FF,$02,$02,$0A,$00,$01,$04 ; Map code 68 (DESK): costs 4/X/2, class
  DEFB $00,$00                         ; 2, toughness 10, value 0, sight 1,
                                       ; protection 4
  DEFB $04,$FF,$02,$02,$08,$00,$01,$04 ; Map code 69 (DESK): costs 4/X/2, class
  DEFB $00,$00                         ; 2, toughness 8, value 0, sight 1,
                                       ; protection 4
  DEFB $03,$FF,$02,$02,$0A,$00,$01,$00 ; Map code 70 (CHAIR): costs 3/X/2,
  DEFB $00,$00                         ; class 2, toughness 10, value 0, sight
                                       ; 1, protection 0
  DEFB $03,$FF,$02,$02,$0A,$00,$01,$00 ; Map code 71 (CHAIR): costs 3/X/2,
  DEFB $00,$00                         ; class 2, toughness 10, value 0, sight
                                       ; 1, protection 0
  DEFB $03,$FF,$02,$02,$0A,$00,$01,$00 ; Map code 72 (CHAIR): costs 3/X/2,
  DEFB $00,$00                         ; class 2, toughness 10, value 0, sight
                                       ; 1, protection 0
  DEFB $03,$FF,$02,$02,$0A,$00,$01,$00 ; Map code 73 (CHAIR): costs 3/X/2,
  DEFB $00,$00                         ; class 2, toughness 10, value 0, sight
                                       ; 1, protection 0
  DEFB $04,$FF,$02,$02,$0F,$00,$01,$02 ; Map code 74 (WORK BENCH): costs 4/X/2,
  DEFB $00,$00                         ; class 2, toughness 15, value 0, sight
                                       ; 1, protection 2
  DEFB $FF,$FF,$FF,$02,$06,$00,$00,$00 ; Map code 75 (ANALYSER): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 6, value 0, sight
                                       ; 0, protection 0
  DEFB $04,$FF,$02,$02,$00,$00,$01,$00 ; Map code 76 (CHAIRS): costs 4/X/2,
  DEFB $00,$00                         ; class 2, toughness 0, value 0, sight
                                       ; 1, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 77 (COFFEE MACHINE): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 20, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 78 (WINDOW): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 79 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 80 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 81 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 82 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 83 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 84 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 85 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 86 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 87 (WATER TANK): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 88 (WATER PUMP): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 89 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $03,$FF,$02,$02,$00,$00,$01,$00 ; Map code 90 (CONVEYOR BELT): costs
  DEFB $00,$00                         ; 3/X/2, class 2, toughness 0, value 0,
                                       ; sight 1, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 91 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 92 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 93 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $03,$FF,$02,$02,$00,$00,$01,$00 ; Map code 94 (CONVEYOR BELT): costs
  DEFB $00,$00                         ; 3/X/2, class 2, toughness 0, value 0,
                                       ; sight 1, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 95 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 96 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 97 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 98 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 99 (EXTRACT MACHINE): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 20, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 100 (PROCESS REDUCER): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $04,$FF,$02,$02,$00,$00,$01,$04 ; Map code 101 (PILE OF RUBBLE): costs
  DEFB $00,$00                         ; 4/X/2, class 2, toughness 0, value 0,
                                       ; sight 1, protection 4
  DEFB $FF,$FF,$FF,$02,$0A,$00,$00,$00 ; Map code 102 (ALGAE TANK): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 10, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0A,$00,$00,$00 ; Map code 103 (ALGAE TANK): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 10, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0A,$00,$00,$00 ; Map code 104 (ALGAE TANK): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 10, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0C,$00,$00,$00 ; Map code 105 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 12, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0C,$00,$00,$00 ; Map code 106 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 12, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0C,$00,$00,$00 ; Map code 107 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 12, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0C,$00,$00,$00 ; Map code 108 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 12, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 109 (VID- SCREEN): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 8, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 110 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 8, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 111 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 8, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 112 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 8, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$08,$00,$00,$00 ; Map code 113 (CONTROL SYSTEM): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 8, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$0C,$32,$00,$00 ; Map code 114 (ISAAC COMP): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 12, value
                                       ; 50, sight 0, protection 0
  DEFB $05,$FF,$02,$02,$08,$00,$00,$02 ; Map code 115 (BUSH): costs 5/X/2,
  DEFB $00,$00                         ; class 2, toughness 8, value 0, sight
                                       ; 0, protection 2
  DEFB $02,$02,$02,$02,$14,$00,$00,$00 ; Map code 116 (TREE): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $02,$02,$02,$02,$14,$00,$00,$00 ; Map code 117 (TREE): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $02,$02,$02,$02,$14,$00,$00,$00 ; Map code 118 (TREE): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $02,$02,$02,$02,$14,$00,$00,$00 ; Map code 119 (TREE): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 20, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$18,$00,$01,$00 ; Map code 120 (FOUNTAIN): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 24, value 0, sight
                                       ; 1, protection 0
  DEFB $02,$02,$02,$02,$00,$00,$01,$00 ; Map code 121 (FLOWER): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 0, value 0, sight
                                       ; 1, protection 0
  DEFB $02,$02,$02,$02,$00,$00,$01,$00 ; Map code 122 (FLOWER): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 0, value 0, sight
                                       ; 1, protection 0
  DEFB $02,$02,$02,$02,$00,$00,$01,$00 ; Map code 123 (FLOWER): costs 2/2/2,
  DEFB $00,$00                         ; class 2, toughness 0, value 0, sight
                                       ; 1, protection 0
  DEFB $02,$03,$02,$02,$00,$00,$01,$00 ; Map code 124 (GRASS): costs 2/3/2,
  DEFB $00,$00                         ; class 2, toughness 0, value 0, sight
                                       ; 1, protection 0
  DEFB $FF,$FF,$FF,$02,$0A,$32,$00,$00 ; Map code 125 (REACTOR): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 10, value 50, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$14,$00,$00,$00 ; Map code 126 (ACCESS WAY): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 20, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$11,$00,$00,$00 ; Map code 127 (GENERA- TOR): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 17, value 0,
                                       ; sight 0, protection 0
  DEFB $FF,$FF,$FF,$02,$11,$00,$00,$00 ; Map code 128 (GENERA- TOR): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 17, value 0,
                                       ; sight 0, protection 0
  DEFB $04,$FF,$02,$02,$0A,$00,$01,$00 ; Map code 129 (BED): costs 4/X/2, class
  DEFB $00,$00                         ; 2, toughness 10, value 0, sight 1,
                                       ; protection 0
  DEFB $04,$FF,$02,$02,$0A,$00,$01,$00 ; Map code 130 (BED): costs 4/X/2, class
  DEFB $00,$00                         ; 2, toughness 10, value 0, sight 1,
                                       ; protection 0
  DEFB $02,$FF,$02,$02,$0A,$00,$00,$02 ; Map code 131 (SHOWER): costs 2/X/2,
  DEFB $00,$00                         ; class 2, toughness 10, value 0, sight
                                       ; 0, protection 2
  DEFB $03,$FF,$02,$02,$13,$00,$01,$00 ; Map code 132 (BATH): costs 3/X/2,
  DEFB $00,$00                         ; class 2, toughness 19, value 0, sight
                                       ; 1, protection 0
  DEFB $06,$FF,$02,$02,$0E,$00,$01,$01 ; Map code 133 (TABLE): costs 6/X/2,
  DEFB $00,$00                         ; class 2, toughness 14, value 0, sight
                                       ; 1, protection 1
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 134 (LOCKERS): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 135 (LOCKERS): costs X/X/X,
  DEFB $00,$00                         ; class 2, toughness 255, value 0, sight
                                       ; 0, protection 0
  DEFB $FF,$FF,$FF,$02,$17,$00,$00,$00 ; Map code 136 (FOOD MACHINE): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 23, value 0,
                                       ; sight 0, protection 0
  DEFB $04,$FF,$02,$02,$0F,$00,$01,$00 ; Map code 137 (MEDI- BE): costs 4/X/2,
  DEFB $00,$00                         ; class 2, toughness 15, value 0, sight
                                       ; 1, protection 0
  DEFB $FF,$FF,$FF,$02,$FF,$00,$00,$00 ; Map code 138 (LIFE MONITORS): costs
  DEFB $00,$00                         ; X/X/X, class 2, toughness 255, value
                                       ; 0, sight 0, protection 0
  DEFB $05,$FF,$02,$02,$0A,$00,$00,$00 ; Map code 139 (CUPBOARD): costs 5/X/2,
  DEFB $00,$00                         ; class 2, toughness 10, value 0, sight
                                       ; 0, protection 0
  DEFB $02,$02,$02,$02,$28,$00,$00,$00 ; Map code 140 (OPEN DOOR): costs 2/2/2,
  DEFB $AB,$43                         ; class 2, toughness 40, value 0, sight
                                       ; 0, protection 0, opened by KEY (171)
                                       ; into 67
  DEFB $02,$02,$02,$02,$28,$00,$00,$00 ; Map code 141 (OPEN DOOR): costs 2/2/2,
  DEFB $AB,$42                         ; class 2, toughness 40, value 0, sight
                                       ; 0, protection 0, opened by KEY (171)
                                       ; into 66
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Map code 142 (?): costs 0/0/0, class
  DEFB $00,$00                         ; 0, toughness 0, value 0, sight 0,
                                       ; protection 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Map code 143 (?): costs 0/0/0, class
  DEFB $00,$00                         ; 0, toughness 0, value 0, sight 0,
                                       ; protection 0
  DEFB $00,$00,$00,$00,$00,$00,$00,$00 ; Map code 144 (?): costs 0/0/0, class
  DEFB $00,$00                         ; 0, toughness 0, value 0, sight 0,
                                       ; protection 0
  DEFB $FF,$00,$00,$00,$00,$00,$00,$00 ; Map code 145 (?): costs X/0/0, class
  DEFB $00,$00                         ; 0, toughness 0, value 0, sight 0,
                                       ; protection 0

; Object table
;
; Used by the routines at 8BE3, 90FE and 932E. The objects lying on the map:
; 200 entries of five bytes (object code, row, column, terrain under it,
; ammunition); an entry whose first byte is 0 is free. At load time seven are
; in use.
;
; Julian Gollop's own label for this table was LOCOBJ (see his names).
  DEFB $A1,$10,$12,$00,$00 ; COFFEE TOKEN at row 16, column 18, on floor,
                           ; ammunition 0
  DEFB $A1,$23,$0A,$00,$00 ; COFFEE TOKEN at row 35, column 10, on floor,
                           ; ammunition 0
  DEFB $A1,$25,$28,$00,$00 ; COFFEE TOKEN at row 37, column 40, on floor,
                           ; ammunition 0
  DEFB $A1,$22,$37,$00,$00 ; COFFEE TOKEN at row 34, column 55, on floor,
                           ; ammunition 0
  DEFB $A6,$18,$49,$00,$00 ; LAWN MOWER at row 24, column 73, on floor,
                           ; ammunition 0
  DEFB $A4,$06,$49,$00,$00 ; MEDI- PROBE at row 6, column 73, on floor,
                           ; ammunition 0
  DEFB $A1,$11,$34,$00,$00 ; COFFEE TOKEN at row 17, column 52, on floor,
                           ; ammunition 0
  DEFB $00,$00,$00,$00,$00 ; Free entries
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;
  DEFB $00,$00,$00,$00,$00 ;

; Unused
;
; Zeros up to the end of the code block (65534).
  DEFS $27B

