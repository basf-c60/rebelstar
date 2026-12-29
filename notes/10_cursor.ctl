# The keyboard, the cursor, the side panel and messages (34024-34929)
c 34024 Read the keyboard once and handle the cursor
D 34024 Used by the routines at #R30646 and #R39196. Flashes the cursor (drawing it and then the map tile under it in turn, each for a while), scans the keyboard once, moves the cursor if a direction key is pressed (#R34193) and keeps the cursor cell information up to date (#R34112). After a cursor move the routine goes round again at once; otherwise it returns, with or without a key.
R 34024 O:34020 Key code (255 if no key is pressed)
  34024 Save the registers
  34028 HL=cursor flash timer
  34031 Count it down
  34032 Store it
  34035,2 Has it reached 0? (H+L is 0 only when both are 0, or when they add up to 256)
  34037 Jump if not
  34039 A=flash phase
  34042 Is it 0?
  34043 Jump if not
  34045 Draw the cursor
  34048 A=1
  34050 Next phase: show the map tile
  34053 Timer: 65,000 for the cursor
  34056 Set it
  34059 Jump forward
  34061 Draw the map tile under the cursor
  34064 A=0
  34066 Next phase: show the cursor
  34069 Timer: 51,000 for the tile
  34072 Set it
  34075 Scan the keyboard (ROM KEY-SCAN)
  34078 A=key number
  34079 Store it
  34082 Move the cursor if a direction key is pressed
  34085 Update the cursor cell information
  34088 A='cursor moved' flag
  34091 Has the cursor moved?
  34092 Jump if not
  34094 Timer 1: draw the cursor straight away
  34097 Set it
  34100 A=0
  34102 Cursor phase
  34105 Jump back to read the keyboard again
  34107 Restore the registers
  34111 Return
c 34112 Keep the cursor cell information up to date
D 34112 Used by the routine at #R34024. While the cursor moves, the information is cleared; when the cursor has stopped, the side panel shows what is in the cell under it (#R34662) and the turn controls. In fire mode only the clearing is done.
  34112 A='cursor moved' flag
  34115 Has the cursor moved?
  34116 Jump if so
  34118 A=information shown flag
  34121 Is the information already shown?
  34122 Return if so
  34123 A=1
  34125 Set the flag
  34128 A=fire mode flag
  34131 Is the game in fire mode?
  34132 Return if so
  34133 Print the panel labels ("MAP:", "OBJECT:", "UNIT:", "OBJECT IN USE:")
  34136 Show what is under the cursor
  34139 Print position: row 17, column 24
  34142 Set the message print position
  34145 Attribute: cyan ink on black
  34147 Set the print attribute
  34150 Message 4 (the turn controls)
  34152 Print it
  34155 Return
  34156 A=information shown flag
  34159 Is the information shown?
  34160 Return if not
  34161 A=fire mode flag
  34164 Is the game in fire mode?
  34165 Jump if so
  34167 Print the panel labels again (rubbing out the information)
  34170 B=160
  34172 Pause
  34175 Loop back
  34177 A=0
  34179 Clear the information shown flag
  34182 Return
c 34183 Pause briefly
D 34183 Used by many routines. A delay loop of 255 DJNZ instructions (about a millisecond).
  34183 Save BC
  34184 B=255
  34186 Count down
  34188 Restore BC
  34189 Return
b 34190 Cursor movement flags
D 34190 Used by the routines at #R34193 to #R34502.
B 34190,1 'Window scrolled sideways' flag
B 34191,1 'Cursor moved' flag
B 34192,1 'Diagonal move' flag
c 34193 Move the cursor if a direction key is pressed
D 34193 Used by the routine at #R34024. Outside fire mode the screen is updated at once (#R34502).
R 34193 A Key code
  34193 Move the cursor
  34196 A=fire mode flag
  34199 Is the game in fire mode?
  34200 Return if so
  34201 A='cursor moved' flag
  34204 Has the cursor moved?
  34205 Update the screen if so
  34208 Return
