# The computer's side: the Operatives' AI (25250-30001)
b 25250 Zone table pointer
D 25250 Used by the routine at #R25252.
c 25252 Find the AI zone that contains a cell
D 25252 Used by the routines at #R25811, #R26813 and #R27311. The map is divided into 40 zones (numbered 0 to 39) by the 52 rectangles in the table at #R28614.
R 25252 E Row of the cell
R 25252 D Column of the cell
R 25252 O:A Zone number, or 255 if the cell is in no zone
  25252 B=52 (number of rectangles)
  25254,6 Point at the first rectangle
  25260 Save the counter
  25261 HL=address of the rectangle
  25264 A=row of the cell
  25265 Is it above the rectangle's top row?
  25266 Jump if so
  25268 Move to the rectangle's bottom row (exclusive)
  25269 Is the cell's row below the rectangle?
  25270 Jump if so
  25272 A=column of the cell
  25273 Move to the rectangle's left column
  25274 Is the cell left of the rectangle?
  25275 Jump if so
  25277 Move to the rectangle's right column (exclusive)
  25278 Is the cell right of the rectangle?
  25279 Jump if so
  25281 Move to the zone number
  25282 A=zone number
  25283 Restore the counter
  25284 Return with the zone number
  25285 HL=address of the rectangle
  25288,7 Move to the next rectangle
  25295 Restore the counter
  25296 Loop back until every rectangle has been checked
  25298 A=255: the cell is in no zone
  25300 Return
