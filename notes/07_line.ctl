# Lines of fire and sight, window scrolling and the fire-mode cursor (32112-33022)
b 32112 Line variables
D 32112 Used by the routines at #R27111, #R32146, #R32169, #R32341, #R32434, #R32498, #R39348 and #R41132. A line is traced with Bresenham's method. The positions are map pixels when a shot is fired (16 to a cell) and map cells when the AI looks for enemies.
W 32112,2 Column where the line starts
W 32114,2 Row where the line starts
W 32116,2 Column where the line ends
W 32118,2 Row where the line ends
B 32120,1 Current column (for a shot, a pixel column in the map window)
B 32121,1 Unused
B 32122,1 Current row (for a shot, a pixel row in the map window)
B 32123,1 Unused
W 32124,2 Column distance
W 32126,2 Row distance
W 32128,2 Row step for a diagonal step (1 or -1)
W 32130,2 Column step for a diagonal step (1 or -1)
W 32132,2 Row step for a straight step
W 32134,2 Column step for a straight step
W 32136,2 Error term
W 32138,2 Length along the long axis
W 32140,2 Length along the short axis
W 32142,2 Range: the distance at which the line stops
W 32144,2 Distance travelled: 2 for each straight step, 3 for each diagonal step
c 32146 Update the line's error term
D 32146 Used by the routines at #R32434 and #R41132.
R 32146 O:F Carry flag set for a straight step, reset for a diagonal step
  32146 HL=error term
  32149 DE=length along the short axis
  32153 Add it
  32154 Store the error term
  32157 DE=length along the long axis
  32161 Clear the carry flag
  32162 Has the error term reached the long axis length?
  32164 Return (carry set) if not: a straight step
  32165 Store the error term less the long axis length
  32168 Return (carry reset): a diagonal step
c 32169 Set up a line
D 32169 Used by the routines at #R27111, #R32341 and #R41132. Works out the distances and steps for a line from #R32112-#R32114 to #R32116-#R32118, and clears the shot trail buffer.
  32169 HL=end column
  32172 DE=start column
  32176 Clear the carry flag
  32177 HL=end column-start column
  32179 Jump if the line goes left
  32181 Store the column distance
  32184,6 Column step +1
  32190 Jump forward
  32192,10 Column distance=start column-end column
  32202 Store it
  32205,6 Column step -1
  32211 HL=end row
  32214 DE=start row
  32218 Clear the carry flag
  32219 HL=end row-start row
  32221 Jump if the line goes up
  32223 Store the row distance
  32226,6 Row step +1
  32232 Jump forward
  32234,10 Row distance=start row-end row
  32244 Store it
  32247,6 Row step -1
  32253 HL=column distance
  32256 DE=row distance
  32260 Clear the carry flag
  32261 Is the column distance the larger?
  32263 Jump if not
  32265,6 The short axis is the rows
  32271,6 The long axis is the columns
  32277,6 A straight step moves along the columns
  32283,6 and not along the rows
  32289 Jump forward
  32291,6 The short axis is the columns
  32297,6 The long axis is the rows
  32303,6 A straight step moves along the rows
  32309,6 and not along the columns
  32315 HL=length along the long axis
  32318,4 Halve it
  32322 Start the error term at half the long axis
  32325 Clear the shot trail buffer
  32328,6 Point at the start of the buffer
  32334,6 Distance travelled 0
  32340 Return
c 32341 Draw a shot
D 32341 Used by the routine at #R39348. Moves the shot one pixel at a time from the firer towards the target point, scrolling the map window when the shot leaves it, until it hits something (a pixel that was already set), reaches the edge of the map or reaches the weapon's range. The trail is then rubbed out.
D 32341 On return, #R31888 is non-zero if the shot hit something; #R32120 and #R32122 hold its last position in the window and #R32144 the distance it travelled.
  32341 Set up the line
  32344 A=1
  32346 Start the shot sound at its highest pitch
  32349 A=11
  32351 Scroll the window by up to 11 cells
  32354 A=0
  32356 Clear the 'shot left the map' flag
  32359 A=pixel column of the shot
  32362 Has it gone off the right of the window?
  32364 Scroll the window right if so
  32367 A=pixel column of the shot
  32370 Has it gone off the left of the window?
  32372 Scroll the window left if so
  32375 A=pixel row of the shot
  32378 Has it gone off the bottom of the window?
  32380 Scroll the window down if so
  32383 A=pixel row of the shot
  32386 Has it gone off the top of the window?
  32388 Scroll the window up if so
  32391 A='shot left the map' flag
  32394 Is it set?
  32395 Jump if so
  32398 A=pixel column
  32401 Store it for plotting
  32404 A=pixel row
  32407 Store it for plotting
  32410 Plot the shot and rub out the end of its trail
  32413 A=non-zero if the pixel was already set
  32416 Has the shot hit something?
  32417 Jump if so
  32420 Make a tick of the shot sound
  32423 Take one step along the line
  32426 Is the shot still in range?
  32429 Jump if not
  32431 Jump back for the next pixel