c 34209 Move the cursor for a direction key
D 34209 Used by the routines at #R34193 and #R38483. The eight keys around S move the cursor: Q, W and E up, A and D sideways, Z, X and C down. When the cursor is at the edge of the window, the window scrolls instead (as long as the map goes on).
R 34209 A Key code (from the ROM KEY-SCAN routine)
  34209,10 Clear the movement flags
  34219,3
  34224 HL=cursor position
  34227 Remember it as the previous position
  34230 Is it D (key 22)?
  34232 Jump if not
  34234 Move right
  34237 A=1
  34239 Set the 'cursor moved' flag
  34242 Return
  34243 Is it A (key 38)?
  34245 Jump if not
  34247 Move left
  34250 A=1
  34252 Set the 'cursor moved' flag
  34255 Return
  34256 Is it W (key 29)?
  34258 Jump if not
  34260 Move up
  34263 A=1
  34265 Set the 'cursor moved' flag
  34268 Return
  34269 Is it X (key 23)?
  34271 Jump if not
  34273 Move down
  34276 A=1
  34278 Set the 'cursor moved' flag
  34281 Return
  34282 Is it E (key 21)?
  34284 Jump if not
  34286 Move up
  34289 Move right
  34292 A=1
  34294 Set the 'cursor moved' flag
  34297 A=1
  34299 Set the 'diagonal move' flag
  34302 Return
  34303 Is it Q (key 37)?
  34305 Jump if not
  34307 Move up
  34310 Move left
  34313 A=1
  34315 Set the 'cursor moved' flag
  34318 A=1
  34320 Set the 'diagonal move' flag
  34323 Return
  34324 Is it Z (key 31)?
  34326 Jump if not
  34328 Move down
  34331 Move left
  34334 A=1
  34336 Set the 'cursor moved' flag
  34339 A=1
  34341 Set the 'diagonal move' flag
  34344 Return
  34345 Is it C (key 15)?
  34347 Return if not
  34348 Move down
  34351 Move right
  34354 A=1
  34356 Set the 'cursor moved' flag
  34359 A=1
  34361 Set the 'diagonal move' flag
  34364 Return
b 34365 Cursor limits
D 34365 Used by the routines at #R34368 to #R34502. In fire mode the limits become 167 and 8, because the cursor then moves a pixel at a time.
B 34365,1 'Window scrolled' flag
B 34366,1 Highest cursor position before the window scrolls (10)
B 34367,1 Lowest cursor position before the window scrolls (0)
c 34368 Move the cursor right
D 34368 Used by the routine at #R34209.
  34368 HL=cursor position
  34371 A=highest cursor position
  34374 Is the cursor at the right of the window?
  34375 Jump if not
  34377 HL=window origin
  34380 A=69
  34382 Is the right edge of the map already in view?
  34383 Return if so
  34384 Move the window one column right
  34385 Store the window origin
  34388 A=1
  34390 Set the 'window scrolled' flag
  34393 A=1
  34395 Set the 'window scrolled sideways' flag
  34398 Return
  34399 Move the cursor one column right
  34400 Store the cursor position
  34403 Return
c 34404 Move the cursor left
D 34404 Used by the routine at #R34209.
  34404 HL=cursor position
  34407 A=lowest cursor position
  34410 Is the cursor at the left of the window?
  34411 Jump if not
  34413 HL=window origin
  34416 A=0
  34418 Is the left edge of the map already in view?
  34419 Return if so
  34420 Move the window one column left
  34421 Store the window origin
  34424 A=1
  34426 Set the 'window scrolled' flag
  34429 A=1
  34431 Set the 'window scrolled sideways' flag
  34434 Return
  34435 Move the cursor one column left
  34436 Store the cursor position
  34439 Return
c 34440 Move the cursor up
D 34440 Used by the routine at #R34209.
  34440 HL=cursor position
  34443 A=lowest cursor position
  34446 Is the cursor at the top of the window?
  34447 Jump if not
  34449 HL=window origin
  34452 A=0
  34454 Is the top edge of the map already in view?
  34455 Return if so
  34456 Move the window one row up
  34457 Store the window origin
  34460 A=1
  34462 Set the 'window scrolled' flag
  34465 Return
  34466 Move the cursor one row up
  34467 Store the cursor position
  34470 Return