b 25301 AI waypoint and zone variables
D 25301 Used by the routines at #R25305 and #R25811.
B 25301,1 Row of the next waypoint
B 25302,1 Column of the next waypoint
B 25303,1 Zone the unit is in
B 25304,1 Zone the unit is heading for
c 25305 Find the waypoint that leads towards the target zone
D 25305 Used by the routine at #R25811. The route table at #R27638 has a list for each zone. Each list is a series of waypoints, each followed by the zones that the waypoint leads to. This routine finds the list for the current zone (#R25303) and then the first waypoint whose zones include the target zone (#R25304).
D 25305 On return the waypoint is in #R25301 and #R25302. If no waypoint lists the target zone, the last waypoint in the list is used.
  25305 Point at the route table
  25308 A=next byte
  25309 Is it 255 (the start of a zone's list)?
  25311 Move to the next byte
  25312 Jump back if not
  25314 B=zone the list is for
  25315 A=current zone
  25318 Is this the list for the current zone?
  25319 Move to the first entry of the list
  25320 Jump back to find the next list if not
  25322 A=next byte of the list
  25323 Is it 254 (a waypoint)?
  25325 Jump if not
  25327 Move to the waypoint's row
  25328,4 Store the waypoint's row
  25332 Move to the waypoint's column
  25333,4 Store the waypoint's column
  25337 Move to the first zone number after the waypoint
  25338 B=zone number
  25339 A=target zone
  25342 Is it the target zone?
  25343 Return if so
  25344 A=zone number
  25345 Is it 255 (the end of the list)?
  25347 Return if so
  25348 Move to the next byte
  25349 Jump back
b 25351 Distance calculation variables
D 25351 Used by the routine at #R25356.
B 25351,1 Row of the first point
B 25352,1 Column of the first point
B 25353,1 Row of the second point
B 25354,1 Column of the second point
B 25355,1 Absolute difference of the rows
c 25356 Measure the distance between two points
D 25356 Used by the routines at #R25450 and #R27311. The distance is twice the larger of the row and column differences plus the smaller one, so a diagonal step counts 3 and a straight step 2.
R 25356 O:A Distance
  25356,6 A=row of the first point - row of the second point
  25362,4 Make it positive
  25368 Store the row difference
  25371,6 A=column of the first point - column of the second point
  25377,4 Make it positive
  25383 HL=row difference
  25386 Is the column difference smaller than the row difference?
  25387 Jump if so
  25389 A=2*column difference+row difference
  25392 Return
  25393 A=column difference+2*row difference
  25395 Return
b 25396 AI movement work area
D 25396 Used by the routines at #R25450, #R26258 and #R27475.
B 25396,1 Row of the AI unit
B 25397,1 Column of the AI unit
W 25398,2 Work pointer
W 25400,2 Work pointer
B 25402,18,2 Direction table: (row step, column step) for no move, then the eight neighbours (up-left, up, up-right, left, right, down-left, down, down-right)
B 25420,30,3 Neighbour list: up to ten entries of (row, column, distance or score)
c 25450 List the eight neighbours of the AI unit by distance from the waypoint
D 25450 Used by the routine at #R26258. Fills the neighbour list at #R25420 with the eight cells around the unit, each with its distance (#R25356) from the waypoint at #R25301, and sorts the list so the nearest comes first.
  25450 Point at the neighbour list
  25453 Set the list pointer
  25456 Point at the eight directions (not the 'no move' entry)
  25459 Set the direction pointer
  25462 HL=waypoint (row, column)
  25465 Make it the first point for the distance calculation
  25468 B=8 (neighbours)
  25470 Save the counter
  25471 HL=direction pointer
  25474 E=row step
  25475 Move to the column step
  25476 D=column step
  25477 Move to the next direction
  25478 Store the direction pointer
  25481 HL=list pointer
  25484,3 A=unit's row
  25487 Add the row step
  25488 Make it the second point's row
  25491 Store it in the list
  25492 Move to the next byte
  25493,3 A=unit's column
  25496 Add the column step
  25497 Make it the second point's column
  25500 Store it in the list
  25501 Move to the next byte
  25502 Store the list pointer
  25505 A=distance from the waypoint
  25508 HL=list pointer
  25511 Store the distance in the list
  25512 Move to the next entry
  25513 Store the list pointer
  25516 Restore the counter
  25517 Loop back for all eight neighbours
  25519,6 Sort the neighbour list
  25525,5 There are 8 entries
  25530 Sort them by distance
  25533 Return
b 25534 Sort variables
D 25534 Used by the routine at #R25539.
W 25534,2 Address of the list to sort
W 25536,2 Sort pointer
B 25538,1 Number of entries
c 25539 Sort a list of three-byte entries
D 25539 Used by the routines at #R25450, #R27311 and #R27475. A bubble sort that puts the entries of a list into order of their third byte, smallest first.
D 25539 On entry, #R25534 holds the address of the list and #R25538 one less than the number of entries.
  25539 A=number of entries
  25542 B=number of passes
  25543 Save the pass counter
  25544 A=number of entries
  25547 B=number of comparisons
  25548 HL=start of the list
  25551,8 Point HL at the third byte of the last entry
  25559 Store the sort pointer
  25562 Save the comparison counter
  25563 HL=sort pointer
  25566,8 Compare this entry's third byte with the previous entry's
  25574 Jump if they are in order
  25576 B=3 (bytes to swap)
  25578 HL=sort pointer
  25581,8 Swap one byte of the two entries
  25589 Store this entry's byte in the previous entry
  25590 Move back to this entry
  25591 Store the previous entry's byte here
  25592 Move to the next byte down
  25593 Store the sort pointer
  25596 Loop back for all three bytes
  25598 Jump forward
  25600 HL=sort pointer
  25603,6 Move back to the previous entry
  25609 Store the sort pointer
  25612 Restore the comparison counter
  25613 Loop back for the next pair
  25615 Restore the pass counter
  25616 Loop back for the next pass
  25618 Return
b 25619 Map scan pointer for the Operatives' turn
D 25619 Used by the routine at #R25621.
c 25621 Play the Operatives' turn
D 25621 Used by the routine at #R24956. The computer plays every Operative in the order in which they appear on the map, scanning from the top left. A unit is played if it belongs to the side whose turn it is and has at least 2 action points (#R36059). Its turn is played by #R25811, and whatever action points it has left afterwards are lost.
  25621 Start at the top left of the map
  25624 Set the scan pointer
  25627 HL=scan pointer
  25630 A=map code
  25631 Store it as the map code under the cursor
  25634 Is it a unit?
  25636 Jump if not
  25638 Is it a unit of the current side with action points left?
  25641 Jump if not
  25643 A=unit code
  25646 Make it the current unit
  25649 Point IX at the unit's record
  25652 Store the address of its record
  25656 A=unit's action points
  25659 Does it have at least 2?
  25661 Jump if not
  25663,3 Cursor at the top left of the window
  25666 Set the cursor position
  25669 HL=unit's map address
  25672 Store it
  25675 Get the unit's row and column
  25678 Centre the map window on the unit
  25681 Remember the unit's position and action points
  25684 Check whether the unit is burdened
  25687 Check whether the unit is wounded
  25690 Show the unit's panel
  25693,13 Clear the path history (#R25755)
  25706 HL=unit's position
  25709 Make it the first entry of the path history
  25712,6 Point at the next free entry
  25718 Play the unit's turn
  25721 IX=address of the unit's record
  25725 A=0
  25727 Take away any action points the unit has left
  25730 HL=scan pointer
  25733 Move to the next cell
  25734 Store the scan pointer
  25737,6 Has the scan reached the end of the map (54000)?
  25743,8 Jump back if not
  25751 Return
b 25752 AI unit variables and path history
D 25752 Used by the routines at #R25621, #R26258 and #R27311.
B 25752,1 Zone the AI unit is in
W 25753,2 Map address of the AI unit
B 25755,54,2 Path history: the cells the unit has visited this turn (row, column), ending with 255
W 25809,2 Path history pointer
c 25811 Play one Operative's turn
D 25811 Used by the routine at #R25621. The unit first looks for enemies it can see (#R27111).
D 25811 If it can see none, it chooses a zone to head for. Every zone is scored by the Raiders in it (#R26813), each score is weighted by how close the zone is to the unit's own zone (#R26966), and the zone with the best score wins. If no zone scores anything the unit does nothing. Otherwise it walks towards the waypoint that leads to the chosen zone (#R25305), or, once it is in that zone, towards the nearest Raider in it (#R27311), one step at a time (#R26258), until it runs out of action points, sees an enemy, or is blocked.
D 25811 If it can see an enemy (#R26016), it fires a snap shot at a random visible enemy whenever it has at least 3 more action points than the shot costs. Otherwise it takes cover: it steps to the neighbouring cell from which the fewest enemies can be seen (#R27475), and keeps doing so until no enemy is in sight or it runs out of action points. If it is already in the best cell, it fires as long as it can afford the bare cost of a shot.
  25811 Find the enemies the unit can see
  25814 A=first entry of the visible enemy list
  25817 Is the list empty?
  25819 Jump if not
  25822 Score the zones by the Raiders in them
  25825 DE=unit's position
  25829 A=unit's zone
  25832 Store it
  25835 B=40 (zones)
  25837 Point at the zone scores
  25840 Set the pointer
  25843 Save the counter
  25844 A=zone number (0-39)
  25846 A=zone number (0-39)
  25847 Store it as the zone being scored
  25850 A=closeness factor for this zone
  25853 B=closeness factor
  25854 HL=pointer to the zone's score
  25857 C=zone's score
  25858 A=0
  25860 A=score*closeness factor
  25863 Store the weighted score
  25864 Move to the next zone
  25865 Store the pointer
  25868 Restore the counter
  25869 Loop back for all 40 zones
  25871 A=0
  25873 Target zone 0 by default
  25876 Best score so far 0 (#R25398 is used as a work byte)
  25879 B=40
  25881 Point at the weighted scores
  25884 C=weighted score
  25885 A=best score so far
  25888 Is this score better?
  25889 Jump if not
  25891 A=this score
  25892 Make it the best score so far
  25895,3 A=zone number
  25898 Make it the target zone
  25901 Move to the next zone
  25902 Loop back for all 40 zones
  25904 A=best score
  25907 Is it 0?
  25908 Return if so (no Raiders worth chasing)
  25909 DE=unit's position
  25913 A=unit's zone
  25916 Store it
  25919 HL=target zone
  25922 Is the unit already in the target zone?
  25923 Jump if so
  25925 Find the waypoint that leads to the target zone
  25928 Take one step towards the waypoint
  25931 Return if the unit could not move
  25932 Is the unit out of action points or dead?
  25934 Return if so
  25935 Look for visible enemies again
  25938 IX=address of the unit's record
  25942 A=map code under the unit
  25945 Is the unit standing on another unit?
  25947 Jump if so
  25949 A=first entry of the visible enemy list
  25952 Is it empty?
  25954 Jump if not (an enemy is in sight)
  25957 HL=unit's position
  25960 DE=waypoint
  25964,9 Has the unit reached the waypoint?
  25973 Jump back to take another step if not
  25975 Jump back to find the next waypoint
  25977 Find the nearest Raider in the target zone
  25980 HL=Raider's position
  25983 Make it the waypoint
  25986 Take one step towards it
  25989 Return if the unit could not move
  25990 Is the unit out of action points or dead?
  25992 Return if so
  25993 Look for visible enemies
  25996 IX=address of the unit's record
  26000 A=map code under the unit
  26003 Is the unit standing on another unit?
  26005 Jump back if so
  26007 A=first entry of the visible enemy list
  26010 Is it empty?
  26012 Jump if not
  26014 Jump back to take another step
N 26016 An enemy is in sight.
  26016 IX=address of the unit's record
  26020 A=unit's object in use
  26023 Point IX at its object record
  26026 Store the address of the weapon's record
  26030 IY=address of the unit's record
  26034 A=unit's maximum action points
  26037 B=weapon's snap shot rate
  26040 C=snap shot cost (8*maximum action points/snap shot rate)
  26043,4 A=snap shot cost plus a margin of 3 action points
  26047 Store the cost plus margin
  26050 IX=address of the unit's record
  26054 A=unit's action points
  26057 HL=cost plus margin
  26060 Has the unit enough action points to fire?
  26061 Jump if not
  26063 Save the cursor position
  26069 Save the window origin
  26075 Save the target cell
  26081 Enter fire mode
  26084 A=random number below the number of visible enemies
  26087 A=2*A
  26089,3 DE=offset of the enemy in the list
  26092 Point at the visible enemy list
  26095 Point at the chosen enemy
  26096 A=enemy's row
  26097 Put it in the window origin
  26100 Move to the column
  26101 A=enemy's column
  26102 Put it in the window origin
  26105 Cursor position (row 8, column 8): the target, as pixel coordinates in the window
  26108 Set the cursor position
  26111 Show the fire panel
  26114 Signal that the computer is firing
  26119 Fire a snap shot
  26122 Clear the 'computer is firing' flag
  26127 Restore the cursor position
  26133 Restore the window origin
  26139 Restore the target cell
  26145 A=0
  26147 Leave fire mode
  26150,8 Restore the normal cursor limits
  26160 Use the normal tile graphic table
  26166 Draw the map window
  26169 Show the unit's panel
  26172 Start the unit's turn again (it may fire again)
  26175 Look for a better cell nearby
  26178 A=1 if the unit is already in the best cell
  26181 Is the unit already in the best cell?
  26182 Jump if not
  26184 IX=address of the unit's record
  26188 A=unit's action points
  26191 Add 3
  26193 HL=cost plus margin
  26196 Can the unit afford a shot without the margin?
  26197 Return if not (its turn is over)
  26198 Look for visible enemies again
  26201 Jump back to fire
  26204 A=1
  26206 Signal 'aim for the best neighbour'
  26209 HL=best cell
  26212 Make it the waypoint
  26215 Take one step towards it
  26218 Clear the flag
  26223 Return if the unit could not move
  26224 Is the unit out of action points or dead?
  26226 Return if so
  26227 Look for visible enemies
  26230 A=first entry of the list
  26233 Is it empty?
  26235 Jump back if not
  26237 IX=address of the unit's record
  26241 A=map code under the unit
  26244 Is the unit standing on another unit?
  26246 If so, put it back where it started this move
  26249 Return
b 26250 AI step variables
D 26250 Used by the routines at #R25811 and #R26258.
B 26250,1 'Aim for the best neighbour' flag
B 26251,1 Snap shot cost plus a margin of 3
W 26252,2 Saved cursor position
W 26254,2 Saved window origin
W 26256,2 Saved target cell
c 26258 Take one step towards the waypoint
D 26258 Used by the routine at #R25811. The eight neighbouring cells are tried in order of their distance from the waypoint (#R25450). A cell is skipped if moving there is not possible (#R30876) or if the unit has already been there this turn (the path history at #R25755). When the 'aim for the best neighbour' flag is set (the unit is taking cover), the path history is ignored but cells holding another unit are skipped. The routine stops at once if the unit cannot afford the move to the nearest cell.
D 26258 When a move is made, the unit's record and the map are updated, opportunity fire is checked (#R41374), and the new cell is added to the path history.
R 26258 O:A 1 if the unit could not afford the move or was blocked; 2 if it moved and is still alive
  26258 HL=unit's position
  26261 Store it
  26264 List the neighbours by distance from the waypoint
  26267 B=8 (neighbours)
  26269 Point at the neighbour list
  26272 Set the pointer
  26275 Save the counter
  26276 HL=pointer
  26279 A=neighbour's row
  26280 Make it the target cell's row
  26283 Move to the column
  26284 A=neighbour's column
  26285 Make it the target cell's column
  26288 Skip the distance
  26289 Move to the next neighbour
  26290 Store the pointer
  26293 HL=target cell
  26296 Save it
  26299 A=0
  26301 Assume a diagonal move
  26304 A=unit's row
  26307 HL=target row
  26310 Is the row the same?
  26311 Jump if so (a straight move)
  26313 A=unit's column
  26316 Point at the target column
  26317 Is the column the same?
  26318 Jump if so (a straight move)
  26320 A=1
  26322 Flag a diagonal move
  26325 Check whether the unit can move there
  26328 HL=target cell
  26331 Restore it
  26334 A='aim for the best neighbour' flag
  26337 Is it set?
  26338 Jump if not
  26340 HL=map address of the target cell
  26343 A=map code there
  26344 Is it a unit?
  26346 Jump if so (try the next neighbour)
  26348 A=movement status
  26351 Is it 2 (not enough action points)?
  26353 Jump if so
  26355 A='aim for the best neighbour' flag
  26358 Is it set?
  26359 Jump if so
  26361 B=24 (path history entries)
  26363 Point at the path history
  26366 Set the pointer
  26369 A=row of the visited cell
  26370 Is it the end of the history?
  26372 Jump if so
  26374 D=row of the visited cell
  26375 A=target row
  26378 Do they match?
  26379 Jump if not
  26381 Move to the column
  26382 D=column of the visited cell
  26383 A=target column
  26386 Do they match?
  26387 Jump if not
  26389 The unit has been here before: try the next neighbour
  26391 HL=pointer
  26394,2 Move to the next visited cell
  26396 Store the pointer
  26399 Loop back for every visited cell
  26401 A=movement status
  26404 Is it 5 (the move is possible)?
  26406 Jump if so
  26408 Restore the counter
  26409 Decrease it
  26410 Jump back to try the next neighbour
  26413 Jump forward (no neighbour would do)
  26415 Restore the counter
  26416 A=map code under the unit
  26419 Is the unit standing on another unit?
  26421 If so, put it back where it started this move
  26424 A=1
  26426 Reset the zero flag
  26427 Return
N 26428 The unit moves.
  26428 Restore the counter
  26429 HL=target cell
  26432 Restore it
  26435 IX=address of the unit's record
  26439 A=unit's action points
  26442 HL=movement cost
  26445 Take it away
  26446 Store the action points left
  26449 HL=movement cost
  26452 A=action points before the move (the action points left plus the cost)
  26453 Store as the action points the unit has spent this turn
  26456 HL=map address of the unit's old cell
  26459 A=map code under the unit
  26462 Put it back in the old cell
  26463 HL=map address of the new cell
  26466 Store it
  26469 A=map code in the new cell
  26470 Remember it as the map code under the unit
  26473 A=unit code
  26476 Put the unit in the new cell
  26477 Centre the map window on the unit
  26480 Show the unit's action points and protection
  26483 IX=address of the unit's record
  26487 A=map code under the unit
  26490 Is the unit standing on another unit?
  26492 If not, remember the unit's position and action points
  26495 Let the Raiders take opportunity fire at the unit
  26498 IX=address of the unit's record
  26502 A=unit's constitution
  26505 Is the unit dead?
  26506 Return if so
  26507 HL=path history pointer
  26510,8 Add the new cell to the path history
  26519 Move to the next entry
  26520 Store the path history pointer
  26523 A=2: the unit moved and is alive
  26525 Reset the zero flag
  26526 Return
b 26527 AI zone scoring data
D 26527 Used by the routines at #R25811 and #R26813.
W 26527,2 Saved target cell
W 26529,2 Address of the AI group's zone weights
N 26531 Zone weights for each AI group (byte 17 of an Operative's record holds 200 plus its group number). Each group has one byte for each of the 40 zones: how much a Raider in that zone attracts the group's units. There is no table for group 0 (it would overlap the code before this block).
B 26531,40,8 Group 1 (the Sentry droids 220 to 222, the Androids 230 to 233, the Master droid 250 and the Patrol droid 240)
B 26571,40,8 Group 2 (the Sentry droids 224 and 225, the Androids 235 and 236, the Master droid 251 and the Patrol droid 244)
B 26611,40,8 Group 3 (the Sentry droid 223, the Android 234 and the Patrol droid 243)
B 26651,40,8 Group 4 (the Sentry droids 226 and 227, the Androids 237 and 238, the Master droid 252 and the Patrol droids 241, 242 and 245 to 249)
B 26691,40,8 Group 5 (the Sentry droids 228 and 229, the Android 239 and the Master droids 253 and 254)
B 26731,40,8 Unused: a sixth table that no unit uses
B 26771,40,8 Zone scores worked out by #R26813
W 26811,2 Saved target cell
c 26813 Score the zones by the Raiders in them
D 26813 Used by the routine at #R25811. Every Raider on the map adds to the score of the zone it stands in. The amount added is the zone's weight for the AI unit's group (the table at #R26531) times a quarter of the Raider's value (byte 2 of its record). A Raider in no zone adds nothing.
  26813 HL=target cell
  26816 Save it
  26819 HL=26491 (the table for group 0, if there were one)
  26822 DE=40
  26825 IX=address of the unit's record
  26829 A=unit's AI group (200+group)
  26832 A=group number
  26834 B=group number
  26835 Point HL at the group's zone weights
  26838 Store the address
  26841,13 Clear the 40 zone scores
  26854 Start at the top left of the map
  26857 Set the scan pointer
  26860 HL=scan pointer
  26863 A=map code
  26864 Is it a unit?
  26866 Jump if not
  26868 Point IX at the unit's record
  26871 A=unit's side
  26874 Is it a Raider?
  26875 Jump if not
  26877 HL=scan pointer
  26880 Get the Raider's row and column
  26883 DE=Raider's position
  26887 A=Raider's zone
  26890 Is the Raider in no zone?
  26892 Jump if so
  26894 Point at the zone scores
  26897,4 Point at this zone's score
  26901 Store the pointer
  26904 HL=group's zone weights
  26907 Point at this zone's weight
  26908 A=weight
  26909 Is it 0?
  26910 Jump if so
  26912 B=weight
  26913 C=Raider's value
  26916,4 C=Raider's value/4
  26920 A=0
  26922 A=weight*value/4
  26925 HL=pointer to the zone's score
  26928 Add the zone's score
  26929 Store the new score
  26930 HL=scan pointer
  26933 Move to the next cell
  26934 Store the scan pointer
  26937,8 Has the scan reached the end of the map (54000)?
  26945,6 Jump back if not
  26951 IX=address of the unit's record
  26955 HL=saved target cell
  26958 Restore it
  26961 Return
b 26962 Zone closeness variables
D 26962 Used by the routines at #R25811 and #R26966.
B 26962,1 AI unit's zone
B 26963,1 Zone being scored
B 26964,1 The larger of the two zone numbers
B 26965,1 The smaller of the two zone numbers
c 26966 Get the closeness factor of two zones
D 26966 Used by the routine at #R25811. Looks up how close the zone being scored (#R26963) is to the AI unit's zone (#R26962) in the table at #R28874. The factor is 6 for the unit's own zone and from 1 (far away) to 4 (near) for the others.
D 26966 The table is a triangle with one row for each zone from 1 to 39, ended by 255; the row for zone n holds the factors for zones 0 to n-1. The routine counts 255 bytes from the start of the table until it has passed as many as the larger zone number. When both zones are 0 that count can never be reached until the 8-bit counter wraps round, so the routine reads on through memory; see #LINK(Bugs#zone0)(the bugs page).
R 26966 O:A Closeness factor
  26966 A=AI unit's zone
  26969 HL=zone being scored
  26972 Is the unit's zone the smaller?
  26973 Jump if so
  26975 Store the unit's zone as the larger
  26978,4 Store the scored zone as the smaller
  26982 Jump forward
  26984 Store the unit's zone as the smaller
  26987,4 Store the scored zone as the larger
  26991 B=0 (rows passed)
  26993 Point at the closeness table
  26996 Move to the next byte
  26997 A=byte
  26998 Is it the end of a row?
  27000 Jump back if not
  27002 Count the row
  27003 A=larger zone number
  27006 Has the routine reached its row?
  27007 Jump back if not
  27009,7 DE=smaller zone number+1
  27016 Point at the entry for the smaller zone
  27017 A=closeness factor
  27018 Is it the end of the row (the two zones are the same)?
  27020 Return if not
  27021 A=6 (the unit's own zone)
  27023 Return
b 27024 Visible enemy variables
D 27024 Used by the routines at #R25811, #R27111 and #R27311.
W 27024,2 Unused
W 27026,2 Map scan pointer
W 27028,2 Visible enemy list pointer
B 27030,75,2 Visible enemy list: (row, column) of each enemy the unit can see, ending with 255 (#R27311 uses three bytes an entry)
B 27105,5 Unused
B 27110,1 Code of the enemy being checked
c 27111 Find the enemies the unit can see
D 27111 Used by the routines at #R25811 and #R27475. For every Raider on the map, the routine traces a line from the AI unit to the Raider, one cell at a time (#R32169 and #R32434). The Raider is seen if the line reaches it without passing through another unit or a cell whose terrain blocks the view (a terrain whose line-of-sight flag, byte 6 of its record, is 0). Objects do not block the view.
D 27111 The positions of the Raiders that can be seen go into the list at #R27030, and their number goes into #R31303 (ready for picking one at random).
  27111 Start at the top left of the map
  27114 Set the scan pointer
  27117 Point at the visible enemy list
  27120 Set the list pointer
  27123,10 Clear the list (fill it with 255)
  27133 HL=AI unit's position
  27136 Save it
  27139 A=0
  27141 No enemies seen yet
  27144 HL=scan pointer
  27147 A=map code
  27148 Store it
  27151 Is it a unit?
  27153 Jump if not
  27155 Point IX at the unit's record
  27158 A=unit's side
  27161 Is it a Raider?
  27162 Jump if not
  27164 HL=scan pointer
  27167 Get the Raider's row and column
  27170,15 Clear the line variables
  27185 A=AI unit's row
  27188 Line starts at the AI unit's row
  27191 Also the current row
  27194 A=AI unit's column
  27197 Line starts at the AI unit's column
  27200 Also the current column
  27203 A=Raider's row
  27206 Line ends at the Raider's row
  27209 A=Raider's column
  27212 Line ends at the Raider's column
  27215 Set up the line
  27218 Take one step along the line
  27221 A=row of the current point
  27224 E=row
  27225 A=column of the current point
  27228 D=column
  27229 HL=map address of the point
  27232 B=map code there
  27233 A=code of the Raider
  27236 Has the line reached the Raider?
  27237 Jump if so
  27239 A=map code
  27240 Is it a unit (in the way)?
  27242 Jump if so
  27244 Is it an object?
  27246 Jump back to take another step if so (objects do not block the view)
  27248 Point IY at the terrain's record
  27251 A=terrain's line-of-sight flag
  27254 Can the unit see through it?
  27255 Jump back to take another step if so
  27257 Jump forward (the view is blocked)
  27259 A=row of the Raider
  27262 HL=list pointer
  27265 Store the row
  27266 Move to the next byte
  27267 A=column of the Raider
  27270 Store the column
  27271 Move to the next entry
  27272 Store the list pointer
  27275,4 Count the enemy
  27279 HL=scan pointer
  27282 Move to the next cell
  27283 Store the scan pointer
  27286,8 Has the scan reached the end of the map (54000)?
  27294,6 Jump back if not
  27302 HL=saved position
  27305 Restore the AI unit's position
  27308 Return
b 27309 List pointer for the nearest Raider search
D 27309 Used by the routine at #R27311.
c 27311 Find the nearest Raider in the AI unit's zone
D 27311 Used by the routine at #R25811. Lists every Raider in the same zone as the AI unit, with its distance (#R25356), sorts the list (#R25539) and leaves the nearest Raider first in the list at #R27030.
  27311 Point at the list
  27314 Set the list pointer
  27317,10 Clear the list
  27327 DE=AI unit's position
  27331 A=AI unit's zone
  27334 Store it
  27337 HL=AI unit's position
  27340 Save it
  27343 Start at the top left of the map
  27346 Set the scan pointer
  27349 HL=scan pointer
  27352 A=map code
  27353 Is it a unit?
  27355 Jump if not
  27357 Point IX at the unit's record
  27360 A=unit's side
  27363 Is it a Raider?
  27364 Jump if not
  27366 HL=scan pointer
  27369 Get the Raider's row and column
  27372 DE=Raider's position
  27376 A=Raider's zone
  27379 HL=AI unit's zone
  27382 Is the Raider in the same zone?
  27383 Jump if not
  27385 HL=list pointer
  27388,5 Store the Raider's row
  27393,4 Store the Raider's column
  27397 Move to the distance byte
  27398 Store the list pointer
  27401 HL=Raider's position
  27404 Make it the first point
  27407 HL=AI unit's position
  27410 Make it the second point
  27413 A=distance between them
  27416 HL=list pointer
  27419 Store the distance
  27420 Move to the next entry
  27421 Store the list pointer
  27424 HL=scan pointer
  27427 Move to the next cell
  27428 Store the scan pointer
  27431,8 Has the scan reached the end of the map (54000)?
  27439,6 Jump back if not
  27447,6 Sort the list
  27453,5 24 entries
  27458 Sort it by distance
  27461 HL=saved position
  27464 Restore the AI unit's position
  27467 Return
b 27468 Best cell variables
D 27468 Used by the routine at #R27475.
W 27468,2 Neighbour list pointer
W 27470,2 Direction table pointer
W 27472,2 Position of the AI unit
B 27474,1 'Already in the best cell' flag
c 27475 Find the nearby cell from which the fewest enemies can be seen
D 27475 Used by the routine at #R25811 when the unit can see an enemy but cannot afford a shot. For the unit's own cell and its eight neighbours, the routine counts the enemies that could be seen from there (#R27111), and sorts the cells by that count (#R25539). Cells the unit cannot see through (and so could not stand in) count as 255.
D 27475 The sort puts the smallest count first, so the cell at the front of the list at #R25420 is the one from which the fewest enemies can be seen: the best cover. If that is the unit's own cell, the 'already in the best cell' flag is set.
  27475 A=0
  27477 Clear the 'already in the best cell' flag
  27480 Point at the neighbour list
  27483 Set the list pointer
  27486 Point at the direction table (starting with 'no move')
  27489 Set the direction pointer
  27492 DE=AI unit's position
  27496 Save it
  27500 HL=map address of the AI unit
  27503 A=unit code
  27504 Take the unit off the map while counting
  27506 Save the unit code
  27507 Save the map address
  27508 B=9 (the unit's cell and its eight neighbours)
  27510 Save the counter
  27511 HL=direction pointer
  27514 E=row step
  27515 Move to the column step
  27516 D=column step
  27517 Move to the next direction
  27518 Store the direction pointer
  27521 HL=list pointer
  27524,3 A=AI unit's row
  27527 Add the row step
  27528 Store it in the list
  27529 Make it the AI unit's row for the count
  27532,3 A=AI unit's column
  27535 Add the column step
  27536 Move to the next byte
  27537 Store it in the list
  27538 Make it the AI unit's column for the count
  27541 Move to the next byte
  27542 Store the list pointer
  27545 DE=cell
  27549 HL=its map address
  27552 A=map code
  27553 Point IY at its terrain record
  27556 A=terrain's line-of-sight flag
  27559 Can the unit see through it?
  27560 Jump if so
  27562 B=255 (not a cell to stand in)
  27564 Jump forward
  27566 Count the enemies that can be seen from the cell
  27569 B=255 (count-1)
  27571 Point just before the visible enemy list
  27574,2 Move to the next entry
  27576 Count it
  27577 A=row byte
  27578 Is it the end of the list?
  27580 Jump back if not
  27582 HL=list pointer
  27585 Store the count
  27586 Move to the next entry
  27587 Store the list pointer
  27590 HL=AI unit's real position
  27593 Restore it
  27596 Restore the counter
  27597 Loop back for all nine cells
  27599 Restore the map address
  27600 Restore the unit code
  27601 Put the unit back on the map
  27602,6 Sort the list
  27608,5 There are 9 entries
  27613 Sort them by count
  27616 A=AI unit's row
  27619 HL=row of the first cell in the list
  27622 Are they the same?
  27623 Return if not
  27624 A=AI unit's column
  27627 HL=column of the first cell
  27630 Are they the same?
  27631 Return if not
  27632 A=1
  27634 Set the 'already in the best cell' flag
  27637 Return
b 27638 AI route table
D 27638 Used by the routine at #R25305. For each zone there is a list that starts with 255 and the zone number. Then come one or more waypoints, each written as 254, row, column, and each followed by the zones that the waypoint leads towards. A unit in the zone heading for a listed zone walks to that waypoint.
B 27638,976,8
b 28614 AI zone rectangles
D 28614 Used by the routine at #R25252. 52 rectangles, five bytes each: top row, bottom row (exclusive), left column, right column (exclusive), zone number. One rectangle has zone 255, which counts as no zone. See #LINK(AI#zones)(the AI page) for a map of the zones.
B 28614,260,5
b 28874 AI zone closeness table
D 28874 Used by the routine at #R26966. The routine starts reading one byte before this block (at 28873, the last byte of the zone rectangles). A triangle of factors, one row for each zone from 1 to 39, each row ended by 255 (the first byte is the end of the empty row for zone 0). The row for zone n holds the closeness factors of zones 0 to n-1: 4 for a near zone down to 1 for a far one.
B 28874,816,8
b 29690 Unused
D 29690 Zeros.
S 29690,310
b 30000 Map scan pointer for the end-of-game check
D 30000 Used by the routine at #R30002.