c 32434 Take one step along a line
D 32434 Used by the routines at #R27111 and #R32341.
  32434 Update the error term
  32437 Jump if this is a diagonal step
  32439 A=current row
  32442 Add the straight row step
  32446 Store it
  32449 A=current column
  32452 Add the straight column step
  32456 Store it
  32459,6 Add 2 to the distance travelled
  32467 Return
  32468 A=current row
  32471 Add the diagonal row step
  32475 Store it
  32478 A=current column
  32481 Add the diagonal column step
  32485 Store it
  32488,7 Add 3 to the distance travelled
  32497 Return
c 32498 Check whether a line is still in range
D 32498 Used by the routines at #R32341 and #R41132.
R 32498 O:F Carry flag set if the distance travelled is less than the range
  32498 HL=distance travelled
  32501 DE=range
  32505 Clear the carry flag
  32506 Compare them
  32508 Return
c 32509 Rub out the rest of a shot's trail
D 32509 Used by the routine at #R32341 when the shot stops.
  32509 A=1
  32511 Mode 1: reset pixels
  32514 B=44 (entries in the trail buffer)
  32516 Save the counter
  32517 HL=trail buffer pointer
  32520 A=next byte
  32521 Is it the end of the buffer?
  32523 Jump if not
  32525,6 Go back to the start of the buffer
  32531 A=pixel column
  32532 Is the entry empty?
  32534 Jump if so
  32536 Store the pixel column
  32539 Move to the row
  32540 A=pixel row
  32541 Store it
  32544 Rub out the pixel
  32547 Make a tick of the shot sound
  32550 HL=trail buffer pointer
  32553,2 Move to the next entry
  32555 Store the pointer
  32558 Restore the counter
  32559 Loop back for all 44 entries
  32561 Return
c 32562 Clear the shot trail buffer
D 32562 Used by the routines at #R32169, #R32578, #R32640, #R32695 and #R32762.
  32562,9 HL=start of the buffer, DE=HL+1, BC=87
  32571 Mark the first entry empty
  32573 Fill the rest of the buffer with 255
  32575 Return
b 32576 Window scrolling variables
D 32576 Used by the routines at #R32341 and #R32578.
B 32576,1 Distance to scroll (cells)
B 32577,1 'Shot left the map' flag
c 32578 Scroll the map window right during a shot
D 32578 Used by the routine at #R32341 when the shot goes off the right of the window. The window moves right by up to 11 cells (as far as the edge of the map allows) and the shot's position is moved left to match. If the window is already at the right edge of the map, the 'shot left the map' flag is set instead.
  32578 A=left column of the window
  32581 Is it 69 (the right edge of the map is in view)?
  32583 Jump if not
  32585 A=1
  32587 Set the 'shot left the map' flag
  32590 Return
  32591 Add 11
  32593 Would the window go past the edge?
  32595 Jump if not
  32597 A=69
  32599 HL=left column
  32602 A=distance to the edge
  32603 Scroll by that much instead
  32606 A=scroll distance
  32609 HL=left column of the window
  32612 Add the scroll distance
  32613 Store the new left column
  32614 A=scroll distance
  32617,8 A=16*scroll distance (pixels)
  32625 B=pixels
  32626 A=pixel column of the shot
  32629 Move it left
  32630 Store it
  32633 Clear the shot trail buffer
  32636 Draw the map window
  32639 Return
c 32640 Scroll the map window left during a shot
D 32640 Used by the routine at #R32341 when the shot goes off the left of the window. Works like #R32578.
  32640 A=left column of the window
  32643 Is it 0 (the left edge of the map is in view)?
  32644 Jump if not
  32646 A=1
  32648 Set the 'shot left the map' flag
  32651 Return
  32652 Take away 11
  32654 Jump if the window can move the full 11 cells
  32656 A=left column
  32659 Scroll only as far as the edge
  32662 A=left column
  32665 HL=scroll distance
  32668 Take it away
  32669 Store the new left column
  32672 A=scroll distance
  32675,8 A=16*scroll distance (pixels)
  32683 HL=pixel column of the shot
  32686 Move it right
  32687 Store it
  32688 Clear the shot trail buffer
  32691 Draw the map window
  32694 Return