c 34471 Move the cursor down
D 34471 Used by the routine at #R34209.
  34471 HL=cursor position
  34474 A=highest cursor position
  34477 Is the cursor at the bottom of the window?
  34478 Jump if not
  34480 HL=window origin
  34483 A=39
  34485 Is the bottom edge of the map already in view?
  34486 Return if so
  34487 Move the window one row down
  34488 Store the window origin
  34491 A=1
  34493 Set the 'window scrolled' flag
  34496 Return
  34497 Move the cursor one row down
  34498 Store the cursor position
  34501 Return
c 34502 Update the screen after a cursor move
D 34502 Used by the routine at #R34193. If the window scrolled, it is redrawn (column by column after a sideways scroll) and the cursor drawn. Otherwise the cursor is drawn in its new place, the old cell is redrawn, and there is a short pause.
  34502 A='window scrolled' flag
  34505 Did the window scroll?
  34506 Jump if not
  34508 A=0
  34510 Clear the flag
  34513 A='window scrolled sideways' flag
  34516 Was it a sideways scroll?
  34517 Jump if not
  34519 Draw the window column by column
  34522 Draw the cursor
  34525 Return
  34526 Draw the window
  34529 Draw the cursor
  34532 Return
  34533 Draw the cursor
  34536 B=80 (not used: the pause below sets B again)
  34538 DE=window origin
  34542 HL=previous cursor position
  34545 Redraw the map tile there
  34548 B=80
  34550 Pause
  34553 Loop back
  34555 Return