c 32695 Scroll the map window down during a shot
D 32695 Used by the routine at #R32341 when the shot goes off the bottom of the window. Works like #R32578, with 39 as the lowest top row.
  32695 A=top row of the window
  32698 Is it 39 (the bottom edge of the map is in view)?
  32700 Jump if not
  32702 A=1
  32704 Set the 'shot left the map' flag
  32707 Return
  32708 A=top row
  32711 Add 11
  32713 Would the window go past the edge?
  32715 Jump if not
  32717 A=39
  32719 HL=top row
  32722 A=distance to the edge
  32723 Scroll by that much instead
  32726 A=scroll distance
  32729 HL=top row of the window
  32732 Add the scroll distance
  32733 Store the new top row
  32736 A=scroll distance
  32739,8 A=16*scroll distance (pixels)
  32747 B=pixels
  32748 A=pixel row of the shot
  32751 Move it up
  32752 Store it
  32755 Clear the shot trail buffer
  32758 Draw the map window
  32761 Return
c 32762 Scroll the map window up during a shot
D 32762 Used by the routine at #R32341 when the shot goes off the top of the window. Works like #R32578.
  32762 A=top row of the window
  32765 Is it 0 (the top edge of the map is in view)?
  32766 Jump if not
  32768 A=1
  32770 Set the 'shot left the map' flag
  32773 Return
  32774 Take away 11
  32776 Jump if the window can move the full 11 cells
  32778 A=top row
  32781 Scroll only as far as the edge
  32784 A=top row
  32787 HL=scroll distance
  32790 Take it away
  32791 Store the new top row
  32794 A=scroll distance
  32797,8 A=16*scroll distance (pixels)
  32805 HL=pixel row of the shot
  32808 Move it down
  32809 Store it
  32810 Clear the shot trail buffer
  32813 Draw the map window
  32816 Return
b 32817 Fire-mode cursor box offsets
D 32817 Used by the routine at #R32978. 41 (row, column) pixel offsets from the cursor point: the outline of a small box. Each pair is (row offset, column offset).
B 32817,82,2
b 32899 Fire-mode cursor box variables
D 32899 Used by the routines at #R32906 and #R32978.
W 32899,2 Offset table pointer
B 32901,1 Pixel row of the box
B 32902,1 Pixel column of the box
W 32903,2 Previous box position (row, column)
B 32905,1 Flash phase
c 32906 Flash the fire-mode cursor box
D 32906 Used by the routines at #R34556 and #R34584 (when the game is in fire mode they come here instead of drawing the normal cursor). The box is drawn by inverting pixels, so drawing it twice in the same place rubs it out. When the cursor has moved, the old box is rubbed out first.
  32906 A='window scrolled' flag
  32909 Has the window scrolled?
  32910 Jump if so
  32912 A=1
  32914 HL=flash phase
  32917 Flip it
  32918 Store it
  32919 A='cursor moved' flag
  32922 Has the cursor moved?
  32923 Jump if not
  32925 A=flash phase
  32928 Is it 0?
  32929 Jump if so (rub out the old box first)
  32931 HL=cursor position
  32934 Make it the box position
  32937 Invert the box
  32940 HL=cursor position
  32943 Remember it as the previous box position
  32946 Return
  32947 HL=previous box position
  32950 Make it the box position
  32953 Invert the box (rubbing out the old one)
  32956 A=1
  32958 Set the flash phase
  32961 Jump back to draw the new box
  32963 Draw the map window (which rubs out the box)
  32966 A=1
  32968 Set the flash phase
  32971 A=0
  32973 Clear the 'window scrolled' flag
  32976 Jump back to draw the box
c 32978 Invert the fire-mode cursor box
D 32978 Used by the routine at #R32906.
R 32978 I:32901 Pixel row and column of the box
  32978 A=2
  32980 Mode 2: invert pixels
  32983 Point at the offset table
  32986 Set the table pointer
  32989 B=41 (pixels)
  32991 Save the counter
  32992 HL=table pointer
  32995 E=row offset
  32996 Move to the column offset
  32997 D=column offset
  32998 Move to the next pair
  32999 Store the table pointer
  33002 A=pixel column of the box
  33005 Add the column offset
  33006 Store it for plotting
  33009 A=pixel row of the box
  33012 Add the row offset
  33013 Store it for plotting
  33016 Invert the pixel
  33019 Restore the counter
  33020 Loop back for all 41 pixels
  33022 Return