c 34556 Draw the cursor
D 34556 Used by many routines. In fire mode the box cursor is flashed instead (#R32906).
  34556 A=fire mode flag
  34559 Is the game in fire mode?
  34560 Flash the box cursor instead if so
  34563 HL=address of the cursor graphic
  34566 Point CHARS at it
  34569 Attribute: bright white ink on black
  34571 Set the print attribute
  34574 HL=cursor position
  34577 Make it the tile position
  34580 Draw the cursor
  34583 Return
c 34584 Draw the map tile under the cursor
D 34584 Used by the routines at #R34024 and #R34502 (which uses the entry point at #R34598). In fire mode the box cursor is flashed instead (#R32906).
D 34584 The entry point at #R34598 draws the map tile for a tile position HL in the map window whose origin is DE.
  34584 A=fire mode flag
  34587 Is the game in fire mode?
  34588 Flash the box cursor instead if so
  34591 DE=window origin
  34595 HL=cursor position
  34598 Make it the tile position
  34601 Add the window origin
  34602 DE=cell
  34603 HL=its map address
  34606 A=map code
  34607 Draw the tile
  34610 Return
c 34611 Print the cursor information panel labels
D 34611 Used by many routines. Prints message 53 ("MAP:", "OBJECT:", "UNIT:", "OBJECT IN USE:" and the blank lines between them) down the right of the screen, which also rubs out whatever was there.
  34611 Save the registers
  34615 Attribute: bright green ink on black
  34617 Set the print attribute
  34620 Print position: row 0, column 24
  34623 Set the message print position
  34626 Message 53
  34628 Print it
  34631 Restore the registers
  34635 Return
c 34636 Clear the side panel
D 34636 Used by many routines. Prints message 54 (the unit panel's labels) in black ink on black paper, which blanks the panel.
  34636 Save the registers
  34640 A=0 (black ink on black paper)
  34642 Set the print attribute
  34645 Print position: row 0, column 24
  34648 Set the message print position
  34651 Message 54
  34653 Print it (invisibly)
  34656 Restore the registers
  34660 Return
b 34661 Map code under the cursor
D 34661 Set by the routines at #R25621 and #R34662.
c 34662 Show what is under the cursor
D 34662 Used by the routines at #R30853 and #R34112. Prints the name of the terrain in the cell under the cursor beside 'MAP:', the object there beside 'OBJECT:', the unit beside 'UNIT:' and its object in use beside 'OBJECT IN USE:'.
  34662 DE=cursor position
  34666 HL=window origin
  34669 Attribute: bright yellow ink on black
  34671 Set the print attribute
  34674 Add them
  34675 DE=cell
  34676 HL=its map address
  34679 A=map code
  34680 Store it
  34683 Is it a unit?
  34685 Jump if so
  34687 Is it an object?
  34689 Jump if so
  34691 Print position: row 1, column 24 (beside 'MAP:')
  34694 Print the terrain's name
  34697 Return
  34698 Print position: row 9, column 24 (beside 'UNIT:')
  34701 Print the unit's name
  34704 A=unit code
  34707 Point IX at the unit's record
  34710 A=unit's object in use
  34713 Print position: row 14, column 24 (beside 'OBJECT IN USE:')
  34716 Print the object's name
  34719 A=map code under the unit
  34722 Is it an object?
  34724 Jump if not
  34726 Print position: row 5, column 24 (beside 'OBJECT:')
  34729 Print the object's name
  34732 Collect the objects in the cell
  34735 A=terrain under the objects
  34738 Print position: row 1, column 24 (beside 'MAP:')
  34741 Print the terrain's name
  34744 Return
  34745 Collect the objects in the cell
  34748 A=terrain under them
  34751 Print position: row 1, column 24 (beside 'MAP:')
  34754 Print the terrain's name
  34757 A=object code
  34760 Print position: row 5, column 24 (beside 'OBJECT:')
  34763 Print the object's name
  34766 Return
c 34767 Print the name of a map code
D 34767 Used by many routines. Looks up the message number for the map code in the table at #R44876 and prints it.
R 34767 A Map code
R 34767 HL Print position
  34767 Set the message print position
  34770,3 DE=map code
  34773 Point at the name table
  34776 Point at the entry for the map code
  34777 A=message number
  34778 Print the message
  34781 Return
c 34782 Point IX at a unit's record
D 34782 Used by many routines. The unit records start at #R46600 and are 40 bytes long.
R 34782 A Unit code (200-254)
R 34782 O:IX Address of the unit's record (46600+40*(code-200))
  34782 A=unit number (0-54)
  34784,8 HL=32*unit number
  34792,3 DE=unit number
  34795,8 HL=40*unit number
  34803 IX=46600
  34807 DE=offset
  34808 IX=address of the unit's record
  34810 Return
c 34811 Point IX at an object type's record
D 34811 Used by many routines. The object type records start at #R61950 and are 16 bytes long.
R 34811 A Object code (146-174)
R 34811 O:IX Address of the record (61950+16*(code-146))
  34811 A=object number
  34813,7 HL=16*object number
  34820 IX=61950
  34824 DE=offset
  34825 IX=address of the record
  34827 Return
c 34828 Point IY at a terrain record
D 34828 Used by many routines. The terrain records start at #R62440 and are 10 bytes long.
R 34828 A Map code (0-145)
R 34828 O:IY Address of the record (62440+10*code)
  34828,6 HL=8*code
  34834,3 DE=code
  34837,2 HL=10*code
  34839 IY=62440
  34843 DE=offset
  34844 IY=address of the record
  34846 Return
b 34847 Message printing variables
D 34847 Used by the routine at #R34852.
W 34847,2 Message text pointer
B 34849,1 Message length
W 34850,2 Message print position (row, column)
c 34852 Print a message from table A
D 34852 Used by many routines. There are two message tables: table A (#R42923, 112 messages: names and the difficulty prompt) and table B (#R40667, 47 messages: panel text and game messages). Each entry is four bytes: the address of the text, its length and an unused 0. The text has no end marker, and '/' starts a new line at the column where the message began.
D 34852 The entry point at #R34857 prints a message from table B.
R 34852 A Message number
R 34852 I:34850 Print position (row, column)
R 34852 I:33471 Attribute
  34852 DE=table A
  34855 Jump forward
  34857 DE=table B
  34860,6 Point CHARS at the game's font (48944 is 256 bytes before #R49200, so character 32 is the first one there)
  34866,5 HL=4*message number
  34871 Point at the table entry
  34872 E=low byte of the text address
  34873 Move to the high byte
  34874 D=high byte
  34875 Move to the length
  34876 A=length
  34877 Store the text address
  34881 Store the length
  34884 HL=print position
  34887 Make it the character print position
  34890 B=length
  34891 Save the counter
  34892 HL=text pointer
  34895 A=next character
  34896 Move the pointer on
  34897 Store it
  34900 Is it '/'?
  34902 Jump if not
  34904 HL=message print position
  34907 Move down a row (back to the message's first column)
  34908 Store it
  34911 Make it the character print position
  34914 Jump forward
  34916 Print the character
  34919 HL=print position
  34922 Move one column right
  34923 Store it
  34926 Restore the counter
  34927 Loop back for every character
  34929 Return
