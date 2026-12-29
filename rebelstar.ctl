@ 24700 start
@ 24700 org
c 24700 Start the game: ask for the difficulty level
D 24700 The BASIC loader runs this with RANDOMIZE USR 24700 straight after loading. It clears the screen, asks for a difficulty level from 1 to 8, and then takes units out of the game for any level below 8.
D 24700 Each level below 8 removes one group of four units from the table at #R24785: three Operatives and one Raider. A unit is removed by setting its arrival turn (byte 29 of its record) to 255. The game ends at turn 80 (see #R30002), so that turn itself never comes, but a Raider can still turn up once the defence lasers have fallen; see #LINK(Bugs#comeback)(the bugs page). So level 8 plays with every unit, and level 1 removes 21 Operatives and 7 Raiders. See #LINK(Trivia#difficulty)(the difficulty level fact).
D 24700 When this routine returns, BASIC line 5 calls #R24900 over and over, once for each game turn.
C 24700,3 Clear the screen
C 24703,2 Set bit 3 of FLAGS2 (CAPS LOCK on), so the ROM returns upper case letters
C 24705,3 Set FLAGS2 (CAPS LOCK)
C 24708,3 Print position: row 10, column 6
C 24711,3 Set the message print position
C 24714,2 Attribute: bright yellow ink on black
C 24716,3 Set the print attribute
C 24719,2 Print message 110 ("WHAT DIFFICULTY LEVEL DO YOU WANT?")
C 24721,3 Print a message from table A
C 24724,2 Attribute: bright green ink on black
C 24726,3 Set the print attribute
C 24729,3 Print position: row 12, column 6
C 24732,3 Set the message print position
C 24735,2 Print message 111 ("(PRESS 1 TO 8)")
C 24737,3 Print a message from table A
C 24740,3 Read the keyboard (ROM KEYBOARD routine): A=key code
C 24743,8 Wait for a key from '1' to '8'
C 24751,1 Save the key
C 24752,3 Make the 'key accepted' sound (#R42551)
C 24755,3 Play a sound effect
C 24758,1 Restore the key
C 24759,1 B=key code
C 24760,2 A=8-level (56 is the code for '8')
C 24762,1 A=8-level
C 24763,1 Return if the level is 8 (keep every unit)
C 24764,4 A=number of units to remove (4 for each level below 8)
C 24768,1 B=number of units to remove
C 24769,3 HL=table of addresses of arrival turns at #R24785
C 24772,1 Save the table pointer
C 24773,3 DE=address of the next unit's arrival turn
C 24776,1 HL=address of the arrival turn
C 24777,2 Set it to 255 (the unit never arrives)
C 24779,1 Restore the table pointer
C 24780,2 Move to the next table entry
C 24782,2 Loop back until every chosen unit has been removed
C 24784,1 Return to BASIC
w 24785 Difficulty level table
D 24785 Used by the routine at #R24700. Addresses of the arrival turns (byte 29 of the unit records) of the units removed at lower difficulty levels, in groups of four. Level 7 removes the first group, level 6 the first two groups, and so on down to level 1, which removes all seven.
N 24785 Group 1: Master droid (250), Patrol droid (241), Sentry droid (224), Nelson Smith (213, a Raider).
W 24785,8,2
N 24793 Group 2: Sentry droid (220), Android (232), Patrol droid (249), Leon Trotsky (201, a Raider).
W 24793,8,2
N 24801 Group 3: Master droid (254), Android (233), Patrol droid (244), Jim Digriz (204, a Raider).
W 24801,8,2
N 24809 Group 4: Patrol droid (246), Android (237), Sentry droid (227), Slarty Bartfast (216, a Raider).
W 24809,8,2
N 24817 Group 5: Master droid (252), Android (230), Sentry droid (228), Billy Bragg (202, a Raider).
W 24817,8,2
N 24825 Group 6: Patrol droid (240), Android (235), Sentry droid (225), Rita Rumpole (218, a Raider).
W 24825,8,2
N 24833 Group 7: Master droid (253), Patrol droid (247), Android (238), Obiwan Kenobi (211, a Raider).
W 24833,8,2
N 24841 Unused (the table has room for more entries than the 28 that level 1 needs).
B 24841,59,8*7,3
c 24900 Play one game turn
D 24900 BASIC line 5 (RANDOMIZE USR 24900: GO TO 5) calls this routine again and again, so each call plays one complete game turn: the Raiders' turn and then the Operatives' turn (#R24956). The game never returns to BASIC for good; it ends with a jump to the ROM reset at address 0 (see #R30002).
D 24900 On the very first call the turn number is still 0, so the routine first puts every unit whose arrival turn is 0 onto the map (#R40547), the Raiders first and then the Operatives.
C 24900,1 Disable interrupts
C 24901,2 Save IX and IY, which BASIC needs
C 24903,2 Save IY
C 24905,3 A=turn number
C 24908,1 Is this the first turn (turn number 0)?
C 24909,2 Jump if not
C 24911,2 Side 0 (the Raiders)
C 24913,3 Set the current side
C 24916,3 Put the Raiders who arrive on turn 0 onto the map
C 24919,2 Side 1 (the Operatives)
C 24921,3 Set the current side
C 24924,3 Put the Operatives who arrive on turn 0 onto the map
C 24927,2 Side 0 again
C 24929,3 Set the current side
C 24932,3 Draw the border around the map window
C 24935,3 Draw the map window
C 24938,3 Check whether the Raiders' reinforcements are due
C 24941,3 Play the turn for both sides
C 24944,6 Point CHARS back at the ROM character set (15360) for BASIC
C 24950,2 Restore IY and IX
C 24952,2 Restore IX
C 24954,1 Enable interrupts
C 24955,1 Return to BASIC (which calls this routine again)
c 24956 Play the turn for both sides
D 24956 Used by the routine at #R24900. This routine adds 1 to the turn number and then plays one turn for each side in turn, starting with the Raiders.
D 24956 At the start of a side's turn, every unit of that side that is on the map gets its action points back. A unit gets its maximum action points (byte 6), halved if it is wounded (#R38158) and halved again if its stamina is below 32. Its stamina then changes by the action points it saved minus the action points it spent last turn (see #LINK(Units#stamina)(the units page)), and its opportunity fire flags are cleared.
D 24956 For the Raiders, the opportunity fire buffer at #R46100 is cleared and the routine allows 166 entries in it. The human player then plays (#R30646). For the Operatives the computer plays (#R25621). After each side, #R30002 checks whether the game is over.
C 24956,3 B=number of sides (2)
C 24959,1 B=number of sides
C 24960,3 Start with side 0 (the Raiders)
C 24963,2 Set side whose turn it is to 0
C 24965,3 Add 1 to the turn number
C 24968,1 Increment turn number
C 24969,1 Save the side counter
C 24970,3 A=current side
C 24973,1 Is it the Raiders?
C 24974,2 Jump if not (only the Raiders have an opportunity fire buffer)
C 24976,1 A=1
C 24977,1 B=1 (side 0 + 1)
C 24978,3 HL=45600 (the buffers are at 45600+500*(side+1): the Raiders' is at #R46100)
C 24981,3 DE=500
C 24984,1 Add 500 (once for the Raiders)
C 24985,2 Loop back until B is zero
C 24987,3 Set the buffer pointer
C 24990,4 DE=buffer+1
C 24994,1 Move DE to the next byte
C 24995,2 Fill the 500-byte buffer with 255 (empty)
C 24997,3 BC=499
C 25000,2 Copy BC bytes from HL to DE (a fill when DE=HL+1)
C 25002,2 The buffer has room for 166 cells (3 bytes each)
C 25004,3 Set the number of opportunity fire cells left
C 25007,3 Clear the message area of the side panel
C 25010,2 Attribute: bright white ink on black
C 25012,3 Set the print attribute
C 25015,3 A=29+side: message 29 ("THE RAIDERS") or 30 ("THE OPERATIVES")
C 25018,2 A=29+side
C 25020,3 Print position: row 0, column 24
C 25023,3 Set the message print position
C 25026,3 Print the side's name
C 25029,2 B=55 (number of units)
C 25031,5 Start with unit 200
C 25036,1 Save the unit counter
C 25037,6 Point IX at the unit's record
C 25043,3 A=unit's side
C 25046,4 Compare the unit's side with the side whose turn it is
C 25050,3 Jump if not
C 25053,2 Clear the stamina change
C 25055,3 Set amount to add
C 25058,3 A=unit's maximum action points
C 25061,1 Is the unit dead or not in use (0 action points)?
C 25062,3 Jump if so
C 25065,2 Action point allowance x2
C 25067,3 Store it
C 25070,4 Make this the current unit
C 25074,4 Double the action points the unit spent last turn
C 25078,3 Is the unit wounded?
C 25081,3 A=1 if it is
C 25084,1 Is it wounded?
C 25085,2 Jump if not
C 25087,3 Halve the allowance for a wounded unit
C 25090,2 Halve action point allowance (doubled)
C 25092,3 A=action points spent (doubled)
C 25095,3 Compare with the allowance
C 25098,1 Has the unit spent less than the allowance?
C 25099,2 Jump if less
C 25101,1 Otherwise A=allowance
C 25102,3 Limit the points spent to it
C 25105,3 A=action points spent (doubled)
C 25108,3 B=unit's stamina cost divisor
C 25111,3 C=action points spent / stamina cost divisor (rounded)
C 25114,3 A=-C (stamina lost)
C 25117,3 Store the stamina change
C 25120,3 A=allowance
C 25123,3 B=action points the unit has spent this turn
C 25126,1 A=allowance - points spent (the points saved)
C 25127,3 B=unit's stamina recovery divisor
C 25130,3 C=points saved / stamina recovery divisor (rounded)
C 25133,1 A=stamina gained
C 25134,3 HL=stamina change
C 25137,1 Add the stamina lost
C 25138,1 Store the stamina change
C 25139,2 Offset 32: the unit's stamina (byte 33) and maximum stamina (byte 32)
C 25141,3 Set offset of the field to adjust
C 25144,3 Add the stamina change to the unit's stamina, keeping it between 0 and the maximum
C 25147,3 A=unit's stamina
C 25150,2 Is it 32 or more?
C 25152,2 Jump if so
C 25154,3 Halve the allowance for a tired unit
C 25157,2 Halve action point allowance (doubled)
C 25159,3 A=allowance (doubled)
C 25162,2 Halve it
C 25164,3 Set the unit's action points for this turn
C 25167,2 Clear the action points spent this turn
C 25169,3 Set action points the unit has spent this turn
C 25172,4 Clear bit 6 of the unit's flags
C 25176,4 Clear bit 7 of the unit's flags (opportunity fire set)
C 25180,3 Move to the next unit
C 25183,1 Increment code of the current unit
C 25184,1 Restore the unit counter
C 25185,1 Decrease it
C 25186,3 Jump back until every unit has been done
C 25189,2 B=255 (pause length)
C 25191,3 Pause for a moment
C 25194,3 Pause briefly
C 25197,3 Pause briefly
C 25200,3 Pause briefly
C 25203,2 Loop back until B is zero
C 25205,3 Make the 'new turn' sound (#R42701)
C 25208,3 Play a sound effect
C 25211,3 Show the cursor cell information and the turn controls
C 25214,3 Draw the map window
C 25217,3 Put any units that arrive on this turn onto the map
C 25220,3 Draw the map window again
C 25223,3 A=current side
C 25226,1 Is it the Raiders?
C 25227,2 Jump if so
C 25229,3 Let the computer play the Operatives' turn
C 25232,2 Jump forward
C 25234,3 Let the human player play the Raiders' turn
C 25237,3 Check whether the game is over
C 25240,3 Move to the next side
C 25243,1 Increment side whose turn it is
C 25244,1 Restore the side counter
C 25245,1 Decrease it
C 25246,3 Jump back until both sides have played
C 25249,1 Return
b 25250 Zone table pointer
D 25250 Used by the routine at #R25252.
B 25250,2,2
c 25252 Find the AI zone that contains a cell
D 25252 Used by the routines at #R25811, #R26813 and #R27311. The map is divided into 40 zones (numbered 0 to 39) by the 52 rectangles in the table at #R28614.
R 25252 E Row of the cell
R 25252 D Column of the cell
R 25252 O:A Zone number, or 255 if the cell is in no zone
C 25252,2 B=52 (number of rectangles)
C 25254,6 Point at the first rectangle
C 25260,1 Save the counter
C 25261,3 HL=address of the rectangle
C 25264,1 A=row of the cell
C 25265,1 Is it above the rectangle's top row?
C 25266,2 Jump if so
C 25268,1 Move to the rectangle's bottom row (exclusive)
C 25269,1 Is the cell's row below the rectangle?
C 25270,2 Jump if so
C 25272,1 A=column of the cell
C 25273,1 Move to the rectangle's left column
C 25274,1 Is the cell left of the rectangle?
C 25275,2 Jump if so
C 25277,1 Move to the rectangle's right column (exclusive)
C 25278,1 Is the cell right of the rectangle?
C 25279,2 Jump if so
C 25281,1 Move to the zone number
C 25282,1 A=zone number
C 25283,1 Restore the counter
C 25284,1 Return with the zone number
C 25285,3 HL=address of the rectangle
C 25288,7 Move to the next rectangle
C 25295,1 Restore the counter
C 25296,2 Loop back until every rectangle has been checked
C 25298,2 A=255: the cell is in no zone
C 25300,1 Return
b 25301 AI waypoint and zone variables
D 25301 Used by the routines at #R25305 and #R25811.
B 25301,1,1 Row of the next waypoint
B 25302,1,1 Column of the next waypoint
B 25303,1,1 Zone the unit is in
B 25304,1,1 Zone the unit is heading for
c 25305 Find the waypoint that leads towards the target zone
D 25305 Used by the routine at #R25811. The route table at #R27638 has a list for each zone. Each list is a series of waypoints, each followed by the zones that the waypoint leads to. This routine finds the list for the current zone (#R25303) and then the first waypoint whose zones include the target zone (#R25304).
D 25305 On return the waypoint is in #R25301 and #R25302. If no waypoint lists the target zone, the last waypoint in the list is used.
C 25305,3 Point at the route table
C 25308,1 A=next byte
C 25309,2 Is it 255 (the start of a zone's list)?
C 25311,1 Move to the next byte
C 25312,2 Jump back if not
C 25314,1 B=zone the list is for
C 25315,3 A=current zone
C 25318,1 Is this the list for the current zone?
C 25319,1 Move to the first entry of the list
C 25320,2 Jump back to find the next list if not
C 25322,1 A=next byte of the list
C 25323,2 Is it 254 (a waypoint)?
C 25325,2 Jump if not
C 25327,1 Move to the waypoint's row
C 25328,4 Store the waypoint's row
C 25332,1 Move to the waypoint's column
C 25333,4 Store the waypoint's column
C 25337,1 Move to the first zone number after the waypoint
C 25338,1 B=zone number
C 25339,3 A=target zone
C 25342,1 Is it the target zone?
C 25343,1 Return if so
C 25344,1 A=zone number
C 25345,2 Is it 255 (the end of the list)?
C 25347,1 Return if so
C 25348,1 Move to the next byte
C 25349,2 Jump back
b 25351 Distance calculation variables
D 25351 Used by the routine at #R25356.
B 25351,1,1 Row of the first point
B 25352,1,1 Column of the first point
B 25353,1,1 Row of the second point
B 25354,1,1 Column of the second point
B 25355,1,1 Absolute difference of the rows
c 25356 Measure the distance between two points
D 25356 Used by the routines at #R25450 and #R27311. The distance is twice the larger of the row and column differences plus the smaller one, so a diagonal step counts 3 and a straight step 2.
R 25356 O:A Distance
C 25356,6 A=row of the first point - row of the second point
C 25362,4 Make it positive
C 25366,2 A=-A
C 25368,3 Store the row difference
C 25371,6 A=column of the first point - column of the second point
C 25377,4 Make it positive
C 25381,2 A=-A
C 25383,3 HL=row difference
C 25386,1 Is the column difference smaller than the row difference?
C 25387,2 Jump if so
C 25389,2 A=2*column difference+row difference
C 25391,1 A=A+absolute difference of the rows
C 25392,1 Return
C 25393,1 A=column difference+2*row difference
C 25394,1 A=A+absolute difference of the rows
C 25395,1 Return
b 25396 AI movement work area
D 25396 Used by the routines at #R25450, #R26258 and #R27475.
B 25396,1,1 Row of the AI unit
B 25397,1,1 Column of the AI unit
W 25398,2,2 Work pointer
W 25400,2,2 Work pointer
B 25402,18,2 Direction table: (row step, column step) for no move, then the eight neighbours (up-left, up, up-right, left, right, down-left, down, down-right)
B 25420,30,3 Neighbour list: up to ten entries of (row, column, distance or score)
c 25450 List the eight neighbours of the AI unit by distance from the waypoint
D 25450 Used by the routine at #R26258. Fills the neighbour list at #R25420 with the eight cells around the unit, each with its distance (#R25356) from the waypoint at #R25301, and sorts the list so the nearest comes first.
C 25450,3 Point at the neighbour list
C 25453,3 Set the list pointer
C 25456,3 Point at the eight directions (not the 'no move' entry)
C 25459,3 Set the direction pointer
C 25462,3 HL=waypoint (row, column)
C 25465,3 Make it the first point for the distance calculation
C 25468,2 B=8 (neighbours)
C 25470,1 Save the counter
C 25471,3 HL=direction pointer
C 25474,1 E=row step
C 25475,1 Move to the column step
C 25476,1 D=column step
C 25477,1 Move to the next direction
C 25478,3 Store the direction pointer
C 25481,3 HL=list pointer
C 25484,3 A=unit's row
C 25487,1 Add the row step
C 25488,3 Make it the second point's row
C 25491,1 Store it in the list
C 25492,1 Move to the next byte
C 25493,3 A=unit's column
C 25496,1 Add the column step
C 25497,3 Make it the second point's column
C 25500,1 Store it in the list
C 25501,1 Move to the next byte
C 25502,3 Store the list pointer
C 25505,3 A=distance from the waypoint
C 25508,3 HL=list pointer
C 25511,1 Store the distance in the list
C 25512,1 Move to the next entry
C 25513,3 Store the list pointer
C 25516,1 Restore the counter
C 25517,2 Loop back for all eight neighbours
C 25519,6 Sort the neighbour list
C 25525,5 There are 8 entries
C 25530,3 Sort them by distance
C 25533,1 Return
b 25534 Sort variables
D 25534 Used by the routine at #R25539.
W 25534,2,2 Address of the list to sort
W 25536,2,2 Sort pointer
B 25538,1,1 Number of entries
c 25539 Sort a list of three-byte entries
D 25539 Used by the routines at #R25450, #R27311 and #R27475. A bubble sort that puts the entries of a list into order of their third byte, smallest first.
D 25539 On entry, #R25534 holds the address of the list and #R25538 one less than the number of entries.
C 25539,3 A=number of entries
C 25542,1 B=number of passes
C 25543,1 Save the pass counter
C 25544,3 A=number of entries
C 25547,1 B=number of comparisons
C 25548,3 HL=start of the list
C 25551,8 Point HL at the third byte of the last entry
C 25559,3 Store the sort pointer
C 25562,1 Save the comparison counter
C 25563,3 HL=sort pointer
C 25566,8 Compare this entry's third byte with the previous entry's
C 25574,2 Jump if they are in order
C 25576,2 B=3 (bytes to swap)
C 25578,3 HL=sort pointer
C 25581,8 Swap one byte of the two entries
C 25589,1 Store this entry's byte in the previous entry
C 25590,1 Move back to this entry
C 25591,1 Store the previous entry's byte here
C 25592,1 Move to the next byte down
C 25593,3 Store the sort pointer
C 25596,2 Loop back for all three bytes
C 25598,2 Jump forward
C 25600,3 HL=sort pointer
C 25603,6 Move back to the previous entry
C 25609,3 Store the sort pointer
C 25612,1 Restore the comparison counter
C 25613,2 Loop back for the next pair
C 25615,1 Restore the pass counter
C 25616,2 Loop back for the next pass
C 25618,1 Return
b 25619 Map scan pointer for the Operatives' turn
D 25619 Used by the routine at #R25621.
B 25619,2,2
c 25621 Play the Operatives' turn
D 25621 Used by the routine at #R24956. The computer plays every Operative in the order in which they appear on the map, scanning from the top left. A unit is played if it belongs to the side whose turn it is and has at least 2 action points (#R36059). Its turn is played by #R25811, and whatever action points it has left afterwards are lost.
C 25621,3 Start at the top left of the map
C 25624,3 Set the scan pointer
C 25627,3 HL=scan pointer
C 25630,1 A=map code
C 25631,3 Store it as the map code under the cursor
C 25634,2 Is it a unit?
C 25636,2 Jump if not
C 25638,3 Is it a unit of the current side with action points left?
C 25641,2 Jump if not
C 25643,3 A=unit code
C 25646,3 Make it the current unit
C 25649,3 Point IX at the unit's record
C 25652,4 Store the address of its record
C 25656,3 A=unit's action points
C 25659,2 Does it have at least 2?
C 25661,2 Jump if not
C 25663,3 Cursor at the top left of the window
C 25666,3 Set the cursor position
C 25669,3 HL=unit's map address
C 25672,3 Store it
C 25675,3 Get the unit's row and column
C 25678,3 Centre the map window on the unit
C 25681,3 Remember the unit's position and action points
C 25684,3 Check whether the unit is burdened
C 25687,3 Check whether the unit is wounded
C 25690,3 Show the unit's panel
C 25693,13 Clear the path history (#R25755)
C 25706,3 HL=unit's position
C 25709,3 Make it the first entry of the path history
C 25712,6 Point at the next free entry
C 25718,3 Play the unit's turn
C 25721,4 IX=address of the unit's record
C 25725,2 A=0
C 25727,3 Take away any action points the unit has left
C 25730,3 HL=scan pointer
C 25733,1 Move to the next cell
C 25734,3 Store the scan pointer
C 25737,6 Has the scan reached the end of the map (54000)?
C 25743,8 Jump back if not
C 25751,1 Return
b 25752 AI unit variables and path history
D 25752 Used by the routines at #R25621, #R26258 and #R27311.
B 25752,1,1 Zone the AI unit is in
W 25753,2,2 Map address of the AI unit
B 25755,54,2 Path history: the cells the unit has visited this turn (row, column), ending with 255
W 25809,2,2 Path history pointer
c 25811 Play one Operative's turn
D 25811 Used by the routine at #R25621. The unit first looks for enemies it can see (#R27111).
D 25811 If it can see none, it chooses a zone to head for. Every zone is scored by the Raiders in it (#R26813), each score is weighted by how close the zone is to the unit's own zone (#R26966), and the zone with the best score wins. If no zone scores anything the unit does nothing. Otherwise it walks towards the waypoint that leads to the chosen zone (#R25305), or, once it is in that zone, towards the nearest Raider in it (#R27311), one step at a time (#R26258), until it runs out of action points, sees an enemy, or is blocked.
D 25811 If it can see an enemy (#R26016), it fires a snap shot at a random visible enemy whenever it has at least 3 more action points than the shot costs. Otherwise it takes cover: it steps to the neighbouring cell from which the fewest enemies can be seen (#R27475), and keeps doing so until no enemy is in sight or it runs out of action points. If it is already in the best cell, it fires as long as it can afford the bare cost of a shot.
C 25811,3 Find the enemies the unit can see
C 25814,3 A=first entry of the visible enemy list
C 25817,2 Is the list empty?
C 25819,3 Jump if not
C 25822,3 Score the zones by the Raiders in them
C 25825,4 DE=unit's position
C 25829,3 A=unit's zone
C 25832,3 Store it
C 25835,2 B=40 (zones)
C 25837,3 Point at the zone scores
C 25840,3 Set the pointer
C 25843,1 Save the counter
C 25844,2 A=zone number (0-39)
C 25846,1 A=zone number (0-39)
C 25847,3 Store it as the zone being scored
C 25850,3 A=closeness factor for this zone
C 25853,1 B=closeness factor
C 25854,3 HL=pointer to the zone's score
C 25857,1 C=zone's score
C 25858,2 A=0
C 25860,1 A=score*closeness factor
C 25861,2 Loop back until B is zero
C 25863,1 Store the weighted score
C 25864,1 Move to the next zone
C 25865,3 Store the pointer
C 25868,1 Restore the counter
C 25869,2 Loop back for all 40 zones
C 25871,2 A=0
C 25873,3 Target zone 0 by default
C 25876,3 Best score so far 0 (#R25398 is used as a work byte)
C 25879,2 B=40
C 25881,3 Point at the weighted scores
C 25884,1 C=weighted score
C 25885,3 A=best score so far
C 25888,1 Is this score better?
C 25889,2 Jump if not
C 25891,1 A=this score
C 25892,3 Make it the best score so far
C 25895,3 A=zone number
C 25898,3 Make it the target zone
C 25901,1 Move to the next zone
C 25902,2 Loop back for all 40 zones
C 25904,3 A=best score
C 25907,1 Is it 0?
C 25908,1 Return if so (no Raiders worth chasing)
C 25909,4 DE=unit's position
C 25913,3 A=unit's zone
C 25916,3 Store it
C 25919,3 HL=target zone
C 25922,1 Is the unit already in the target zone?
C 25923,2 Jump if so
C 25925,3 Find the waypoint that leads to the target zone
C 25928,3 Take one step towards the waypoint
C 25931,1 Return if the unit could not move
C 25932,2 Is the unit out of action points or dead?
C 25934,1 Return if so
C 25935,3 Look for visible enemies again
C 25938,4 IX=address of the unit's record
C 25942,3 A=map code under the unit
C 25945,2 Is the unit standing on another unit?
C 25947,2 Jump if so
C 25949,3 A=first entry of the visible enemy list
C 25952,2 Is it empty?
C 25954,3 Jump if not (an enemy is in sight)
C 25957,3 HL=unit's position
C 25960,4 DE=waypoint
C 25964,9 Has the unit reached the waypoint?
C 25973,2 Jump back to take another step if not
C 25975,2 Jump back to find the next waypoint
C 25977,3 Find the nearest Raider in the target zone
C 25980,3 HL=Raider's position
C 25983,3 Make it the waypoint
C 25986,3 Take one step towards it
C 25989,1 Return if the unit could not move
C 25990,2 Is the unit out of action points or dead?
C 25992,1 Return if so
C 25993,3 Look for visible enemies
C 25996,4 IX=address of the unit's record
C 26000,3 A=map code under the unit
C 26003,2 Is the unit standing on another unit?
C 26005,2 Jump back if so
C 26007,3 A=first entry of the visible enemy list
C 26010,2 Is it empty?
C 26012,2 Jump if not
C 26014,2 Jump back to take another step
N 26016 An enemy is in sight.
C 26016,4 IX=address of the unit's record
C 26020,3 A=unit's object in use
C 26023,3 Point IX at its object record
C 26026,4 Store the address of the weapon's record
C 26030,4 IY=address of the unit's record
C 26034,3 A=unit's maximum action points
C 26037,3 B=weapon's snap shot rate
C 26040,3 C=snap shot cost (8*maximum action points/snap shot rate)
C 26043,4 A=snap shot cost plus a margin of 3 action points
C 26047,3 Store the cost plus margin
C 26050,4 IX=address of the unit's record
C 26054,3 A=unit's action points
C 26057,3 HL=cost plus margin
C 26060,1 Has the unit enough action points to fire?
C 26061,2 Jump if not
C 26063,3 Save the cursor position
C 26066,3 Set saved cursor position to cursor position
C 26069,3 Save the window origin
C 26072,3 Set saved window origin to window origin
C 26075,3 Save the target cell
C 26078,3 Set saved target cell to target cell
C 26081,3 Enter fire mode
C 26084,3 A=random number below the number of visible enemies
C 26087,2 A=2*A
C 26089,3 DE=offset of the enemy in the list
C 26092,3 Point at the visible enemy list
C 26095,1 Point at the chosen enemy
C 26096,1 A=enemy's row
C 26097,3 Put it in the window origin
C 26100,1 Move to the column
C 26101,1 A=enemy's column
C 26102,3 Put it in the window origin
C 26105,3 Cursor position (row 8, column 8): the target, as pixel coordinates in the window
C 26108,3 Set the cursor position
C 26111,3 Show the fire panel
C 26114,2 Signal that the computer is firing
C 26116,3 Set 'computer is firing' flag
C 26119,3 Fire a snap shot
C 26122,2 Clear the 'computer is firing' flag
C 26124,3 Set 'computer is firing' flag
C 26127,3 Restore the cursor position
C 26130,3 Set cursor position to saved cursor position
C 26133,3 Restore the window origin
C 26136,3 Set window origin to saved window origin
C 26139,3 Restore the target cell
C 26142,3 Set target cell to saved target cell
C 26145,2 A=0
C 26147,3 Leave fire mode
C 26150,10 Restore the normal cursor limits
C 26160,3 Use the normal tile graphic table
C 26163,3 Set the tile graphic table
C 26166,3 Draw the map window
C 26169,3 Show the unit's panel
C 26172,3 Start the unit's turn again (it may fire again)
C 26175,3 Look for a better cell nearby
C 26178,3 A=1 if the unit is already in the best cell
C 26181,1 Is the unit already in the best cell?
C 26182,2 Jump if not
C 26184,4 IX=address of the unit's record
C 26188,3 A=unit's action points
C 26191,2 Add 3
C 26193,3 HL=cost plus margin
C 26196,1 Can the unit afford a shot without the margin?
C 26197,1 Return if not (its turn is over)
C 26198,3 Look for visible enemies again
C 26201,3 Jump back to fire
C 26204,2 A=1
C 26206,3 Signal 'aim for the best neighbour'
C 26209,3 HL=best cell
C 26212,3 Make it the waypoint
C 26215,3 Take one step towards it
C 26218,3 Clear the flag
C 26221,2 Set AI 'aim for the best neighbour' flag to 0
C 26223,1 Return if the unit could not move
C 26224,2 Is the unit out of action points or dead?
C 26226,1 Return if so
C 26227,3 Look for visible enemies
C 26230,3 A=first entry of the list
C 26233,2 Is it empty?
C 26235,2 Jump back if not
C 26237,4 IX=address of the unit's record
C 26241,3 A=map code under the unit
C 26244,2 Is the unit standing on another unit?
C 26246,3 If so, put it back where it started this move
C 26249,1 Return
b 26250 AI step variables
D 26250 Used by the routines at #R25811 and #R26258.
B 26250,1,1 'Aim for the best neighbour' flag
B 26251,1,1 Snap shot cost plus a margin of 3
W 26252,2,2 Saved cursor position
W 26254,2,2 Saved window origin
W 26256,2,2 Saved target cell
c 26258 Take one step towards the waypoint
D 26258 Used by the routine at #R25811. The eight neighbouring cells are tried in order of their distance from the waypoint (#R25450). A cell is skipped if moving there is not possible (#R30876) or if the unit has already been there this turn (the path history at #R25755). When the 'aim for the best neighbour' flag is set (the unit is taking cover), the path history is ignored but cells holding another unit are skipped. The routine stops at once if the unit cannot afford the move to the nearest cell.
D 26258 When a move is made, the unit's record and the map are updated, opportunity fire is checked (#R41374), and the new cell is added to the path history.
R 26258 O:A 1 if the unit could not afford the move or was blocked; 2 if it moved and is still alive
C 26258,3 HL=unit's position
C 26261,3 Store it
C 26264,3 List the neighbours by distance from the waypoint
C 26267,2 B=8 (neighbours)
C 26269,3 Point at the neighbour list
C 26272,3 Set the pointer
C 26275,1 Save the counter
C 26276,3 HL=pointer
C 26279,1 A=neighbour's row
C 26280,3 Make it the target cell's row
C 26283,1 Move to the column
C 26284,1 A=neighbour's column
C 26285,3 Make it the target cell's column
C 26288,1 Skip the distance
C 26289,1 Move to the next neighbour
C 26290,3 Store the pointer
C 26293,3 HL=target cell
C 26296,3 Save it
C 26299,2 A=0
C 26301,3 Assume a diagonal move
C 26304,3 A=unit's row
C 26307,3 HL=target row
C 26310,1 Is the row the same?
C 26311,2 Jump if so (a straight move)
C 26313,3 A=unit's column
C 26316,1 Point at the target column
C 26317,1 Is the column the same?
C 26318,2 Jump if so (a straight move)
C 26320,2 A=1
C 26322,3 Flag a diagonal move
C 26325,3 Check whether the unit can move there
C 26328,3 HL=target cell
C 26331,3 Restore it
C 26334,3 A='aim for the best neighbour' flag
C 26337,1 Is it set?
C 26338,2 Jump if not
C 26340,3 HL=map address of the target cell
C 26343,1 A=map code there
C 26344,2 Is it a unit?
C 26346,2 Jump if so (try the next neighbour)
C 26348,3 A=movement status
C 26351,2 Is it 2 (not enough action points)?
C 26353,2 Jump if so
C 26355,3 A='aim for the best neighbour' flag
C 26358,1 Is it set?
C 26359,2 Jump if so
C 26361,2 B=24 (path history entries)
C 26363,3 Point at the path history
C 26366,3 Set the pointer
C 26369,1 A=row of the visited cell
C 26370,2 Is it the end of the history?
C 26372,2 Jump if so
C 26374,1 D=row of the visited cell
C 26375,3 A=target row
C 26378,1 Do they match?
C 26379,2 Jump if not
C 26381,1 Move to the column
C 26382,1 D=column of the visited cell
C 26383,3 A=target column
C 26386,1 Do they match?
C 26387,2 Jump if not
C 26389,2 The unit has been here before: try the next neighbour
C 26391,3 HL=pointer
C 26394,2 Move to the next visited cell
C 26396,3 Store the pointer
C 26399,2 Loop back for every visited cell
C 26401,3 A=movement status
C 26404,2 Is it 5 (the move is possible)?
C 26406,2 Jump if so
C 26408,1 Restore the counter
C 26409,1 Decrease it
C 26410,3 Jump back to try the next neighbour
C 26413,2 Jump forward (no neighbour would do)
C 26415,1 Restore the counter
C 26416,3 A=map code under the unit
C 26419,2 Is the unit standing on another unit?
C 26421,3 If so, put it back where it started this move
C 26424,2 A=1
C 26426,1 Reset the zero flag
C 26427,1 Return
N 26428 The unit moves.
C 26428,1 Restore the counter
C 26429,3 HL=target cell
C 26432,3 Restore it
C 26435,4 IX=address of the unit's record
C 26439,3 A=unit's action points
C 26442,3 HL=movement cost
C 26445,1 Take it away
C 26446,3 Store the action points left
C 26449,3 HL=movement cost
C 26452,1 A=action points before the move (the action points left plus the cost)
C 26453,3 Store as the action points the unit has spent this turn
C 26456,3 HL=map address of the unit's old cell
C 26459,3 A=map code under the unit
C 26462,1 Put it back in the old cell
C 26463,3 HL=map address of the new cell
C 26466,3 Store it
C 26469,1 A=map code in the new cell
C 26470,3 Remember it as the map code under the unit
C 26473,3 A=unit code
C 26476,1 Put the unit in the new cell
C 26477,3 Centre the map window on the unit
C 26480,3 Show the unit's action points and protection
C 26483,4 IX=address of the unit's record
C 26487,3 A=map code under the unit
C 26490,2 Is the unit standing on another unit?
C 26492,3 If not, remember the unit's position and action points
C 26495,3 Let the Raiders take opportunity fire at the unit
C 26498,4 IX=address of the unit's record
C 26502,3 A=unit's constitution
C 26505,1 Is the unit dead?
C 26506,1 Return if so
C 26507,3 HL=path history pointer
C 26510,8 Add the new cell to the path history
C 26518,1 Store column of the target cell at HL
C 26519,1 Move to the next entry
C 26520,3 Store the path history pointer
C 26523,2 A=2: the unit moved and is alive
C 26525,1 Reset the zero flag
C 26526,1 Return
b 26527 AI zone scoring data
D 26527 Used by the routines at #R25811 and #R26813.
W 26527,2,2 Saved target cell
W 26529,2,2 Address of the AI group's zone weights
N 26531 Zone weights for each AI group (byte 17 of an Operative's record holds 200 plus its group number). Each group has one byte for each of the 40 zones: how much a Raider in that zone attracts the group's units. There is no table for group 0 (it would overlap the code before this block).
B 26531,40,8 Group 1 (the Sentry droids 220 to 222, the Androids 230 to 233, the Master droid 250 and the Patrol droid 240)
B 26571,40,8 Group 2 (the Sentry droids 224 and 225, the Androids 235 and 236, the Master droid 251 and the Patrol droid 244)
B 26611,40,8 Group 3 (the Sentry droid 223, the Android 234 and the Patrol droid 243)
B 26651,40,8 Group 4 (the Sentry droids 226 and 227, the Androids 237 and 238, the Master droid 252 and the Patrol droids 241, 242 and 245 to 249)
B 26691,40,8 Group 5 (the Sentry droids 228 and 229, the Android 239 and the Master droids 253 and 254)
B 26731,40,8 Unused: a sixth table that no unit uses
B 26771,40,8 Zone scores worked out by #R26813
W 26811,2,2 Saved target cell
c 26813 Score the zones by the Raiders in them
D 26813 Used by the routine at #R25811. Every Raider on the map adds to the score of the zone it stands in. The amount added is the zone's weight for the AI unit's group (the table at #R26531) times a quarter of the Raider's value (byte 2 of its record). A Raider in no zone adds nothing.
C 26813,3 HL=target cell
C 26816,3 Save it
C 26819,3 HL=26491 (the table for group 0, if there were one)
C 26822,3 DE=40
C 26825,4 IX=address of the unit's record
C 26829,3 A=unit's AI group (200+group)
C 26832,2 A=group number
C 26834,1 B=group number
C 26835,1 Point HL at the group's zone weights
C 26836,2 Loop back until B is zero
C 26838,3 Store the address
C 26841,13 Clear the 40 zone scores
C 26854,3 Start at the top left of the map
C 26857,3 Set the scan pointer
C 26860,3 HL=scan pointer
C 26863,1 A=map code
C 26864,2 Is it a unit?
C 26866,2 Jump if not
C 26868,3 Point IX at the unit's record
C 26871,3 A=unit's side
C 26874,1 Is it a Raider?
C 26875,2 Jump if not
C 26877,3 HL=scan pointer
C 26880,3 Get the Raider's row and column
C 26883,4 DE=Raider's position
C 26887,3 A=Raider's zone
C 26890,2 Is the Raider in no zone?
C 26892,2 Jump if so
C 26894,3 Point at the zone scores
C 26897,4 Point at this zone's score
C 26901,3 Store the pointer
C 26904,3 HL=group's zone weights
C 26907,1 Point at this zone's weight
C 26908,1 A=weight
C 26909,1 Is it 0?
C 26910,2 Jump if so
C 26912,1 B=weight
C 26913,3 C=Raider's value
C 26916,4 C=Raider's value/4
C 26920,2 A=0
C 26922,1 A=weight*value/4
C 26923,2 Loop back until B is zero
C 26925,3 HL=pointer to the zone's score
C 26928,1 Add the zone's score
C 26929,1 Store the new score
C 26930,3 HL=scan pointer
C 26933,1 Move to the next cell
C 26934,3 Store the scan pointer
C 26937,8 Has the scan reached the end of the map (54000)?
C 26945,6 Jump back if not
C 26951,4 IX=address of the unit's record
C 26955,3 HL=saved target cell
C 26958,3 Restore it
C 26961,1 Return
b 26962 Zone closeness variables
D 26962 Used by the routines at #R25811 and #R26966.
B 26962,1,1 AI unit's zone
B 26963,1,1 Zone being scored
B 26964,1,1 The larger of the two zone numbers
B 26965,1,1 The smaller of the two zone numbers
c 26966 Get the closeness factor of two zones
D 26966 Used by the routine at #R25811. Looks up how close the zone being scored (#R26963) is to the AI unit's zone (#R26962) in the table at #R28874. The factor is 6 for the unit's own zone and from 1 (far away) to 4 (near) for the others.
D 26966 The table is a triangle with one row for each zone from 1 to 39, ended by 255; the row for zone n holds the factors for zones 0 to n-1. The routine counts 255 bytes from the start of the table until it has passed as many as the larger zone number. When both zones are 0 that count can never be reached until the 8-bit counter wraps round, so the routine reads on through memory; see #LINK(Bugs#zone0)(the bugs page).
R 26966 O:A Closeness factor
C 26966,3 A=AI unit's zone
C 26969,3 HL=zone being scored
C 26972,1 Is the unit's zone the smaller?
C 26973,2 Jump if so
C 26975,3 Store the unit's zone as the larger
C 26978,4 Store the scored zone as the smaller
C 26982,2 Jump forward
C 26984,3 Store the unit's zone as the smaller
C 26987,4 Store the scored zone as the larger
C 26991,2 B=0 (rows passed)
C 26993,3 Point at the closeness table
C 26996,1 Move to the next byte
C 26997,1 A=byte
C 26998,2 Is it the end of a row?
C 27000,2 Jump back if not
C 27002,1 Count the row
C 27003,3 A=larger zone number
C 27006,1 Has the routine reached its row?
C 27007,2 Jump back if not
C 27009,7 DE=smaller zone number+1
C 27016,1 Point at the entry for the smaller zone
C 27017,1 A=closeness factor
C 27018,2 Is it the end of the row (the two zones are the same)?
C 27020,1 Return if not
C 27021,2 A=6 (the unit's own zone)
C 27023,1 Return
b 27024 Visible enemy variables
D 27024 Used by the routines at #R25811, #R27111 and #R27311.
W 27024,2,2 Unused
W 27026,2,2 Map scan pointer
W 27028,2,2 Visible enemy list pointer
B 27030,75,2*37,1 Visible enemy list: (row, column) of each enemy the unit can see, ending with 255 (#R27311 uses three bytes an entry)
B 27105,5,5 Unused
B 27110,1,1 Code of the enemy being checked
c 27111 Find the enemies the unit can see
D 27111 Used by the routines at #R25811 and #R27475. For every Raider on the map, the routine traces a line from the AI unit to the Raider, one cell at a time (#R32169 and #R32434). The Raider is seen if the line reaches it without passing through another unit or a cell whose terrain blocks the view (a terrain whose line-of-sight flag, byte 6 of its record, is 0). Objects do not block the view.
D 27111 The positions of the Raiders that can be seen go into the list at #R27030, and their number goes into #R31303 (ready for picking one at random).
C 27111,3 Start at the top left of the map
C 27114,3 Set the scan pointer
C 27117,3 Point at the visible enemy list
C 27120,3 Set the list pointer
C 27123,10 Clear the list (fill it with 255)
C 27133,3 HL=AI unit's position
C 27136,3 Save it
C 27139,2 A=0
C 27141,3 No enemies seen yet
C 27144,3 HL=scan pointer
C 27147,1 A=map code
C 27148,3 Store it
C 27151,2 Is it a unit?
C 27153,2 Jump if not
C 27155,3 Point IX at the unit's record
C 27158,3 A=unit's side
C 27161,1 Is it a Raider?
C 27162,2 Jump if not
C 27164,3 HL=scan pointer
C 27167,3 Get the Raider's row and column
C 27170,15 Clear the line variables
C 27185,3 A=AI unit's row
C 27188,3 Line starts at the AI unit's row
C 27191,3 Also the current row
C 27194,3 A=AI unit's column
C 27197,3 Line starts at the AI unit's column
C 27200,3 Also the current column
C 27203,3 A=Raider's row
C 27206,3 Line ends at the Raider's row
C 27209,3 A=Raider's column
C 27212,3 Line ends at the Raider's column
C 27215,3 Set up the line
C 27218,3 Take one step along the line
C 27221,3 A=row of the current point
C 27224,1 E=row
C 27225,3 A=column of the current point
C 27228,1 D=column
C 27229,3 HL=map address of the point
C 27232,1 B=map code there
C 27233,3 A=code of the Raider
C 27236,1 Has the line reached the Raider?
C 27237,2 Jump if so
C 27239,1 A=map code
C 27240,2 Is it a unit (in the way)?
C 27242,2 Jump if so
C 27244,2 Is it an object?
C 27246,2 Jump back to take another step if so (objects do not block the view)
C 27248,3 Point IY at the terrain's record
C 27251,3 A=terrain's line-of-sight flag
C 27254,1 Can the unit see through it?
C 27255,2 Jump back to take another step if so
C 27257,2 Jump forward (the view is blocked)
C 27259,3 A=row of the Raider
C 27262,3 HL=list pointer
C 27265,1 Store the row
C 27266,1 Move to the next byte
C 27267,3 A=column of the Raider
C 27270,1 Store the column
C 27271,1 Move to the next entry
C 27272,3 Store the list pointer
C 27275,4 Count the enemy
C 27279,3 HL=scan pointer
C 27282,1 Move to the next cell
C 27283,3 Store the scan pointer
C 27286,8 Has the scan reached the end of the map (54000)?
C 27294,8 Jump back if not
C 27302,3 HL=saved position
C 27305,3 Restore the AI unit's position
C 27308,1 Return
b 27309 List pointer for the nearest Raider search
D 27309 Used by the routine at #R27311.
B 27309,2,2
c 27311 Find the nearest Raider in the AI unit's zone
D 27311 Used by the routine at #R25811. Lists every Raider in the same zone as the AI unit, with its distance (#R25356), sorts the list (#R25539) and leaves the nearest Raider first in the list at #R27030.
C 27311,3 Point at the list
C 27314,3 Set the list pointer
C 27317,10 Clear the list
C 27327,4 DE=AI unit's position
C 27331,3 A=AI unit's zone
C 27334,3 Store it
C 27337,3 HL=AI unit's position
C 27340,3 Save it
C 27343,3 Start at the top left of the map
C 27346,3 Set the scan pointer
C 27349,3 HL=scan pointer
C 27352,1 A=map code
C 27353,2 Is it a unit?
C 27355,2 Jump if not
C 27357,3 Point IX at the unit's record
C 27360,3 A=unit's side
C 27363,1 Is it a Raider?
C 27364,2 Jump if not
C 27366,3 HL=scan pointer
C 27369,3 Get the Raider's row and column
C 27372,4 DE=Raider's position
C 27376,3 A=Raider's zone
C 27379,3 HL=AI unit's zone
C 27382,1 Is the Raider in the same zone?
C 27383,2 Jump if not
C 27385,3 HL=list pointer
C 27388,5 Store the Raider's row
C 27393,4 Store the Raider's column
C 27397,1 Move to the distance byte
C 27398,3 Store the list pointer
C 27401,3 HL=Raider's position
C 27404,3 Make it the first point
C 27407,3 HL=AI unit's position
C 27410,3 Make it the second point
C 27413,3 A=distance between them
C 27416,3 HL=list pointer
C 27419,1 Store the distance
C 27420,1 Move to the next entry
C 27421,3 Store the list pointer
C 27424,3 HL=scan pointer
C 27427,1 Move to the next cell
C 27428,3 Store the scan pointer
C 27431,8 Has the scan reached the end of the map (54000)?
C 27439,8 Jump back if not
C 27447,6 Sort the list
C 27453,5 24 entries
C 27458,3 Sort it by distance
C 27461,3 HL=saved position
C 27464,3 Restore the AI unit's position
C 27467,1 Return
b 27468 Best cell variables
D 27468 Used by the routine at #R27475.
W 27468,2,2 Neighbour list pointer
W 27470,2,2 Direction table pointer
W 27472,2,2 Position of the AI unit
B 27474,1,1 'Already in the best cell' flag
c 27475 Find the nearby cell from which the fewest enemies can be seen
D 27475 Used by the routine at #R25811 when the unit can see an enemy but cannot afford a shot. For the unit's own cell and its eight neighbours, the routine counts the enemies that could be seen from there (#R27111), and sorts the cells by that count (#R25539). Cells the unit cannot see through (and so could not stand in) count as 255.
D 27475 The sort puts the smallest count first, so the cell at the front of the list at #R25420 is the one from which the fewest enemies can be seen: the best cover. If that is the unit's own cell, the 'already in the best cell' flag is set.
C 27475,2 A=0
C 27477,3 Clear the 'already in the best cell' flag
C 27480,3 Point at the neighbour list
C 27483,3 Set the list pointer
C 27486,3 Point at the direction table (starting with 'no move')
C 27489,3 Set the direction pointer
C 27492,4 DE=AI unit's position
C 27496,4 Save it
C 27500,3 HL=map address of the AI unit
C 27503,1 A=unit code
C 27504,2 Take the unit off the map while counting
C 27506,1 Save the unit code
C 27507,1 Save the map address
C 27508,2 B=9 (the unit's cell and its eight neighbours)
C 27510,1 Save the counter
C 27511,3 HL=direction pointer
C 27514,1 E=row step
C 27515,1 Move to the column step
C 27516,1 D=column step
C 27517,1 Move to the next direction
C 27518,3 Store the direction pointer
C 27521,3 HL=list pointer
C 27524,3 A=AI unit's row
C 27527,1 Add the row step
C 27528,1 Store it in the list
C 27529,3 Make it the AI unit's row for the count
C 27532,3 A=AI unit's column
C 27535,1 Add the column step
C 27536,1 Move to the next byte
C 27537,1 Store it in the list
C 27538,3 Make it the AI unit's column for the count
C 27541,1 Move to the next byte
C 27542,3 Store the list pointer
C 27545,4 DE=cell
C 27549,3 HL=its map address
C 27552,1 A=map code
C 27553,3 Point IY at its terrain record
C 27556,3 A=terrain's line-of-sight flag
C 27559,1 Can the unit see through it?
C 27560,2 Jump if so
C 27562,2 B=255 (not a cell to stand in)
C 27564,2 Jump forward
C 27566,3 Count the enemies that can be seen from the cell
C 27569,2 B=255 (count-1)
C 27571,3 Point just before the visible enemy list
C 27574,2 Move to the next entry
C 27576,1 Count it
C 27577,1 A=row byte
C 27578,2 Is it the end of the list?
C 27580,2 Jump back if not
C 27582,3 HL=list pointer
C 27585,1 Store the count
C 27586,1 Move to the next entry
C 27587,3 Store the list pointer
C 27590,3 HL=AI unit's real position
C 27593,3 Restore it
C 27596,1 Restore the counter
C 27597,2 Loop back for all nine cells
C 27599,1 Restore the map address
C 27600,1 Restore the unit code
C 27601,1 Put the unit back on the map
C 27602,6 Sort the list
C 27608,5 There are 9 entries
C 27613,3 Sort them by count
C 27616,3 A=AI unit's row
C 27619,3 HL=row of the first cell in the list
C 27622,1 Are they the same?
C 27623,1 Return if not
C 27624,3 A=AI unit's column
C 27627,3 HL=column of the first cell
C 27630,1 Are they the same?
C 27631,1 Return if not
C 27632,2 A=1
C 27634,3 Set the 'already in the best cell' flag
C 27637,1 Return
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
S 29690,310,310
b 30000 Map scan pointer for the end-of-game check
D 30000 Used by the routine at #R30002.
B 30000,2,2
c 30002 Check whether the game is over
D 30002 Used by the routine at #R24956 after each side's turn. The checks are made in this order:
D 30002 #LIST { If the turn number is 80, the Raiders lose. } { If no Raider is on the map, the Raiders lose. } { If the ISAAC computer at row 13, column 38 (map address #R51078) has been destroyed, the Raiders win. } LIST#
D 30002 Because the turn limit is checked first, destroying the computer during the Raiders' 80th turn still loses the game; see #LINK(Bugs#turn80)(the bugs page). Either way the game ends by clearing the screen, drawing a picture (#R30211 or #R30376) and playing a tune, waiting for a key, and then resetting the Spectrum with a jump to address 0.
C 30002,3 A=turn number
C 30005,2 Is it turn 80?
C 30007,2 Jump if so (the Raiders lose)
C 30009,6 Start at the top left of the map
C 30015,3 HL=scan pointer
C 30018,1 A=map code
C 30019,2 Is it a unit?
C 30021,2 Jump if not
C 30023,3 Point IX at the unit's record
C 30026,3 A=unit's side
C 30029,1 Is it a Raider?
C 30030,2 Jump if so (at least one Raider is left)
C 30032,3 HL=scan pointer
C 30035,1 Move to the next cell
C 30036,3 Store the scan pointer
C 30039,6 Has the scan reached the end of the map (54000)?
C 30045,2 Jump back if not
N 30047 The Raiders have lost.
C 30047,3 Clear the screen
C 30050,6 The 'RAIDERS LOSE' picture
C 30056,3 Draw it
C 30059,3 Play the end-of-game tune
C 30062,3 Wait until no key is pressed
C 30065,3 Wait for a key press
C 30068,3 Reset the Spectrum
C 30071,3 HL=map address of the ISAAC computer
C 30074,1 A=map code there
C 30075,2 Is it still the ISAAC computer (114)?
C 30077,1 Return if so (the game goes on)
N 30078 The Raiders have won.
C 30078,3 Clear the screen
C 30081,6 The 'RAIDERS WIN' picture
C 30087,3 Draw it
C 30090,3 Play the end-of-game tune
C 30093,3 Wait until no key is pressed
C 30096,3 Wait for a key press
C 30099,3 Reset the Spectrum
c 30102 Clear the screen
D 30102 Used by the routines at #R24700 and #R30002. Fills the display file and the attribute file with 0 (black ink on black paper).
C 30102,9 HL=16384 (start of the display file), DE=16385, BC=6911
C 30111,2 Clear the first byte
C 30113,2 Copy it to the rest of the display file and attributes
C 30115,1 Return
c 30116 Play the end-of-game tune
D 30116 Used by the routine at #R30002. Plays a fixed series of the game's sound effects.
C 30116,3 The 'key accepted' sound
C 30119,3 Play a sound effect
C 30122,3 The 'no ammunition' sound
C 30125,3 Play a sound effect
C 30128,3 Sound effect at #R42687
C 30131,3 Play a sound effect
C 30134,3 The 'weapon loaded' sound
C 30137,3 Play a sound effect
C 30140,3 The 'new turn' sound
C 30143,3 Play a sound effect
C 30146,2 B=12 (repeats)
C 30148,1 Save the counter
C 30149,3 The 'shot hits' sound
C 30152,3 Play a sound effect
C 30155,1 Restore the counter
C 30156,2 Loop back 12 times
C 30158,3 The 'unit dies' sound
C 30161,3 Play a sound effect
C 30164,1 Return
w 30165 End-of-game picture pointer
D 30165 Used by the routine at #R30167.
W 30165,2,2
c 30167 Draw an end-of-game picture
D 30167 Used by the routine at #R30002. The picture is 165 map codes (11 rows of 15), drawn with the map's own tile graphics. The routine writes 15 tiles on each row, but the map window and its border are only 11 tiles wide, so the right-hand part spills into the side panel.
D 30167 On entry, #R30165 holds the address of the picture.
C 30167,6 Start at the top left of the map window
C 30173,2 B=165 (tiles)
C 30175,1 Save the counter
C 30176,3 HL=picture pointer
C 30179,1 A=next map code
C 30180,1 Move the pointer on
C 30181,3 Store it
C 30184,3 Draw the tile
C 30187,3 A=tile column
C 30190,1 Move one column right
C 30191,3 Store it
C 30194,2 Has the row of 15 tiles been drawn?
C 30196,2 Jump if not
C 30198,2 A=0
C 30200,3 Back to the first column
C 30203,3 HL=tile row
C 30206,1 Move down a row
C 30207,1 Restore the counter
C 30208,2 Loop back for all 165 tiles
C 30210,1 Return
b 30211 'RAIDERS WIN' picture
D 30211 Used by the routine at #R30002. 165 map codes (11 rows of 15 tiles).
D 30211 #HTML(<img class="pic" src="../images/pic_win.png" alt="The RAIDERS WIN picture">)
B 30211,165,15
b 30376 'RAIDERS LOSE' picture
D 30376 Used by the routine at #R30002. 165 map codes (11 rows of 15 tiles).
D 30376 #HTML(<img class="pic" src="../images/pic_lose.png" alt="The RAIDERS LOSE picture">)
B 30376,165,15
c 30541 Check whether the Raiders' reinforcements are due
D 30541 Used by the routine at #R24900 once a game turn. While any of the three defence lasers (map code 42) on row 45 of the map, at columns 27, 46 and 61 (map addresses #R53627, #R53646 and #R53661), is still standing, nothing happens.
D 30541 Once all three are destroyed, every Raider whose arrival turn is 100 or more gets a real arrival turn: the current turn plus (arrival turn - 100). Three Raiders are set up this way: Topper Henley and Obiwan Kenobi (arrival turn 102, so they arrive two turns later) and Zeera Camay (104, four turns later). They then land on the map at the start of that turn (#R40547). The arrival turn 255 of a Raider left out by the difficulty level is changed in the same way; see #LINK(Bugs#comeback)(the bugs page).
C 30541,3 A=map code at row 45, column 27
C 30544,2 Is the defence laser still there?
C 30546,1 Return if so
C 30547,3 A=map code at row 45, column 46
C 30550,2 Is the defence laser still there?
C 30552,1 Return if so
C 30553,3 A=map code at row 45, column 61
C 30556,2 Is the defence laser still there?
C 30558,1 Return if so
C 30559,2 B=55 (units)
C 30561,5 Start with unit 200
C 30566,1 Save the counter
C 30567,3 A=unit code
C 30570,3 Point IX at the unit's record
C 30573,3 A=unit's side
C 30576,1 Is it a Raider?
C 30577,2 Jump if not
C 30579,3 A=unit's arrival turn
C 30582,2 Is it 100 or more (a reinforcement)?
C 30584,2 Jump if not
C 30586,3 A=arrival turn
C 30589,2 Take away 100
C 30591,4 Add the current turn
C 30595,3 Set the unit's arrival turn
C 30598,3 Move to the next unit
C 30601,1 Increment code of the current unit
C 30602,1 Restore the counter
C 30603,2 Loop back for all 55 units
C 30605,1 Return
b 30606 Scores
D 30606 The routine at #R40294 adds to these scores whenever a unit is killed or a piece of terrain destroyed, but nothing ever reads them; see #LINK(Trivia#scores)(the trivia page).
W 30606,2,2 Raiders' score
W 30608,2,2 Operatives' score
B 30610,8,8 Unused
W 30618,2,2 Address of the tile graphic table in use (#R54000 normally, #R54768 in fire mode)
c 30620 Draw a map tile
D 30620 Used by many routines. Draws the 16x16 tile for a map code at a position in the map window. Each entry in the tile graphic table (normally #R54000) is three bytes: the address of the tile's four characters (32 bytes) and the attribute byte.
R 30620 A Map code
R 30620 I:#R33466 Tile position (row, column) in the map window
C 30620,3 DE=map code
C 30623,3 HL=address of the tile graphic table
C 30626,1 HL=table+code (the entries are 3 bytes each)
C 30627,1 HL=table+2*code
C 30628,1 HL=table+3*code
C 30629,1 E=low byte of the graphic address
C 30630,1 Move to the high byte
C 30631,1 D=high byte
C 30632,1 Move to the attribute
C 30633,1 A=attribute
C 30634,1 HL=graphic address
C 30635,3 Point CHARS at the tile's characters
C 30638,3 Set the print attribute
C 30641,3 Draw the tile
C 30644,1 Return
b 30645 Turn number
D 30645 Incremented at the start of each game turn by #R24956. The game ends when it reaches 80 (#R30002).
B 30645,1,1
c 30646 Play the Raiders' turn
D 30646 Used by the routine at #R24956. The player moves the cursor around the map (#R34024) and presses a key:
D 30646 #TABLE(default) { =h Key | =h Action } { 0 | End the turn } { J | Centre the map window on the cursor (#R36121) } { N | Select the next unit with action points left (#R35943) } { I | Show information about the unit under the cursor (#R42066) } { S | Select the unit under the cursor and control it (#R30694) } TABLE#
D 30646 Cursor movement (Q, W, E, A, D, Z, X and C) is handled inside #R34024.
C 30646,3 Wait for a key, moving the cursor if a direction key is pressed
C 30649,3 A=key code
C 30652,2 Is it '0' (end the turn)?
C 30654,2 Jump if so
C 30656,2 Is it 'J' (centre)?
C 30658,3 Centre the map window on the cursor if so
C 30661,3 A=key code
C 30664,2 Is it 'N' (next unit)?
C 30666,3 Select the next unit if so
C 30669,3 A=key code
C 30672,2 Is it 'I' (information)?
C 30674,3 Show information about the unit under the cursor if so
C 30677,3 A=key code
C 30680,2 Is it 'S' (select)?
C 30682,3 Select the unit under the cursor if so
C 30685,2 Jump back for the next key
C 30687,3 Make the 'key accepted' sound
C 30690,3 Call it to end the turn
C 30693,1 Return
c 30694 Select and control the unit under the cursor
D 30694 Used by the routine at #R30646 when S is pressed. Nothing happens unless the cursor is on a unit of the player's side with action points left, which has not set opportunity fire this turn (bit 7 of its flags) and has not been deactivated by a droid key (bit 4).
D 30694 The selected unit's panel is shown and the unit is controlled by #R38483 until it has no action points left, is killed, or the player presses K. While the unit is selected it flashes: it is drawn for a while and then blanked out for a while.
D 30694 If the unit holds a cup of coffee and has all its action points, the player is first asked whether it should drink it (#R42321).
C 30694,3 A=map code under the cursor
C 30697,2 Is it a unit?
C 30699,1 Return if not
C 30700,3 Is it a unit of the current side with action points left?
C 30703,1 Return if not
C 30704,3 A=unit code
C 30707,3 Make it the current unit
C 30710,3 Point IX at the unit's record
C 30713,4 Store the address of its record
C 30717,4 Has the unit set opportunity fire?
C 30721,1 Return if so
C 30722,4 Has the unit been deactivated by a droid key?
C 30726,1 Return if so
C 30727,3 Centre the map window on the cursor
C 30730,3 Make the 'unit selected' sound (#R42729)
C 30733,3 Play a sound effect
C 30736,3 Offer the unit a drink if it holds a cup of coffee
C 30739,3 Check whether the unit is burdened
C 30742,3 Check whether the unit is wounded
C 30745,3 Show the unit's panel
C 30748,3 Remember the cursor position and the unit's map address
C 30751,3 Remember the unit's position and action points
C 30754,3 Draw the map window
C 30757,2 B=80 (delay loop: show the unit for a while)
C 30759,1 Save the counter
C 30760,3 Read a key and carry out the unit's action
C 30763,3 Remember the cursor position and the unit's map address
C 30766,2 Jump if the action ended the unit's control
C 30768,4 IX=address of the unit's record
C 30772,4 Has the unit set opportunity fire?
C 30776,2 Jump if so
C 30778,3 Pause
C 30781,1 Restore the counter
C 30782,2 Loop back
C 30784,2 A=0 (black ink on black paper)
C 30786,3 Set the print attribute
C 30789,6 Point CHARS at the blank floor tile (#R55535)
C 30795,3 HL=cursor position
C 30798,3 Make it the tile position
C 30801,3 Blank out the unit
C 30804,2 B=40 (delay loop: keep it blank for a while)
C 30806,1 Save the counter
C 30807,3 Read a key and carry out the unit's action
C 30810,3 Remember the cursor position and the unit's map address
C 30813,2 Jump if the action ended the unit's control
C 30815,4 IX=address of the unit's record
C 30819,4 Has the unit set opportunity fire?
C 30823,2 Jump if so
C 30825,3 Pause
C 30828,1 Restore the counter
C 30829,2 Loop back
C 30831,2 Jump back to show the unit again
C 30833,1 Discard the counter
C 30834,4 IX=address of the unit's record
C 30838,3 A=unit's action points
C 30841,2 Is there just 1 left?
C 30843,2 Jump if not
C 30845,2 A=0
C 30847,3 Throw away the last action point (nothing costs only 1)
C 30850,3 Draw the map window, and continue into #R30853
c 30853 Show the cursor information and the turn controls
D 30853 Used by the routines at #R24956, #R35943 and #R42066. The routine at #R30694 also runs on into it when a unit's control ends. Prints the panel labels and the turn controls (message 4) on the right of the screen, and what is under the cursor.
C 30853,3 Print the cursor information panel labels
C 30856,2 Attribute: cyan ink on black
C 30858,3 Set the print attribute
C 30861,3 Print position: row 17, column 24
C 30864,3 Set the message print position
C 30867,2 Print message 4 (the turn controls: "S=SELECT 0=END TURN N=NEXT UNIT I=INFO J=CENTRE")
C 30869,3 Print it
C 30872,3 Show what is under the cursor
C 30875,1 Return
c 30876 Check whether the current unit can move to a cell
D 30876 Used by the routines at #R26258 and #R38583. Works out whether the current unit can move into the target cell (#R35804) and how many action points it would cost.
D 30876 #TABLE(default) { =h Status | =h Meaning } { 0 | The cell holds an enemy unit (the move becomes a melee attack) } { 1 | The terrain is impassable for this unit's movement class } { 2 | Not enough action points } { 3 | The cell holds an enemy, but the unit is standing on another unit, so it cannot attack } { 4 | The cell holds a friendly unit and the two together are too large to squeeze past each other } { 5 | The move is possible } TABLE#
D 30876 The cost is the terrain's movement cost for the unit's movement class (from the terrain record, #R62440), plus the obstruction of the object shown in the cell if there are objects there (#R35811), plus 1 for a diagonal move. The total is doubled if the unit is burdened (#R37888). A friendly unit in the way does not block the move if the two units' sizes add up to less than 21; the cost is then worked out for the terrain under the friendly unit.
R 30876 I:#R35804 Row and column of the target cell
R 30876 I:#R34192 1 for a diagonal move
R 30876 O:#R35808 Movement cost
R 30876 O:#R35809 Movement status
C 30876,2 A=0
C 30878,3 Start with a cost of 0
C 30881,4 DE=target cell
C 30885,3 HL=map address of the target cell
C 30888,3 Store it
C 30891,1 A=map code there
C 30892,3 Store it
C 30895,2 Is it a unit?
C 30897,2 Jump if not
C 30899,3 Point IX at the unit's record
C 30902,3 A=unit's side
C 30905,3 HL=side whose turn it is
C 30908,1 Is it a friendly unit?
C 30909,2 Jump if so
C 30911,2 A=0
C 30913,3 Status 0: attack the enemy
C 30916,4 IX=address of the current unit's record
C 30920,3 A=map code under the current unit
C 30923,2 Is the current unit standing on another unit?
C 30925,1 Return if not
C 30926,2 A=3
C 30928,3 Status 3: no attack from on top of another unit
C 30931,1 Return
C 30932,3 A=map code under the friendly unit
C 30935,3 Use that as the map code of the target cell
C 30938,3 B=friendly unit's size
C 30941,4 IX=address of the current unit's record
C 30945,3 A=current unit's size
C 30948,1 Add the friendly unit's size
C 30949,2 Is the total less than 21?
C 30951,2 Jump if so
C 30953,2 A=4
C 30955,3 Status 4: too large to squeeze past
C 30958,1 Return
C 30959,3 A=map code of the target cell
C 30962,2 Is it an object?
C 30964,2 Jump if not
C 30966,3 Point IX at the object's record
C 30969,3 A=object's obstruction
C 30972,3 Start the cost with it
C 30975,3 Collect the objects in the cell
C 30978,3 A=terrain under the objects
C 30981,3 Use that as the map code of the target cell
C 30984,3 A=map code of the target cell
C 30987,3 Point IY at its terrain record
C 30990,4 IX=address of the current unit's record
C 30994,3 A=unit's movement class
C 30997,3 DE=movement class
C 31000,2 Point IY at the movement cost for that class
C 31002,3 A=movement cost
C 31005,2 Is it 255 (impassable)?
C 31007,2 Jump if not
C 31009,2 A=1
C 31011,3 Status 1: impassable
C 31014,1 Return
C 31015,3 HL=cost so far
C 31018,1 Add the movement cost
C 31019,1 Store the cost
C 31020,3 A=diagonal move flag
C 31023,1 Is this a diagonal move?
C 31024,2 Jump if not
C 31026,1 Add 1 for a diagonal move
C 31027,3 A=burdened flag
C 31030,1 Is the unit burdened?
C 31031,2 Jump if not
C 31033,2 Double the cost
C 31035,3 A=unit's action points
C 31038,1 Has the unit enough?
C 31039,2 Jump if so
C 31041,2 A=2
C 31043,3 Status 2: not enough action points
C 31046,1 Return
C 31047,2 A=5
C 31049,3 Status 5: the move is possible
C 31052,1 Return
c 31053 Move the current unit to the target cell
D 31053 Used by the routine at #R38583 after #R30876 has found that the move is possible. Takes away the cost, moves the unit on the map and plays the footstep sound. A unit left with fewer than 2 action points loses them; if it then stands on another unit it is put back where it was before the move (#R36194).
R 31053 O:F Zero flag set if the unit's control should continue (it has action points and is alive)
C 31053,4 IX=address of the current unit's record
C 31057,3 A=unit's action points
C 31060,3 HL=movement cost
C 31063,1 Take it away
C 31064,3 Store the action points left
C 31067,3 A=action points spent this turn
C 31070,3 HL=movement cost
C 31073,1 Add the cost
C 31074,3 Store it
C 31077,3 HL=map address of the unit's old cell
C 31080,3 A=map code under the unit
C 31083,1 Put it back in the old cell
C 31084,3 HL=map address of the new cell
C 31087,1 A=map code there
C 31088,3 Remember it as the map code under the unit
C 31091,3 A=unit code
C 31094,1 Put the unit in the new cell
C 31095,3 Centre the map window on the unit
C 31098,3 Make the footstep sound (#R42483)
C 31101,3 Play a sound effect
C 31104,3 A=unit's action points
C 31107,2 Are there 2 or more left?
C 31109,2 Jump if so
C 31111,2 A=0
C 31113,3 Take away the last action point
C 31116,3 A=map code under the unit
C 31119,2 Is the unit standing on another unit?
C 31121,3 If so, put it back where it was before the move
C 31124,3 Three NOPs: something has been taken out here
C 31127,2 A=1
C 31129,1 Reset the zero flag (end the unit's control)
C 31130,1 Return
C 31131,3 Remember the cursor position and the unit's map address
C 31134,3 A=map code under the unit
C 31137,2 Is the unit standing on another unit?
C 31139,2 Jump if so
C 31141,3 Remember the unit's position and action points
C 31144,3 Three more NOPs
C 31147,3 A=unit's constitution
C 31150,1 Is the unit dead?
C 31151,2 Jump if so
C 31153,1 Set the zero flag (carry on controlling the unit)
C 31154,1 Return
c 31155 Wait until no key is pressed
D 31155 Used by many routines. While it waits, the routine keeps adding 1 to one byte of the random pool at #R31223 and moving on to the next byte (#R31259), so how long the player holds a key down stirs the pool used by the random number routine (#R31304). (Tested, log keywait.txt: it returned at once with no key held and was still waiting after 100 frames with a key held.)
C 31155,1 Save the registers
C 31156,1 Save DE
C 31157,1 Save BC
C 31158,1 Save AF
C 31159,3 HL=random pool pointer
C 31162,1 Stir the pool byte
C 31163,3 Scan the keyboard (ROM KEY-SCAN)
C 31166,1 A=key number
C 31167,2 Is it 255 (no key pressed)?
C 31169,2 Jump back if not (a key is still down)
C 31171,3 Move the random pool pointer on
C 31174,1 Restore the registers
C 31175,1 Restore BC
C 31176,1 Restore DE
C 31177,1 Restore HL
C 31178,1 Return
c 31179 Wait for a key press
D 31179 Used by the routines at #R30002 and #R42086. Stirs the random pool in the same way as #R31155.
C 31179,1 Save the registers
C 31180,1 Save DE
C 31181,1 Save BC
C 31182,1 Save AF
C 31183,3 HL=random pool pointer
C 31186,1 Stir the pool byte
C 31187,3 Scan the keyboard (ROM KEY-SCAN)
C 31190,1 A=key number
C 31191,2 Is it 255 (no key pressed)?
C 31193,2 Jump back if so
C 31195,3 Move the random pool pointer on
C 31198,1 Restore the registers
C 31199,1 Restore BC
C 31200,1 Restore DE
C 31201,1 Restore HL
C 31202,1 Return
c 31203 Unused border flash routine
D 31203 Nothing calls this routine. It would set the border to the colour in A, wait about a quarter of a second and set the border back to black. See #LINK(Trivia#leftovers)(the trivia page).
R 31203 A Border colour
C 31203,1 Save HL, DE and BC
C 31204,1 Save DE
C 31205,1 Save the loop counter
C 31206,2 Set the border colour
C 31208,2 B=255
C 31210,3 Pause
C 31213,2 Loop back 255 times
C 31215,2 A=0
C 31217,2 Set the border to black
C 31219,1 Restore BC, DE and HL
C 31220,1 Restore DE
C 31221,1 Restore HL
C 31222,1 Return
b 31223 Random pool
D 31223 32 bytes that #R31155 and #R31179 stir while waiting for keys and that #R31304 adds into each random number. At load time they are all 0.
B 31223,32,8
B 31255,2,2 Unused (the end of the pool: when a pointer reaches 31255 it goes back to #R31223)
W 31257,2,2 Random pool pointer used while waiting for keys
c 31259 Move the key-wait random pool pointer on
D 31259 Used by the routines at #R31155 and #R31179. The pointer at #R31257 goes round the 32 bytes of the pool.
C 31259,3 HL=pointer
C 31262,1 Move to the next byte
C 31263,3 Store the pointer
C 31266,1 Clear the carry flag
C 31267,3 DE=31255 (end of the pool)
C 31270,2 Has the pointer reached the end?
C 31272,1 Return if not
C 31273,3 Back to the start of the pool
C 31276,3 Store the pointer
C 31279,1 Return
w 31280 Random pool pointer used by the random number routine
D 31280 Used by the routines at #R31282 and #R31304.
W 31280,2,2
c 31282 Move the random-number pool pointer on
D 31282 Used by the routine at #R31304. The pointer at #R31280 goes round the 32 bytes of the pool.
C 31282,3 HL=pointer
C 31285,1 Move to the next byte
C 31286,3 Store the pointer
C 31289,1 Clear the carry flag
C 31290,3 DE=31255 (end of the pool)
C 31293,2 Has the pointer reached the end?
C 31295,1 Return if not
C 31296,3 Back to the start of the pool
C 31299,3 Store the pointer
C 31302,1 Return
b 31303 Random number range
D 31303 Set before each call to #R31304. The AI also uses it to count the enemies a unit can see (#R27111).
B 31303,1,1
c 31304 Generate a random number
D 31304 Used by many routines. Returns a number from 0 to N-1, where N is the value in #R31303.
D 31304 Each attempt adds up the R register, a byte of the ROM picked by R (from 1536 to 1663), the current byte of the random pool (which is then incremented) and the low byte of the FRAMES counter. If the total (modulo 256) is below N it is the result; otherwise the routine tries again, up to 255 times. If every attempt fails, the result is N/2, so for small ranges the middle value turns up more often than the others. See #LINK(Random#fallback)(the random numbers page).
R 31304 I:#R31303 Range N
R 31304 O:A Random number from 0 to N-1
C 31304,1 Save HL, DE and BC
C 31305,1 Save DE
C 31306,1 Save BC
C 31307,2 B=255 (attempts)
C 31309,1 Save the counter
C 31310,2 A=R register
C 31312,3 HL=1536+R
C 31315,1 B=ROM byte
C 31316,2 A=R register again
C 31318,1 Add the ROM byte
C 31319,3 HL=random pool pointer
C 31322,1 Add the pool byte
C 31323,1 Stir the pool byte
C 31324,3 HL=FRAMES
C 31327,1 Add its low byte
C 31328,3 HL=range
C 31331,1 Is the total below the range?
C 31332,2 Jump if so
C 31334,1 Restore the counter
C 31335,2 Loop back for another attempt
C 31337,3 A=range
C 31340,2 Halve it: give up and use the middle value
C 31342,2 Jump forward
C 31344,1 Discard the counter
C 31345,1 Save the result
C 31346,3 Move the random pool pointer on
C 31349,1 Restore the result
C 31350,1 Restore BC, DE and HL
C 31351,1 Restore DE
C 31352,1 Restore HL
C 31353,1 Return
c 31354 Look up the damage table
D 31354 Used by the routines at #R38807, #R38962 and #R39348. Gives the base damage that a weapon's damage row does against a target's damage class, from the table at #R45388 (eight bytes a row).
R 31354 A Damage row (from the weapon, or the unit's unarmed damage)
R 31354 B Target's damage class
R 31354 O:A Base damage
C 31354,6 HL=8*damage row
C 31360,4 Add the damage class
C 31364,3 DE=45388 (the damage table)
C 31367,1 Point at the table entry
C 31368,1 A=base damage
C 31369,1 Return
c 31370 Divide 8*A by B
D 31370 Used by many routines, mostly to work out action point costs: the cost of an action done at a rate of B per 8 turns' worth of action points is 8*(maximum action points)/B.
R 31370 A Dividend/8
R 31370 B Divisor
R 31370 O:C 8*A/B, rounded down
C 31370,6 HL=8*A
C 31376,3 DE=divisor
C 31379,1 Clear the carry flag
C 31380,2 C=0
C 31382,2 Take away the divisor
C 31384,1 Return if the result went below 0
C 31385,1 Count the subtraction
C 31386,2 Jump back
b 31388 Damage variables
D 31388 Used by the routines at #R31394, #R38807 and #R39348.
B 31388,1,1 Target unit's code
W 31389,2,2 Address of the target unit's record
W 31391,2,2 Map address of the target
B 31393,1,1 Damage
c 31394 Deal damage to a unit
D 31394 Used by the routines at #R38807 and #R39348 (which also fires opportunity shots for #R41493). The damage done is the sum of two random numbers from 0 to the base damage, less the target's armour (byte 13 of its record) and less the protection of the terrain it stands on (byte 7 of the terrain record). If either subtraction leaves nothing, no damage is done. The damage is never more than the target's constitution.
D 31394 The explosion is drawn (#R31806) and the damage is taken off the target's constitution. If the target survives, it also loses morale: 16 times (8*damage/maximum constitution), rounded down, but never more morale than it has.
D 31394 If the constitution reaches 0 the target dies (#R31518): its body or wreck and everything it carried are left in its cell (droids keep their carried objects, which vanish with them), its value (byte 2 of its record) is added to the score of the killer's side, the killer gains morale equal to the dead unit's value, every unit on the dead unit's side loses a quarter of the value in morale, and every unit on the other side (the killer too) gains the same. All 55 units are changed, even those that are dead or have not arrived. Nothing in the game uses morale except to show it: see #LINK(Units#morale)(the units page).
R 31394 A Base damage (from the damage table)
R 31394 I:#R31388 Code of the target unit
R 31394 I:#R35804 Row and column of the target
C 31394,1 Is the base damage 0?
C 31395,1 Return if so
C 31396,1 A=base damage+1
C 31397,3 Set the random number range (0 to the base damage)
C 31400,3 First random number
C 31403,1 B=first number
C 31404,3 Second random number
C 31407,1 Add them
C 31408,3 Store the damage
C 31411,3 A=target unit's code
C 31414,3 Point IX at the target's record
C 31417,4 Store the address of its record
C 31421,3 A=damage
C 31424,3 Take away the target's armour
C 31427,1 Return if the armour stops it all
C 31428,1 Return if nothing is left
C 31429,3 Store the damage
C 31432,3 Find the terrain under the target
C 31435,3 A=map code of that terrain
C 31438,3 Point IY at its terrain record
C 31441,3 A=damage
C 31444,3 Take away the terrain's protection
C 31447,1 Return if the protection stops it all
C 31448,1 Return if nothing is left
C 31449,3 Store the damage
C 31452,4 IX=address of the target's record
C 31456,3 Is the damage less than the target's constitution?
C 31459,2 Jump if so
C 31461,3 Otherwise the damage is the whole constitution
C 31464,3 Store the damage
C 31467,3 Draw the explosion
C 31470,3 A=target's constitution
C 31473,3 HL=damage
C 31476,1 Take it away
C 31477,3 Store the constitution left
C 31480,1 Is the target dead?
C 31481,2 Jump if so
C 31483,3 A=damage
C 31486,3 B=target's maximum constitution
C 31489,3 C=8*damage/maximum constitution
C 31492,1 A=8*damage/maximum constitution
C 31493,8 A=16*C (morale lost)
C 31501,3 Is that less than the target's morale?
C 31504,2 Jump if so
C 31506,3 Otherwise take away all its morale
C 31509,1 B=morale lost
C 31510,3 A=target's morale
C 31513,1 Take away the morale lost
C 31514,3 Store the morale left
C 31517,1 Return
N 31518 The target unit dies.
C 31518,3 Find the terrain under the target
C 31521,4 DE=target cell
C 31525,3 HL=its map address
C 31528,3 Store it
C 31531,3 A=terrain under the target
C 31534,1 Take the unit off the map
C 31535,4 IX=address of the target's record
C 31539,3 A=object left when the unit dies (body or wreck)
C 31542,1 Is there one?
C 31543,2 Jump if not
C 31545,3 It is the object to put down
C 31548,2 A=0
C 31550,3 With no ammunition
C 31553,3 Add it to the objects in the cell
C 31556,4 Does the unit keep its carried objects when it dies (bit 3 of its flags)?
C 31560,2 Jump if so (they vanish with it)
C 31562,3 HL=address of the target's record
C 31565,4 Point at its first carried object
C 31569,3 Store the inventory pointer
C 31572,2 B=4 (carried objects)
C 31574,1 Save the counter
C 31575,3 HL=inventory pointer
C 31578,1 A=carried object
C 31579,1 Is the slot empty?
C 31580,2 Jump if so
C 31582,3 It is the object to put down
C 31585,1 Move to its ammunition
C 31586,1 A=ammunition
C 31587,3 Store it
C 31590,3 Add the object to the objects in the cell
C 31593,3 HL=inventory pointer
C 31596,2 Move to the next slot
C 31598,3 Store the inventory pointer
C 31601,1 Restore the counter
C 31602,2 Loop back for all four slots
C 31604,3 Collect the objects in the cell
C 31607,3 A=first object found
C 31610,1 Are there any?
C 31611,2 Jump if not
C 31613,3 Find the object to show in the cell
C 31616,3 A=that object
C 31619,3 HL=map address of the target
C 31622,1 Show it on the map
C 31623,4 IX=address of the target's record
C 31627,3 A=dead unit's value
C 31630,3 Store it as the amount to add
C 31633,4 IX=address of the current unit's record (the killer)
C 31637,1 B=value
C 31638,3 A=killer's side
C 31641,3 Score for the killer's side
C 31644,1 A=value
C 31645,3 Add the value to the killer's side's score
C 31648,2 Offset 11: morale
C 31650,3 Set offset of the field to adjust
C 31653,3 Add the value to the killer's morale
C 31656,3 A=value
C 31659,4 A=value/4
C 31663,3 Store the morale change
C 31666,2 B=55 (units)
C 31668,5 Start with unit 200 (36632 is the unit counter here)
C 31673,1 Save the counter
C 31674,3 A=unit code
C 31677,3 Point IX at the unit's record
C 31680,3 A=unit's side
C 31683,4 IY=address of the dead unit's record
C 31687,3 Is the unit on the dead unit's side?
C 31690,2 Jump if so
C 31692,6 Morale change: +value/4
C 31698,2 Offset 11: morale
C 31700,3 Set offset of the field to adjust
C 31703,3 Add it to the unit's morale
C 31706,2 Jump forward
C 31708,5 Morale change: -value/4
C 31713,3 Set amount to add
C 31716,2 Offset 11: morale
C 31718,3 Set offset of the field to adjust
C 31721,3 Take it from the unit's morale
C 31724,3 Move to the next unit
C 31727,1 Increment work variable
C 31728,1 Restore the counter
C 31729,2 Loop back for all 55 units
C 31731,3 Draw the map window
C 31734,3 Make the 'unit dies' sound (#R42583)
C 31737,3 Play a sound effect
C 31740,1 Return
b 31741 Explosion graphics
D 31741 Used by the routine at #R31806. Two frames, each four characters (a 16x16 tile).
D 31741 #HTML(<img class="tile" src="../images/explosion.png" alt="The two explosion frames">)
B 31741,32,8 Frame 1
B 31773,32,8 Frame 2
B 31805,1,1 Map code under the explosion
c 31806 Draw an explosion
D 31806 Used by the routine at #R31394. The explosion is drawn at the cursor position, (damage+1)/2 times, so bigger hits flash longer. Each time the two frames are shown with a sound, and the map tile is put back.
R 31806 I:#R31393 Damage
C 31806,3 Draw the map window
C 31809,4 DE=cursor position
C 31813,3 HL=window origin
C 31816,1 Add them
C 31817,1 DE=cell under the cursor
C 31818,3 HL=its map address
C 31821,1 A=map code there
C 31822,3 Store it
C 31825,3 A=damage
C 31828,1 Add 1
C 31829,2 Halve it
C 31831,1 B=number of flashes
C 31832,1 Save the counter
C 31833,4 DE=cursor position
C 31837,4 Make it the tile position
C 31841,6 Point CHARS at frame 1
C 31847,2 Attribute: bright yellow ink on black
C 31849,3 Set the print attribute
C 31852,3 Draw frame 1
C 31855,3 Make the explosion sound (#R42505)
C 31858,3 Play a sound effect
C 31861,6 Point CHARS at frame 2
C 31867,3 Draw frame 2
C 31870,3 Play the sound again
C 31873,3 A=map code under the explosion
C 31876,3 Draw the map tile again
C 31879,3 Play the sound again
C 31882,1 Restore the counter
C 31883,2 Loop back
C 31885,1 Return
b 31886 Pixel plotting variables
D 31886 Used by the routine at #R31890.
B 31886,1,1 Pixel column (0-175 across the map window)
B 31887,1,1 Pixel row (0-175 down the map window)
B 31888,1,1 Non-zero if the pixel was already set
B 31889,1,1 Plot mode: 0 set, 1 reset, 2 invert
c 31890 Plot a pixel in the map window
D 31890 Used by the routines at #R32053, #R32509 and #R32978. The screen address of each pixel row of the map window comes from the table at #R48840. In mode 0 the routine also notes whether the pixel was already set, which is how a shot finds out that it has hit something.
R 31890 I:#R31886 Pixel column
R 31890 I:#R31887 Pixel row
R 31890 I:#R31889 Plot mode
R 31890 O:#R31888 Non-zero if the pixel was already set (mode 0)
C 31890,2 H=0
C 31892,3 A=pixel row
C 31895,1 L=pixel row
C 31896,1 HL=2*row
C 31897,3 DE=48840 (screen line address table)
C 31900,1 Point at the row's entry
C 31901,1 E=low byte of the screen address
C 31902,1 Move to the high byte
C 31903,1 D=high byte
C 31904,3 A=pixel column
C 31907,6 A=column/8 (the character column)
C 31913,3 HL=A
C 31916,1 HL=screen address of the byte
C 31917,3 A=pixel column
C 31920,2 A=column mod 8
C 31922,1 Add 1
C 31923,1 B=number of shifts
C 31924,1 Set the carry flag
C 31925,2 A=0
C 31927,1 Shift the carry bit into place
C 31928,2 Loop back
C 31930,1 B=pixel mask
C 31931,3 A=plot mode
C 31934,2 Is it 1 (reset)?
C 31936,2 Jump if so
C 31938,2 Is it 2 (invert)?
C 31940,2 Jump if so
C 31942,1 A=pixel mask
C 31943,1 Is the pixel already set?
C 31944,3 Store the result
C 31947,1 A=pixel mask
C 31948,1 Set the pixel
C 31949,1 Store the byte
C 31950,1 Return
C 31951,1 A=pixel mask
C 31952,2 Invert it
C 31954,1 Reset the pixel
C 31955,1 Store the byte
C 31956,1 Return
C 31957,1 A=pixel mask
C 31958,1 Invert the pixel
C 31959,1 Store the byte
C 31960,1 Return
b 31961 Shot trail buffer
D 31961 Used by the routines at #R32053, #R32341 and #R32562. The last 44 pixels of a shot's path, two bytes each (column, row), so that the trail can be rubbed out behind the shot. 255 marks an empty entry and 254 the end of the buffer.
B 31961,88,8
B 32049,1,1 End of the buffer (254)
B 32050,1,1 Unused
W 32051,2,2 Trail buffer pointer
c 32053 Move a shot one pixel along
D 32053 Used by the routine at #R32341. Plots the shot's new pixel (noting whether it was already set, which means the shot has hit something) and rubs out the pixel at the far end of its trail.
R 32053 I:#R31886 Pixel column of the shot
R 32053 I:#R31887 Pixel row of the shot
R 32053 O:#R31888 Non-zero if the shot has hit something
C 32053,3 HL=trail buffer pointer
C 32056,3 A=pixel column
C 32059,1 Store it in the buffer
C 32060,1 Move to the next byte
C 32061,3 A=pixel row
C 32064,1 Store it in the buffer
C 32065,1 Move to the next entry
C 32066,3 Store the pointer
C 32069,1 A=next byte
C 32070,2 Is it the end of the buffer?
C 32072,2 Jump if not
C 32074,6 Go back to the start of the buffer
C 32080,2 A=0
C 32082,3 Mode 0: set the pixel
C 32085,3 Plot the shot's pixel
C 32088,3 HL=trail buffer pointer
C 32091,1 A=column of the oldest pixel in the trail
C 32092,3 Store it
C 32095,1 Move to its row
C 32096,1 A=row of the oldest pixel
C 32097,3 Store it
C 32100,2 Is the entry empty?
C 32102,1 Return if so
C 32103,2 A=1
C 32105,3 Mode 1: reset the pixel
C 32108,3 Rub out the oldest pixel
C 32111,1 Return
b 32112 Line variables
D 32112 Used by the routines at #R27111, #R32146, #R32169, #R32341, #R32434, #R32498, #R39348 and #R41132. A line is traced with Bresenham's method. The positions are map pixels when a shot is fired (16 to a cell) and map cells when the AI looks for enemies.
W 32112,2,2 Column where the line starts
W 32114,2,2 Row where the line starts
W 32116,2,2 Column where the line ends
W 32118,2,2 Row where the line ends
B 32120,1,1 Current column (for a shot, a pixel column in the map window)
B 32121,1,1 Unused
B 32122,1,1 Current row (for a shot, a pixel row in the map window)
B 32123,1,1 Unused
W 32124,2,2 Column distance
W 32126,2,2 Row distance
W 32128,2,2 Row step for a diagonal step (1 or -1)
W 32130,2,2 Column step for a diagonal step (1 or -1)
W 32132,2,2 Row step for a straight step
W 32134,2,2 Column step for a straight step
W 32136,2,2 Error term
W 32138,2,2 Length along the long axis
W 32140,2,2 Length along the short axis
W 32142,2,2 Range: the distance at which the line stops
W 32144,2,2 Distance travelled: 2 for each straight step, 3 for each diagonal step
c 32146 Update the line's error term
D 32146 Used by the routines at #R32434 and #R41132.
R 32146 O:F Carry flag set for a straight step, reset for a diagonal step
C 32146,3 HL=error term
C 32149,4 DE=length along the short axis
C 32153,1 Add it
C 32154,3 Store the error term
C 32157,4 DE=length along the long axis
C 32161,1 Clear the carry flag
C 32162,2 Has the error term reached the long axis length?
C 32164,1 Return (carry set) if not: a straight step
C 32165,3 Store the error term less the long axis length
C 32168,1 Return (carry reset): a diagonal step
c 32169 Set up a line
D 32169 Used by the routines at #R27111, #R32341 and #R41132. Works out the distances and steps for a line from #R32112-#R32114 to #R32116-#R32118, and clears the shot trail buffer.
C 32169,3 HL=end column
C 32172,4 DE=start column
C 32176,1 Clear the carry flag
C 32177,2 HL=end column-start column
C 32179,2 Jump if the line goes left
C 32181,3 Store the column distance
C 32184,6 Column step +1
C 32190,2 Jump forward
C 32192,10 Column distance=start column-end column
C 32202,3 Store it
C 32205,6 Column step -1
C 32211,3 HL=end row
C 32214,4 DE=start row
C 32218,1 Clear the carry flag
C 32219,2 HL=end row-start row
C 32221,2 Jump if the line goes up
C 32223,3 Store the row distance
C 32226,6 Row step +1
C 32232,2 Jump forward
C 32234,10 Row distance=start row-end row
C 32244,3 Store it
C 32247,6 Row step -1
C 32253,3 HL=column distance
C 32256,4 DE=row distance
C 32260,1 Clear the carry flag
C 32261,2 Is the column distance the larger?
C 32263,2 Jump if not
C 32265,6 The short axis is the rows
C 32271,6 The long axis is the columns
C 32277,6 A straight step moves along the columns
C 32283,6 and not along the rows
C 32289,2 Jump forward
C 32291,6 The short axis is the columns
C 32297,6 The long axis is the rows
C 32303,6 A straight step moves along the rows
C 32309,6 and not along the columns
C 32315,3 HL=length along the long axis
C 32318,4 Halve it
C 32322,3 Start the error term at half the long axis
C 32325,3 Clear the shot trail buffer
C 32328,6 Point at the start of the buffer
C 32334,6 Distance travelled 0
C 32340,1 Return
c 32341 Draw a shot
D 32341 Used by the routine at #R39348. Moves the shot one pixel at a time from the firer towards the target point, scrolling the map window when the shot leaves it, until it hits something (a pixel that was already set), reaches the edge of the map or reaches the weapon's range. The trail is then rubbed out.
D 32341 On return, #R31888 is non-zero if the shot hit something; #R32120 and #R32122 hold its last position in the window and #R32144 the distance it travelled.
C 32341,3 Set up the line
C 32344,2 A=1
C 32346,3 Start the shot sound at its highest pitch
C 32349,2 A=11
C 32351,3 Scroll the window by up to 11 cells
C 32354,2 A=0
C 32356,3 Clear the 'shot left the map' flag
C 32359,3 A=pixel column of the shot
C 32362,2 Has it gone off the right of the window?
C 32364,3 Scroll the window right if so
C 32367,3 A=pixel column of the shot
C 32370,2 Has it gone off the left of the window?
C 32372,3 Scroll the window left if so
C 32375,3 A=pixel row of the shot
C 32378,2 Has it gone off the bottom of the window?
C 32380,3 Scroll the window down if so
C 32383,3 A=pixel row of the shot
C 32386,2 Has it gone off the top of the window?
C 32388,3 Scroll the window up if so
C 32391,3 A='shot left the map' flag
C 32394,1 Is it set?
C 32395,3 Jump if so
C 32398,3 A=pixel column
C 32401,3 Store it for plotting
C 32404,3 A=pixel row
C 32407,3 Store it for plotting
C 32410,3 Plot the shot and rub out the end of its trail
C 32413,3 A=non-zero if the pixel was already set
C 32416,1 Has the shot hit something?
C 32417,3 Jump if so
C 32420,3 Make a tick of the shot sound
C 32423,3 Take one step along the line
C 32426,3 Is the shot still in range?
C 32429,2 Jump if not
C 32431,3 Jump back for the next pixel
c 32434 Take one step along a line
D 32434 Used by the routines at #R27111 and #R32341.
C 32434,3 Update the error term
C 32437,2 Jump if this is a diagonal step
C 32439,3 A=current row
C 32442,3 Add the straight row step
C 32445,1 A=A+row step for a straight step
C 32446,3 Store it
C 32449,3 A=current column
C 32452,3 Add the straight column step
C 32455,1 A=A+column step for a straight step
C 32456,3 Store it
C 32459,8 Add 2 to the distance travelled
C 32467,1 Return
C 32468,3 A=current row
C 32471,3 Add the diagonal row step
C 32474,1 A=A+row step for a diagonal step
C 32475,3 Store it
C 32478,3 A=current column
C 32481,3 Add the diagonal column step
C 32484,1 A=A+column step for a diagonal step
C 32485,3 Store it
C 32488,9 Add 3 to the distance travelled
C 32497,1 Return
c 32498 Check whether a line is still in range
D 32498 Used by the routines at #R32341 and #R41132.
R 32498 O:F Carry flag set if the distance travelled is less than the range
C 32498,3 HL=distance travelled
C 32501,4 DE=range
C 32505,1 Clear the carry flag
C 32506,2 Compare them
C 32508,1 Return
c 32509 Rub out the rest of a shot's trail
D 32509 Used by the routine at #R32341 when the shot stops.
C 32509,2 A=1
C 32511,3 Mode 1: reset pixels
C 32514,2 B=44 (entries in the trail buffer)
C 32516,1 Save the counter
C 32517,3 HL=trail buffer pointer
C 32520,1 A=next byte
C 32521,2 Is it the end of the buffer?
C 32523,2 Jump if not
C 32525,6 Go back to the start of the buffer
C 32531,1 A=pixel column
C 32532,2 Is the entry empty?
C 32534,2 Jump if so
C 32536,3 Store the pixel column
C 32539,1 Move to the row
C 32540,1 A=pixel row
C 32541,3 Store it
C 32544,3 Rub out the pixel
C 32547,3 Make a tick of the shot sound
C 32550,3 HL=trail buffer pointer
C 32553,2 Move to the next entry
C 32555,3 Store the pointer
C 32558,1 Restore the counter
C 32559,2 Loop back for all 44 entries
C 32561,1 Return
c 32562 Clear the shot trail buffer
D 32562 Used by the routines at #R32169, #R32578, #R32640, #R32695 and #R32762.
C 32562,9 HL=start of the buffer, DE=HL+1, BC=87
C 32571,2 Mark the first entry empty
C 32573,2 Fill the rest of the buffer with 255
C 32575,1 Return
b 32576 Window scrolling variables
D 32576 Used by the routines at #R32341 and #R32578.
B 32576,1,1 Distance to scroll (cells)
B 32577,1,1 'Shot left the map' flag
c 32578 Scroll the map window right during a shot
D 32578 Used by the routine at #R32341 when the shot goes off the right of the window. The window moves right by up to 11 cells (as far as the edge of the map allows) and the shot's position is moved left to match. If the window is already at the right edge of the map, the 'shot left the map' flag is set instead.
C 32578,3 A=left column of the window
C 32581,2 Is it 69 (the right edge of the map is in view)?
C 32583,2 Jump if not
C 32585,2 A=1
C 32587,3 Set the 'shot left the map' flag
C 32590,1 Return
C 32591,2 Add 11
C 32593,2 Would the window go past the edge?
C 32595,2 Jump if not
C 32597,2 A=69
C 32599,3 HL=left column
C 32602,1 A=distance to the edge
C 32603,3 Scroll by that much instead
C 32606,3 A=scroll distance
C 32609,3 HL=left column of the window
C 32612,1 Add the scroll distance
C 32613,1 Store the new left column
C 32614,3 A=scroll distance
C 32617,8 A=16*scroll distance (pixels)
C 32625,1 B=pixels
C 32626,3 A=pixel column of the shot
C 32629,1 Move it left
C 32630,3 Store it
C 32633,3 Clear the shot trail buffer
C 32636,3 Draw the map window
C 32639,1 Return
c 32640 Scroll the map window left during a shot
D 32640 Used by the routine at #R32341 when the shot goes off the left of the window. Works like #R32578.
C 32640,3 A=left column of the window
C 32643,1 Is it 0 (the left edge of the map is in view)?
C 32644,2 Jump if not
C 32646,2 A=1
C 32648,3 Set the 'shot left the map' flag
C 32651,1 Return
C 32652,2 Take away 11
C 32654,2 Jump if the window can move the full 11 cells
C 32656,3 A=left column
C 32659,3 Scroll only as far as the edge
C 32662,3 A=left column
C 32665,3 HL=scroll distance
C 32668,1 Take it away
C 32669,3 Store the new left column
C 32672,3 A=scroll distance
C 32675,8 A=16*scroll distance (pixels)
C 32683,3 HL=pixel column of the shot
C 32686,1 Move it right
C 32687,1 Store it
C 32688,3 Clear the shot trail buffer
C 32691,3 Draw the map window
C 32694,1 Return
c 32695 Scroll the map window down during a shot
D 32695 Used by the routine at #R32341 when the shot goes off the bottom of the window. Works like #R32578, with 39 as the lowest top row.
C 32695,3 A=top row of the window
C 32698,2 Is it 39 (the bottom edge of the map is in view)?
C 32700,2 Jump if not
C 32702,2 A=1
C 32704,3 Set the 'shot left the map' flag
C 32707,1 Return
C 32708,3 A=top row
C 32711,2 Add 11
C 32713,2 Would the window go past the edge?
C 32715,2 Jump if not
C 32717,2 A=39
C 32719,3 HL=top row
C 32722,1 A=distance to the edge
C 32723,3 Scroll by that much instead
C 32726,3 A=scroll distance
C 32729,3 HL=top row of the window
C 32732,1 Add the scroll distance
C 32733,3 Store the new top row
C 32736,3 A=scroll distance
C 32739,8 A=16*scroll distance (pixels)
C 32747,1 B=pixels
C 32748,3 A=pixel row of the shot
C 32751,1 Move it up
C 32752,3 Store it
C 32755,3 Clear the shot trail buffer
C 32758,3 Draw the map window
C 32761,1 Return
c 32762 Scroll the map window up during a shot
D 32762 Used by the routine at #R32341 when the shot goes off the top of the window. Works like #R32578.
C 32762,3 A=top row of the window
C 32765,1 Is it 0 (the top edge of the map is in view)?
C 32766,2 Jump if not
C 32768,2 A=1
C 32770,3 Set the 'shot left the map' flag
C 32773,1 Return
C 32774,2 Take away 11
C 32776,2 Jump if the window can move the full 11 cells
C 32778,3 A=top row
C 32781,3 Scroll only as far as the edge
C 32784,3 A=top row
C 32787,3 HL=scroll distance
C 32790,1 Take it away
C 32791,3 Store the new top row
C 32794,3 A=scroll distance
C 32797,8 A=16*scroll distance (pixels)
C 32805,3 HL=pixel row of the shot
C 32808,1 Move it down
C 32809,1 Store it
C 32810,3 Clear the shot trail buffer
C 32813,3 Draw the map window
C 32816,1 Return
b 32817 Fire-mode cursor box offsets
D 32817 Used by the routine at #R32978. 41 (row, column) pixel offsets from the cursor point: the outline of a small box. Each pair is (row offset, column offset).
B 32817,82,2
b 32899 Fire-mode cursor box variables
D 32899 Used by the routines at #R32906 and #R32978.
W 32899,2,2 Offset table pointer
B 32901,1,1 Pixel row of the box
B 32902,1,1 Pixel column of the box
W 32903,2,2 Previous box position (row, column)
B 32905,1,1 Flash phase
c 32906 Flash the fire-mode cursor box
D 32906 Used by the routines at #R34556 and #R34584 (when the game is in fire mode they come here instead of drawing the normal cursor). The box is drawn by inverting pixels, so drawing it twice in the same place rubs it out. When the cursor has moved, the old box is rubbed out first.
C 32906,3 A='window scrolled' flag
C 32909,1 Has the window scrolled?
C 32910,2 Jump if so
C 32912,2 A=1
C 32914,3 HL=flash phase
C 32917,1 Flip it
C 32918,1 Store it
C 32919,3 A='cursor moved' flag
C 32922,1 Has the cursor moved?
C 32923,2 Jump if not
C 32925,3 A=flash phase
C 32928,1 Is it 0?
C 32929,2 Jump if so (rub out the old box first)
C 32931,3 HL=cursor position
C 32934,3 Make it the box position
C 32937,3 Invert the box
C 32940,3 HL=cursor position
C 32943,3 Remember it as the previous box position
C 32946,1 Return
C 32947,3 HL=previous box position
C 32950,3 Make it the box position
C 32953,3 Invert the box (rubbing out the old one)
C 32956,2 A=1
C 32958,3 Set the flash phase
C 32961,2 Jump back to draw the new box
C 32963,3 Draw the map window (which rubs out the box)
C 32966,2 A=1
C 32968,3 Set the flash phase
C 32971,2 A=0
C 32973,3 Clear the 'window scrolled' flag
C 32976,2 Jump back to draw the box
c 32978 Invert the fire-mode cursor box
D 32978 Used by the routine at #R32906.
R 32978 I:#R32901 Pixel row and column of the box
C 32978,2 A=2
C 32980,3 Mode 2: invert pixels
C 32983,3 Point at the offset table
C 32986,3 Set the table pointer
C 32989,2 B=41 (pixels)
C 32991,1 Save the counter
C 32992,3 HL=table pointer
C 32995,1 E=row offset
C 32996,1 Move to the column offset
C 32997,1 D=column offset
C 32998,1 Move to the next pair
C 32999,3 Store the table pointer
C 33002,3 A=pixel column of the box
C 33005,1 Add the column offset
C 33006,3 Store it for plotting
C 33009,3 A=pixel row of the box
C 33012,1 Add the row offset
C 33013,3 Store it for plotting
C 33016,3 Invert the pixel
C 33019,1 Restore the counter
C 33020,2 Loop back for all 41 pixels
C 33022,1 Return
b 33023 Fire mode variables
D 33023 Used by the fire mode routines (#R39100, #R39196, #R39348).
B 33023,1,1 Fire mode flag (1 while aiming)
B 33024,2,2 Unused
W 33026,2,2 Window origin when fire mode was entered
B 33028,1,1 Pixel column of the firer in the map window
B 33029,1,1 Pixel row of the firer in the map window
W 33030,2,2 Cursor position (row, column) of the firer when fire mode was entered
W 33032,2,2 Address of the record of the object in use (the weapon)
B 33034,1,1 Damage lost over the distance of the shot
W 33035,2,2 Saved window origin
W 33037,2,2 Saved cursor position
c 33039 Convert the fire-mode cursor to map pixel coordinates
D 33039 Used by the routines at #R39100 and #R39348. In fire mode the cursor position (#R34014) is in pixels within the map window, so the map pixel position is 16 times the window origin plus the cursor position.
R 33039 O:#R33080 Map pixel column
R 33039 O:#R33082 Map pixel row
C 33039,3 A=left column of the window
C 33042,7 HL=16*left column
C 33049,3 A=pixel column of the cursor
C 33052,4 Add it
C 33056,3 Store the map pixel column
C 33059,3 A=top row of the window
C 33062,7 HL=16*top row
C 33069,3 A=pixel row of the cursor
C 33072,4 Add it
C 33076,3 Store the map pixel row
C 33079,1 Return
b 33080 Fire panel variables
D 33080 Used by the routines at #R33039, #R33087 and #R39348.
W 33080,2,2 Map pixel column
W 33082,2,2 Map pixel row
B 33084,1,1 Chance to hit (per cent)
B 33085,1,1 Cost of an aimed shot
B 33086,1,1 Cost of a snap shot
c 33087 Show the fire panel
D 33087 Used by the routines at #R25811, #R39196, #R39348, #R41132, #R41493 and #R42050. Prints the fire mode panel on the right of the screen and works out the shot figures:
D 33087 #LIST { Chance to hit (per cent) = weapon's base accuracy + weapon's accuracy bonus per skill point x unit's weapon skill } { Aimed shot cost = 8 x unit's maximum action points / weapon's aimed shot rate } { Snap shot cost = 8 x unit's maximum action points / weapon's snap shot rate } LIST#
D 33087 The loop that multiplies the accuracy bonus by the weapon skill runs 256 times when the skill is 0. Because 256 times anything is 0 in eight bits, this still gives the right answer.
C 33087,2 Attribute: bright green ink on black
C 33089,3 Set the print attribute
C 33092,3 Print position: row 0, column 24
C 33095,3 Set the message print position
C 33098,2 Message 34 (the panel labels: "% Chance On Target", "AMMO:", "ACTION POINTS:")
C 33100,3 Print it
C 33103,2 Attribute: cyan ink on black
C 33105,3 Set the print attribute
C 33108,2 Message 35 (the fire mode keys)
C 33110,3 Print it
C 33113,2 Attribute: white ink on black
C 33115,3 Set the print attribute
C 33118,3 Print position: row 15, column 24
C 33121,3 Set the message print position
C 33124,2 Message 36 ("Cost=" twice)
C 33126,3 Print it
C 33129,2 Attribute: bright yellow ink on black
C 33131,3 Set the print attribute
C 33134,4 IX=address of the current unit's record
C 33138,3 A=unit's object in use
C 33141,3 Print position: row 0, column 24
C 33144,3 Print the weapon's name
C 33147,3 B=unit's weapon skill
C 33150,4 IX=address of the weapon's record
C 33154,2 A=0
C 33156,3 Add the weapon's accuracy bonus once for each skill point
C 33159,2 Loop back
C 33161,3 Add the weapon's base accuracy
C 33164,3 Store the chance to hit
C 33167,3 Print position: row 4, column 24
C 33170,3 Set the print position
C 33173,3 Print the chance to hit
C 33176,3 B=weapon's aimed shot rate
C 33179,4 IX=address of the unit's record
C 33183,3 A=unit's maximum action points
C 33186,3 C=8*maximum action points/aimed shot rate
C 33189,1 A=aimed shot cost
C 33190,3 Store it
C 33193,3 Print position: row 15, column 29
C 33196,3 Set the print position
C 33199,3 Print the aimed shot cost
C 33202,3 A=unit's maximum action points
C 33205,4 IX=address of the weapon's record
C 33209,3 B=weapon's snap shot rate
C 33212,3 C=8*maximum action points/snap shot rate
C 33215,1 A=snap shot cost
C 33216,3 Store it
C 33219,3 Print position: row 18, column 29
C 33222,3 Set the print position
C 33225,3 Print the snap shot cost
C 33228,3 Print position: row 6, column 24
C 33231,4 IX=address of the unit's record
C 33235,3 Set the print position
C 33238,3 A=ammunition in the weapon
C 33241,3 Print it
C 33244,3 Print position: row 9, column 24
C 33247,3 Set the print position
C 33250,3 A=unit's action points
C 33253,3 Print them
C 33256,1 Return
c 33257 Deviate one coordinate of a missed shot
D 33257 Used by the routine at #R39348 when a shot misses. The coordinate moves by D/(65+R) pixels (rounded, but with the rounding test the wrong way round), where D is an eighth of the maximum deviation (#R33340) and R is a random number from 0 to 84+1.5 x the chance to hit. A better chance to hit therefore means a smaller miss. Whether the coordinate moves up or down (left or right) is decided by a second random number from 0 to 99 (below 50 means minus).
R 33257 I:#R33342 Coordinate (map pixels)
R 33257 O:HL New coordinate
C 33257,3 HL=chance to hit
C 33260,1 B=chance to hit
C 33261,2 A=85
C 33263,1 Add the chance
C 33264,2 Halve the chance
C 33266,1 Add half the chance
C 33267,3 Set the random number range
C 33270,3 A=random number
C 33273,2 Add 65 (in one byte: wraps round to 0 or a small number when the random number is 191 or more; see #LINK(Bugs#deviation)(the bugs page))
C 33275,3 DE=divisor
C 33278,3 HL=maximum deviation
C 33281,12 Divide it by 8
C 33293,2 C=0
C 33295,1 Clear the carry flag
C 33296,2 Take away the divisor
C 33298,2 Jump if the result went below 0
C 33300,1 Count the subtraction
C 33301,2 Jump back
C 33303,1 HL=remainder
C 33304,2 DE=divisor/2
C 33306,2 Carry the shifted bit into the low byte
C 33308,1 Clear the carry flag
C 33309,2 Compare the remainder with half the divisor
C 33311,2 Jump if the remainder is at least half (no rounding up)
C 33313,1 Round the result up (when the remainder is below half: the test is the wrong way round)
C 33314,3 DE=deviation
C 33317,3 HL=coordinate
C 33320,2 A=100
C 33322,3 Set the random number range
C 33325,3 A=random number from 0 to 99
C 33328,2 Is it 50 or more?
C 33330,2 Jump if not
C 33332,1 Move the coordinate one way
C 33333,1 Return
C 33334,1 Clear the carry flag
C 33335,2 Move the coordinate the other way
C 33337,1 Return
b 33338 Shot deviation variables
D 33338 Used by the routines at #R33257 and #R39348.
W 33338,2,2 Length of the shot (twice the longer distance plus the shorter one, in map pixels)
W 33340,2,2 Maximum deviation
W 33342,2,2 Coordinate to deviate
B 33344,1,1 How far the roll missed by (roll-chance+1)
c 33345 Find the cell where a shot stopped
D 33345 Used by the routine at #R39348. Turns the shot's last pixel position in the map window into a cell, sets it as the target cell and returns its map address.
R 33345 O:HL Map address of the cell
C 33345,3 A=pixel row of the shot
C 33348,8 A=row/16
C 33356,3 Put it in the cursor position
C 33359,3 A=pixel column of the shot
C 33362,8 A=column/16
C 33370,3 Put it in the cursor position
C 33373,3 Set the target cell from the cursor
C 33376,4 DE=target cell
C 33380,3 HL=its map address
C 33383,1 Return
c 33384 Draw the 'hit' animation
D 33384 Used by the routine at #R38962 when a unit attacks a piece of terrain. Draws four frames (#R60431) at the cursor, each with a burst of the sound at #R42537.
C 33384,2 Attribute: bright white ink on black
C 33386,3 Set the print attribute
C 33389,3 HL=sound effect data at #R42537
C 33392,3 Copy it to the sound workspace
C 33395,2 B=4 (frames)
C 33397,3 Point at the first frame
C 33400,1 Save the counter
C 33401,1 Save the frame address
C 33402,3 Point CHARS at the frame
C 33405,3 HL=cursor position
C 33408,3 Make it the tile position
C 33411,3 Draw the frame
C 33414,3 Play the sound
C 33417,1 Restore the frame address
C 33418,3 Move to the next frame
C 33421,1 Point at the next frame
C 33422,1 Restore the counter
C 33423,2 Loop back for all four frames
C 33425,1 Return
c 33426 Check whether the fire-mode cursor is on the firer
D 33426 Used by the routines at #R39196, #R39330 and #R39348. A unit cannot aim at itself.
R 33426 O:A Map code of the cell under the cursor
R 33426 O:F Zero flag set if it is the current unit
C 33426,3 A=pixel row of the cursor
C 33429,8 A=row/16
C 33437,1 E=cursor cell row
C 33438,3 A=pixel column of the cursor
C 33441,8 A=column/16
C 33449,1 D=cursor cell column
C 33450,3 HL=window origin
C 33453,1 Add the cursor cell
C 33454,1 DE=cell
C 33455,3 HL=its map address
C 33458,1 A=map code there
C 33459,3 HL=current unit's code
C 33462,1 Is it the current unit?
C 33463,1 Return
b 33464 Screen variables
D 33464 Used by many routines.
B 33464,1,1 Top row of the map window (0-39)
B 33465,1,1 Left column of the map window (0-69)
B 33466,1,1 Tile row in the map window (0-10)
B 33467,1,1 Tile column in the map window (0-10)
B 33468,1,1 Print row (0-23)
B 33469,1,1 Print column (0-31)
B 33470,1,1 [B_ATTR] Border attribute
B 33471,1,1 Print attribute
W 33472,2,2 Work pointer (used by many routines)
W 33474,48,2 [P_DATA] Screen address of the first pixel line of each character row (0-23)
c 33522 Print a character
D 33522 Used by many routines. Copies the eight bytes of a character from the character set that CHARS (23606) points at to the screen and sets its attribute. Both the font and the tiles are drawn this way: each tile is four characters.
D 33522 Julian Gollop's own label for this routine was FPRINT (see #LINK(Labels)(his names)).
R 33522 A Character code
R 33522 I:#R33468 Print position (row, column)
R 33522 I:#R33471 Attribute
C 33522,1 Save HL, DE and AF
C 33523,1 Save DE
C 33524,1 Save AF
C 33525,4 DE=print position
C 33529,1 A=column
C 33530,2 DE=row
C 33532,5 Point at the row's entry in the screen address table
C 33537,1 E=low byte of the address
C 33538,1 Move to the high byte
C 33539,1 D=high byte
C 33540,3 HL=column
C 33543,1 HL=screen address of the character cell
C 33544,1 Restore the character code
C 33545,1 Save the screen address
C 33546,4 DE=CHARS
C 33550,6 HL=8*character code
C 33556,1 Point at the character's bytes
C 33557,1 DE=screen address
C 33558,2 B=8 (pixel lines)
C 33560,1 [PR_LOO] A=byte of the character
C 33561,1 Put it on the screen
C 33562,1 Move down a pixel line
C 33563,1 Move to the next byte
C 33564,2 Loop back for all eight
C 33566,1 HL=screen address below the cell
C 33567,1 Back to the last pixel line of the cell
C 33568,9 HL=attribute address of the cell
C 33577,3 A=attribute
C 33580,1 Set it
C 33581,1 Restore DE and HL
C 33582,1 Restore HL
C 33583,1 Return
b 33584 Border graphics
D 33584 Used by the routine at #R33648. Eight characters: the left and right edges, the top and bottom edges, and the four corners of the border round the map window.
D 33584 #HTML(<img class="tile" src="../images/border.png" alt="The border characters">)
D 33584 Julian Gollop's own label for this table was B_DATA (see #LINK(Labels)(his names)).
B 33584,64,8
c 33648 Draw the border around the map window
D 33648 Used by the routine at #R24900.
C 33648,1 Save the registers
C 33649,1 Save DE
C 33650,1 Save BC
C 33651,1 Save AF
C 33652,3 Save CHARS
C 33655,3 Set work pointer to CHARS (character set pointer)
C 33658,6 Point CHARS at the border graphics
C 33664,3 A=border attribute
C 33667,3 Make it the print attribute
C 33670,2 B=22 (character rows down each side)
C 33672,1 [BP_L1] Save the counter
C 33673,3 A=row (1-22)
C 33676,1 H=row
C 33677,2 L=0
C 33679,3 Set the print position (column 0)
C 33682,2 Character 1 (the left edge)
C 33684,3 Print it
C 33687,2 Column 23
C 33689,3 Set the print position
C 33692,2 Character 3 (the right edge)
C 33694,3 Print it
C 33697,1 Restore the counter
C 33698,2 Loop back for all 22 rows
C 33700,2 B=22 (character columns along the top and bottom)
C 33702,1 [BP_L2] Save the counter
C 33703,2 A=23-B (unused)
C 33705,1 Subtract the counter
C 33706,1 L=column (22 down to 1)
C 33707,2 H=0 (row 0)
C 33709,3 Set the print position
C 33712,2 Character 0 (the top edge)
C 33714,3 Print it
C 33717,2 Row 23
C 33719,3 Set the print position
C 33722,2 Character 2 (the bottom edge)
C 33724,3 Print it
C 33727,1 Restore the counter
C 33728,2 Loop back for all 22 columns
C 33730,3 Top left corner
C 33733,3 Set the print position
C 33736,2 Character 4
C 33738,3 Print it
C 33741,2 Top right corner
C 33743,3 Set the print position
C 33746,2 Character 5
C 33748,3 Print it
C 33751,2 Bottom right corner
C 33753,3 Set the print position
C 33756,2 Character 7
C 33758,3 Print it
C 33761,2 Bottom left corner
C 33763,3 Set the print position
C 33766,2 Character 6
C 33768,3 Print it
C 33771,6 Restore CHARS
C 33777,1 Restore the registers
C 33778,1 Restore BC
C 33779,1 Restore DE
C 33780,1 Restore HL
C 33781,1 Return
c 33782 Draw a tile in the map window
D 33782 Used by many routines. Prints characters 0 to 3 of the graphics that CHARS points at as a 2x2 block at a tile position in the map window (tile row r, column c is at character row 2r+1, column 2c+1, inside the border).
R 33782 I:#R33466 Tile position (row, column)
C 33782,3 HL=tile position
C 33785,2 H=2*column
C 33787,1 Add 1 for the border
C 33788,2 L=2*row
C 33790,1 Add 1 for the border
C 33791,3 Set the print position
C 33794,2 Character 0 (top left)
C 33796,3 Print it
C 33799,1 One column right
C 33800,3 Set the print position
C 33803,2 Character 1 (top right)
C 33805,3 Print it
C 33808,1 One column left
C 33809,1 One row down
C 33810,3 Set the print position
C 33813,2 Character 2 (bottom left)
C 33815,3 Print it
C 33818,1 One column right
C 33819,3 Set the print position
C 33822,2 Character 3 (bottom right)
C 33824,3 Print it
C 33827,1 Return
c 33828 Get the map address of a cell
D 33828 Used by many routines. The map at #R50000 is 80 cells wide and 50 high, one byte per cell.
R 33828 E Row (0-49)
R 33828 D Column (0-79)
R 33828 O:HL 50000+80*row+column
C 33828,9 HL=64*row
C 33837,1 A=column
C 33838,2 D=0, so DE=row
C 33840,2 B=16
C 33842,1 [LOO_1] Add the row 16 more times (HL=80*row)
C 33843,2 Loop back
C 33845,1 DE=column
C 33846,1 Add it
C 33847,3 DE=50000 (the map)
C 33850,1 Add it
C 33851,1 Return
c 33852 Draw the map window
D 33852 Used by many routines. Draws the 11x11 cells of the map whose top left corner is at the window origin (#R33464), a row at a time.
C 33852,4 DE=window origin
C 33856,3 HL=its map address
C 33859,3 Store it
C 33862,2 B=11 (rows)
C 33864,1 [OUTL] Save the counter
C 33865,3 A=tile row (0-10)
C 33868,3 Set the tile row
C 33871,2 A=0
C 33873,3 Start at tile column 0
C 33876,2 B=11 (columns)
C 33878,1 [INL] Save the counter
C 33879,3 HL=map pointer
C 33882,1 A=map code
C 33883,1 Move to the next cell
C 33884,3 Store the map pointer
C 33887,3 Draw the tile
C 33890,3 HL=tile position
C 33893,1 Move one column right
C 33894,3 Store it
C 33897,1 Restore the counter
C 33898,2 Loop back for all 11 columns
C 33900,3 HL=map pointer
C 33903,3 Move to the start of the next row (80-11=69 cells on)
C 33906,1 Point at the start of the next row
C 33907,3 Store the map pointer
C 33910,1 Restore the counter
C 33911,2 Loop back for all 11 rows
C 33913,1 Return
c 33914 Draw the map window a column at a time
D 33914 Used by the routine at #R34502 after the window has scrolled sideways. Draws the same 11x11 cells as #R33852, but column by column.
D 33914 Julian Gollop's own label for this routine was P2SCRN (see #LINK(Labels)(his names)).
C 33914,4 DE=window origin
C 33918,3 HL=its map address
C 33921,3 Store it
C 33924,2 B=11 (columns)
C 33926,1 [OUTL2] Save the counter
C 33927,3 A=tile column (0-10)
C 33930,3 Set the tile column
C 33933,2 A=0
C 33935,3 Start at tile row 0
C 33938,2 B=11 (rows)
C 33940,1 [INL2] Save the counter
C 33941,3 HL=map pointer
C 33944,1 A=map code
C 33945,3 DE=80
C 33948,1 Move down a row
C 33949,3 Store the map pointer
C 33952,3 Draw the tile
C 33955,3 HL=tile position
C 33958,1 Move one row down
C 33959,3 Store it
C 33962,1 Restore the counter
C 33963,2 Loop back for all 11 rows
C 33965,3 HL=map pointer
C 33968,3 DE=879 (11 rows less one cell)
C 33971,1 Clear the carry flag
C 33972,2 Move back to the top of the next column
C 33974,3 Store the map pointer
C 33977,1 Restore the counter
C 33978,2 Loop back for all 11 columns
C 33980,1 Return
b 33981 Cursor graphic
D 33981 Used by the routine at #R34556. Four characters: a square bracket in each corner of the tile.
D 33981 #HTML(<img class="tile" src="../images/cursor.png" alt="The cursor">)
D 33981 Julian Gollop's own label for this table was C1_DAT (see #LINK(Labels)(his names)).
B 33981,32,8
b 34013 Cursor variables
D 34013 Used by the cursor and keyboard routines.
D 34013 Julian Gollop's own label for the first variable here was K_STAT (see #LINK(Labels)(his names)).
B 34013,1,1 Information shown flag (1 while the cursor cell's information is on the panel)
B 34014,1,1 Cursor row in the map window (0-10, or a pixel row in fire mode)
B 34015,1,1 Cursor column in the map window (0-10, or a pixel column in fire mode)
W 34016,2,2 [CURDAT] Address of the cursor graphic
W 34018,2,2 [CURTEM] Previous cursor position
B 34020,1,1 Key code (from the ROM KEY-SCAN routine)
W 34021,2,2 [COUNT] Cursor flash timer
B 34023,1,1 [CURTYP] Cursor flash phase
c 34024 Read the keyboard once and handle the cursor
D 34024 Used by the routines at #R30646 and #R39196. Flashes the cursor (drawing it and then the map tile under it in turn, each for a while), scans the keyboard once, moves the cursor if a direction key is pressed (#R34193) and keeps the cursor cell information up to date (#R34112). After a cursor move the routine goes round again at once; otherwise it returns, with or without a key.
R 34024 O:#R34020 Key code (255 if no key is pressed)
C 34024,1 Save the registers
C 34025,1 Save BC
C 34026,1 Save DE
C 34027,1 Save HL
C 34028,3 [CURLOO] HL=cursor flash timer
C 34031,1 Count it down
C 34032,3 Store it
C 34035,2 Has it reached 0? (H+L is 0 only when both are 0, or when they add up to 256)
C 34037,2 Jump if not
C 34039,3 A=flash phase
C 34042,1 Is it 0?
C 34043,2 Jump if not
C 34045,3 Draw the cursor
C 34048,2 A=1
C 34050,3 Next phase: show the map tile
C 34053,3 Timer: 65,000 for the cursor
C 34056,3 Set it
C 34059,2 Jump forward
C 34061,3 [UNDO] Draw the map tile under the cursor
C 34064,2 A=0
C 34066,3 Next phase: show the cursor
C 34069,3 Timer: 51,000 for the tile
C 34072,3 Set it
C 34075,3 [CONT13] Scan the keyboard (ROM KEY-SCAN)
C 34078,1 A=key number
C 34079,3 Store it
C 34082,3 Move the cursor if a direction key is pressed
C 34085,3 Update the cursor cell information
C 34088,3 A='cursor moved' flag
C 34091,1 Has the cursor moved?
C 34092,2 Jump if not
C 34094,3 Timer 1: draw the cursor straight away
C 34097,3 Set it
C 34100,2 A=0
C 34102,3 Cursor phase
C 34105,2 Jump back to read the keyboard again
C 34107,1 [BAKKY] Restore the registers
C 34108,1 Restore DE
C 34109,1 Restore BC
C 34110,1 Restore AF
C 34111,1 Return
c 34112 Keep the cursor cell information up to date
D 34112 Used by the routine at #R34024. While the cursor moves, the information is cleared; when the cursor has stopped, the side panel shows what is in the cell under it (#R34662) and the turn controls. In fire mode only the clearing is done.
D 34112 Julian Gollop's own label for this routine was KS_CHK (see #LINK(Labels)(his names)).
C 34112,3 A='cursor moved' flag
C 34115,1 Has the cursor moved?
C 34116,2 Jump if so
C 34118,3 A=information shown flag
C 34121,1 Is the information already shown?
C 34122,1 Return if so
C 34123,2 A=1
C 34125,3 Set the flag
C 34128,3 A=fire mode flag
C 34131,1 Is the game in fire mode?
C 34132,1 Return if so
C 34133,3 Print the panel labels ("MAP:", "OBJECT:", "UNIT:", "OBJECT IN USE:")
C 34136,3 Show what is under the cursor
C 34139,3 Print position: row 17, column 24
C 34142,3 Set the message print position
C 34145,2 Attribute: cyan ink on black
C 34147,3 Set the print attribute
C 34150,2 Message 4 (the turn controls)
C 34152,3 Print it
C 34155,1 Return
C 34156,3 [PRESSD] A=information shown flag
C 34159,1 Is the information shown?
C 34160,1 Return if not
C 34161,3 A=fire mode flag
C 34164,1 Is the game in fire mode?
C 34165,2 Jump if so
C 34167,3 Print the panel labels again (rubbing out the information)
C 34170,2 [QUARK] B=160
C 34172,3 [LOO_6] Pause
C 34175,2 Loop back
C 34177,2 [NOGGY] A=0
C 34179,3 Clear the information shown flag
C 34182,1 Return
c 34183 Pause briefly
D 34183 Used by many routines. A delay loop of 255 DJNZ instructions (about a millisecond).
C 34183,1 Save BC
C 34184,2 B=255
C 34186,2 [LOO_4] Count down
C 34188,1 Restore BC
C 34189,1 Return
b 34190 Cursor movement flags
D 34190 Used by the routines at #R34193 to #R34502.
D 34190 Julian Gollop's own label for the first variable here was LR_SCR (see #LINK(Labels)(his names)).
B 34190,1,1 'Window scrolled sideways' flag
B 34191,1,1 'Cursor moved' flag
B 34192,1,1 'Diagonal move' flag
c 34193 Move the cursor if a direction key is pressed
D 34193 Used by the routine at #R34024. Outside fire mode the screen is updated at once (#R34502).
D 34193 Julian Gollop's own label for this routine was PRE_K (see #LINK(Labels)(his names)).
R 34193 A Key code
C 34193,3 Move the cursor
C 34196,3 A=fire mode flag
C 34199,1 Is the game in fire mode?
C 34200,1 Return if so
C 34201,3 A='cursor moved' flag
C 34204,1 Has the cursor moved?
C 34205,3 Update the screen if so
C 34208,1 Return
c 34209 Move the cursor for a direction key
D 34209 Used by the routines at #R34193 and #R38483. The eight keys around S move the cursor: Q, W and E up, A and D sideways, Z, X and C down. When the cursor is at the edge of the window, the window scrolls instead (as long as the map goes on).
R 34209 A Key code (from the ROM KEY-SCAN routine)
C 34209,10 Clear the movement flags
C 34222,2 Set 'diagonal move' flag to 0
C 34224,3 HL=cursor position
C 34227,3 Remember it as the previous position
C 34230,2 Is it D (key 22)?
C 34232,2 Jump if not
C 34234,3 Move right
C 34237,2 A=1
C 34239,3 Set the 'cursor moved' flag
C 34242,1 Return
C 34243,2 [NOT_R] Is it A (key 38)?
C 34245,2 Jump if not
C 34247,3 Move left
C 34250,2 A=1
C 34252,3 Set the 'cursor moved' flag
C 34255,1 Return
C 34256,2 [NOT_L] Is it W (key 29)?
C 34258,2 Jump if not
C 34260,3 Move up
C 34263,2 A=1
C 34265,3 Set the 'cursor moved' flag
C 34268,1 Return
C 34269,2 [NOT_U] Is it X (key 23)?
C 34271,2 Jump if not
C 34273,3 Move down
C 34276,2 A=1
C 34278,3 Set the 'cursor moved' flag
C 34281,1 Return
C 34282,2 [NOT_D] Is it E (key 21)?
C 34284,2 Jump if not
C 34286,3 Move up
C 34289,3 Move right
C 34292,2 A=1
C 34294,3 Set the 'cursor moved' flag
C 34297,2 A=1
C 34299,3 Set the 'diagonal move' flag
C 34302,1 Return
C 34303,2 [NOT_UR] Is it Q (key 37)?
C 34305,2 Jump if not
C 34307,3 Move up
C 34310,3 Move left
C 34313,2 A=1
C 34315,3 Set the 'cursor moved' flag
C 34318,2 A=1
C 34320,3 Set the 'diagonal move' flag
C 34323,1 Return
C 34324,2 [NOT_UL] Is it Z (key 31)?
C 34326,2 Jump if not
C 34328,3 Move down
C 34331,3 Move left
C 34334,2 A=1
C 34336,3 Set the 'cursor moved' flag
C 34339,2 A=1
C 34341,3 Set the 'diagonal move' flag
C 34344,1 Return
C 34345,2 [NOT_DL] Is it C (key 15)?
C 34347,1 Return if not
C 34348,3 Move down
C 34351,3 Move right
C 34354,2 A=1
C 34356,3 Set the 'cursor moved' flag
C 34359,2 A=1
C 34361,3 Set the 'diagonal move' flag
C 34364,1 Return
b 34365 Cursor limits
D 34365 Used by the routines at #R34368 to #R34502. In fire mode the limits become 167 and 8, because the cursor then moves a pixel at a time.
B 34365,1,1 'Window scrolled' flag
B 34366,1,1 Highest cursor position before the window scrolls (10)
B 34367,1,1 Lowest cursor position before the window scrolls (0)
c 34368 Move the cursor right
D 34368 Used by the routine at #R34209.
D 34368 Julian Gollop's own label for this routine was RIGHT (see #LINK(Labels)(his names)).
C 34368,3 HL=cursor position
C 34371,3 A=highest cursor position
C 34374,1 Is the cursor at the right of the window?
C 34375,2 Jump if not
C 34377,3 HL=window origin
C 34380,2 A=69
C 34382,1 Is the right edge of the map already in view?
C 34383,1 Return if so
C 34384,1 Move the window one column right
C 34385,3 Store the window origin
C 34388,2 A=1
C 34390,3 Set the 'window scrolled' flag
C 34393,2 A=1
C 34395,3 Set the 'window scrolled sideways' flag
C 34398,1 Return
C 34399,1 [NO_RSC] Move the cursor one column right
C 34400,3 Store the cursor position
C 34403,1 Return
c 34404 Move the cursor left
D 34404 Used by the routine at #R34209.
D 34404 Julian Gollop's own label for this routine was LEFT (see #LINK(Labels)(his names)).
C 34404,3 HL=cursor position
C 34407,3 A=lowest cursor position
C 34410,1 Is the cursor at the left of the window?
C 34411,2 Jump if not
C 34413,3 HL=window origin
C 34416,2 A=0
C 34418,1 Is the left edge of the map already in view?
C 34419,1 Return if so
C 34420,1 Move the window one column left
C 34421,3 Store the window origin
C 34424,2 A=1
C 34426,3 Set the 'window scrolled' flag
C 34429,2 A=1
C 34431,3 Set the 'window scrolled sideways' flag
C 34434,1 Return
C 34435,1 [NO_LSC] Move the cursor one column left
C 34436,3 Store the cursor position
C 34439,1 Return
c 34440 Move the cursor up
D 34440 Used by the routine at #R34209.
D 34440 Julian Gollop's own label for this routine was UP (see #LINK(Labels)(his names)).
C 34440,3 HL=cursor position
C 34443,3 A=lowest cursor position
C 34446,1 Is the cursor at the top of the window?
C 34447,2 Jump if not
C 34449,3 HL=window origin
C 34452,2 A=0
C 34454,1 Is the top edge of the map already in view?
C 34455,1 Return if so
C 34456,1 Move the window one row up
C 34457,3 Store the window origin
C 34460,2 A=1
C 34462,3 Set the 'window scrolled' flag
C 34465,1 Return
C 34466,1 [NO_USC] Move the cursor one row up
C 34467,3 Store the cursor position
C 34470,1 Return
c 34471 Move the cursor down
D 34471 Used by the routine at #R34209.
D 34471 Julian Gollop's own label for this routine was DOWN (see #LINK(Labels)(his names)).
C 34471,3 HL=cursor position
C 34474,3 A=highest cursor position
C 34477,1 Is the cursor at the bottom of the window?
C 34478,2 Jump if not
C 34480,3 HL=window origin
C 34483,2 A=39
C 34485,1 Is the bottom edge of the map already in view?
C 34486,1 Return if so
C 34487,1 Move the window one row down
C 34488,3 Store the window origin
C 34491,2 A=1
C 34493,3 Set the 'window scrolled' flag
C 34496,1 Return
C 34497,1 [NO_DSC] Move the cursor one row down
C 34498,3 Store the cursor position
C 34501,1 Return
c 34502 Update the screen after a cursor move
D 34502 Used by the routine at #R34193. If the window scrolled, it is redrawn (column by column after a sideways scroll) and the cursor drawn. Otherwise the cursor is drawn in its new place, the old cell is redrawn, and there is a short pause.
D 34502 Julian Gollop's own label for this routine was REPRIN (see #LINK(Labels)(his names)).
C 34502,3 A='window scrolled' flag
C 34505,1 Did the window scroll?
C 34506,2 Jump if not
C 34508,2 A=0
C 34510,3 Clear the flag
C 34513,3 A='window scrolled sideways' flag
C 34516,1 Was it a sideways scroll?
C 34517,2 Jump if not
C 34519,3 Draw the window column by column
C 34522,3 Draw the cursor
C 34525,1 Return
C 34526,3 [NORMAL] Draw the window
C 34529,3 Draw the cursor
C 34532,1 Return
C 34533,3 [NOT_SC] Draw the cursor
C 34536,2 B=80 (not used: the pause below sets B again)
C 34538,4 DE=window origin
C 34542,3 HL=previous cursor position
C 34545,3 Redraw the map tile there
C 34548,2 B=80
C 34550,3 [LOO_11] Pause
C 34553,2 Loop back
C 34555,1 Return
c 34556 Draw the cursor
D 34556 Used by many routines. In fire mode the box cursor is flashed instead (#R32906).
D 34556 Julian Gollop's own label for this routine was P_CURS (see #LINK(Labels)(his names)).
C 34556,3 A=fire mode flag
C 34559,1 Is the game in fire mode?
C 34560,3 Flash the box cursor instead if so
C 34563,3 HL=address of the cursor graphic
C 34566,3 Point CHARS at it
C 34569,2 Attribute: bright white ink on black
C 34571,3 Set the print attribute
C 34574,3 HL=cursor position
C 34577,3 Make it the tile position
C 34580,3 Draw the cursor
C 34583,1 Return
c 34584 Draw the map tile under the cursor
D 34584 Used by the routines at #R34024 and #R34502 (which uses the entry point at #R34598). In fire mode the box cursor is flashed instead (#R32906).
D 34584 The entry point at #R34598 draws the map tile for a tile position HL in the map window whose origin is DE.
D 34584 Julian Gollop's own label for this routine was UNPRIN (see #LINK(Labels)(his names)).
C 34584,3 A=fire mode flag
C 34587,1 Is the game in fire mode?
C 34588,3 Flash the box cursor instead if so
C 34591,4 DE=window origin
C 34595,3 HL=cursor position
N 34598 This entry point is used by the routine at #R34502.
C 34598,3 [UP2] Make it the tile position
C 34601,1 Add the window origin
C 34602,1 DE=cell
C 34603,3 HL=its map address
C 34606,1 A=map code
C 34607,3 Draw the tile
C 34610,1 Return
c 34611 Print the cursor information panel labels
D 34611 Used by many routines. Prints message 53 ("MAP:", "OBJECT:", "UNIT:", "OBJECT IN USE:" and the blank lines between them) down the right of the screen, which also rubs out whatever was there.
C 34611,1 Save the registers
C 34612,1 Save DE
C 34613,1 Save BC
C 34614,1 Save AF
C 34615,2 Attribute: bright green ink on black
C 34617,3 Set the print attribute
C 34620,3 Print position: row 0, column 24
C 34623,3 Set the message print position
C 34626,2 Message 53
C 34628,3 Print it
C 34631,1 Restore the registers
C 34632,1 Restore BC
C 34633,1 Restore DE
C 34634,1 Restore HL
C 34635,1 Return
c 34636 Clear the side panel
D 34636 Used by many routines. Prints message 54 (the unit panel's labels) in black ink on black paper, which blanks the panel.
C 34636,1 Save the registers
C 34637,1 Save DE
C 34638,1 Save BC
C 34639,1 Save AF
C 34640,2 A=0 (black ink on black paper)
C 34642,3 Set the print attribute
C 34645,3 Print position: row 0, column 24
C 34648,3 Set the message print position
C 34651,2 Message 54
C 34653,3 Print it (invisibly)
C 34656,1 Restore the registers
C 34657,1 Restore BC
C 34658,1 Restore DE
C 34659,1 Restore HL
C 34660,1 Return
b 34661 Map code under the cursor
D 34661 Set by the routines at #R25621 and #R34662.
B 34661,1,1
c 34662 Show what is under the cursor
D 34662 Used by the routines at #R30853 and #R34112. Prints the name of the terrain in the cell under the cursor beside 'MAP:', the object there beside 'OBJECT:', the unit beside 'UNIT:' and its object in use beside 'OBJECT IN USE:'.
C 34662,4 DE=cursor position
C 34666,3 HL=window origin
C 34669,2 Attribute: bright yellow ink on black
C 34671,3 Set the print attribute
C 34674,1 Add them
C 34675,1 DE=cell
C 34676,3 HL=its map address
C 34679,1 A=map code
C 34680,3 Store it
C 34683,2 Is it a unit?
C 34685,2 Jump if so
C 34687,2 Is it an object?
C 34689,2 Jump if so
C 34691,3 Print position: row 1, column 24 (beside 'MAP:')
C 34694,3 Print the terrain's name
C 34697,1 Return
C 34698,3 [CHR_DO] Print position: row 9, column 24 (beside 'UNIT:')
C 34701,3 Print the unit's name
C 34704,3 A=unit code
C 34707,3 Point IX at the unit's record
C 34710,3 A=unit's object in use
C 34713,3 Print position: row 14, column 24 (beside 'OBJECT IN USE:')
C 34716,3 Print the object's name
C 34719,3 A=map code under the unit
C 34722,2 Is it an object?
C 34724,2 Jump if not
C 34726,3 Print position: row 5, column 24 (beside 'OBJECT:')
C 34729,3 Print the object's name
C 34732,3 Collect the objects in the cell
C 34735,3 A=terrain under the objects
C 34738,3 [NOT_OB] Print position: row 1, column 24 (beside 'MAP:')
C 34741,3 Print the terrain's name
C 34744,1 Return
C 34745,3 [OBJ_DO] Collect the objects in the cell
C 34748,3 A=terrain under them
C 34751,3 Print position: row 1, column 24 (beside 'MAP:')
C 34754,3 Print the terrain's name
C 34757,3 A=object code
C 34760,3 Print position: row 5, column 24 (beside 'OBJECT:')
C 34763,3 Print the object's name
C 34766,1 Return
c 34767 Print the name of a map code
D 34767 Used by many routines. Looks up the message number for the map code in the table at #R44876 and prints it.
R 34767 A Map code
R 34767 HL Print position
C 34767,3 Set the message print position
C 34770,3 DE=map code
C 34773,3 Point at the name table
C 34776,1 Point at the entry for the map code
C 34777,1 A=message number
C 34778,3 Print the message
C 34781,1 Return
c 34782 Point IX at a unit's record
D 34782 Used by many routines. The unit records start at #R46600 and are 40 bytes long.
R 34782 A Unit code (200-254)
R 34782 O:IX Address of the unit's record (46600+40*(code-200))
C 34782,2 A=unit number (0-54)
C 34784,8 HL=32*unit number
C 34792,3 DE=unit number
C 34795,8 HL=40*unit number
C 34803,4 IX=46600
C 34807,1 DE=offset
C 34808,2 IX=address of the unit's record
C 34810,1 Return
c 34811 Point IX at an object type's record
D 34811 Used by many routines. The object type records start at #R61950 and are 16 bytes long.
R 34811 A Object code (146-174)
R 34811 O:IX Address of the record (61950+16*(code-146))
C 34811,2 A=object number
C 34813,7 HL=16*object number
C 34820,4 IX=61950
C 34824,1 DE=offset
C 34825,2 IX=address of the record
C 34827,1 Return
c 34828 Point IY at a terrain record
D 34828 Used by many routines. The terrain records start at #R62440 and are 10 bytes long.
R 34828 A Map code (0-145)
R 34828 O:IY Address of the record (62440+10*code)
C 34828,6 HL=8*code
C 34834,3 DE=code
C 34837,2 HL=10*code
C 34839,4 IY=62440
C 34843,1 DE=offset
C 34844,2 IY=address of the record
C 34846,1 Return
b 34847 Message printing variables
D 34847 Used by the routine at #R34852.
D 34847 Julian Gollop's own label for the first variable here was MESPOS (see #LINK(Labels)(his names)).
W 34847,2,2 Message text pointer
B 34849,1,1 [MESLEN] Message length
W 34850,2,2 Message print position (row, column)
c 34852 Print a message from table A
D 34852 Used by many routines. There are two message tables: table A (#R42923, 112 messages: names and the difficulty prompt) and table B (#R40667, 47 messages: panel text and game messages). Each entry is four bytes: the address of the text, its length and an unused 0. The text has no end marker, and '/' starts a new line at the column where the message began.
D 34852 The entry point at #R34857 prints a message from table B.
D 34852 Julian Gollop's own label for this routine was MPRINT (see #LINK(Labels)(his names)).
R 34852 A Message number
R 34852 I:#R34850 Print position (row, column)
R 34852 I:#R33471 Attribute
C 34852,3 DE=table A
C 34855,2 Jump forward
N 34857 This entry point is used by the routines at #R24956, #R30853, #R33087, #R34112, #R36390, #R36635, #R37174, #R37378, #R37517, #R37740, #R37965, #R38583, #R38807, #R39348, #R40370, #R41132, #R42086 and #R42321.
C 34857,3 DE=table B
C 34860,6 [CONT7] Point CHARS at the game's font (48944 is 256 bytes before #R49200, so character 32 is the first one there)
C 34866,5 HL=4*message number
C 34871,1 Point at the table entry
C 34872,1 E=low byte of the text address
C 34873,1 Move to the high byte
C 34874,1 D=high byte
C 34875,1 Move to the length
C 34876,1 A=length
C 34877,4 Store the text address
C 34881,3 Store the length
C 34884,3 HL=print position
C 34887,3 Make it the character print position
C 34890,1 B=length
C 34891,1 [LOO_7] Save the counter
C 34892,3 HL=text pointer
C 34895,1 A=next character
C 34896,1 Move the pointer on
C 34897,3 Store it
C 34900,2 Is it '/'?
C 34902,2 Jump if not
C 34904,3 HL=message print position
C 34907,1 Move down a row (back to the message's first column)
C 34908,3 Store it
C 34911,3 Make it the character print position
C 34914,2 Jump forward
C 34916,3 [NONEW] Print the character
C 34919,3 HL=print position
C 34922,1 Move one column right
C 34923,3 Store it
C 34926,1 [LOOBAK] Restore the counter
C 34927,2 Loop back for every character
C 34929,1 Return
t 34930 Messages 0 to 30 (table B)
D 34930 Used by the routine at #R34857. Panel text and game messages. A '/' starts a new line. The text is printed exactly as it is here, spelling and all (CANT, PROTEC:).
T 34930,20,20 Message 0
T 34950,26,26 Message 1
T 34976,46,46 Message 2
T 35022,33,33 Message 3
T 35055,62,45,17 Message 4
T 35117,98,45*2,8 Message 5
T 35215,116,45*2,26 Message 6
T 35331,8,8 Message 7
T 35339,6,6 Message 8
T 35345,6,6 Message 9
T 35351,7,7 Message 10
T 35358,2,2 Message 11
T 35360,5,5 Message 12
T 35365,6,6 Message 13
T 35371,4,4 Message 14
T 35375,5,5 Message 15
T 35380,6,6 Message 16
T 35386,2,2 Message 17
T 35388,5,5 Message 18
T 35393,54,45,9 Message 19
T 35447,54,45,9 Message 20
T 35501,107,45*2,17 Message 21
T 35608,22,22 Message 22
T 35630,8,8 Message 23
T 35638,17,17 Message 24
T 35655,29,29 Message 25
T 35684,28,28 Message 26
T 35712,8,8 Message 27
T 35720,8,8 Message 28
T 35728,12,12 Message 29
T 35740,17,17 Message 30
b 35757 Objects in the target cell
D 35757 Set by the routine at #R35811.
B 35757,1,1 Terrain under the objects
B 35758,40,8 Up to 20 (object code, ammunition) pairs
B 35798,2,2 Unused
W 35800,2,2 List pointer
W 35802,2,2 Object table pointer
B 35804,1,1 Row of the target cell
B 35805,1,1 Column of the target cell
B 35806,1,1 Code of the current unit
B 35807,1,1 Map code of the target cell (or the terrain under it)
B 35808,1,1 Movement cost
B 35809,1,1 Movement status (see #R30876)
B 35810,1,1 Number of objects in the cell
c 35811 Collect the objects in a cell
D 35811 Used by many routines. Objects lying on the map are kept in the object table at #R63900: 200 entries of five bytes (object code, row, column, terrain under the object, ammunition). The map itself shows only one of them (#R37049); this routine looks through the whole table for the objects in the target cell.
D 35811 Up to 20 objects are copied as (object code, ammunition) pairs into the list at #R35758, which has room for 20, and the terrain under them is put in #R35757. Only the first ten pairs of the list are cleared beforehand, and the routines that use the list look at no more than ten entries.
R 35811 I:#R34014 Cursor position (the target cell is worked out from it)
R 35811 O:#R35757 Terrain under the objects
R 35811 O:#R35758 List of (object, ammunition) pairs, ending with 0
R 35811 O:#R35810 Number of objects
C 35811,13 Clear the list at #R35758
C 35824,2 A=0
C 35826,3 No objects found yet
C 35829,3 Set the target cell from the cursor
C 35832,3 Point at the list
C 35835,3 Set the list pointer
C 35838,3 Point at the object table
C 35841,3 Set the table pointer
C 35844,2 B=200 (entries)
C 35846,1 Save the counter
C 35847,4 IX=table pointer
C 35851,3 A=object code
C 35854,1 Is the entry in use?
C 35855,2 Jump if not
C 35857,3 A=target row
C 35860,3 Is the object in that row?
C 35863,2 Jump if not
C 35865,3 A=target column
C 35868,3 Is the object in that column?
C 35871,2 Jump if not
C 35873,3 A=terrain under the object
C 35876,3 Store it
C 35879,3 HL=list pointer
C 35882,3 A=object code
C 35885,1 Add it to the list
C 35886,1 Move to the next byte
C 35887,3 A=object's ammunition
C 35890,1 Add it to the list
C 35891,1 Move to the next pair
C 35892,3 Store the list pointer
C 35895,3 A=number of objects found
C 35898,1 Count this one
C 35899,3 Store the count
C 35902,2 Has it reached 20?
C 35904,2 Jump if so (stop looking)
C 35906,3 Move to the next table entry
C 35909,2 IX=IX+DE
C 35911,4 Store the table pointer
C 35915,1 Restore the counter
C 35916,2 Loop back for all 200 entries
C 35918,1 Return
C 35919,1 Discard the counter
C 35920,1 Return
c 35921 Set the target cell from the cursor
D 35921 Used by many routines.
R 35921 O:#R35804 Row and column of the cell under the cursor
C 35921,4 DE=cursor position
C 35925,3 HL=window origin
C 35928,1 Add them
C 35929,3 Store the target cell
C 35932,1 Return
b 35933 Turn variables
D 35933 Used by many routines.
B 35933,1,1 Side whose turn it is (0 Raiders, 1 Operatives)
W 35934,2,2 Saved cursor position
W 35936,2,2 Saved window origin
W 35938,2,2 Map address of the current unit
B 35940,1,1 Number of sides (2)
W 35941,2,2 Map pointer for 'next unit' (#R35943)
c 35943 Select the next unit
D 35943 Used by the routine at #R30646 when N is pressed. Searches the map onwards from where the last search stopped for a unit of the current side with action points left, and centres the window on it. The search wraps round from the bottom right of the map to the top left and gives up after 4000 cells.
C 35943,3 BC=4000 (cells)
C 35946,1 Save the counter
C 35947,3 HL=map pointer
C 35950,1 Move to the next cell
C 35951,3 Store the pointer
C 35954,1 A=map code
C 35955,2 Is it a unit?
C 35957,2 Jump if not
C 35959,3 Point IX at the unit's record
C 35962,3 A=unit's side
C 35965,3 HL=side whose turn it is
C 35968,1 Is it on the current side?
C 35969,2 Jump if not
C 35971,3 A=unit's action points
C 35974,1 Has it any left?
C 35975,2 Jump if not
C 35977,3 HL=map pointer
C 35980,3 Get the unit's row and column
C 35983,3 Cursor at the top left of the window
C 35986,3 Set the cursor position
C 35989,3 Centre the window on the unit
C 35992,3 Show the cursor cell information
C 35995,1 Discard the counter
C 35996,3 Wait until no key is pressed
C 35999,1 Return
C 36000,3 HL=map pointer
C 36003,1 Clear the carry flag
C 36004,3 DE=53999 (the last cell)
C 36007,2 Is the pointer at the last cell?
C 36009,2 Jump if not
C 36011,3 HL=49999 (one before the first cell)
C 36014,3 Wrap round
C 36017,1 Restore the counter
C 36018,1 Count down
C 36019,1 A=high byte of the counter
C 36020,1 Is it 0?
C 36021,2 Jump back if not
C 36023,1 A=low byte of the counter
C 36024,1 Is it 0?
C 36025,2 Jump back if not
C 36027,1 Return
c 36028 Get the row and column of a map address
D 36028 Used by many routines.
R 36028 HL Map address
R 36028 O:#R35804 Row and column
C 36028,1 Clear the carry flag
C 36029,3 DE=50000
C 36032,2 HL=offset into the map
C 36034,3 DE=80 (cells in a row)
C 36037,2 B=0 (rows)
C 36039,2 Take away a row
C 36041,2 Jump if the result went below 0
C 36043,1 Count the row
C 36044,2 Jump back
C 36046,1 HL=column
C 36047,1 A=row
C 36048,3 Store the row
C 36051,1 A=column
C 36052,3 Store the column
C 36055,1 Return
b 36056 Action point allowance
D 36056 Used by the routine at #R24956 (twice the action points a unit gets for the turn).
B 36056,1,1
B 36057,2,2 Unused
c 36059 Check whether the unit under the cursor can be played
D 36059 Used by the routines at #R25621 and #R30694.
R 36059 I:#R34661 Map code of a unit
R 36059 O:F Zero flag reset if the unit is on the current side and has action points left
C 36059,3 A=unit code
C 36062,3 Point IX at the unit's record
C 36065,3 A=unit's side
C 36068,3 HL=side whose turn it is
C 36071,1 Is it on the current side?
C 36072,2 Jump if so
C 36074,1 Set the zero flag (no)
C 36075,1 Return
C 36076,3 A=unit's action points
C 36079,1 Has it any left?
C 36080,1 Return (zero flag set) if not
C 36081,2 A=1
C 36083,1 Reset the zero flag (yes)
C 36084,1 Return
c 36085 Restore the saved cursor position and window origin
D 36085 Used by many routines. Puts back the view saved by #R36098.
C 36085,3 HL=saved cursor position
C 36088,3 Restore it
C 36091,3 HL=saved window origin
C 36094,3 Restore it
C 36097,1 Return
c 36098 Save the cursor position and window origin
D 36098 Used by many routines. Also notes the map address of the cell under the cursor (the current unit's cell).
C 36098,3 HL=cursor position
C 36101,3 Save it
C 36104,4 DE=window origin
C 36108,4 Save it
C 36112,1 Add them
C 36113,1 DE=cell under the cursor
C 36114,3 HL=its map address
C 36117,3 Store it as the current unit's map address
C 36120,1 Return
c 36121 Centre the map window on the cursor
D 36121 Used by many routines. The window is moved so that the target cell is in its middle (or as near as the edges of the map allow), and the cursor is put on that cell.
D 36121 The entry point at #R36124 centres the window on the cell already in #R35804.
C 36121,3 Set the target cell from the cursor
N 36124 This entry point is used by the routines at #R25621, #R26258 and #R35943.
C 36124,3 HL=target cell
C 36127,1 A=column
C 36128,2 Is it 5 or more?
C 36130,3 Jump if so
C 36133,2 Otherwise use 5
C 36135,2 Is it less than 74?
C 36137,3 Jump if so
C 36140,2 Otherwise use 74
C 36142,2 Take away 5
C 36144,3 That is the window's left column
C 36147,1 B=left column
C 36148,1 A=target column
C 36149,1 Take away the left column
C 36150,3 That is the cursor column
C 36153,1 A=row
C 36154,2 Is it 5 or more?
C 36156,3 Jump if so
C 36159,2 Otherwise use 5
C 36161,2 Is it less than 44?
C 36163,3 Jump if so
C 36166,2 Otherwise use 44
C 36168,2 Take away 5
C 36170,3 That is the window's top row
C 36173,1 B=top row
C 36174,1 A=target row
C 36175,1 Take away the top row
C 36176,3 That is the cursor row
C 36179,3 Timer 1: draw the cursor straight away
C 36182,3 Set it
C 36185,2 A=0
C 36187,3 Cursor phase
C 36190,3 Draw the map window
C 36193,1 Return
c 36194 Put the current unit back where it started its move
D 36194 Used by the routines at #R25811, #R26258, #R31053 and #R38483. A unit may move through a friendly unit but may not stop on top of one. When a unit ends its control (or runs out of action points) while it stands on another unit, it is moved back to the cell and given back the action points it had when #R36259 last noted them.
R 36194 O:F Zero flag set
C 36194,4 IX=address of the current unit's record
C 36198,3 Set the target cell from the cursor
C 36201,4 DE=target cell
C 36205,3 HL=its map address (where the unit is now)
C 36208,4 DE=position noted by #R36259
C 36212,4 Move the window origin there (#R36121 puts it right below)
C 36216,3 A=map code under the unit
C 36219,1 Put it back in the cell
C 36220,3 HL=map address of the noted position
C 36223,1 A=map code there
C 36224,3 Remember it as the map code under the unit
C 36227,3 A=unit code
C 36230,1 Put the unit back in the noted cell
C 36231,3 Cursor at the top left of the window
C 36234,3 Set the cursor position
C 36237,3 A=action points noted
C 36240,3 Give them back
C 36243,3 Note the position and action points again
C 36246,3 Centre the window on the cursor
C 36249,3 Show the unit's action points and protection
C 36252,3 Wait until no key is pressed
C 36255,2 A=0
C 36257,1 Set the zero flag
C 36258,1 Return
c 36259 Note the current unit's position and action points
D 36259 Used by many routines, whenever the unit is not standing on another unit.
C 36259,3 Set the target cell from the cursor
C 36262,3 HL=target cell
C 36265,3 Note it
C 36268,4 IX=address of the current unit's record
C 36272,3 A=unit's action points
C 36275,3 Note them
C 36278,1 Return
b 36279 Noted position and action points
D 36279 Used by the routines at #R36194 and #R36259.
W 36279,2,2 Position (row, column)
B 36281,1,1 Action points
c 36282 Print a number
D 36282 Used by many routines. Prints a number from 0 to 255 in three character cells: one or two digits followed by spaces, or three digits. The entry point at #R36357 prints a two-digit number.
R 36282 A Number
R 36282 I:#R33468 Print position
C 36282,2 Is it less than 10?
C 36284,2 Jump if not
C 36286,2 A=digit
C 36288,3 Print it
C 36291,2 A=' '
C 36293,4 Move one column right
C 36297,3 Set the print position
C 36300,3 Print a space
C 36303,2 A=' '
C 36305,1 Move one column right
C 36306,3 Set the print position
C 36309,3 Print a space
C 36312,1 Return
C 36313,2 Is it less than 100?
C 36315,2 Jump if not
C 36317,3 Print the two digits
C 36320,1 Move one column right
C 36321,3 Set the print position
C 36324,2 A=' '
C 36326,3 Print a space
C 36329,1 Return
C 36330,2 Is it 200 or more?
C 36332,2 Jump if not
C 36334,2 Take away 200
C 36336,1 C=last two digits
C 36337,2 A='2'
C 36339,2 Jump forward
C 36341,2 Take away 100
C 36343,1 C=last two digits
C 36344,2 A='1'
C 36346,3 Print the hundreds digit
C 36349,3 HL=print position
C 36352,1 Move one column right
C 36353,3 Set the print position
C 36356,1 A=last two digits
C 36357,2 B=0 (tens)
C 36359,2 Is it less than 10?
C 36361,3 Jump if so
C 36364,2 Take away 10
C 36366,1 Count the ten
C 36367,2 Jump back
C 36369,1 C=units
C 36370,1 A=tens
C 36371,2 A=tens digit
C 36373,3 HL=print position
C 36376,3 Print it
C 36379,1 A=units
C 36380,2 A=units digit
C 36382,1 Move one column right
C 36383,3 Set the print position
C 36386,3 Print it
C 36389,1 Return
c 36390 Show the current unit's panel
D 36390 Used by many routines. Prints the unit's name, its morale and stamina as words, its action points and protection, the unit control keys, and WOUNDED! or BURDENED where they apply.
D 36390 Morale and stamina are shown as one of six words, picked by dividing the value (limited to 160) by 32: PANICKED, SCARED, AFRAID, NERVOUS, OK, GREAT for morale, and FEEBLE, WEAK, TIRED, TIRING, OK, GREAT for stamina.
C 36390,2 Attribute: bright green ink on black
C 36392,3 Set the print attribute
C 36395,3 Print position: row 0, column 24
C 36398,3 Set the message print position
C 36401,2 Message 5 (the labels "MORALE:", "STAMINA:", "ACTION POINTS:", "PROTEC:")
C 36403,3 Print it
C 36406,2 Attribute: bright white ink on black
C 36408,3 Set the print attribute
C 36411,3 A=unit code
C 36414,3 Print position: row 0, column 24
C 36417,3 Print the unit's name
C 36420,2 Attribute: cyan ink on black
C 36422,3 Set the print attribute
C 36425,3 Print position: row 11, column 24
C 36428,3 Set the message print position
C 36431,2 Message 6 (the unit control keys)
C 36433,3 Print it
C 36436,4 IX=address of the unit's record
C 36440,2 Attribute: bright yellow ink on black
C 36442,3 Set the print attribute
C 36445,3 Print position: row 3, column 24
C 36448,3 Set the message print position
C 36451,3 A=unit's morale
C 36454,2 Is it less than 160?
C 36456,2 Jump if so
C 36458,2 Otherwise use 160
C 36460,10 Divide by 32 (0-5)
C 36470,2 Messages 7 to 12 (PANICKED to GREAT)
C 36472,3 Print the morale word
C 36475,3 Print position: row 5, column 24
C 36478,3 Set the message print position
C 36481,3 A=unit's stamina
C 36484,2 Is it less than 160?
C 36486,2 Jump if so
C 36488,2 Otherwise use 160
C 36490,10 Divide by 32 (0-5)
C 36500,2 Messages 13 to 18 (FEEBLE to GREAT)
C 36502,3 Print the stamina word
C 36505,3 Print the action points and protection
C 36508,2 Attribute: flashing bright yellow ink on red
C 36510,3 Set the print attribute
C 36513,3 A=wounded flag
C 36516,1 Is the unit wounded?
C 36517,2 Jump if not
C 36519,3 Print position: row 11, column 24
C 36522,3 Set the message print position
C 36525,2 Message 27 ("WOUNDED!")
C 36527,3 Print it
C 36530,2 Attribute: 205 (flashing bright cyan ink on blue)
C 36532,3 Set the print attribute
C 36535,3 A=burdened flag
C 36538,1 Is the unit burdened?
C 36539,1 Return if not
C 36540,3 Print position: row 12, column 24
C 36543,3 Set the message print position
C 36546,2 Message 28 ("BURDENED")
C 36548,3 Print it
C 36551,1 Return
c 36552 Show the current unit's action points and protection
D 36552 Used by many routines. The protection shown is that of the terrain under the unit (byte 7 of its terrain record), or of the terrain under the objects if the unit stands on objects.
C 36552,3 Point CHARS at the game's font
C 36555,3 Set it
C 36558,4 IX=address of the unit's record
C 36562,2 Attribute: bright white ink on black
C 36564,3 Set the print attribute
C 36567,3 Print position: row 8, column 24
C 36570,3 Set the print position
C 36573,3 A=unit's action points
C 36576,3 Print them
C 36579,3 A=map code under the unit
C 36582,2 Is it an object?
C 36584,2 Jump if not
C 36586,3 Collect the objects in the cell
C 36589,3 A=terrain under them
C 36592,3 Point IY at the terrain's record
C 36595,3 Print position: row 10, column 24
C 36598,3 Set the print position
C 36601,3 A=terrain's protection
C 36604,3 Print it
C 36607,4 IY=0
C 36611,1 Return
c 36612 Divide A by B and round
D 36612 Used by many routines, mostly to work out an action cost as a fraction of a unit's maximum action points.
R 36612 A Dividend
R 36612 B Divisor
R 36612 O:C A/B rounded to the nearest whole number (halves round up)
C 36612,2 C=0
C 36614,1 Is A less than B?
C 36615,2 Jump if so
C 36617,1 Take B away
C 36618,1 Count it
C 36619,2 Jump back
C 36621,3 B=(B+1)/2
C 36624,1 Is the remainder less than half of B?
C 36625,1 Return if so
C 36626,1 Otherwise round up
C 36627,1 Return
b 36628 Inventory variables
D 36628 Used by the routines at #R31394, #R36635, #R37049 and #R37429.
W 36628,2,2 Inventory pointer
W 36630,2,2 Work variable
W 36632,2,2 Work variable
B 36634,1,1 Unused
c 36635 Change the object in use
D 36635 Used by the routine at #R38483 when O is pressed. Shows the object in use and the (up to) four objects the unit carries, and waits for a key:
D 36635 #LIST { 1 to 4 make that carried object the object in use. This costs a tenth of the unit's maximum action points (rounded) if nothing is in use, or a fifth if another object is in use. } { 0 puts the object in use away, for a tenth of the maximum action points. } { K returns without doing anything. } LIST#
D 36635 The object in use is not a separate thing: it is a copy of one of the carried objects (its code goes in byte 19 of the unit's record and its ammunition in byte 1), so choosing an object does not take it out of the inventory. Afterwards the unit's tile is changed to show the unit holding the object (#R36939). Units with bit 2 of their flags set (all the droids) cannot change their object.
C 36635,3 Draw the map window
C 36638,4 IX=address of the unit's record
C 36642,4 Can the unit change its object (bit 2 of its flags)?
C 36646,1 Return if not
C 36647,2 Attribute: bright green ink on black
C 36649,3 Set the print attribute
C 36652,3 Print position: row 0, column 24
C 36655,3 Set the message print position
C 36658,2 Message 19 ("OBJECT IN USE:", "Ammo:")
C 36660,3 Print it
C 36663,2 Attribute: bright cyan ink on black
C 36665,3 Set the print attribute
C 36668,2 Message 20 ("Which do you want to use? Press1-4 0=None K=Return")
C 36670,3 Print it
C 36673,2 Attribute: bright white ink on black
C 36675,3 Set the print attribute
C 36678,2 Message 21 ("(1)" to "(4)")
C 36680,3 Print it
C 36683,2 Attribute: bright yellow ink on black
C 36685,3 Set the print attribute
C 36688,3 Print position: row 2, column 24
C 36691,3 A=unit's object in use
C 36694,1 Is there one?
C 36695,2 Jump if not
C 36697,3 Print its name
C 36700,3 Print position: row 4, column 28
C 36703,3 Set the print position
C 36706,3 A=its ammunition
C 36709,3 Print it
C 36712,4 IX=address of the unit's record
C 36716,3 HL=same
C 36719,4 Point at the first carried object
C 36723,3 Store the inventory pointer
C 36726,3 Print position: row 13, column 24 (first slot's name)
C 36729,3 Store it
C 36732,3 Print position: row 12, column 27 (first slot's ammunition)
C 36735,3 Store it
C 36738,2 B=4 (slots)
C 36740,1 Save the counter
C 36741,3 HL=inventory pointer
C 36744,1 B=object code
C 36745,1 Move to its ammunition
C 36746,1 A=ammunition
C 36747,3 Store it
C 36750,1 Move to the next slot
C 36751,3 Store the inventory pointer
C 36754,1 A=object code
C 36755,1 Is the slot empty?
C 36756,2 Jump if so
C 36758,3 HL=name print position
C 36761,3 Print the object's name
C 36764,3 HL=ammunition print position
C 36767,3 Set the print position
C 36770,2 Attribute: white ink on black
C 36772,3 Set the print attribute
C 36775,3 A=ammunition
C 36778,3 Print it
C 36781,2 Attribute: bright yellow ink on black
C 36783,3 Set the print attribute
C 36786,3 HL=name print position
C 36789,4 Move down three rows
C 36793,3 Store it
C 36796,3 HL=ammunition print position
C 36799,1 Move down three rows
C 36800,3 Store it
C 36803,1 Restore the counter
C 36804,2 Loop back for all four slots
C 36806,3 Read the keyboard (ROM KEYBOARD routine): A=key code
C 36809,2 Is it 'K'?
C 36811,3 Jump if so (return)
C 36814,1 Is a key pressed?
C 36815,2 Jump back if not
C 36817,3 Store the key
C 36820,2 Is it '0'?
C 36822,2 Jump if not
C 36824,3 A=unit's maximum action points
C 36827,2 B=10
C 36829,3 C=a tenth of them
C 36832,1 B=cost
C 36833,3 Can the unit afford it?
C 36836,3 Jump if not
C 36839,2 A=0
C 36841,3 No ammunition in use
C 36844,3 No object in use
C 36847,3 Jump forward
C 36850,2 Is the key above '4'?
C 36852,2 Jump back if so
C 36854,2 Is it below '1'?
C 36856,2 Jump back if so
C 36858,3 Store the key
C 36861,2 B=10 (cost: a tenth of the action points)
C 36863,3 A=unit's object in use
C 36866,1 Is there one?
C 36867,2 Jump if not
C 36869,2 B=5 (cost: a fifth of the action points)
C 36871,3 A=unit's maximum action points
C 36874,3 C=cost
C 36877,1 B=cost
C 36878,3 Can the unit afford it?
C 36881,3 Jump if not
C 36884,2 Jump back if the carry flag is set (it never is here)
C 36886,3 A=key
C 36889,2 A=slot number (0-3)
C 36891,2 A=2*slot
C 36893,2 Add 21 (the first slot's offset in the record)
C 36895,3 DE=offset of the slot
C 36898,4 HL=address of the unit's record
C 36902,3 HL=address of the record
C 36905,1 Point at the slot
C 36906,1 A=object in the slot
C 36907,3 Make it the object in use
C 36910,1 Move to its ammunition
C 36911,1 A=ammunition
C 36912,3 Copy it to the object in use
C 36915,3 Make the 'object changed' sound (#R42615)
C 36918,3 Play a sound effect
C 36921,3 A=action points left
C 36924,3 Set the unit's action points
C 36927,3 Change the unit's tile to show the object
C 36930,3 Show the unit's panel
C 36933,3 Wait until no key is pressed
C 36936,2 A=255
C 36938,1 Return
c 36939 Change a unit's tile to show its object in use
D 36939 Used by many routines. Each unit code has its own entry in the tile graphic table at #R54000, and this routine points it at the right picture for the unit's type and the object in use, taken from the table at #R45132 (32 two-byte entries for each unit type: the first for no object, then one for each object code from 146 up).
C 36939,3 A=unit code
C 36942,3 DE=unit code
C 36945,3 HL=0
C 36948,3 HL=3*unit code
C 36951,3 DE=54000 (the tile graphic table)
C 36954,1 Point at the unit code's entry
C 36955,3 Store it
C 36958,4 IX=address of the unit's record
C 36962,3 A=unit's object in use
C 36965,1 Is there one?
C 36966,2 Jump if not (use entry 0)
C 36968,2 A=object code-145 (entries 1 up)
C 36970,3 DE=entry number
C 36973,3 A=unit's type
C 36976,9 HL=64*type
C 36985,2 Add 2*entry number
C 36987,3 DE=45132 (the unit graphics table)
C 36990,1 Point at the entry
C 36991,1 E=low byte of the graphic address
C 36992,1 Move to the high byte
C 36993,1 D=high byte
C 36994,3 HL=address of the unit code's tile entry
C 36997,1 Store the low byte
C 36998,1 Move to the high byte
C 36999,1 Store the high byte
C 37000,3 Draw the map window
C 37003,1 Return
c 37004 Find the terrain in the target cell
D 37004 Used by the routines at #R31394 and #R37174. Looks past any unit and objects in the target cell to the terrain underneath.
R 37004 I:#R35804 Row and column of the target cell
R 37004 O:#R35807 Map code of the terrain (0-145)
C 37004,4 DE=target cell
C 37008,3 HL=its map address
C 37011,1 A=map code
C 37012,2 Is it a unit?
C 37014,2 Jump if not
C 37016,3 Point IX at the unit's record
C 37019,3 A=map code under the unit
C 37022,2 Is it an object?
C 37024,2 Jump if so
C 37026,3 Store the terrain
C 37029,1 Return
C 37030,2 Is it an object?
C 37032,2 Jump if so
C 37034,3 Store the terrain
C 37037,1 Return
C 37038,3 Collect the objects in the cell
C 37041,3 A=terrain under them
C 37044,3 Store it
C 37047,1 Return
b 37048 Object shown in a cell
D 37048 Set by the routine at #R37049.
B 37048,1,1
c 37049 Choose the object to show in a cell
D 37049 Used by many routines after #R35811. Of the objects in the cell, the one shown on the map is the one with the highest obstruction (byte 10 of its record); when several share the highest obstruction, the first one in the list wins.
R 37049 I:#R35758 List of objects in the cell
R 37049 O:#R37048 Object to show (0 if there are none)
C 37049,3 Point at the list
C 37052,3 Set the pointer
C 37055,3 A=first object
C 37058,3 Start with it
C 37061,2 B=10 (list entries)
C 37063,1 Save the counter
C 37064,3 HL=pointer
C 37067,1 A=object code
C 37068,1 Is the entry empty?
C 37069,2 Jump if so
C 37071,3 Point IX at the object's record
C 37074,3 A=its obstruction
C 37077,3 Store it
C 37080,3 A=object chosen so far
C 37083,3 Point IX at its record
C 37086,3 A=obstruction of the object chosen so far
C 37089,3 HL=obstruction of this object
C 37092,1 Is this object's obstruction higher?
C 37093,2 Jump if so
C 37095,3 HL=pointer
C 37098,2 Move to the next pair
C 37100,3 Store the pointer
C 37103,1 Restore the counter
C 37104,2 Loop back for all ten entries
C 37106,1 Return
C 37107,3 HL=pointer
C 37110,1 A=this object
C 37111,3 Choose it instead
C 37114,2 Jump back
b 37116 Object being moved
D 37116 Used by the routines that put objects down and pick them up.
B 37116,1,1 Object code
B 37117,1,1 Ammunition
c 37118 Put an object in the object table
D 37118 Used by the routines at #R31394 and #R37174. Puts the object in #R37116 (with the ammunition in #R37117) into the first free entry of the object table at #R63900, at the target cell and with the terrain in #R35807 under it. If all 200 entries are in use, the object simply disappears.
C 37118,3 Point at the object table
C 37121,3 Set the table pointer
C 37124,2 B=200 (entries)
C 37126,1 Save the counter
C 37127,3 HL=table pointer
C 37130,1 A=object code
C 37131,1 Is the entry free?
C 37132,2 Jump if not
C 37134,3 A=object code to put down
C 37137,1 Store it
C 37138,1 Move to the row
C 37139,3 A=target row
C 37142,1 Store it
C 37143,1 Move to the column
C 37144,3 A=target column
C 37147,1 Store it
C 37148,1 Move to the terrain byte
C 37149,3 A=terrain in the cell
C 37152,1 Store it
C 37153,1 Move to the ammunition byte
C 37154,3 A=ammunition
C 37157,1 Store it
C 37158,1 Restore the counter
C 37159,1 Return
C 37160,3 HL=table pointer
C 37163,3 Move to the next entry
C 37166,1 Point at the next entry
C 37167,3 Store the table pointer
C 37170,1 Restore the counter
C 37171,2 Loop back for all 200 entries
C 37173,1 Return
c 37174 Drop the object in use
D 37174 Used by the routine at #R38483 when M is pressed. The unit puts down its object in use in its own cell. It costs a tenth of the unit's maximum action points (rounded). There must be room in the cell (#R37429): fewer than ten objects, and their total bulk with the new object less than 21; otherwise the message 'NO ROOM TO DROP OBJECT' appears and nothing happens (the action points are not spent).
D 37174 The object leaves the inventory (#R37317), the cell's displayed object is chosen again (#R37049), and the unit's tile and burden are updated. Units with bit 1 of their flags set (all the droids) cannot drop or pick up objects.
R 37174 O:A 255 if the object was dropped, 250 if not
C 37174,3 Draw the map window
C 37177,4 IX=address of the unit's record
C 37181,4 Can the unit drop objects (bit 1 of its flags)?
C 37185,1 Return if not
C 37186,3 A=unit's object in use
C 37189,1 Is there one?
C 37190,2 Jump if not
C 37192,3 It is the object to put down
C 37195,2 B=10
C 37197,3 A=unit's maximum action points
C 37200,3 C=a tenth of them
C 37203,1 B=cost
C 37204,3 Can the unit afford it?
C 37207,2 Jump if so
C 37209,3 Show the unit's panel
C 37212,2 Jump forward
C 37214,3 Is there room in the cell?
C 37217,2 Jump if so
C 37219,3 Clear the side panel
C 37222,2 Attribute: bright white ink on black
C 37224,3 Set the print attribute
C 37227,3 Print position: row 0, column 24
C 37230,3 Set the message print position
C 37233,2 Message 22 ("NO ROOM TO DROP OBJECT")
C 37235,3 Print it
C 37238,2 B=255
C 37240,12 Pause
C 37252,2 Loop back
C 37254,3 Show the unit's panel
C 37257,2 Jump forward
C 37259,4 IX=address of the unit's record
C 37263,3 A=ammunition in the object in use
C 37266,3 It is the ammunition of the object to put down
C 37269,3 Find the terrain in the unit's cell
C 37272,3 Put the object in the object table
C 37275,3 Collect the objects in the cell
C 37278,3 Choose the object to show
C 37281,3 Take the object out of the inventory
C 37284,3 A=object to show
C 37287,3 Make it the map code under the unit
C 37290,3 A=action points left
C 37293,3 Set the unit's action points
C 37296,3 Change the unit's tile (it now holds nothing)
C 37299,3 Check whether the unit is still burdened
C 37302,3 Show the unit's panel
C 37305,3 Make the 'object dropped' sound (#R42563)
C 37308,3 Play a sound effect
C 37311,2 A=255
C 37313,1 Return
C 37314,2 A=250
C 37316,1 Return
c 37317 Take the object in use out of the inventory
D 37317 Used by the routine at #R37174. Finds the first slot holding the object in use with the same ammunition, empties it, and clears the object in use.
C 37317,3 HL=address of the unit's record
C 37320,4 IX=same
C 37324,4 Point at the first slot
C 37328,3 Store the pointer
C 37331,2 B=4 (slots)
C 37333,1 Save the counter
C 37334,3 A=object in use
C 37337,3 HL=pointer
C 37340,1 Is it in this slot?
C 37341,2 Jump if not
C 37343,1 Move to the slot's ammunition
C 37344,3 A=ammunition of the object in use
C 37347,1 Does it match?
C 37348,2 Jump if not
C 37350,2 Empty the ammunition byte
C 37352,1 Back to the object byte
C 37353,2 Empty the slot
C 37355,2 A=0
C 37357,3 No object in use
C 37360,3 No ammunition in use
C 37363,1 Restore the counter
C 37364,1 Return
C 37365,3 HL=pointer
C 37368,2 Move to the next slot
C 37370,3 Store the pointer
C 37373,1 Restore the counter
C 37374,2 Loop back for all four slots
C 37376,1 Return
b 37377 Action points left after an action
D 37377 Set by the routine at #R37378.
B 37377,1,1
c 37378 Check whether the current unit can afford an action
D 37378 Used by many routines. If the unit has fewer action points than the cost, the message 'NOT ENOUGH ACTION POINTS' is shown for a moment. Note that the action points are not taken away here: the caller does that afterwards with the value left in #R37377.
R 37378 B Cost in action points
R 37378 IX Address of the unit's record
R 37378 O:#R37377 Action points left after paying the cost
R 37378 O:F Zero flag set if the unit cannot afford it
C 37378,3 A=unit's action points
C 37381,1 Has it enough?
C 37382,2 Jump if so
C 37384,3 Clear the side panel
C 37387,3 Print position: row 0, column 24
C 37390,3 Set the message print position
C 37393,2 Attribute: bright white ink on black
C 37395,3 Set the print attribute
C 37398,2 Message 1 ("NOT ENOUGH ACTION POINTS")
C 37400,3 Print it
C 37403,2 B=255
C 37405,12 Pause
C 37417,2 Loop back
C 37419,1 Set the zero flag (no)
C 37420,1 Return
C 37421,1 A=action points left
C 37422,3 Store them
C 37425,2 A=1
C 37427,1 Reset the zero flag (yes)
C 37428,1 Return
c 37429 Check whether there is room to drop an object
D 37429 Used by the routine at #R37174. There is room if the cell holds fewer than ten objects and their total bulk (byte 9 of each object's record), including the object being dropped, is less than 21.
R 37429 I:#R37116 Object being dropped
R 37429 O:F Zero flag reset if there is room
C 37429,3 Collect the objects in the cell
C 37432,3 Point at the list
C 37435,3 Set the pointer
C 37438,2 A=0
C 37440,3 Total bulk 0
C 37443,3 Number of objects 0
C 37446,2 B=10 (list entries)
C 37448,1 Save the counter
C 37449,3 HL=pointer
C 37452,1 A=object code
C 37453,1 Is the entry empty?
C 37454,2 Jump if so
C 37456,3 HL=number of objects
C 37459,1 Count this one
C 37460,3 Point IX at the object's record
C 37463,3 A=its bulk
C 37466,3 HL=total bulk
C 37469,1 Add it
C 37470,1 Store the total
C 37471,3 HL=pointer
C 37474,2 Move to the next pair
C 37476,3 Store the pointer
C 37479,1 Restore the counter
C 37480,2 Loop back for all ten entries
C 37482,3 A=number of objects
C 37485,2 Are there ten already?
C 37487,2 Jump if so (no room)
C 37489,3 A=object being dropped
C 37492,3 Point IX at its record
C 37495,3 A=its bulk
C 37498,3 HL=total bulk
C 37501,1 Add it
C 37502,2 Is the total 21 or more?
C 37504,2 Jump if so (no room)
C 37506,2 A=255
C 37508,1 Reset the zero flag (room)
C 37509,1 Return
C 37510,2 A=0
C 37512,1 Set the zero flag (no room)
C 37513,1 Return
b 37514 Pick-up list variables
D 37514 Used by the routines at #R37517 and #R37965.
B 37514,1,1 Number of the next object in the list (1 up)
W 37515,2,2 List pointer
c 37517 List the objects that can be picked up
D 37517 Used by the routine at #R37965. Shows up to seven of the objects in the unit's cell, numbered from 1, each with its ammunition, and then 'Press1-n' where n is the number of objects.
C 37517,3 Draw the map window
C 37520,2 Attribute: bright cyan ink on black
C 37522,3 Set the print attribute
C 37525,3 Print position: row 0, column 24
C 37528,3 Set the message print position
C 37531,2 Message 24 ("Press1- K=Return")
C 37533,3 Print it
C 37536,3 Point at the list of objects in the cell
C 37539,3 Set the list pointer
C 37542,2 A=1
C 37544,3 Start numbering at 1
C 37547,3 Print position: row 3, column 24
C 37550,3 Store it
C 37553,2 B=7 (at most seven objects)
C 37555,1 Save the counter
C 37556,3 HL=list pointer
C 37559,1 A=object code
C 37560,1 Is the list finished?
C 37561,2 Jump if so
C 37563,3 Point IX at the object's record
C 37566,2 Attribute: bright green ink on black
C 37568,3 Set the print attribute
C 37571,3 HL=print position
C 37574,3 Set the message print position
C 37577,2 Message 23 ("( ):")
C 37579,3 Print it
C 37582,3 HL=print position
C 37585,3 One column right (inside the brackets)
C 37588,1 Move the print position one column right
C 37589,3 Set the print position
C 37592,3 HL=number of the object
C 37595,1 A=number
C 37596,1 Count it
C 37597,2 A=digit
C 37599,3 Print it
C 37602,3 HL=list pointer
C 37605,1 Move to the ammunition
C 37606,1 A=ammunition
C 37607,3 HL=print position
C 37610,3 Four columns right
C 37613,1 Move the print position four columns right
C 37614,3 Set the print position
C 37617,3 Print the ammunition
C 37620,2 Attribute: bright yellow ink on black
C 37622,3 Set the print attribute
C 37625,3 HL=list pointer
C 37628,1 A=object code
C 37629,2 Move to the next pair
C 37631,3 Store the list pointer
C 37634,3 HL=print position
C 37637,1 Move down a row
C 37638,3 Set the message print position
C 37641,2 Move down two more rows
C 37643,3 Store the print position
C 37646,3 HL=message print position
C 37649,3 Print the object's name
C 37652,1 Restore the counter
C 37653,2 Loop back for up to seven objects
C 37655,2 Jump forward
C 37657,1 Discard the counter
C 37658,2 Attribute: bright cyan ink on black
C 37660,3 Set the print attribute
C 37663,3 Print position: row 0, column 31 (after 'Press1-')
C 37666,3 Set the print position
C 37669,3 A=number of the next object
C 37672,2 A=digit of the last object's number
C 37674,3 Print it
C 37677,1 Return
c 37678 Take an object out of the object table
D 37678 Used by the routine at #R37965. Removes the first entry for the object in #R37116 with the ammunition in #R37117 at the target cell.
C 37678,3 Point at the object table
C 37681,3 Set the table pointer
C 37684,2 B=200 (entries)
C 37686,1 Save the counter
C 37687,3 HL=table pointer
C 37690,3 A=object code wanted
C 37693,1 Is this it?
C 37694,2 Jump if not
C 37696,1 Move to the row
C 37697,3 A=target row
C 37700,1 Does it match?
C 37701,2 Jump if not
C 37703,1 Move to the column
C 37704,3 A=target column
C 37707,1 Does it match?
C 37708,2 Jump if not
C 37710,2 Move to the ammunition
C 37712,3 A=ammunition wanted
C 37715,1 Does it match?
C 37716,2 Jump if not
C 37718,3 HL=table pointer
C 37721,2 Free the entry
C 37723,1 Restore the counter
C 37724,1 Return
C 37725,1 Restore the counter
C 37726,3 HL=table pointer
C 37729,3 Move to the next entry
C 37732,1 Point at the next entry
C 37733,3 Store the table pointer
C 37736,2 Loop back for all 200 entries
C 37738,1 Return
b 37739 Total weight carried
D 37739 Set by the routine at #R37804.
B 37739,1,1
c 37740 Check whether the current unit has a free inventory slot
D 37740 Used by the routine at #R37965. If all four slots are full, the message 'YOU ALREADY CARRY FOUR THINGS' is shown for a moment.
R 37740 O:F Zero flag set if all four slots are full
C 37740,3 HL=address of the unit's record
C 37743,4 IX=same
C 37747,4 Point at the first slot
C 37751,2 B=4 (slots)
C 37753,1 A=object in the slot
C 37754,1 Is the slot empty?
C 37755,2 Jump if so
C 37757,2 Move to the next slot
C 37759,2 Loop back for all four slots
C 37761,3 Clear the side panel
C 37764,2 Attribute: bright white ink on black
C 37766,3 Set the print attribute
C 37769,3 Print position: row 0, column 24
C 37772,3 Set the message print position
C 37775,2 Message 25 ("YOU ALREADY CARRY FOUR THINGS")
C 37777,3 Print it
C 37780,2 B=255
C 37782,12 Pause
C 37794,2 Loop back
C 37796,1 Set the zero flag (no free slot)
C 37797,1 Return
C 37798,2 A=255
C 37800,1 Reset the zero flag (a free slot)
C 37801,1 Return
w 37802 Address of the current unit's record
D 37802 Used by many routines.
W 37802,2,2
c 37804 Work out the total weight the current unit carries
D 37804 Used by the routines at #R37853 and #R37888. Adds up the weights (byte 8 of each object's record) of the four carried objects. The object in use is one of them, so it is not counted twice.
R 37804 O:#R37739 Total weight
R 37804 O:IX Address of the unit's record
C 37804,2 A=0
C 37806,3 Start the total at 0
C 37809,3 HL=address of the unit's record
C 37812,4 Point at the first slot
C 37816,3 Store the pointer
C 37819,2 B=4 (slots)
C 37821,1 Save the counter
C 37822,3 HL=pointer
C 37825,1 A=object in the slot
C 37826,2 Move to the next slot
C 37828,3 Store the pointer
C 37831,1 Is the slot empty?
C 37832,2 Jump if so
C 37834,3 Point IX at the object's record
C 37837,3 A=its weight
C 37840,3 HL=total weight
C 37843,1 Add it
C 37844,1 Store the total
C 37845,1 Restore the counter
C 37846,2 Loop back for all four slots
C 37848,4 IX=address of the unit's record
C 37852,1 Return
c 37853 Check whether the current unit can lift an object
D 37853 Used by the routine at #R37965. A unit can pick up an object if the total weight it would then carry is less than twice its strength (byte 17 of its record). Above its strength it is burdened (#R37888) but can still carry the load.
R 37853 I:#R37116 Object to pick up
R 37853 O:F Zero flag set if the unit can lift it
C 37853,3 Work out the total weight carried
C 37856,3 A=object to pick up
C 37859,3 Point IX at its record
C 37862,3 A=its weight
C 37865,3 HL=total weight carried
C 37868,1 Add it
C 37869,4 IX=address of the unit's record
C 37873,3 B=unit's strength
C 37876,2 Double it
C 37878,1 Is the new total less than twice the strength?
C 37879,2 Jump if so
C 37881,2 A=1
C 37883,1 Reset the zero flag (too heavy)
C 37884,1 Return
C 37885,1 Set the zero flag (it can be lifted)
C 37886,1 Return
b 37887 Burdened flag
D 37887 Set by the routine at #R37888. A burdened unit pays double for every move (#R30876).
B 37887,1,1
c 37888 Check whether the current unit is burdened
D 37888 Used by many routines. A unit is burdened if the total weight it carries is at least its strength (byte 17 of its record).
R 37888 O:#R37887 1 if the unit is burdened, 0 if not
C 37888,3 Work out the total weight carried
C 37891,3 A=total weight
C 37894,3 Is it less than the unit's strength?
C 37897,2 Jump if not
C 37899,1 A=0
C 37900,3 Not burdened
C 37903,1 Return
C 37904,2 A=1
C 37906,3 Burdened
C 37909,1 Return
c 37910 Put the object being picked up into a free inventory slot
D 37910 Used by the routine at #R37965. The object (and its ammunition) goes into the first empty slot and also becomes the object in use.
C 37910,3 HL=address of the unit's record
C 37913,4 IX=same
C 37917,4 Point at the first slot
C 37921,3 Store the pointer
C 37924,2 B=4 (slots)
C 37926,1 Save the counter
C 37927,3 HL=pointer
C 37930,1 A=object in the slot
C 37931,2 Move to the next slot
C 37933,3 Store the pointer
C 37936,1 Is the slot empty?
C 37937,2 Jump if not
C 37939,3 HL=pointer
C 37942,1 Back to the empty slot's ammunition byte
C 37943,3 A=ammunition of the object
C 37946,1 Store it in the slot
C 37947,3 Make it the ammunition in use
C 37950,1 Back to the empty slot's object byte
C 37951,3 A=object code
C 37954,1 Store it in the slot
C 37955,3 Make it the object in use
C 37958,1 Restore the counter
C 37959,1 Return
C 37960,1 Restore the counter
C 37961,2 Loop back for all four slots
C 37963,1 Return
b 37964 Terrain under the objects being picked up
D 37964 Used by the routine at #R37965.
B 37964,1,1
c 37965 Pick up an object
D 37965 Used by the routine at #R38483 when P is pressed. Lists the objects in the unit's cell (#R37517) and waits for a number key (or K to cancel). Picking up an object:
D 37965 #LIST { needs a free inventory slot (#R37740), } { costs a quarter of the unit's maximum action points (rounded), } { and is refused with 'OBJECT IS TOO HEAVY TO CARRY' if the total weight would reach twice the unit's strength (#R37853). } LIST#
D 37965 The object goes into the inventory and becomes the object in use (#R37910), and leaves the object table (#R37678). The cell then shows the next object chosen by #R37049, or the terrain if no objects are left. Units with bit 1 of their flags set (all the droids) cannot pick up objects.
C 37965,4 IX=address of the unit's record
C 37969,4 Can the unit pick up objects (bit 1 of its flags)?
C 37973,1 Return if not
C 37974,3 Collect the objects in the cell
C 37977,3 A=terrain under them
C 37980,3 Store it
C 37983,3 A=first object
C 37986,1 Are there any?
C 37987,1 Return if not
C 37988,3 Clear the side panel
C 37991,3 List the objects
C 37994,3 Read the keyboard (ROM KEYBOARD routine): A=key code
C 37997,2 Is it 'K'?
C 37999,3 Jump if so
C 38002,2 Is it below '1'?
C 38004,2 Jump back if so
C 38006,3 HL=number after the last object listed
C 38009,2 A=number pressed
C 38011,1 Is it one of the numbers listed?
C 38012,2 Jump back if not
C 38014,1 A=list entry (0 up)
C 38015,5 DE=2*entry
C 38020,3 Point at the list
C 38023,1 Point at the chosen pair
C 38024,1 A=object code
C 38025,3 It is the object to pick up
C 38028,1 Move to the ammunition
C 38029,1 A=ammunition
C 38030,3 Store it
C 38033,3 Has the unit a free slot?
C 38036,3 Jump if not
C 38039,3 A=unit's maximum action points
C 38042,2 B=4
C 38044,3 C=a quarter of them
C 38047,1 B=cost
C 38048,3 Can the unit afford it?
C 38051,3 Jump if not
C 38054,3 Can the unit lift the object?
C 38057,4 IX=address of the unit's record
C 38061,2 Jump if so
C 38063,3 Clear the side panel
C 38066,2 Attribute: bright white ink on black
C 38068,3 Set the print attribute
C 38071,3 Print position: row 0, column 24
C 38074,3 Set the message print position
C 38077,2 Message 26 ("OBJECT IS TOO HEAVY TO CARRY")
C 38079,3 Print it
C 38082,2 B=255
C 38084,12 Pause
C 38096,2 Loop back
C 38098,2 Jump forward
C 38100,3 Put the object in a free slot and in use
C 38103,3 Check whether the unit is now burdened
C 38106,3 Take the object out of the object table
C 38109,3 Collect the objects left in the cell
C 38112,3 Choose the object to show
C 38115,3 Make the 'object picked up' sound (#R42573)
C 38118,3 Play a sound effect
C 38121,4 IX=address of the unit's record
C 38125,3 A=object to show
C 38128,3 Make it the map code under the unit
C 38131,1 Are there any objects left?
C 38132,2 Jump if so
C 38134,3 A=terrain under the objects
C 38137,3 Make it the map code under the unit
C 38140,3 A=action points left
C 38143,3 Set the unit's action points
C 38146,3 Show the unit's panel
C 38149,3 Change the unit's tile to show the object
C 38152,3 Wait until no key is pressed
C 38155,2 A=255
C 38157,1 Return
c 38158 Check whether the current unit is wounded
D 38158 Used by many routines. A unit is wounded if its constitution (byte 9) is below its wound threshold (byte 10). A wounded unit gets half its action points at the start of each turn (#R24956).
R 38158 O:#R38182 1 if the unit is wounded, 0 if not
C 38158,4 IX=address of the unit's record
C 38162,3 A=unit's constitution
C 38165,3 Is it below the wound threshold?
C 38168,2 Jump if so
C 38170,2 A=0
C 38172,3 Not wounded
C 38175,1 Return
C 38176,2 A=1
C 38178,3 Wounded
C 38181,1 Return
b 38182 Wounded flag
D 38182 Set by the routine at #R38158.
B 38182,1,1
t 38183 Messages 34 to 41 (table B)
D 38183 Used by the routine at #R34857. The fire mode panel and its messages.
T 38183,117,45*2,27 Message 34
T 38300,82,47,35 Message 35
T 38382,19,19 Message 36
T 38401,17,17 Message 37
T 38418,17,17 Message 38
T 38435,17,17 Message 39
T 38452,15,15 Message 40
T 38467,16,16 Message 41
c 38483 Carry out one key press for the selected unit
D 38483 Used by the routine at #R30694 while a unit is selected. The keys are:
D 38483 #TABLE(default) { =h Key | =h Action } { O | Change the object in use (#R36635) } { M | Drop the object in use (#R37174) } { P | Pick up an object (#R37965) } { F | Fire mode (#R39196) } { L | Load the weapon (#R40370) } { I | Show the unit's details (#R42076) } { K | End the unit's control } { Q W E A D Z X C | Move, open a door, attack or use a special object (#R41744) } TABLE#
D 38483 None of the first six works while the unit is passing through (standing on) another unit. If K is pressed then, the unit is first put back where it started its move (#R36194).
R 38483 O:F Zero flag reset if the unit's control should end
C 38483,3 Scan the keyboard (ROM KEY-SCAN)
C 38486,1 A=key number
C 38487,3 Store it
C 38490,4 IX=address of the unit's record
C 38494,3 A=map code under the unit
C 38497,2 Is the unit standing on another unit?
C 38499,3 A=key number
C 38502,2 Jump if so (only K and the direction keys work)
C 38504,2 Is it O (key 26)?
C 38506,3 Change the object in use if so
C 38509,2 Is it M (key 16)?
C 38511,3 Drop the object in use if so
C 38514,2 Is it P (key 34)?
C 38516,3 Pick up an object if so
C 38519,2 Is it F (key 14)?
C 38521,3 Enter fire mode if so
C 38524,2 Is it L (key 25)?
C 38526,3 Load the weapon if so
C 38529,2 Is it I (key 18)?
C 38531,3 Show the unit's details if so
C 38534,2 Is it K (key 17)?
C 38536,2 Jump if not
C 38538,4 IX=address of the unit's record
C 38542,3 A=map code under the unit
C 38545,2 Is the unit standing on another unit?
C 38547,3 Put it back where it started its move if so
C 38550,2 A=1
C 38552,1 Reset the zero flag (end the unit's control)
C 38553,1 Return
C 38554,3 A=key number
C 38557,3 Move the cursor if it is a direction key
C 38560,3 A='cursor moved' flag
C 38563,1 Was it a direction key?
C 38564,3 Jump if not
C 38567,3 Set the target cell (the cell the cursor has moved to)
C 38570,4 DE=target cell
C 38574,3 HL=its map address
C 38577,3 Store it
C 38580,3 Check for a special object in use, then try to move
c 38583 Open a door or try to move into the target cell
D 38583 Used by the routines at #R38483, #R38962 and #R41744 (the first two jump to the shared endings at #R38663, #R38709 and #R38730). Some terrain can be opened with an object: if the target cell's terrain record names an object (byte 8) and the unit's object in use is that object, the terrain is replaced by the map code in byte 9 (an open door) for a quarter of the unit's maximum action points. See #LINK(Objects#keys)(the objects page) for the doors and keys.
D 38583 Otherwise the move is checked (#R30876): an enemy in the cell is attacked (#R38807), impassable terrain is attacked (#R38962), a possible move is made (#R31053), and anything else shows a message for a moment.
C 38583,3 HL=map address of the target cell
C 38586,1 A=map code there
C 38587,2 Is it a unit or an object?
C 38589,2 Jump if so
C 38591,3 Point IY at its terrain record
C 38594,3 A=object that opens the terrain
C 38597,1 Can it be opened?
C 38598,2 Jump if not
C 38600,4 IX=address of the unit's record
C 38604,3 Is the unit holding the right object?
C 38607,2 Jump if not
C 38609,3 A=unit's maximum action points
C 38612,2 B=4
C 38614,3 C=a quarter of them
C 38617,1 B=cost
C 38618,3 Can the unit afford it?
C 38621,2 Jump if not
C 38623,3 A=map code of the opened terrain
C 38626,3 HL=map address of the cell
C 38629,1 Open it
C 38630,3 A=action points left
C 38633,3 Set the unit's action points
C 38636,3 Draw the map window
C 38639,3 Wait until no key is pressed
C 38642,2 Jump forward
C 38644,3 Check whether the unit can move there
C 38647,3 A=movement status
C 38650,1 Is there an enemy in the cell?
C 38651,3 Attack it if so
C 38654,2 Is the move possible?
C 38656,2 Jump if so
C 38658,2 Is the terrain impassable?
C 38660,3 Attack the terrain if so
N 38663 This entry point is used by the routine at #R38962.
C 38663,1 A=message number (status-1)
C 38664,3 Store it
C 38667,3 Clear the side panel
C 38670,3 Draw the map window
C 38673,3 Print position: row 0, column 24
C 38676,3 Set the message print position
C 38679,2 Attribute: bright white ink on black
C 38681,3 Set the print attribute
C 38684,3 A=message number: 0 ("YOU CANT MOVE THERE!"), 1 ("NOT ENOUGH ACTION POINTS"), 2 ("NO COMBAT, YOU ARE MOVING PAST A FRIENDLY UNIT") or 3 ("YOU ARE TOO LARGE TO SQUEEZE PAST")
C 38687,3 Print it
C 38690,2 B=255
C 38692,12 Pause
C 38704,2 Loop back
C 38706,3 Wait until no key is pressed
N 38709 This entry point is used by the routines at #R38962 and #R41744.
C 38709,3 Show the unit's panel
C 38712,3 Put the cursor back on the unit
C 38715,1 Set the zero flag (carry on controlling the unit)
C 38716,2 Jump forward
C 38718,3 Move the unit
C 38721,1 Save the result
C 38722,3 Show the unit's action points and protection
C 38725,3 Wait until no key is pressed
C 38728,1 Restore the result
C 38729,1 Return
N 38730 This entry point is used by the routine at #R38483.
C 38730,4 IX=address of the unit's record
C 38734,3 A=map code under the unit
C 38737,2 Is the unit standing on another unit?
C 38739,3 If not, note the unit's position and action points
C 38742,2 A=0
C 38744,1 Set the zero flag (carry on controlling the unit)
C 38745,1 Return
c 38746 Get the current unit's melee figures
D 38746 Used by the routines at #R38807 and #R38962. A unit fights with its object in use if it has one that can be used in melee (bit 0 of the object's use flags), and otherwise with its bare hands.
D 38746 #TABLE(default) { =h | =h With an object | =h Unarmed } { Damage row | object's melee damage (byte 11) | unit's unarmed damage (byte 15) } { Rate (attacks per 8 turns' action points) | object's melee rate (byte 13) | 40 } { Chance to hit (per cent) | object's base accuracy (byte 3) + unit's weapon skill | 20 + 2 x unit's weapon skill } TABLE#
R 38746 O:A Damage row
R 38746 O:B Melee rate
R 38746 O:#R38961 Chance to hit
C 38746,4 IX=address of the unit's record
C 38750,3 A=unit's object in use
C 38753,1 Is there one?
C 38754,2 Jump if not
C 38756,3 Point IX at the object's record
C 38759,4 Can it be used in melee?
C 38763,2 Jump if not
C 38765,3 E=object's melee damage
C 38768,3 B=object's melee rate
C 38771,3 A=object's base accuracy
C 38774,4 IX=address of the unit's record
C 38778,3 Add the unit's weapon skill
C 38781,3 That is the chance to hit
C 38784,1 A=damage row
C 38785,1 Return
C 38786,4 IX=address of the unit's record
C 38790,2 A=20
C 38792,3 Add the unit's weapon skill
C 38795,3 Add it again
C 38798,3 That is the chance to hit
C 38801,3 A=unit's unarmed damage
C 38804,2 B=40 (melee rate)
C 38806,1 Return
c 38807 Attack an enemy unit in melee
D 38807 Used by the routine at #R38583 when the unit moves into an enemy. The attack costs 8 x maximum action points / melee rate. A random number from 0 to 99 below the chance to hit (#R38746) means a hit, which deals the damage from the damage table for the melee damage row and the target's damage class (#R31394).
R 38807 O:F Zero flag reset if the unit has no action points left (its control ends)
C 38807,3 Draw the map window
C 38810,3 Get the melee figures
C 38813,1 Save the damage row
C 38814,4 IX=address of the unit's record
C 38818,3 A=unit's maximum action points
C 38821,3 C=attack cost
C 38824,3 A=unit's action points
C 38827,1 Has it enough?
C 38828,2 Jump if so
C 38830,3 Clear the side panel
C 38833,2 Attribute: bright white ink on black
C 38835,3 Set the print attribute
C 38838,3 Print position: row 0, column 24
C 38841,3 Set the message print position
C 38844,2 Message 1 ("NOT ENOUGH ACTION POINTS")
C 38846,3 Print it
C 38849,2 B=255
C 38851,12 Pause
C 38863,2 Loop back
C 38865,3 Put the cursor back on the unit
C 38868,3 Show the unit's panel
C 38871,3 Wait until no key is pressed
C 38874,1 Discard the damage row
C 38875,2 A=0
C 38877,1 Set the zero flag (carry on)
C 38878,1 Return
C 38879,1 Pay the cost
C 38880,3 Store the action points left
C 38883,3 A=action points spent this turn
C 38886,1 Add the cost
C 38887,3 Store it
C 38890,4 DE=target cell
C 38894,3 HL=its map address
C 38897,1 A=enemy's code
C 38898,3 Store it
C 38901,3 Point IX at the enemy's record
C 38904,4 Store the address of its record
C 38908,2 A=100
C 38910,3 Set the random number range
C 38913,3 A=random number from 0 to 99
C 38916,3 HL=chance to hit
C 38919,1 Is it a hit?
C 38920,2 Jump if so
C 38922,2 Jump back (a miss)
C 38924,1 Restore the damage row
C 38925,3 B=enemy's damage class
C 38928,3 A=base damage
C 38931,3 Deal the damage
C 38934,3 Put the cursor back on the unit
C 38937,3 Show the unit's panel
C 38940,3 Wait until no key is pressed
C 38943,4 IX=address of the unit's record
C 38947,3 A=unit's action points
C 38950,1 Has it any left?
C 38951,2 Jump if not
C 38953,2 A=0
C 38955,1 Set the zero flag (carry on)
C 38956,1 Return
C 38957,2 A=255
C 38959,1 Reset the zero flag (end the unit's control)
C 38960,1 Return
b 38961 Melee chance to hit
D 38961 Set by the routine at #R38746.
B 38961,1,1
c 38962 Attack a piece of terrain
D 38962 Used by the routine at #R38583 when the terrain in the target cell is impassable. Terrain with a toughness (byte 4 of its record) of 255 cannot be damaged, and a unit standing on another unit cannot attack; both give 'YOU CANT MOVE THERE!'.
D 38962 The attack costs the same as a melee attack (#R38746). The terrain is destroyed (replaced by floor, map code 0) if the sum of two random numbers from 0 to the base damage (the damage table entry for the melee damage row and the terrain's damage class) is at least its toughness. The attacker then gains the terrain's value (byte 5) in morale, and the side is meant to score it too; see #LINK(Bugs#score)(the bugs page).
C 38962,3 A=map code under the unit
C 38965,2 Is the unit standing on another unit?
C 38967,2 Jump if so
C 38969,4 DE=target cell
C 38973,3 HL=its map address
C 38976,1 A=map code there
C 38977,2 Is it terrain?
C 38979,2 Jump if so
C 38981,2 A=1 (message 0: "YOU CANT MOVE THERE!")
C 38983,3 Show it
C 38986,3 Store the map address
C 38989,3 Point IY at the terrain's record
C 38992,3 A=terrain's toughness
C 38995,2 Can it be damaged?
C 38997,2 Jump if not
C 38999,3 Get the melee figures
C 39002,1 Save the damage row
C 39003,3 A=unit's maximum action points
C 39006,3 C=attack cost
C 39009,3 A=unit's action points
C 39012,1 Has it enough?
C 39013,2 Jump if so
C 39015,1 Discard the damage row
C 39016,2 A=2 (message 1: "NOT ENOUGH ACTION POINTS")
C 39018,3 Show it
C 39021,1 Pay the cost
C 39022,3 Store the action points left
C 39025,3 A=action points spent this turn
C 39028,1 Add the cost
C 39029,3 Store it
C 39032,1 Restore the damage row
C 39033,3 B=terrain's damage class
C 39036,3 A=base damage
C 39039,1 Add 1
C 39040,3 Set the random number range (0 to the base damage)
C 39043,3 First random number
C 39046,1 C=first number
C 39047,3 Second random number
C 39050,1 Add them
C 39051,3 Is the total below the terrain's toughness?
C 39054,3 Jump if so (the terrain survives)
C 39057,3 A=terrain's value (but this is overwritten at once)
C 39060,3 A=side whose turn it is
C 39063,3 Score for this side
C 39066,3 Add A (the side number, not the value) to the side's score
C 39069,3 A=unit's morale
C 39072,3 Add the terrain's value
C 39075,3 Is it more than the unit's maximum morale?
C 39078,2 Jump if not
C 39080,3 Otherwise use the maximum
C 39083,3 Store the morale
C 39086,3 HL=map address of the terrain
C 39089,2 Replace it with floor
C 39091,3 Draw the 'hit' animation
C 39094,3 Draw the map window
C 39097,3 Jump back to finish
c 39100 Enter fire mode
D 39100 Used by the routines at #R25811, #R39196 and #R41493. In fire mode the cursor moves a pixel at a time within the map window, and the map is drawn with the fire-mode tile graphic table (#R54768). The fire-mode cursor starts at the middle of the firer's tile.
C 39100,4 IX=address of the unit's record
C 39104,2 A=1
C 39106,3 Set the fire mode flag
C 39109,3 HL=window origin
C 39112,3 Save it
C 39115,3 HL=cursor position
C 39118,3 Save it
C 39121,3 A=cursor column
C 39124,10 A=16*column+8 (pixel column of the middle of the tile)
C 39134,3 Store it as the firer's pixel column
C 39137,3 Make it the cursor column
C 39140,3 A=cursor row
C 39143,10 A=16*row+8 (pixel row of the middle of the tile)
C 39153,3 Store it as the firer's pixel row
C 39156,3 Make it the cursor row
C 39159,3 Work out the map pixel position
C 39162,3 HL=map pixel column
C 39165,3 Make it the start of the line of fire
C 39168,3 HL=map pixel row
C 39171,3 Make it the start of the line of fire
C 39174,2 A=167
C 39176,3 Highest cursor position (pixels)
C 39179,2 A=8
C 39181,3 Lowest cursor position (pixels)
C 39184,2 A=0
C 39186,3 Clear the flash phase
C 39189,3 Use the fire-mode tile graphic table
C 39192,3 Set the tile graphic table
C 39195,1 Return
c 39196 Fire mode
D 39196 Used by the routine at #R38483 when F is pressed. The unit's object in use must be a weapon that can fire (bits 0 and 1 of its use flags). The player moves the box cursor with the direction keys and presses:
D 39196 #TABLE(default) { =h Key | =h Action } { 1 | Aimed shot (#R39330) } { 2 | Snap shot (#R39348): half the chance to hit } { U | Opportunity fire (#R39320): fire at any enemy that moves along the line to the cursor } { I | Show the details of the unit under the cursor (#R42050) } { K | Leave fire mode } TABLE#
C 39196,4 IX=address of the unit's record
C 39200,3 A=unit's weapon skill
C 39203,2 Is it 255 (cannot fire)?
C 39205,1 Return if so
C 39206,3 A=unit's object in use
C 39209,1 Is there one?
C 39210,1 Return if not
C 39211,3 Point IX at the object's record
C 39214,4 Store the address of the weapon's record
C 39218,4 Is it a weapon (bit 0)?
C 39222,1 Return if not
C 39223,4 Can it fire (bit 1)?
C 39227,1 Return if not
C 39228,3 Enter fire mode
C 39231,3 Draw the map window
C 39234,3 Show the fire panel
C 39237,3 Read the keyboard once and handle the cursor
C 39240,3 Scan the keyboard (ROM KEY-SCAN)
C 39243,1 A=key number
C 39244,2 Is it '2' (key 28)?
C 39246,2 Jump if so
C 39248,2 Is it '1' (key 36)?
C 39250,2 Jump if so
C 39252,2 Is it 'U' (key 10)?
C 39254,2 Jump if so
C 39256,2 Is it 'I' (key 18)?
C 39258,3 Show the details of the unit under the cursor if so
C 39261,2 Is it 'K' (key 17)?
C 39263,2 Jump if so
C 39265,2 Jump back for the next key
C 39267,3 Fire an aimed shot
C 39270,2 Jump back
C 39272,3 Fire a snap shot
C 39275,2 Jump back
C 39277,2 A=0
C 39279,3 Leave fire mode
C 39282,10 Restore the normal cursor limits
C 39292,3 HL=saved window origin
C 39295,3 Restore it
C 39298,3 HL=saved cursor position
C 39301,3 Restore it
C 39304,3 Use the normal tile graphic table
C 39307,3 Set the tile graphic table
C 39310,3 Draw the map window
C 39313,3 Show the unit's panel
C 39316,3 Wait until no key is pressed
C 39319,1 Return
C 39320,3 Is the cursor on the firer?
C 39323,2 Jump back if so
C 39325,3 Set opportunity fire along the line to the cursor
C 39328,2 Leave fire mode
c 39330 Fire an aimed shot
D 39330 Used by the routine at #R39196.
C 39330,3 Is the cursor on the firer?
C 39333,1 Return if so
C 39334,3 A=aimed shot cost
C 39337,1 B=cost
C 39338,4 IX=address of the unit's record
C 39342,3 Can the unit afford it?
C 39345,1 Return if not
C 39346,2 Fire
c 39348 Fire a snap shot
D 39348 Used by the routines at #R25811, #R39196, #R39330 and #R41493. A snap shot has half the chance to hit of an aimed shot. The entry point at #R39372 fires a shot whose cost has already been checked.
D 39348 One round of ammunition is used. A random number from 0 to 99 below the chance to hit means the shot goes where the cursor is; otherwise the end point is moved (#R33257) by an amount that grows with the length of the shot and with how badly the roll missed. The shot then travels pixel by pixel (#R32341) and stops at the first pixel already set on the screen (the firer's own tile is blanked first), at the edge of the map, or at the end of the weapon's range (16 x byte 2 of its record, where a straight pixel counts 2 and a diagonal one 3).
D 39348 If it stops on a unit, that unit takes the damage table entry for the weapon's fire damage row and the unit's damage class, less one point for every 8 x (byte 1 of the weapon's record) of distance (#R31394). If it stops on terrain, the terrain is destroyed if two random numbers from 0 to one less than that damage add up to at least its toughness. Objects are not harmed. The action points are taken only after the shot.
C 39348,3 Is the cursor on the firer?
C 39351,1 Return if so
C 39352,3 A=snap shot cost
C 39355,1 B=cost
C 39356,4 IX=address of the unit's record
C 39360,3 Can the unit afford it?
C 39363,1 Return if not
C 39364,3 A=chance to hit
C 39367,2 Halve it for a snap shot
C 39369,3 Store it
N 39372 This entry point is used by the routine at #R39330.
C 39372,4 IX=address of the unit's record
C 39376,3 A=ammunition in the weapon
C 39379,1 Is there any?
C 39380,2 Jump if so
C 39382,3 Clear the side panel
C 39385,2 Attribute: bright white ink on black
C 39387,3 Set the print attribute
C 39390,3 Print position: row 0, column 24
C 39393,3 Set the message print position
C 39396,2 Message 39 ("NO AMMO IN WEAPON")
C 39398,3 Print it
C 39401,2 B=255
C 39403,1 Save the counter
C 39404,12 Pause
C 39416,1 Restore the counter
C 39417,2 Loop back
C 39419,1 Return
C 39420,3 HL=cursor position (the target)
C 39423,3 Save it
C 39426,3 HL=window origin
C 39429,3 Save it
C 39432,3 HL=address of the unit's record
C 39435,4 Point HL at byte 19
C 39439,1 Move to the next object byte
C 39440,1 Move to the next object byte (slots at bytes 21, 23, 25, 27)
C 39441,1 A=object in the slot
C 39442,3 Is it the object in use?
C 39445,2 Jump back if not
C 39447,1 Move to its ammunition
C 39448,1 A=ammunition
C 39449,3 Does it match?
C 39452,2 Jump back if not
C 39454,1 Use a round from the slot
C 39455,3 And from the object in use
C 39458,4 IX=address of the weapon's record
C 39462,3 A=weapon's range
C 39465,7 HL=16*range
C 39472,3 Store the range of the shot
C 39475,3 Work out the map pixel position of the cursor
C 39478,3 HL=map pixel column
C 39481,3 Make it the end of the line of fire
C 39484,3 HL=map pixel row
C 39487,3 Make it the end of the line of fire
C 39490,3 HL=window origin when fire mode was entered
C 39493,3 Put the window back there (on the firer)
C 39496,3 A=firer's pixel column
C 39499,3 Start the shot there
C 39502,3 A=firer's pixel row
C 39505,3 Start the shot there
C 39508,3 Draw the map window
C 39511,2 Attribute: bright white ink on black
C 39513,3 Set the print attribute
C 39516,3 HL=firer's cursor position
C 39519,3 Make it the tile position
C 39522,6 Point CHARS at the blank floor tile
C 39528,3 Blank out the firer (so the shot does not hit it)
C 39531,2 A=100
C 39533,3 Set the random number range
C 39536,3 A=random number from 0 to 99
C 39539,3 HL=chance to hit
C 39542,1 Is it below the chance to hit?
C 39543,3 Jump if so (on target)
C 39546,1 Take away the chance
C 39547,1 Add 1
C 39548,3 That is how badly the shot missed
C 39551,3 HL=start column
C 39554,4 DE=end column
C 39558,1 Clear the carry flag
C 39559,2 HL=start column-end column
C 39561,2 Jump if negative
C 39563,3 Store the column distance
C 39566,2 Jump forward
C 39568,10 Column distance=end column-start column
C 39578,3 Store it
C 39581,3 HL=start row
C 39584,4 DE=end row
C 39588,1 Clear the carry flag
C 39589,2 HL=start row-end row
C 39591,2 Jump if negative
C 39593,3 Store the row distance
C 39596,2 Jump forward
C 39598,10 Row distance=end row-start row
C 39608,3 Store it
C 39611,3 HL=row distance
C 39614,4 DE=column distance
C 39618,1 Clear the carry flag
C 39619,2 Is the row distance the smaller?
C 39621,2 Jump if so
C 39623,3 HL=row distance
C 39626,4 DE=column distance
C 39630,1 HL=2*row distance
C 39631,1 Add the column distance
C 39632,3 Store the length of the shot
C 39635,2 Jump forward
C 39637,3 HL=column distance
C 39640,4 DE=row distance
C 39644,1 HL=2*column distance
C 39645,1 Add the row distance
C 39646,3 Store the length of the shot
C 39649,3 A=how badly the shot missed
C 39652,2 Halve it
C 39654,1 Add 1
C 39655,1 B=multiplier
C 39656,4 DE=length of the shot
C 39660,3 HL=0
C 39663,1 HL=length*multiplier
C 39664,2 Loop back
C 39666,3 That is the maximum deviation
C 39669,3 HL=end column
C 39672,3 Make it the coordinate to deviate
C 39675,3 Deviate it
C 39678,3 Store the new end column
C 39681,3 HL=end row
C 39684,3 Make it the coordinate to deviate
C 39687,3 Deviate it
C 39690,3 Store the new end row
C 39693,2 Attribute: flashing bright yellow ink on red
C 39695,3 Set the print attribute
C 39698,3 Print position: row 10, column 24
C 39701,3 Set the message print position
C 39704,2 Message 38 ("**OFF*** *TARGET*")
C 39706,3 Print it
C 39709,2 Jump forward
C 39711,2 Attribute: flashing bright cyan ink on blue
C 39713,3 Set the print attribute
C 39716,3 Print position: row 10, column 24
C 39719,3 Set the message print position
C 39722,2 Message 37 ("***ON*** *TARGET*")
C 39724,3 Print it
C 39727,3 Draw the shot
C 39730,3 A=non-zero if it hit something
C 39733,1 Did it?
C 39734,3 Jump if not
C 39737,3 Use the normal tile graphic table
C 39740,3 Set the tile graphic table
C 39743,4 IX=address of the weapon's record
C 39747,3 A=weapon's damage drop-off distance
C 39750,6 HL=8*drop-off distance
C 39756,1 DE=same
C 39757,3 HL=distance travelled
C 39760,2 C=0
C 39762,1 Clear the carry flag
C 39763,2 Take away 8*drop-off distance
C 39765,2 Jump if the result went below 0
C 39767,1 Count it
C 39768,2 Jump back
C 39770,1 A=damage lost
C 39771,3 Store it
C 39774,3 HL=map address of the cell where the shot stopped
C 39777,1 Save it
C 39778,3 Draw the 'shot hits' animation
C 39781,1 Restore the map address
C 39782,1 A=map code there
C 39783,2 Is it a unit?
C 39785,3 Jump if so
C 39788,2 Is it an object?
C 39790,2 Jump if so (objects are not harmed)
C 39792,3 Point IY at the terrain's record
C 39795,4 IX=address of the weapon's record
C 39799,3 A=weapon's fire damage row
C 39802,3 B=terrain's damage class
C 39805,3 A=base damage
C 39808,3 HL=damage lost
C 39811,1 Take it away
C 39812,2 Jump if nothing is left
C 39814,3 Set the random number range (0 to damage-1)
C 39817,3 First random number
C 39820,1 B=first number
C 39821,3 Second random number
C 39824,1 Add them
C 39825,3 Is the total below the terrain's toughness?
C 39828,2 Jump if so (the terrain survives)
C 39830,4 DE=target cell
C 39834,3 HL=its map address
C 39837,2 Replace the terrain with floor
C 39839,4 IX=address of the firer's record
C 39843,3 A=terrain's value
C 39846,3 Store it as the amount to add
C 39849,2 Offset 11: morale
C 39851,3 Set offset of the field to adjust
C 39854,3 Add the value to the firer's morale
C 39857,3 A=terrain's value (but this is overwritten at once)
C 39860,3 A=firer's side
C 39863,3 Score for this side
C 39866,3 Add A (the side number, not the value) to the side's score
C 39869,2 Jump forward
C 39871,3 Store the target unit's code
C 39874,3 Point IX at the target's record
C 39877,4 IY=address of the weapon's record
C 39881,3 A=weapon's fire damage row
C 39884,3 B=target's damage class
C 39887,3 A=base damage
C 39890,3 HL=damage lost
C 39893,1 Take it away
C 39894,2 Jump if nothing is left
C 39896,3 Deal the damage
C 39899,3 Draw the map window
C 39902,2 B=255
C 39904,12 Pause
C 39916,2 Loop back
C 39918,3 A=action points left after the shot
C 39921,4 IX=address of the firer's record
C 39925,3 Pay for the shot
C 39928,2 A=0
C 39930,3 Clear the flash phase
C 39933,3 A='computer is firing' flag
C 39936,1 Is the computer firing?
C 39937,2 Jump if so
C 39939,3 HL=saved cursor position (the target)
C 39942,3 Restore it
C 39945,3 HL=saved window origin
C 39948,3 Restore it
C 39951,3 Use the fire-mode tile graphic table
C 39954,3 Set the tile graphic table
C 39957,3 Draw the map window
C 39960,3 Show the fire panel
C 39963,1 Return
C 39964,3 Use the fire-mode tile graphic table
C 39967,3 Set the tile graphic table
C 39970,3 Show the fire panel
C 39973,1 Return
b 39974 'Computer is firing' flag
D 39974 Set by the routine at #R25811 while an Operative fires, and checked by #R39348.
B 39974,1,1
b 39975 'Shot hits' animation graphics
D 39975 Used by the routine at #R40229. Six frames of four characters each, a blank tile, and the table of thirteen frames that makes up the animation.
D 39975 #HTML(<img class="tile" src="../images/hit.png" alt="The frames of the shot hits animation">)
B 39975,32,8 Frame 1
B 40007,32,8 Frame 2
B 40039,32,8 Frame 3
B 40071,32,8 Frame 4
B 40103,32,8 Frame 5
B 40135,32,8 Frame 6
B 40167,32,8 Blank tile (drawn last)
B 40199,2,2 Unused
W 40201,26,2 The frames in order: 1, 2, 3, 4, 5, then 2, 3, 4, 5 twice more, then 6
W 40227,2,2 Frame pointer
c 40229 Draw the 'shot hits' animation
D 40229 Used by the routine at #R39348. Draws the thirteen frames at the cursor, each with a burst of the sound at #R42491, and finishes with a blank tile (the map is redrawn afterwards).
C 40229,3 Draw the map window
C 40232,3 HL=cursor position
C 40235,3 Make it the tile position
C 40238,2 Attribute: bright white ink on black
C 40240,3 Set the print attribute
C 40243,3 Point at the frame table
C 40246,3 Set the frame pointer
C 40249,3 HL=sound effect data at #R42491
C 40252,3 Copy it to the sound workspace
C 40255,2 B=13 (frames)
C 40257,1 Save the counter
C 40258,3 HL=frame pointer
C 40261,1 A=low byte of the frame's address
C 40262,3 Put it in CHARS
C 40265,1 Move to the high byte
C 40266,1 A=high byte
C 40267,3 Put it in CHARS
C 40270,1 Move to the next frame
C 40271,3 Store the frame pointer
C 40274,3 Draw the frame
C 40277,3 Play the sound
C 40280,1 Restore the counter
C 40281,2 Loop back for all thirteen frames
C 40283,6 Point CHARS at the blank tile
C 40289,3 Draw it
C 40292,1 Return
b 40293 Side to score
D 40293 Used by the routine at #R40294.
B 40293,1,1
c 40294 Add to a side's score
D 40294 Used by the routines at #R31394, #R38962 and #R39348. Adds A to the word at #R30606 (Raiders) or #R30608 (Operatives). Nothing reads the scores.
R 40294 A Points to add
R 40294 I:#R40293 Side
C 40294,3 HL=side
C 40297,3 DE=side
C 40300,3 Point at the scores
C 40303,1 Point at the side's score
C 40304,1 HL=30606+2*side
C 40305,1 Save the address
C 40306,1 E=low byte of the score
C 40307,1 Move to the high byte
C 40308,1 D=high byte
C 40309,3 HL=points
C 40312,1 Add the score
C 40313,1 DE=new score
C 40314,1 Restore the address
C 40315,1 Store the low byte
C 40316,1 Move to the high byte
C 40317,1 Store the high byte
C 40318,1 Return
b 40319 Figure adjustment variables
D 40319 Used by the routine at #R40321.
B 40319,1,1 Amount to add (signed)
B 40320,1,1 Offset of the maximum in the unit's record (the current value is the next byte)
c 40321 Adjust one of a unit's figures
D 40321 Used by many routines. Adds a signed amount to one of a unit's figures, keeping the result between 0 and the maximum stored in the byte before it. The offset in #R40320 is 8 for constitution, 11 for morale and 32 for stamina.
R 40321 IX Address of the unit's record
R 40321 I:#R40319 Amount to add (-128 to 127)
R 40321 I:#R40320 Offset of the maximum
C 40321,4 Store the record address
C 40325,3 HL=same
C 40328,6 DE=offset
C 40334,1 Point at the maximum
C 40335,3 A=amount
C 40338,1 Is it negative?
C 40339,3 Jump if so
C 40342,1 Point at the current value
C 40343,1 Add the amount
C 40344,2 Jump unless the total went past 255
C 40346,1 Back to the maximum
C 40347,1 A=maximum
C 40348,2 Jump forward
C 40350,1 Back to the maximum
C 40351,1 Is the total more than the maximum?
C 40352,2 Jump if not
C 40354,1 Otherwise use the maximum
C 40355,1 Move to the current value
C 40356,1 Store it
C 40357,1 Return
C 40358,2 A=amount to take away
C 40360,1 Move to the current value
C 40361,1 B=amount
C 40362,1 A=current value
C 40363,1 Take the amount away
C 40364,2 Jump unless it went below 0
C 40366,2 Otherwise use 0
C 40368,1 Store it
C 40369,1 Return
c 40370 Load the weapon
D 40370 Used by the routine at #R38483 when L is pressed. Loading costs half the unit's maximum action points (rounded). The unit must carry a clip of the right ammunition type (byte 5 of the weapon's record): the clip is used up and the weapon's ammunition is set to the clip's size (byte 1 of the clip's record), whatever was left in it before. See #LINK(Objects#ammo)(the objects page).
R 40370 O:A 0
C 40370,4 IX=address of the unit's record
C 40374,3 A=unit's object in use
C 40377,1 Is there one?
C 40378,1 Return if not
C 40379,3 Point IX at the object's record
C 40382,4 Store the address of the weapon's record
C 40386,4 Can it fire (bit 1)?
C 40390,1 Return if not
C 40391,4 IX=address of the unit's record
C 40395,3 A=unit's maximum action points
C 40398,2 B=2
C 40400,3 C=half of them
C 40403,1 B=cost
C 40404,3 Can the unit afford it?
C 40407,2 Jump if so
C 40409,3 Show the unit's panel
C 40412,2 A=0
C 40414,1 Return
C 40415,4 IY=address of the weapon's record
C 40419,3 HL=address of the unit's record
C 40422,4 Point HL at byte 19
C 40426,2 B=4 (slots)
C 40428,1 Move to the next slot
C 40429,1 Point at the next slot's object
C 40430,1 A=object in the slot
C 40431,1 Is the slot empty?
C 40432,2 Jump if so
C 40434,3 Is it the weapon's ammunition type?
C 40437,2 Jump if so
C 40439,2 Loop back for all four slots
C 40441,3 Clear the side panel
C 40444,2 Attribute: bright white ink on black
C 40446,3 Set the print attribute
C 40449,3 Print position: row 0, column 24
C 40452,3 Set the message print position
C 40455,2 Message 40 ("NO AMMO TO LOAD")
C 40457,3 Print it
C 40460,3 Make the 'no ammunition' sound (#R42603)
C 40463,3 Play a sound effect
C 40466,3 Show the unit's panel
C 40469,2 A=0
C 40471,1 Return
C 40472,2 Use up the clip (empty the slot)
C 40474,3 Point IX at the clip's record
C 40477,3 C=clip's size
C 40480,4 IX=address of the unit's record
C 40484,3 HL=same
C 40487,4 Point HL at byte 19
C 40491,1 Move to the next object byte
C 40492,1 Move to the next object byte
C 40493,1 A=object in the slot
C 40494,3 Is it the object in use?
C 40497,2 Jump back if not
C 40499,1 Move to its ammunition
C 40500,1 A=ammunition
C 40501,3 Does it match?
C 40504,2 Jump back if not
C 40506,1 Load the weapon in the slot
C 40507,3 Load the object in use
C 40510,3 A=action points left
C 40513,3 Set the unit's action points
C 40516,3 Clear the side panel
C 40519,2 Attribute: bright white ink on black
C 40521,3 Set the print attribute
C 40524,3 Print position: row 0, column 24
C 40527,3 Set the message print position
C 40530,2 Message 41 ("WEAPON IS LOADED")
C 40532,3 Print it
C 40535,3 Make the 'weapon loaded' sound (#R42717)
C 40538,3 Play a sound effect
C 40541,3 Show the unit's panel
C 40544,2 A=0
C 40546,1 Return
c 40547 Put the units that arrive this turn onto the map
D 40547 Used by the routines at #R24900 and #R24956. Every unit of the current side whose arrival turn (byte 29) is the current turn is placed at a random cell in its arrival area: row = top row (byte 30) + a random number below the height (byte 37), column = left column (byte 31) + a random number below the width (byte 38).
D 40547 The cell must not hold a unit, and its terrain must be passable for the unit's movement class. A cell holding an object is tested with whatever the object table happens to hold where its terrain record would be. If all 255 tries fail, the routine returns with the unit counter still on the stack, so the RET jumps to a nonsense address; see #LINK(Bugs#arrival)(the bugs page).
C 40547,2 A=200 (first unit)
C 40549,3 Set the current unit
C 40552,2 B=55 (units)
C 40554,1 Save the counter
C 40555,3 A=unit code
C 40558,3 Point IX at the unit's record
C 40561,3 A=unit's side
C 40564,3 HL=side whose turn it is
C 40567,1 Is the unit on the current side?
C 40568,2 Jump if not
C 40570,3 A=unit's arrival turn
C 40573,3 HL=turn number
C 40576,1 Does it arrive this turn?
C 40577,2 Jump if not
C 40579,2 B=255 (tries)
C 40581,1 Save the counter
C 40582,3 A=height of the arrival area
C 40585,3 Set the random number range
C 40588,3 A=random number below the height
C 40591,3 Add the top row
C 40594,3 Store the row
C 40597,3 A=width of the arrival area
C 40600,3 Set the random number range
C 40603,3 A=random number below the width
C 40606,3 Add the left column
C 40609,3 Store the column
C 40612,4 DE=chosen cell
C 40616,3 HL=its map address
C 40619,1 A=map code there
C 40620,3 Store the map address
C 40623,3 Remember the map code as the one under the unit
C 40626,2 Is there a unit there?
C 40628,2 Jump if so (try again)
C 40630,3 Point IY at the terrain's record
C 40633,5 DE=unit's movement class
C 40638,2 Point IY at the movement cost
C 40640,3 A=movement cost
C 40643,2 Is the terrain impassable?
C 40645,2 Jump if so (try again)
C 40647,1 Discard the counter
C 40648,3 HL=map address of the cell
C 40651,3 A=unit code
C 40654,1 Put the unit there
C 40655,3 Move to the next unit
C 40658,1 Increment code of the current unit
C 40659,1 Restore the counter
C 40660,2 Loop back for all 55 units
C 40662,1 Return
C 40663,1 Restore the try counter
C 40664,2 Try again (up to 255 times)
C 40666,1 Return with the unit counter still on the stack (a bug)
b 40667 Message table B
D 40667 Used by the routine at #R34857. 47 entries of four bytes: the address of the text, its length and an unused 0. Messages 31 to 33 are empty.
D 40667 Julian Gollop's own label for this table was MDATA2 (see #LINK(Labels)(his names)).
W 40667,2,2 Message 0: "YOU / CANT / MOVE / THERE!"
B 40669,2,2
W 40671,2,2 Message 1: "NOT / ENOUGH / ACTION / POINTS  "
B 40673,2,2
W 40675,2,2 Message 2: "NO / COMBAT, / YOU / ARE / MOVING / PAST / A / FRIENDLY / UN"
B 40677,2,2
W 40679,2,2 Message 3: "YOU / ARE / TOO / LARGE / TO / SQUEEZE / PAST"
B 40681,2,2
W 40683,2,2 Message 4: "S=SELECT / 0=END    /   TURN   / N=NEXT   /   UNIT   / I=INF..."
B 40685,2,2
W 40687,2,2 Message 5: "         /          / MORALE:  /          / STAMINA: /      ..."
B 40689,2,2
W 40691,2,2 Message 6: "         /          / K=CANCEL / I=INFO   / F=FIRE   /   MOD..."
B 40693,2,2
W 40695,2,2 Message 7: "PANICKED"
B 40697,2,2
W 40699,2,2 Message 8: "SCARED"
B 40701,2,2
W 40703,2,2 Message 9: "AFRAID"
B 40705,2,2
W 40707,2,2 Message 10: "NERVOUS"
B 40709,2,2
W 40711,2,2 Message 11: "OK"
B 40713,2,2
W 40715,2,2 Message 12: "GREAT"
B 40717,2,2
W 40719,2,2 Message 13: "FEEBLE"
B 40721,2,2
W 40723,2,2 Message 14: "WEAK"
B 40725,2,2
W 40727,2,2 Message 15: "TIRED"
B 40729,2,2
W 40731,2,2 Message 16: "TIRING"
B 40733,2,2
W 40735,2,2 Message 17: "OK"
B 40737,2,2
W 40739,2,2 Message 18: "GREAT"
B 40741,2,2
W 40743,2,2 Message 19: "OBJECT   / IN USE:  /          /          / Ammo:    /      "
B 40745,2,2
W 40747,2,2 Message 20: "Which do / you want / to use?  / Press1-4 / 0=None   / K=Ret"
B 40749,2,2
W 40751,2,2 Message 21: "(1)      /          /          / (2)      /          /      ..."
B 40753,2,2
W 40755,2,2 Message 22: "NO / ROOM / TO / DROP / OBJECT"
B 40757,2,2
W 40759,2,2 Message 23: "( ):    "
B 40761,2,2
W 40763,2,2 Message 24: "Press1-  / K=Return"
B 40765,2,2
W 40767,2,2 Message 25: "YOU / ALREADY / CARRY / FOUR / THINGS"
B 40769,2,2
W 40771,2,2 Message 26: "OBJECT / IS / TOO / HEAVY / TO / CARRY"
B 40773,2,2
W 40775,2,2 Message 27: "WOUNDED!"
B 40777,2,2
W 40779,2,2 Message 28: "BURDENED"
B 40781,2,2
W 40783,2,2 Message 29: "THE  / RAIDERS"
B 40785,2,2
W 40787,2,2 Message 30: "THE  / OPERA- / TIVES"
B 40789,2,2
W 40791,2,2 Message 31: empty
B 40793,2,2
W 40795,2,2 Message 32: empty
B 40797,2,2
W 40799,2,2 Message 33: empty
B 40801,2,2
W 40803,2,2 Message 34: "         /          / % Chance / OnTarget /          / AMMO:..."
B 40805,2,2
W 40807,2,2 Message 35: "1=AIMED  /   SHOT   /  / 2=SNAP   /   SHOT   /  / U=OPPOR- /..."
B 40809,2,2
W 40811,2,2 Message 36: "Cost=    /  /  / Cost=   "
B 40813,2,2
W 40815,2,2 Message 37: "***ON*** / *TARGET*"
B 40817,2,2
W 40819,2,2 Message 38: "**OFF*** / *TARGET*"
B 40821,2,2
W 40823,2,2 Message 39: "NO / AMMO / IN / WEAPON"
B 40825,2,2
W 40827,2,2 Message 40: "NO / AMMO / TO / LOAD"
B 40829,2,2
W 40831,2,2 Message 41: "WEAPON / IS / LOADED"
B 40833,2,2
W 40835,2,2 Message 42: "NO MORE / OPPOR- / TUNITY / FIRE / AVAIL- / ABLE"
B 40837,2,2
W 40839,2,2 Message 43: "MORALE: /    (   ) / STAMINA: /    (   ) / CONSTI- / TUTION:..."
B 40841,2,2
W 40843,2,2 Message 44: "Press    / Any Key"
B 40845,2,2
W 40847,2,2 Message 45: "YOU / DRINK / THE / COFFEE"
B 40849,2,2
W 40851,2,2 Message 46: "DO / YOU / WANT / TO / DRINK / THE / COFFEE? /  / (Press / Y"
B 40853,2,2
t 40855 Messages 42 to 46 (table B)
D 40855 Used by the routine at #R34857. Opportunity fire, unit information and coffee messages.
T 40855,38,38 Message 42
T 40893,106,43,41,22 Message 43
T 40999,16,16 Message 44
T 41015,1,1
T 41016,20,20 Message 45
T 41036,53,48,5 Message 46
b 41089 Opportunity fire and morale variables
D 41089 Used by the routines at #R31394, #R41132 and #R41374.
B 41089,1,1 Morale change when a unit dies
W 41090,2,2 Opportunity fire buffer pointer
B 41092,1,1 Opportunity fire cells left in the buffer
B 41093,1,1 Row of the cell under the fire-mode cursor
B 41094,1,1 Column of the cell under the fire-mode cursor
c 41095 Find the cell under the fire-mode cursor
D 41095 Used by the routines at #R41132 and #R42050.
R 41095 O:#R41093 Row and column of the cell
C 41095,3 A=pixel row of the cursor
C 41098,8 A=row/16
C 41106,3 HL=top row of the window
C 41109,1 Add it
C 41110,3 Store the row
C 41113,3 A=pixel column of the cursor
C 41116,8 A=column/16
C 41124,3 HL=left column of the window
C 41127,1 Add it
C 41128,3 Store the column
C 41131,1 Return
c 41132 Set opportunity fire
D 41132 Used by the routine at #R39196 when U is pressed. The cells along a line from the firer to the cell under the cursor (the line stops there; tested, log ai17.txt) are added to the Raiders' opportunity fire buffer at #R46100, three bytes each (row, column, firer's code), and the unit's 'opportunity fire' flag (bit 7 of its flags) is set, which ends its control for the turn. When an Operative later moves into one of those cells, the firer takes a snap shot at it (#R41374).
D 41132 The buffer has room for 166 cells a turn for the whole side. When it is full, 'NO MORE OPPORTUNITY FIRE AVAILABLE' is shown. The line also stops when it goes off the map.
R 41132 IX Address of the unit's record
C 41132,3 A=cells left in the buffer
C 41135,1 Is the buffer full?
C 41136,3 Jump if so
C 41139,15 Clear the line variables
C 41154,4 Set the unit's opportunity fire flag
C 41158,3 Find the cell under the cursor
C 41161,3 HL=window origin when fire mode was entered
C 41164,4 DE=firer's cursor position
C 41168,1 HL=firer's cell
C 41169,3 Make it the target cell
C 41172,3 A=firer's row
C 41175,3 Line starts at the firer's row
C 41178,3 Also the current row
C 41181,3 A=firer's column
C 41184,3 Line starts at the firer's column
C 41187,3 Also the current column
C 41190,3 A=row of the cell under the cursor
C 41193,3 Line ends there
C 41196,3 A=column of the cell under the cursor
C 41199,3 Line ends there
C 41202,3 Set up the line
C 41205,3 HL=length along the long axis
C 41208,1 Double it
C 41209,4 DE=length along the short axis
C 41213,1 Add it
C 41214,3 That is the length of the line: it ends at the cursor cell and does not go beyond it (tested, log ai17.txt)
C 41217,3 Update the error term
C 41220,2 Jump if this is a diagonal step
C 41222,3 A=current row
C 41225,3 Add the straight row step
C 41228,1 A=A+row step for a straight step
C 41229,3 Store it
C 41232,3 A=current column
C 41235,3 Add the straight column step
C 41238,1 A=A+column step for a straight step
C 41239,3 Store it
C 41242,8 Add 2 to the distance
C 41250,2 Jump forward
C 41252,9 Add 3 to the distance
C 41261,3 A=current row
C 41264,3 Add the diagonal row step
C 41267,1 A=A+row step for a diagonal step
C 41268,3 Store it
C 41271,3 Add the cell (with the new row and the old column) to the buffer
C 41274,2 Jump if the buffer is now full
C 41276,3 A=current column
C 41279,3 Add the diagonal column step
C 41282,1 A=A+column step for a diagonal step
C 41283,3 Store it
C 41286,3 Add the cell to the buffer
C 41289,2 Jump if the buffer is now full
C 41291,3 Is the line still within its length?
C 41294,2 Jump back if so
C 41296,3 Wait until no key is pressed
C 41299,1 Return
C 41300,3 Clear the side panel
C 41303,2 Attribute: bright white ink on black
C 41305,3 Set the print attribute
C 41308,3 Print position: row 0, column 24
C 41311,3 Set the message print position
C 41314,2 Message 42 ("NO MORE OPPORTUNITY FIRE AVAILABLE")
C 41316,3 Print it
C 41319,2 B=255
C 41321,12 Pause
C 41333,2 Loop back
C 41335,3 Show the fire panel
C 41338,1 Return
c 41339 Add a cell to the opportunity fire buffer
D 41339 Used by the routine at #R41132.
R 41339 O:F Zero flag set if the buffer is now full
C 41339,3 HL=buffer pointer
C 41342,3 A=current row
C 41345,1 Store it
C 41346,1 Move to the next byte
C 41347,3 A=current column
C 41350,1 Store it
C 41351,1 Move to the next byte
C 41352,3 A=firer's code
C 41355,1 Store it
C 41356,1 Move to the next entry
C 41357,3 Store the buffer pointer
C 41360,4 One cell fewer left
C 41364,1 Return
b 41365 Saved state for opportunity fire
D 41365 Used by the routines at #R41374 and #R41493.
B 41365,1,1 Code of the moving unit
W 41366,2,2 Address of the moving unit's record
W 41368,2,2 Moving unit's position
W 41370,2,2 Window origin
W 41372,2,2 Cursor position
c 41374 Check for opportunity fire at a moving unit
D 41374 Used by the routine at #R26258 each time an Operative moves. Every entry in the opportunity fire buffers of the other sides is compared with the unit's new cell, and each firer whose line covers the cell gets a chance to shoot (#R41493).
D 41374 In practice only the Raiders have a buffer (#R46100). The buffer for side n is at 45600+500*(n+1), so the routine would look for an Operatives' buffer at #R46600, where the unit records are; it never does, because only the Operatives' moves are checked.
C 41374,3 Set the target cell from the cursor (the unit's new cell)
C 41377,3 A=moving unit's code
C 41380,3 Save it
C 41383,3 HL=address of its record
C 41386,3 Save it
C 41389,3 HL=its position
C 41392,3 Save it
C 41395,3 HL=window origin
C 41398,3 Save it
C 41401,3 HL=cursor position
C 41404,3 Save it
C 41407,3 A=number of sides
C 41410,1 B=number of sides
C 41411,2 A=0
C 41413,3 Start with side 0
C 41416,1 Save the counter
C 41417,3 A=side to check
C 41420,3 HL=side whose turn it is
C 41423,1 Is it the moving unit's own side?
C 41424,2 Jump if so
C 41426,1 B=side
C 41427,1 B=side+1
C 41428,3 DE=500
C 41431,3 HL=45600
C 41434,1 HL=45600+500*(side+1)
C 41435,2 Loop back
C 41437,3 Store the buffer pointer
C 41440,2 B=166 (entries)
C 41442,1 Save the counter
C 41443,3 HL=buffer pointer
C 41446,1 A=row of the entry
C 41447,2 Is it the end of the entries in use?
C 41449,2 Jump if so
C 41451,1 C=row
C 41452,3 A=row of the moving unit
C 41455,1 Do they match?
C 41456,2 Jump if not
C 41458,1 Move to the column
C 41459,1 C=column
C 41460,3 A=column of the moving unit
C 41463,1 Do they match?
C 41464,2 Jump if not
C 41466,3 Let the firer shoot
C 41469,3 HL=buffer pointer
C 41472,3 Move to the next entry
C 41475,1 Point at the next entry
C 41476,3 Store the buffer pointer
C 41479,1 Restore the counter
C 41480,2 Loop back for all 166 entries
C 41482,3 Move to the next side
C 41485,1 Increment side being checked
C 41486,1 Restore the counter
C 41487,2 Loop back for each side
C 41489,1 Return
C 41490,1 Discard the counter
C 41491,2 Jump back to the next side
c 41493 Take an opportunity shot
D 41493 Used by the routine at #R41374. The firer named in the buffer entry shoots a snap shot at the moving unit if it is alive, its weapon has ammunition, and it has enough action points for a snap shot. If it fires, it pays the snap shot cost as usual (#R39348) and keeps the rest, so it fires again each time the moving unit steps into another cell of its line while it can afford a shot. If it is dead, has no ammunition or cannot afford the shot, it loses all its remaining action points (tested, log oppfire_ap.txt: with 30 action points and a snap cost of 9 Leon Trotsky fired three times as a droid walked three cells of his line and kept 3; with 19 he fired twice and the third cell took his last action point away).
D 41493 The view moves to the firer, the shot is fired as if the player had aimed a snap shot at the moving unit (#R39348), and then everything is put back as it was for the computer's move.
C 41493,3 HL=buffer pointer
C 41496,2 Move to the firer's code
C 41498,1 A=firer's code
C 41499,3 Make it the current unit
C 41502,3 Point IX at its record
C 41505,4 Store the address of its record
C 41509,3 A=firer's constitution
C 41512,1 Is the firer dead?
C 41513,2 Jump if so
C 41515,3 A=ammunition in its weapon
C 41518,1 Is there any?
C 41519,2 Jump if not
C 41521,3 A=firer's object in use
C 41524,3 Point IX at its record
C 41527,4 Store the address of the weapon's record
C 41531,4 IX=address of the firer's record
C 41535,4 IY=address of the weapon's record
C 41539,3 A=firer's maximum action points
C 41542,3 B=weapon's snap shot rate
C 41545,3 C=snap shot cost
C 41548,3 A=firer's action points
C 41551,1 Take away the cost
C 41552,2 Jump if the firer can afford it
C 41554,2 A=0
C 41556,3 Take away all the firer's action points
C 41559,3 A=moving unit's code
C 41562,3 Make it the current unit again
C 41565,3 HL=address of its record
C 41568,3 Make it current again
C 41571,4 IX=same
C 41575,1 Return
C 41576,3 Point at the map
C 41579,3 BC=4000 (cells)
C 41582,1 D=map code
C 41583,3 A=firer's code
C 41586,1 Is the firer here?
C 41587,2 Jump if so
C 41589,1 Move to the next cell
C 41590,1 Count down
C 41591,4 Jump back until the whole map has been searched
C 41599,3 DE=50000
C 41602,1 Clear the carry flag
C 41603,2 HL=offset into the map
C 41605,3 DE=80
C 41608,2 C=0 (rows)
C 41610,1 Clear the carry flag
C 41611,2 Take away a row
C 41613,2 Jump if the result went below 0
C 41615,1 Count the row
C 41616,2 Jump back
C 41618,1 HL=column
C 41619,1 A=row
C 41620,3 Put it in the window origin
C 41623,1 A=column
C 41624,3 Put it in the window origin
C 41627,3 Cursor at the top left of the window
C 41630,3 Set the cursor position
C 41633,3 Centre the window on the firer
C 41636,3 Enter fire mode
C 41639,3 HL=saved window origin (showing the moving unit)
C 41642,3 Restore it
C 41645,3 A=saved cursor row
C 41648,10 A=16*row+8 (the middle of the moving unit's tile)
C 41658,3 Make it the cursor row
C 41661,3 A=saved cursor column
C 41664,10 A=16*column+8
C 41674,3 Make it the cursor column
C 41677,3 Show the fire panel
C 41680,3 Fire a snap shot
C 41683,3 A=moving unit's code
C 41686,3 Make it the current unit again
C 41689,3 HL=address of its record
C 41692,3 Make it current again
C 41695,3 HL=its position
C 41698,3 Restore it
C 41701,3 HL=saved window origin
C 41704,3 Restore it
C 41707,3 HL=saved cursor position
C 41710,3 Restore it
C 41713,2 A=0
C 41715,3 Leave fire mode
C 41718,10 Restore the normal cursor limits
C 41728,3 Use the normal tile graphic table
C 41731,3 Set the tile graphic table
C 41734,3 Draw the map window
C 41737,3 Show the moving unit's panel
C 41740,1 Return
b 41741 Opportunity fire check variables
D 41741 Used by the routine at #R41374.
B 41741,1,1 Side being checked
W 41742,2,2 Buffer pointer
c 41744 Use a special object or move
D 41744 Used by the routines at #R38483 (when a direction key is pressed) and #R42000 (which jumps back to the ending at #R41983). Some objects do something when the unit holding them moves into a cell:
D 41744 #TABLE(default) { =h Object in use | =h Effect } { MEDI-PROBE (164) | Moving into a unit that is not a droid heals it (#R42000) } { DROID PROBE (163) | Moving into a droid repairs it (#R42000) } { DROID KEY (165) | Moving into a droid switches it off, or on again if it is off, for a fifth of the unit's maximum action points } { LAWN MOWER (166) | Mows the flower or grass the unit is standing on (map codes 121 to 124), which becomes floor, and then the move goes ahead as usual. The mowing costs nothing } { COFFEE TOKEN (161) | Moving into a coffee machine (map code 77) turns the token into a cup of COFFEE, for a third of the unit's maximum action points } TABLE#
D 41744 In every other case the move goes ahead as usual (#R38583). A droid here means a unit with bit 0 of its flags set. See #LINK(Objects#special)(the objects page).
C 41744,4 IX=address of the unit's record
C 41748,3 A=unit's object in use
C 41751,2 Is it the MEDI-PROBE?
C 41753,2 Jump if not
C 41755,3 HL=map address of the target cell
C 41758,1 A=map code there
C 41759,2 Is it a unit?
C 41761,3 Jump if not (an ordinary move)
C 41764,3 Store the patient's code
C 41767,3 Point IX at its record
C 41770,4 Is it a droid?
C 41774,3 Jump if so (an ordinary move, which means an attack if it is an enemy)
C 41777,3 Heal it
C 41780,2 Is it the DROID PROBE?
C 41782,2 Jump if not
C 41784,3 HL=map address of the target cell
C 41787,1 A=map code there
C 41788,2 Is it a unit?
C 41790,3 Jump if not
C 41793,3 Store the droid's code
C 41796,3 Point IX at its record
C 41799,4 Is it a droid?
C 41803,3 Jump if not
C 41806,3 Repair it
C 41809,2 Is it the DROID KEY?
C 41811,2 Jump if not
C 41813,3 HL=map address of the target cell
C 41816,1 A=map code there
C 41817,2 Is it a unit?
C 41819,3 Jump if not
C 41822,3 Point IX at its record
C 41825,4 Store the address of its record
C 41829,4 Is it a droid?
C 41833,3 Jump if not
C 41836,4 IX=address of the unit's record
C 41840,3 A=unit's maximum action points
C 41843,2 B=5
C 41845,3 C=a fifth of them
C 41848,1 B=cost
C 41849,3 Can the unit afford it?
C 41852,3 Jump if not
C 41855,3 A=action points left
C 41858,3 Set the unit's action points
C 41861,4 IX=address of the droid's record
C 41865,4 Is the droid switched off (bit 4 of its flags)?
C 41869,2 Jump if so
C 41871,4 Switch it off
C 41875,2 Jump forward
C 41877,4 Switch it on again
C 41881,3 Make the 'droid switched on' sound (#R42637)
C 41884,3 Play a sound effect
C 41887,2 Jump forward
C 41889,2 Is it the LAWN MOWER?
C 41891,2 Jump if not
C 41893,3 A=map code under the unit
C 41896,2 Is it below 121?
C 41898,3 Jump if so (an ordinary move)
C 41901,2 Is it 125 or more?
C 41903,3 Jump if so (an ordinary move)
C 41906,2 A=0
C 41908,3 Mow it: the unit now stands on floor
C 41911,3 Make the mowing sound (#R42647)
C 41914,3 Play a sound effect
C 41917,2 Jump forward to an ordinary move
C 41919,2 Is it the COFFEE TOKEN?
C 41921,2 Jump if not
C 41923,3 HL=map address of the target cell
C 41926,1 A=map code there
C 41927,2 Is it a coffee machine (77)?
C 41929,2 Jump if not
C 41931,3 A=unit's maximum action points
C 41934,2 B=3
C 41936,3 C=a third of them
C 41939,1 B=cost
C 41940,3 Can the unit afford it?
C 41943,2 Jump if not
C 41945,3 A=action points left
C 41948,3 Set the unit's action points
C 41951,2 A=173 (COFFEE)
C 41953,3 It becomes the object in use
C 41956,3 HL=address of the unit's record
C 41959,4 Point HL at byte 19
C 41963,3 DE=2
C 41966,1 Move to the next slot
C 41967,1 A=object in the slot
C 41968,2 Is it the COFFEE TOKEN?
C 41970,2 Jump back if not
C 41972,2 Turn it into COFFEE
C 41974,3 Change the unit's tile
C 41977,3 Make the coffee machine sound (#R42671)
C 41980,3 Play a sound effect
N 41983 This entry point is used by the routine at #R42000.
C 41983,3 Wait until no key is pressed
C 41986,4 IX=address of the unit's record
C 41990,3 Finish (show the panel, put the cursor back)
C 41993,4 IX=address of the unit's record
C 41997,3 Open a door or move as usual
c 42000 Heal or repair a unit with a probe
D 42000 Used by the routine at #R41744. Using a MEDI-PROBE or DROID PROBE takes all the unit's action points, so it can only be done when the unit has its full maximum. The patient gains a random amount of constitution from 0 to 8, up to its maximum.
C 42000,4 IX=address of the unit's record
C 42004,3 B=unit's maximum action points (the cost)
C 42007,3 Can the unit afford it?
C 42010,2 Jump if not
C 42012,2 A=0
C 42014,3 The unit has no action points left
C 42017,3 A=patient's code
C 42020,3 Point IX at its record
C 42023,2 A=9
C 42025,3 Set the random number range
C 42028,3 A=random number from 0 to 8
C 42031,3 Store it as the amount to add
C 42034,2 Offset 8: constitution
C 42036,3 Set offset of the field to adjust
C 42039,3 Add it to the patient's constitution
C 42042,3 Make the healing sound (#R42621)
C 42045,3 Play a sound effect
C 42048,2 Jump back to finish
c 42050 Show the details of the unit under the fire-mode cursor
D 42050 Used by the routine at #R39196 when I is pressed.
C 42050,3 Find the cell under the fire-mode cursor
C 42053,3 HL=that cell
C 42056,3 Make it the target cell
C 42059,3 Show the details of the unit there
C 42062,3 Show the fire panel again
C 42065,1 Return
c 42066 Show the details of the unit under the cursor
D 42066 Used by the routine at #R30646 when I is pressed.
C 42066,3 Set the target cell from the cursor
C 42069,3 Show the details of the unit there
C 42072,3 Show the cursor cell information again
C 42075,1 Return
c 42076 Show the selected unit's details
D 42076 Used by the routine at #R38483 when I is pressed.
C 42076,3 Set the target cell from the cursor (the unit's cell)
C 42079,3 Show the details of the unit there
C 42082,3 Show the unit's panel again
C 42085,1 Return
c 42086 Show the details of a unit
D 42086 Used by the routines at #R42050, #R42066 and #R42076. If the target cell holds a unit, its name and side are shown with its morale, stamina and constitution (each as current and maximum), armour, action points (current and maximum) and weapon skill. The panel stays until every key has been released and then a key is pressed and released. This works for enemy units too.
C 42086,3 Draw the map window
C 42089,4 DE=target cell
C 42093,3 HL=its map address
C 42096,3 Store it
C 42099,1 A=map code there
C 42100,2 Is it a unit?
C 42102,2 Jump if so
C 42104,1 Return
C 42105,3 Point IX at the unit's record
C 42108,3 Clear the side panel
C 42111,2 Attribute: bright green ink on black
C 42113,3 Set the print attribute
C 42116,3 Print position: row 6, column 24
C 42119,3 Set the message print position
C 42122,2 Message 43 (the labels)
C 42124,3 Print it
C 42127,2 Attribute: bright magenta ink on black
C 42129,3 Set the print attribute
C 42132,3 Print position: row 22, column 24
C 42135,3 Set the message print position
C 42138,2 Message 44 ("Press Any Key")
C 42140,3 Print it
C 42143,2 Attribute: bright cyan ink on black
C 42145,3 Set the print attribute
C 42148,3 HL=map address of the unit
C 42151,1 A=unit code
C 42152,3 Print position: row 0, column 24
C 42155,3 Print the unit's name
C 42158,2 Attribute: yellow ink on black
C 42160,3 Set the print attribute
C 42163,3 Print position: row 2, column 24
C 42166,3 Set the message print position
C 42169,3 A=unit's side
C 42172,2 Message 29 or 30 ("THE RAIDERS" or "THE OPERATIVES")
C 42174,3 Print it
C 42177,2 Attribute: bright yellow ink on black
C 42179,3 Set the print attribute
C 42182,3 Print position: row 7, column 24
C 42185,3 Set the print position
C 42188,3 A=morale
C 42191,3 Print it
C 42194,3 Print position: row 7, column 28
C 42197,3 Set the print position
C 42200,3 A=maximum morale
C 42203,3 Print it
C 42206,3 Print position: row 9, column 24
C 42209,3 Set the print position
C 42212,3 A=stamina
C 42215,3 Print it
C 42218,3 Print position: row 9, column 28
C 42221,3 Set the print position
C 42224,3 A=maximum stamina
C 42227,3 Print it
C 42230,3 Print position: row 12, column 24
C 42233,3 Set the print position
C 42236,3 A=constitution
C 42239,3 Print it
C 42242,3 Print position: row 12, column 28
C 42245,3 Set the print position
C 42248,3 A=maximum constitution
C 42251,3 Print it
C 42254,3 Print position: row 14, column 24
C 42257,3 Set the print position
C 42260,3 A=armour
C 42263,3 Print it
C 42266,3 Print position: row 17, column 24
C 42269,3 Set the print position
C 42272,3 A=action points
C 42275,3 Print them
C 42278,3 Print position: row 17, column 28
C 42281,3 Set the print position
C 42284,3 A=maximum action points
C 42287,3 Print them
C 42290,3 Print position: row 20, column 24
C 42293,3 Set the print position
C 42296,3 A=weapon skill
C 42299,3 Print it
C 42302,3 Wait until no key is pressed
C 42305,3 Wait for a key press
C 42308,3 Wait until it is released
C 42311,2 A=0
C 42313,3 Clear the flash phase
C 42316,4 IX=address of the current unit's record
C 42320,1 Return
c 42321 Offer the selected unit a drink of coffee
D 42321 Used by the routine at #R30694. A unit holding COFFEE that still has all its action points is asked 'DO YOU WANT TO DRINK THE COFFEE?'. Pressing Y drinks it: morale goes up by a random amount from 0 to 19 and stamina by a random amount from 0 to 9 (each up to its maximum), the coffee is gone, and the unit has no action points left. N leaves the coffee for later.
C 42321,3 Draw the map window
C 42324,3 A=unit's action points
C 42327,3 Has it all its action points?
C 42330,1 Return if not
C 42331,3 A=unit's object in use
C 42334,2 Is it COFFEE (173)?
C 42336,1 Return if not
C 42337,3 Clear the side panel
C 42340,2 Attribute: bright cyan ink on black
C 42342,3 Set the print attribute
C 42345,3 Print position: row 0, column 24
C 42348,3 Set the message print position
C 42351,2 Message 46 ("DO YOU WANT TO DRINK THE COFFEE? (Press Y=Yes, N=No)")
C 42353,3 Print it
C 42356,3 Scan the keyboard (ROM KEY-SCAN)
C 42359,1 A=key number
C 42360,2 Is it N (key 8)?
C 42362,2 Jump if so
C 42364,2 Is it Y (key 2)?
C 42366,2 Jump back if not
C 42368,3 Clear the side panel
C 42371,2 Attribute: bright white ink on black
C 42373,3 Set the print attribute
C 42376,3 Print position: row 0, column 24
C 42379,3 Set the message print position
C 42382,2 Message 45 ("YOU DRINK THE COFFEE")
C 42384,3 Print it
C 42387,2 A=20
C 42389,3 Set the random number range
C 42392,3 A=random number from 0 to 19
C 42395,3 Store it as the amount to add
C 42398,2 Offset 11: morale
C 42400,3 Set offset of the field to adjust
C 42403,3 Add it to the unit's morale
C 42406,2 A=10
C 42408,3 Set the random number range
C 42411,3 A=random number from 0 to 9
C 42414,3 Store it as the amount to add
C 42417,2 Offset 32: stamina
C 42419,3 Set offset of the field to adjust
C 42422,3 Add it to the unit's stamina
C 42425,2 A=0
C 42427,4 No object in use
C 42431,3 HL=address of the unit's record
C 42434,4 Point HL at byte 19
C 42438,3 DE=2
C 42441,1 Move to the next slot
C 42442,1 A=object in the slot
C 42443,2 Is it the COFFEE?
C 42445,2 Jump back if not
C 42447,2 Empty the slot
C 42449,2 A=0
C 42451,3 The unit has no action points left
C 42454,3 Make the drinking sound (#R42659)
C 42457,3 Play a sound effect
C 42460,3 Change the unit's tile
C 42463,3 Show the unit's panel
C 42466,1 Return
b 42467 Leftover code
D 42467 Nothing uses these 16 bytes, which are code: a CALL to #R35921 followed by a JP into the middle of the unit selection routine (#R30754), and the stump of a routine that would have followed a line across the map: it fetches the target cell, stores HL at its own address, calls the next instruction and returns. The 2 Players tape keeps a longer version of it; see #LINK(Labels#draft)(the page of Julian Gollop's own names). See #LINK(Trivia#leftovers)(the trivia page).
B 42467,16,8
b 42483 Sound effects
D 42483 Used by the routine at #R42767. Each sound effect is: the number of steps, the number of sweeps in each step, a delay scale, the number of half-cycles n, and then n pairs of (delay, change). In each sweep the speaker is toggled n times, after delay x scale loops each time; after each step every delay has its change added to it. The routine always copies 20 bytes, so a definition can run on into the next one.
B 42483,8,8 Footstep (#R31053)
B 42491,14,8,6 Shot hits (#R40229) and the end-of-game tune
B 42505,14,8,6 Explosion (#R31806)
B 42519,18,8*2,2 Unused sound effect
B 42537,14,8,6 Terrain hit (#R33384)
B 42551,12,8,4 Key accepted (#R24700, #R30646)
B 42563,10,8,2 Object dropped (#R37174)
B 42573,10,8,2 Object picked up (#R37965)
B 42583,20,8*2,4 Unit dies (#R31394)
B 42603,12,8,4 No ammunition to load (#R40370): its fifth pair is the first two bytes of the next sound
B 42615,6,6 Object changed (#R36635)
B 42621,16,8 Probe used (#R42000)
B 42637,10,8,2 Droid switched on (#R41744)
B 42647,12,8,4 Lawn mower (#R41744)
B 42659,12,8,4 Coffee drunk (#R42321)
B 42671,16,8 Coffee machine (#R41744)
B 42687,14,8,6 End-of-game tune only (#R30116)
B 42701,16,8 New turn (#R24956)
B 42717,12,8,4 Weapon loaded (#R40370)
B 42729,8,8 Unit selected (#R30694)
B 42737,20,8*2,4 Sound workspace (a copy of the effect being played)
B 42757,1,1 Speaker state (bit 4)
c 42758 Copy a sound effect to the workspace
D 42758 Used by the routines at #R33384, #R40229 and #R42767.
R 42758 HL Address of the sound effect
C 42758,3 DE=sound workspace
C 42761,3 BC=20 (bytes)
C 42764,2 Copy the definition
C 42766,1 Return
c 42767 Play a sound effect
D 42767 Used by many routines. The entry point at #R42770 plays the sound already in the workspace again.
R 42767 HL Address of the sound effect
C 42767,3 Copy the sound effect to the workspace
N 42770 This entry point is used by the routines at #R31806, #R33384 and #R40229.
C 42770,3 A=number of steps
C 42773,1 B=steps
C 42774,1 Save the step counter
C 42775,3 A=number of sweeps
C 42778,1 B=sweeps
C 42779,1 Save the sweep counter
C 42780,3 A=number of half-cycles
C 42783,1 B=half-cycles
C 42784,3 Point at the first (delay, change) pair
C 42787,3 DE=2
C 42790,1 Save the half-cycle counter
C 42791,1 B=delay
C 42792,3 A=delay scale
C 42795,1 C=scale
C 42796,1 Count down
C 42797,2 Loop back
C 42799,2 Loop back delay times
C 42801,3 A=speaker state
C 42804,2 Toggle the speaker bit
C 42806,3 Store it
C 42809,2 Send it to the speaker
C 42811,1 Restore the half-cycle counter
C 42812,1 Move to the next pair
C 42813,2 Loop back for all the half-cycles
C 42815,1 Restore the sweep counter
C 42816,2 Loop back for all the sweeps
C 42818,3 Point at the first pair
C 42821,3 A=number of half-cycles
C 42824,1 B=half-cycles
C 42825,3 DE=2
C 42828,1 A=delay
C 42829,1 Move to the change
C 42830,1 Add it
C 42831,1 Back to the delay
C 42832,1 Store the new delay
C 42833,1 Move to the next pair
C 42834,2 Loop back for all the pairs
C 42836,1 Restore the step counter
C 42837,2 Loop back for all the steps
C 42839,1 Return
b 42840 Shot sound variables
D 42840 Used by the routines at #R32341 and #R42843.
B 42840,1,1 Pitch (the delay grows by 1 each tick, from 1 to 131)
W 42841,2,2 Timer
c 42843 Make a tick of the shot sound
D 42843 Used by the routines at #R32341 and #R32509. Each tick plays cycles of the shot's whine, each one slightly lower than the last, until their delays add up to 130. The pitch carries on from one tick to the next, so the whine falls as the shot travels; once the delay reaches 131 it stays there, and each tick then ends with a short pause.
C 42843,3 HL=0
C 42846,3 Reset the timer
C 42849,2 A=16 (speaker bit on)
C 42851,2 Send it to the speaker
C 42853,3 A=pitch
C 42856,1 B=delay
C 42857,1 Wait
C 42858,2 Loop back
C 42860,3 A=pitch
C 42863,3 DE=pitch
C 42866,3 HL=timer
C 42869,1 Add the pitch
C 42870,3 Store the timer
C 42873,3 DE=130
C 42876,1 Clear the carry flag
C 42877,2 Has the timer reached 130?
C 42879,2 Jump if so
C 42881,2 A=0 (speaker bit off)
C 42883,2 Send it to the speaker
C 42885,3 A=pitch
C 42888,1 B=delay
C 42889,1 Wait
C 42890,2 Loop back
C 42892,3 HL=pitch
C 42895,1 Lower the pitch
C 42896,1 A=new pitch
C 42897,2 Has it reached 132?
C 42899,2 Jump back if not
C 42901,2 A=131
C 42903,3 Keep it at 131
C 42906,2 Jump back
C 42908,3 A=pitch
C 42911,2 Is it 131?
C 42913,1 Return if not
C 42914,2 B=255
C 42916,4 Pause
C 42920,2 Loop back
C 42922,1 Return
b 42923 Message table A
D 42923 Used by the routine at #R34852. 112 entries of four bytes: the address of the text, its length and an unused 0.
W 42923,2,2 Message 0: three blank lines
B 42925,2,2
W 42927,2,2 Message 1: "WALL"
B 42929,2,2
W 42931,2,2 Message 2: "DROID / BAY"
B 42933,2,2
W 42935,2,2 Message 3: "DROID / MEND"
B 42937,2,2
W 42939,2,2 Message 4: "PILLAR"
B 42941,2,2
W 42943,2,2 Message 5: "DEFENCE / LASER"
B 42945,2,2
W 42947,2,2 Message 6: "SUIT / RACK"
B 42949,2,2
W 42951,2,2 Message 7: "GAS / CANNIS- / TERS"
B 42953,2,2
W 42955,2,2 Message 8: "FUEL / DRUMS"
B 42957,2,2
W 42959,2,2 Message 9: "MOON / ROVER"
B 42961,2,2
W 42963,2,2 Message 10: "LOO"
B 42965,2,2
W 42967,2,2 Message 11: "SPARE / ENGINE"
B 42969,2,2
W 42971,2,2 Message 12: "SPARE / TYRES"
B 42973,2,2
W 42975,2,2 Message 13: "WALL / CONTROLS"
B 42977,2,2
W 42979,2,2 Message 14: "SMALL / CRATER"
B 42981,2,2
W 42983,2,2 Message 15: "LARGE / CRATER"
B 42985,2,2
W 42987,2,2 Message 16: "AIRLOCK / DOOR"
B 42989,2,2
W 42991,2,2 Message 17: "SLIDING / DOOR"
B 42993,2,2
W 42995,2,2 Message 18: "SECURITY / DOOR"
B 42997,2,2
W 42999,2,2 Message 19: "DESK"
B 43001,2,2
W 43003,2,2 Message 20: "CHAIR"
B 43005,2,2
W 43007,2,2 Message 21: "WORK / BENCH"
B 43009,2,2
W 43011,2,2 Message 22: "ANALYSER"
B 43013,2,2
W 43015,2,2 Message 23: "CHAIRS"
B 43017,2,2
W 43019,2,2 Message 24: "COFFEE / MACHINE"
B 43021,2,2
W 43023,2,2 Message 25: "WINDOW"
B 43025,2,2
W 43027,2,2 Message 26: "WATER / TANK"
B 43029,2,2
W 43031,2,2 Message 27: "WATER / PUMP"
B 43033,2,2
W 43035,2,2 Message 28: "PROCESS / REDUCER"
B 43037,2,2
W 43039,2,2 Message 29: "CONVEYOR / BELT"
B 43041,2,2
W 43043,2,2 Message 30: "EXTRACT / MACHINE"
B 43045,2,2
W 43047,2,2 Message 31: "ALGAE / TANK"
B 43049,2,2
W 43051,2,2 Message 32: "CONTROL / SYSTEM"
B 43053,2,2
W 43055,2,2 Message 33: "VID- / SCREEN"
B 43057,2,2
W 43059,2,2 Message 34: "ISAAC / COMP"
B 43061,2,2
W 43063,2,2 Message 35: "BUSH"
B 43065,2,2
W 43067,2,2 Message 36: "TREE"
B 43069,2,2
W 43071,2,2 Message 37: "FOUNTAIN"
B 43073,2,2
W 43075,2,2 Message 38: "FLOWER"
B 43077,2,2
W 43079,2,2 Message 39: "GRASS"
B 43081,2,2
W 43083,2,2 Message 40: "REACTOR"
B 43085,2,2
W 43087,2,2 Message 41: "ACCESS / WAY"
B 43089,2,2
W 43091,2,2 Message 42: "GENERA- / TOR"
B 43093,2,2
W 43095,2,2 Message 43: "BED"
B 43097,2,2
W 43099,2,2 Message 44: "SHOWER"
B 43101,2,2
W 43103,2,2 Message 45: "BATH"
B 43105,2,2
W 43107,2,2 Message 46: "TABLE"
B 43109,2,2
W 43111,2,2 Message 47: "LOCKERS"
B 43113,2,2
W 43115,2,2 Message 48: "FOOD / MACHINE"
B 43117,2,2
W 43119,2,2 Message 49: "MEDI- / BE"
B 43121,2,2
W 43123,2,2 Message 50: "LIFE / MONITORS"
B 43125,2,2
W 43127,2,2 Message 51: "CUPBOARD"
B 43129,2,2
W 43131,2,2 Message 52: "PILE OF / RUBBLE"
B 43133,2,2
W 43135,2,2 Message 53: the cursor information panel labels
B 43137,2,2
W 43139,2,2 Message 54: 24 blank lines
B 43141,2,2
W 43143,2,2 Message 55: "OPEN / DOOR"
B 43145,2,2
W 43147,2,2 Message 56: "LASER / GUN"
B 43149,2,2
W 43151,2,2 Message 57: "LASER / PISTOL"
B 43153,2,2
W 43155,2,2 Message 58: "LASER / HEAD"
B 43157,2,2
W 43159,2,2 Message 59: "PISTOL"
B 43161,2,2
W 43163,2,2 Message 60: "AUTO- / RIFLE"
B 43165,2,2
W 43167,2,2 Message 61: "ZEEKER"
B 43169,2,2
W 43171,2,2 Message 62: "BLAST / TORCH"
B 43173,2,2
W 43175,2,2 Message 63: "LIGHT / SABRE"
B 43177,2,2
W 43179,2,2 Message 64: "PHOTON"
B 43181,2,2
W 43183,2,2 Message 65: "DEAD / BODY"
B 43185,2,2
W 43187,2,2 Message 66: "SENTRY / DROID"
B 43189,2,2
W 43191,2,2 Message 67: "ANDROID"
B 43193,2,2
W 43195,2,2 Message 68: "MASTER / DROID"
B 43197,2,2
W 43199,2,2 Message 69: "PATROL / DROID"
B 43201,2,2
W 43203,2,2 Message 70: "COMBAT / DROID"
B 43205,2,2
W 43207,2,2 Message 71: "COFFEE / TOKEN"
B 43209,2,2
W 43211,2,2 Message 72: "CRATES"
B 43213,2,2
W 43215,2,2 Message 73: "DROID / PROBE"
B 43217,2,2
W 43219,2,2 Message 74: "MEDI- / PROBE"
B 43221,2,2
W 43223,2,2 Message 75: "DROID / KEY"
B 43225,2,2
W 43227,2,2 Message 76: "LAWN / MOWER"
B 43229,2,2
W 43231,2,2 Message 77: "LASER / PACK-1"
B 43233,2,2
W 43235,2,2 Message 78: "LASER / PACK-2"
B 43237,2,2
W 43239,2,2 Message 79: "PISTOL / CLIP"
B 43241,2,2
W 43243,2,2 Message 80: "RIFLE / CLIP"
B 43245,2,2
W 43247,2,2 Message 81: "KEY"
B 43249,2,2
W 43251,2,2 Message 82: "LASER / PACK-3"
B 43253,2,2
W 43255,2,2 Message 83: "COFFEE"
B 43257,2,2
W 43259,2,2 Message 84: "LEEDER / KRENON"
B 43261,2,2
W 43263,2,2 Message 85: "LEON / TROTSKY"
B 43265,2,2
W 43267,2,2 Message 86: "BILLY / BRAGG"
B 43269,2,2
W 43271,2,2 Message 87: "ELANE / FREUYH"
B 43273,2,2
W 43275,2,2 Message 88: "JIM / DIGRIZ"
B 43277,2,2
W 43279,2,2 Message 89: "JILL"
B 43281,2,2
W 43283,2,2 Message 90: "KURT / LEVINE"
B 43285,2,2
W 43287,2,2 Message 91: "JOEY"
B 43289,2,2
W 43291,2,2 Message 92: "TOPPER / HENLEY"
B 43293,2,2
W 43295,2,2 Message 93: "OBIWAN / KENOBI"
B 43297,2,2
W 43299,2,2 Message 94: "JASPER / PRUNE"
B 43301,2,2
W 43303,2,2 Message 95: "NELSON / SMITH"
B 43305,2,2
W 43307,2,2 Message 96: "ZEERA / CAMAY"
B 43309,2,2
W 43311,2,2 Message 97: "SLARTY / BARTFAST"
B 43313,2,2
W 43315,2,2 Message 98: "DON / CALONI"
B 43317,2,2
W 43319,2,2 Message 99: "RITA / RUMPOLE"
B 43321,2,2
W 43323,2,2 Message 100: "NED / NARKEY"
B 43325,2,2
W 43327,2,2 Message 101: "ZAC / DOLITTLE"
B 43329,2,2
W 43331,2,2 Message 102: "LUKE / SOLO"
B 43333,2,2
W 43335,2,2 Message 103: "RATFACE / FLANIGAN"
B 43337,2,2
W 43339,2,2 Message 104: "BASIL / MCNEE"
B 43341,2,2
W 43343,2,2 Message 105: "SHONA / SPARK"
B 43345,2,2
W 43347,2,2 Message 106: "DICK / TURVEY"
B 43349,2,2
W 43351,2,2 Message 107: "CRIMSON / PLUCK"
B 43353,2,2
W 43355,2,2 Message 108: "STIKE / VOMIT"
B 43357,2,2
W 43359,2,2 Message 109: "SID / VICIOUS"
B 43361,2,2
W 43363,2,2 Message 110: "WHAT DIFFICULTY LEVEL / DO YOU WANT?"
B 43365,2,2
W 43367,2,2 Message 111: "(PRESS 1 TO 8)"
B 43369,2,2
t 43371 Messages 0 to 111 (table A)
D 43371 Used by the routine at #R34852. The names of the terrain (1 to 52), the panel labels (53 and 54), the names of the objects (55 to 83) and the units (84 to 109), and the difficulty prompt (110 and 111). Names 100 to 109 are never used: see #LINK(Trivia#names)(the trivia page).
T 43371,26,26 Message 0
T 43397,4,4 Message 1
T 43401,9,9 Message 2
T 43410,10,10 Message 3
T 43420,6,6 Message 4
T 43426,13,13 Message 5
T 43439,9,9 Message 6
T 43448,16,16 Message 7
T 43464,10,10 Message 8
T 43474,10,10 Message 9
T 43484,3,3 Message 10
T 43487,12,12 Message 11
T 43499,11,11 Message 12
T 43510,13,13 Message 13
T 43523,12,12 Message 14
T 43535,12,12 Message 15
T 43547,12,12 Message 16
T 43559,12,12 Message 17
T 43571,13,13 Message 18
T 43584,4,4 Message 19
T 43588,5,5 Message 20
T 43593,10,10 Message 21
T 43603,8,8 Message 22
T 43611,6,6 Message 23
T 43617,14,14 Message 24
T 43631,6,6 Message 25
T 43637,10,10 Message 26
T 43647,10,10 Message 27
T 43657,15,15 Message 28
T 43672,13,13 Message 29
T 43685,15,15 Message 30
T 43700,10,10 Message 31
T 43710,14,14 Message 32
T 43724,11,11 Message 33
T 43735,10,10 Message 34
T 43745,4,4 Message 35
T 43749,4,4 Message 36
T 43753,8,8 Message 37
T 43761,6,6 Message 38
T 43767,5,5 Message 39
T 43772,7,7 Message 40
T 43779,10,10 Message 41
T 43789,11,11 Message 42
T 43800,3,3 Message 43
T 43803,6,6 Message 44
T 43809,4,4 Message 45
T 43813,5,5 Message 46
T 43818,7,7 Message 47
T 43825,12,12 Message 48
T 43837,8,8 Message 49
T 43845,1,1
T 43846,13,13 Message 50
T 43859,8,8 Message 51
T 43867,14,14 Message 52
T 43881,153,45*3,18 Message 53
T 44034,215,45*4,35 Message 54
T 44249,9,9 Unused (a 25th blank line)
T 44258,9,9 Message 55
T 44267,9,9 Message 56
T 44276,12,12 Message 57
T 44288,10,10 Message 58
T 44298,6,6 Message 59
T 44304,11,11 Message 60
T 44315,6,6 Message 61
T 44321,11,11 Message 62
T 44332,11,11 Message 63
T 44343,6,6 Message 64
T 44349,9,9 Message 65
T 44358,12,12 Message 66
T 44370,7,7 Message 67
T 44377,12,12 Message 68
T 44389,12,12 Message 69
T 44401,12,12 Message 70
T 44413,12,12 Message 71
T 44425,6,6 Message 72
T 44431,11,11 Message 73
T 44442,11,11 Message 74
T 44453,9,9 Message 75
T 44462,10,10 Message 76
T 44472,12,12 Message 77
T 44484,12,12 Message 78
T 44496,11,11 Message 79
T 44507,10,10 Message 80
T 44517,3,3 Message 81
T 44520,12,12 Message 82
T 44532,6,6 Message 83
T 44538,13,13 Message 84
T 44551,12,12 Message 85
T 44563,11,11 Message 86
T 44574,12,12 Message 87
T 44586,10,10 Message 88
T 44596,4,4 Message 89
T 44600,11,11 Message 90
T 44611,4,4 Message 91
T 44615,13,13 Message 92
T 44628,13,13 Message 93
T 44641,12,12 Message 94
T 44653,12,12 Message 95
T 44665,11,11 Message 96
T 44676,15,15 Message 97
T 44691,10,10 Message 98
T 44701,12,12 Message 99
T 44713,10,10 Message 100
T 44723,12,12 Message 101
T 44735,9,9 Message 102
T 44744,16,16 Message 103
T 44760,11,11 Message 104
T 44771,11,11 Message 105
T 44782,11,11 Message 106
T 44793,13,13 Message 107
T 44806,11,11 Message 108
T 44817,11,11 Message 109
T 44828,34,34 Message 110
T 44862,14,14 Message 111
b 44876 Name table
D 44876 Used by the routine at #R34767. For each map code, the number of the message in table A that names it. Codes with no name point at message 0 (blank).
D 44876 Julian Gollop's own label for this table was NAMDAT (see #LINK(Labels)(his names)).
B 44876,1,1 Map code 0: message 0 ((blank))
B 44877,1,1 Map code 1: message 1 (WALL)
B 44878,1,1 Map code 2: message 1 (WALL)
B 44879,1,1 Map code 3: message 1 (WALL)
B 44880,1,1 Map code 4: message 1 (WALL)
B 44881,1,1 Map code 5: message 1 (WALL)
B 44882,1,1 Map code 6: message 1 (WALL)
B 44883,1,1 Map code 7: message 1 (WALL)
B 44884,1,1 Map code 8: message 1 (WALL)
B 44885,1,1 Map code 9: message 1 (WALL)
B 44886,1,1 Map code 10: message 1 (WALL)
B 44887,1,1 Map code 11: message 1 (WALL)
B 44888,1,1 Map code 12: message 1 (WALL)
B 44889,1,1 Map code 13: message 1 (WALL)
B 44890,1,1 Map code 14: message 1 (WALL)
B 44891,1,1 Map code 15: message 1 (WALL)
B 44892,1,1 Map code 16: message 1 (WALL)
B 44893,1,1 Map code 17: message 1 (WALL)
B 44894,1,1 Map code 18: message 1 (WALL)
B 44895,1,1 Map code 19: message 1 (WALL)
B 44896,1,1 Map code 20: message 1 (WALL)
B 44897,1,1 Map code 21: message 1 (WALL)
B 44898,1,1 Map code 22: message 1 (WALL)
B 44899,1,1 Map code 23: message 1 (WALL)
B 44900,1,1 Map code 24: message 1 (WALL)
B 44901,1,1 Map code 25: message 1 (WALL)
B 44902,1,1 Map code 26: message 1 (WALL)
B 44903,1,1 Map code 27: message 1 (WALL)
B 44904,1,1 Map code 28: message 1 (WALL)
B 44905,1,1 Map code 29: message 1 (WALL)
B 44906,1,1 Map code 30: message 1 (WALL)
B 44907,1,1 Map code 31: message 1 (WALL)
B 44908,1,1 Map code 32: message 1 (WALL)
B 44909,1,1 Map code 33: message 1 (WALL)
B 44910,1,1 Map code 34: message 1 (WALL)
B 44911,1,1 Map code 35: message 1 (WALL)
B 44912,1,1 Map code 36: message 1 (WALL)
B 44913,1,1 Map code 37: message 1 (WALL)
B 44914,1,1 Map code 38: message 2 (DROID / BAY)
B 44915,1,1 Map code 39: message 2 (DROID / BAY)
B 44916,1,1 Map code 40: message 3 (DROID / MEND)
B 44917,1,1 Map code 41: message 4 (PILLAR)
B 44918,1,1 Map code 42: message 5 (DEFENCE / LASER)
B 44919,1,1 Map code 43: message 6 (SUIT / RACK)
B 44920,1,1 Map code 44: message 7 (GAS / CANNIS- / TERS)
B 44921,1,1 Map code 45: message 8 (FUEL / DRUMS)
B 44922,1,1 Map code 46: message 9 (MOON / ROVER)
B 44923,1,1 Map code 47: message 9 (MOON / ROVER)
B 44924,1,1 Map code 48: message 9 (MOON / ROVER)
B 44925,1,1 Map code 49: message 9 (MOON / ROVER)
B 44926,1,1 Map code 50: message 10 (LOO)
B 44927,1,1 Map code 51: message 11 (SPARE / ENGINE)
B 44928,1,1 Map code 52: message 13 (WALL / CONTROLS)
B 44929,1,1 Map code 53: message 13 (WALL / CONTROLS)
B 44930,1,1 Map code 54: message 13 (WALL / CONTROLS)
B 44931,1,1 Map code 55: message 13 (WALL / CONTROLS)
B 44932,1,1 Map code 56: message 14 (SMALL / CRATER)
B 44933,1,1 Map code 57: message 15 (LARGE / CRATER)
B 44934,1,1 Map code 58: message 15 (LARGE / CRATER)
B 44935,1,1 Map code 59: message 15 (LARGE / CRATER)
B 44936,1,1 Map code 60: message 15 (LARGE / CRATER)
B 44937,1,1 Map code 61: message 16 (AIRLOCK / DOOR)
B 44938,1,1 Map code 62: message 16 (AIRLOCK / DOOR)
B 44939,1,1 Map code 63: message 12 (SPARE / TYRES)
B 44940,1,1 Map code 64: message 17 (SLIDING / DOOR)
B 44941,1,1 Map code 65: message 17 (SLIDING / DOOR)
B 44942,1,1 Map code 66: message 18 (SECURITY / DOOR)
B 44943,1,1 Map code 67: message 18 (SECURITY / DOOR)
B 44944,1,1 Map code 68: message 19 (DESK)
B 44945,1,1 Map code 69: message 19 (DESK)
B 44946,1,1 Map code 70: message 20 (CHAIR)
B 44947,1,1 Map code 71: message 20 (CHAIR)
B 44948,1,1 Map code 72: message 20 (CHAIR)
B 44949,1,1 Map code 73: message 20 (CHAIR)
B 44950,1,1 Map code 74: message 21 (WORK / BENCH)
B 44951,1,1 Map code 75: message 22 (ANALYSER)
B 44952,1,1 Map code 76: message 23 (CHAIRS)
B 44953,1,1 Map code 77: message 24 (COFFEE / MACHINE)
B 44954,1,1 Map code 78: message 25 (WINDOW)
B 44955,1,1 Map code 79: message 26 (WATER / TANK)
B 44956,1,1 Map code 80: message 26 (WATER / TANK)
B 44957,1,1 Map code 81: message 26 (WATER / TANK)
B 44958,1,1 Map code 82: message 26 (WATER / TANK)
B 44959,1,1 Map code 83: message 26 (WATER / TANK)
B 44960,1,1 Map code 84: message 26 (WATER / TANK)
B 44961,1,1 Map code 85: message 26 (WATER / TANK)
B 44962,1,1 Map code 86: message 26 (WATER / TANK)
B 44963,1,1 Map code 87: message 26 (WATER / TANK)
B 44964,1,1 Map code 88: message 27 (WATER / PUMP)
B 44965,1,1 Map code 89: message 28 (PROCESS / REDUCER)
B 44966,1,1 Map code 90: message 29 (CONVEYOR / BELT)
B 44967,1,1 Map code 91: message 28 (PROCESS / REDUCER)
B 44968,1,1 Map code 92: message 28 (PROCESS / REDUCER)
B 44969,1,1 Map code 93: message 28 (PROCESS / REDUCER)
B 44970,1,1 Map code 94: message 29 (CONVEYOR / BELT)
B 44971,1,1 Map code 95: message 28 (PROCESS / REDUCER)
B 44972,1,1 Map code 96: message 28 (PROCESS / REDUCER)
B 44973,1,1 Map code 97: message 28 (PROCESS / REDUCER)
B 44974,1,1 Map code 98: message 28 (PROCESS / REDUCER)
B 44975,1,1 Map code 99: message 30 (EXTRACT / MACHINE)
B 44976,1,1 Map code 100: message 28 (PROCESS / REDUCER)
B 44977,1,1 Map code 101: message 52 (PILE OF / RUBBLE)
B 44978,1,1 Map code 102: message 31 (ALGAE / TANK)
B 44979,1,1 Map code 103: message 31 (ALGAE / TANK)
B 44980,1,1 Map code 104: message 31 (ALGAE / TANK)
B 44981,1,1 Map code 105: message 32 (CONTROL / SYSTEM)
B 44982,1,1 Map code 106: message 32 (CONTROL / SYSTEM)
B 44983,1,1 Map code 107: message 32 (CONTROL / SYSTEM)
B 44984,1,1 Map code 108: message 32 (CONTROL / SYSTEM)
B 44985,1,1 Map code 109: message 33 (VID- / SCREEN)
B 44986,1,1 Map code 110: message 32 (CONTROL / SYSTEM)
B 44987,1,1 Map code 111: message 32 (CONTROL / SYSTEM)
B 44988,1,1 Map code 112: message 32 (CONTROL / SYSTEM)
B 44989,1,1 Map code 113: message 32 (CONTROL / SYSTEM)
B 44990,1,1 Map code 114: message 34 (ISAAC / COMP)
B 44991,1,1 Map code 115: message 35 (BUSH)
B 44992,1,1 Map code 116: message 36 (TREE)
B 44993,1,1 Map code 117: message 36 (TREE)
B 44994,1,1 Map code 118: message 36 (TREE)
B 44995,1,1 Map code 119: message 36 (TREE)
B 44996,1,1 Map code 120: message 37 (FOUNTAIN)
B 44997,1,1 Map code 121: message 38 (FLOWER)
B 44998,1,1 Map code 122: message 38 (FLOWER)
B 44999,1,1 Map code 123: message 38 (FLOWER)
B 45000,1,1 Map code 124: message 39 (GRASS)
B 45001,1,1 Map code 125: message 40 (REACTOR)
B 45002,1,1 Map code 126: message 41 (ACCESS / WAY)
B 45003,1,1 Map code 127: message 42 (GENERA- / TOR)
B 45004,1,1 Map code 128: message 42 (GENERA- / TOR)
B 45005,1,1 Map code 129: message 43 (BED)
B 45006,1,1 Map code 130: message 43 (BED)
B 45007,1,1 Map code 131: message 44 (SHOWER)
B 45008,1,1 Map code 132: message 45 (BATH)
B 45009,1,1 Map code 133: message 46 (TABLE)
B 45010,1,1 Map code 134: message 47 (LOCKERS)
B 45011,1,1 Map code 135: message 47 (LOCKERS)
B 45012,1,1 Map code 136: message 48 (FOOD / MACHINE)
B 45013,1,1 Map code 137: message 49 (MEDI- / BE)
B 45014,1,1 Map code 138: message 50 (LIFE / MONITORS)
B 45015,1,1 Map code 139: message 51 (CUPBOARD)
B 45016,1,1 Map code 140: message 55 (OPEN / DOOR)
B 45017,1,1 Map code 141: message 55 (OPEN / DOOR)
B 45018,1,1 Map code 142: message 0 ((blank))
B 45019,1,1 Map code 143: message 0 ((blank))
B 45020,1,1 Map code 144: message 0 ((blank))
B 45021,1,1 Map code 145: message 0 ((blank))
B 45022,1,1 [QQ_OBJ] Map code 146: message 56 (LASER / GUN)
B 45023,1,1 Map code 147: message 57 (LASER / PISTOL)
B 45024,1,1 Map code 148: message 58 (LASER / HEAD)
B 45025,1,1 Map code 149: message 59 (PISTOL)
B 45026,1,1 Map code 150: message 60 (AUTO- / RIFLE)
B 45027,1,1 Map code 151: message 61 (ZEEKER)
B 45028,1,1 Map code 152: message 62 (BLAST / TORCH)
B 45029,1,1 Map code 153: message 63 (LIGHT / SABRE)
B 45030,1,1 Map code 154: message 64 (PHOTON)
B 45031,1,1 Map code 155: message 65 (DEAD / BODY)
B 45032,1,1 Map code 156: message 66 (SENTRY / DROID)
B 45033,1,1 Map code 157: message 67 (ANDROID)
B 45034,1,1 Map code 158: message 68 (MASTER / DROID)
B 45035,1,1 Map code 159: message 69 (PATROL / DROID)
B 45036,1,1 Map code 160: message 70 (COMBAT / DROID)
B 45037,1,1 Map code 161: message 71 (COFFEE / TOKEN)
B 45038,1,1 Map code 162: message 72 (CRATES)
B 45039,1,1 Map code 163: message 73 (DROID / PROBE)
B 45040,1,1 Map code 164: message 74 (MEDI- / PROBE)
B 45041,1,1 Map code 165: message 75 (DROID / KEY)
B 45042,1,1 Map code 166: message 76 (LAWN / MOWER)
B 45043,1,1 Map code 167: message 77 (LASER / PACK-1)
B 45044,1,1 Map code 168: message 78 (LASER / PACK-2)
B 45045,1,1 Map code 169: message 79 (PISTOL / CLIP)
B 45046,1,1 Map code 170: message 80 (RIFLE / CLIP)
B 45047,1,1 Map code 171: message 81 (KEY)
B 45048,1,1 Map code 172: message 82 (LASER / PACK-3)
B 45049,1,1 Map code 173: message 83 (COFFEE)
B 45050,1,1 Map code 174: message 65 (DEAD / BODY)
B 45051,1,1 Map code 175: message 0 ((blank))
B 45052,1,1 Map code 176: message 0 ((blank))
B 45053,1,1 Map code 177: message 0 ((blank))
B 45054,1,1 Map code 178: message 0 ((blank))
B 45055,1,1 Map code 179: message 0 ((blank))
B 45056,1,1 Map code 180: message 0 ((blank))
B 45057,1,1 Map code 181: message 0 ((blank))
B 45058,1,1 Map code 182: message 0 ((blank))
B 45059,1,1 Map code 183: message 0 ((blank))
B 45060,1,1 Map code 184: message 0 ((blank))
B 45061,1,1 Map code 185: message 0 ((blank))
B 45062,1,1 Map code 186: message 0 ((blank))
B 45063,1,1 Map code 187: message 0 ((blank))
B 45064,1,1 Map code 188: message 0 ((blank))
B 45065,1,1 Map code 189: message 0 ((blank))
B 45066,1,1 Map code 190: message 0 ((blank))
B 45067,1,1 Map code 191: message 0 ((blank))
B 45068,1,1 Map code 192: message 0 ((blank))
B 45069,1,1 Map code 193: message 0 ((blank))
B 45070,1,1 Map code 194: message 0 ((blank))
B 45071,1,1 Map code 195: message 0 ((blank))
B 45072,1,1 Map code 196: message 0 ((blank))
B 45073,1,1 Map code 197: message 0 ((blank))
B 45074,1,1 Map code 198: message 0 ((blank))
B 45075,1,1 Map code 199: message 0 ((blank))
B 45076,1,1 [QQ_CHR] Map code 200: message 84 (LEEDER / KRENON)
B 45077,1,1 Map code 201: message 85 (LEON / TROTSKY)
B 45078,1,1 Map code 202: message 86 (BILLY / BRAGG)
B 45079,1,1 Map code 203: message 87 (ELANE / FREUYH)
B 45080,1,1 Map code 204: message 88 (JIM / DIGRIZ)
B 45081,1,1 Map code 205: message 89 (JILL)
B 45082,1,1 Map code 206: message 90 (KURT / LEVINE)
B 45083,1,1 Map code 207: message 91 (JOEY)
B 45084,1,1 Map code 208: message 70 (COMBAT / DROID)
B 45085,1,1 Map code 209: message 70 (COMBAT / DROID)
B 45086,1,1 Map code 210: message 92 (TOPPER / HENLEY)
B 45087,1,1 Map code 211: message 93 (OBIWAN / KENOBI)
B 45088,1,1 Map code 212: message 94 (JASPER / PRUNE)
B 45089,1,1 Map code 213: message 95 (NELSON / SMITH)
B 45090,1,1 Map code 214: message 70 (COMBAT / DROID)
B 45091,1,1 Map code 215: message 96 (ZEERA / CAMAY)
B 45092,1,1 Map code 216: message 97 (SLARTY / BARTFAST)
B 45093,1,1 Map code 217: message 98 (DON / CALONI)
B 45094,1,1 Map code 218: message 99 (RITA / RUMPOLE)
B 45095,1,1 Map code 219: message 70 (COMBAT / DROID)
B 45096,1,1 Map code 220: message 66 (SENTRY / DROID)
B 45097,1,1 Map code 221: message 66 (SENTRY / DROID)
B 45098,1,1 Map code 222: message 66 (SENTRY / DROID)
B 45099,1,1 Map code 223: message 66 (SENTRY / DROID)
B 45100,1,1 Map code 224: message 66 (SENTRY / DROID)
B 45101,1,1 Map code 225: message 66 (SENTRY / DROID)
B 45102,1,1 Map code 226: message 66 (SENTRY / DROID)
B 45103,1,1 Map code 227: message 66 (SENTRY / DROID)
B 45104,1,1 Map code 228: message 66 (SENTRY / DROID)
B 45105,1,1 Map code 229: message 67 (ANDROID)
B 45106,1,1 Map code 230: message 67 (ANDROID)
B 45107,1,1 Map code 231: message 67 (ANDROID)
B 45108,1,1 Map code 232: message 67 (ANDROID)
B 45109,1,1 Map code 233: message 67 (ANDROID)
B 45110,1,1 Map code 234: message 67 (ANDROID)
B 45111,1,1 Map code 235: message 67 (ANDROID)
B 45112,1,1 Map code 236: message 67 (ANDROID)
B 45113,1,1 Map code 237: message 67 (ANDROID)
B 45114,1,1 Map code 238: message 67 (ANDROID)
B 45115,1,1 Map code 239: message 67 (ANDROID)
B 45116,1,1 Map code 240: message 67 (ANDROID)
B 45117,1,1 Map code 241: message 69 (PATROL / DROID)
B 45118,1,1 Map code 242: message 69 (PATROL / DROID)
B 45119,1,1 Map code 243: message 69 (PATROL / DROID)
B 45120,1,1 Map code 244: message 69 (PATROL / DROID)
B 45121,1,1 Map code 245: message 69 (PATROL / DROID)
B 45122,1,1 Map code 246: message 69 (PATROL / DROID)
B 45123,1,1 Map code 247: message 69 (PATROL / DROID)
B 45124,1,1 Map code 248: message 69 (PATROL / DROID)
B 45125,1,1 Map code 249: message 69 (PATROL / DROID)
B 45126,1,1 Map code 250: message 68 (MASTER / DROID)
B 45127,1,1 Map code 251: message 68 (MASTER / DROID)
B 45128,1,1 Map code 252: message 68 (MASTER / DROID)
B 45129,1,1 Map code 253: message 68 (MASTER / DROID)
B 45130,1,1 Map code 254: message 68 (MASTER / DROID)
B 45131,1,1 Map code 255: message 68 (MASTER / DROID)
b 45132 Unit graphics table
D 45132 Used by the routine at #R36939. For each unit type, 32 two-byte entries: the address of the unit's tile graphic with nothing in use, then with each object from code 146 up. Only humans can change their object, so only the first row matters; the rows for types 1 to 3 are partly filled, and the rows for types 4 and 5 would lie in the damage table that follows.
D 45132 Julian Gollop's own label for this table was PUTDAT (see #LINK(Labels)(his names)).
N 45132 Type 0 (human).
W 45132,2,2 With nothing in use: #HTML(<img class="tile" src="../images/units/human_00.png" alt="">)
W 45134,2,2 With LASER GUN (146): #HTML(<img class="tile" src="../images/units/human_01.png" alt="">)
W 45136,2,2 With LASER PISTOL (147): #HTML(<img class="tile" src="../images/units/human_02.png" alt="">)
W 45138,2,2 With LASER HEAD (148): #HTML(<img class="tile" src="../images/units/human_03.png" alt="">)
W 45140,2,2 With PISTOL (149): #HTML(<img class="tile" src="../images/units/human_04.png" alt="">)
W 45142,2,2 With AUTO- RIFLE (150): #HTML(<img class="tile" src="../images/units/human_05.png" alt="">)
W 45144,2,2 With ZEEKER (151): #HTML(<img class="tile" src="../images/units/human_06.png" alt="">)
W 45146,2,2 With BLAST TORCH (152): #HTML(<img class="tile" src="../images/units/human_07.png" alt="">)
W 45148,2,2 With LIGHT SABRE (153): #HTML(<img class="tile" src="../images/units/human_08.png" alt="">)
W 45150,2,2 With PHOTON (154): #HTML(<img class="tile" src="../images/units/human_09.png" alt="">)
W 45152,2,2 With DEAD BODY (155): #HTML(<img class="tile" src="../images/units/human_10.png" alt="">)
W 45154,2,2 With SENTRY DROID (156): #HTML(<img class="tile" src="../images/units/human_11.png" alt="">)
W 45156,2,2 With ANDROID (157): #HTML(<img class="tile" src="../images/units/human_12.png" alt="">)
W 45158,2,2 With MASTER DROID (158): #HTML(<img class="tile" src="../images/units/human_13.png" alt="">)
W 45160,2,2 With PATROL DROID (159): #HTML(<img class="tile" src="../images/units/human_14.png" alt="">)
W 45162,2,2 With COMBAT DROID (160): #HTML(<img class="tile" src="../images/units/human_15.png" alt="">)
W 45164,2,2 With COFFEE TOKEN (161): #HTML(<img class="tile" src="../images/units/human_16.png" alt="">)
W 45166,2,2 With CRATES (162): #HTML(<img class="tile" src="../images/units/human_17.png" alt="">)
W 45168,2,2 With DROID PROBE (163): #HTML(<img class="tile" src="../images/units/human_18.png" alt="">)
W 45170,2,2 With MEDI- PROBE (164): #HTML(<img class="tile" src="../images/units/human_19.png" alt="">)
W 45172,2,2 With DROID KEY (165): #HTML(<img class="tile" src="../images/units/human_20.png" alt="">)
W 45174,2,2 With LAWN MOWER (166): #HTML(<img class="tile" src="../images/units/human_21.png" alt="">)
W 45176,2,2 With LASER PACK-1 (167): #HTML(<img class="tile" src="../images/units/human_22.png" alt="">)
W 45178,2,2 With LASER PACK-2 (168): #HTML(<img class="tile" src="../images/units/human_23.png" alt="">)
W 45180,2,2 With PISTOL CLIP (169): #HTML(<img class="tile" src="../images/units/human_24.png" alt="">)
W 45182,2,2 With RIFLE CLIP (170): #HTML(<img class="tile" src="../images/units/human_25.png" alt="">)
W 45184,2,2 With KEY (171): #HTML(<img class="tile" src="../images/units/human_26.png" alt="">)
W 45186,2,2 With LASER PACK-3 (172): #HTML(<img class="tile" src="../images/units/human_27.png" alt="">)
W 45188,2,2 With COFFEE (173): #HTML(<img class="tile" src="../images/units/human_28.png" alt="">)
W 45190,2,2 With DEAD BODY (174): #HTML(<img class="tile" src="../images/units/human_29.png" alt="">)
W 45192,2,2 With ? (175)
W 45194,2,2 With ? (176)
N 45196 Type 1 (sentry droid).
W 45196,2,2 With nothing in use
W 45198,2,2 With LASER GUN (146)
W 45200,2,2 With LASER PISTOL (147)
W 45202,2,2 With LASER HEAD (148)
W 45204,2,2 With PISTOL (149)
W 45206,2,2 With AUTO- RIFLE (150)
W 45208,2,2 With ZEEKER (151)
W 45210,2,2 With BLAST TORCH (152)
W 45212,2,2 With LIGHT SABRE (153)
W 45214,2,2 With PHOTON (154)
W 45216,2,2 With DEAD BODY (155)
W 45218,2,2 With SENTRY DROID (156)
W 45220,2,2 With ANDROID (157)
W 45222,2,2 With MASTER DROID (158)
W 45224,2,2 With PATROL DROID (159)
W 45226,2,2 With COMBAT DROID (160)
W 45228,2,2 With COFFEE TOKEN (161)
W 45230,2,2 With CRATES (162)
W 45232,2,2 With DROID PROBE (163)
W 45234,2,2 With MEDI- PROBE (164)
W 45236,2,2 With DROID KEY (165)
W 45238,2,2 With LAWN MOWER (166)
W 45240,2,2 With LASER PACK-1 (167)
W 45242,2,2 With LASER PACK-2 (168)
W 45244,2,2 With PISTOL CLIP (169)
W 45246,2,2 With RIFLE CLIP (170)
W 45248,2,2 With KEY (171)
W 45250,2,2 With LASER PACK-3 (172)
W 45252,2,2 With COFFEE (173)
W 45254,2,2 With DEAD BODY (174)
W 45256,2,2 With ? (175)
W 45258,2,2 With ? (176)
N 45260 Type 2 (android).
W 45260,2,2 With nothing in use
W 45262,2,2 With LASER GUN (146)
W 45264,2,2 With LASER PISTOL (147)
W 45266,2,2 With LASER HEAD (148)
W 45268,2,2 With PISTOL (149)
W 45270,2,2 With AUTO- RIFLE (150)
W 45272,2,2 With ZEEKER (151)
W 45274,2,2 With BLAST TORCH (152)
W 45276,2,2 With LIGHT SABRE (153)
W 45278,2,2 With PHOTON (154)
W 45280,2,2 With DEAD BODY (155)
W 45282,2,2 With SENTRY DROID (156)
W 45284,2,2 With ANDROID (157)
W 45286,2,2 With MASTER DROID (158)
W 45288,2,2 With PATROL DROID (159)
W 45290,2,2 With COMBAT DROID (160)
W 45292,2,2 With COFFEE TOKEN (161)
W 45294,2,2 With CRATES (162)
W 45296,2,2 With DROID PROBE (163)
W 45298,2,2 With MEDI- PROBE (164)
W 45300,2,2 With DROID KEY (165)
W 45302,2,2 With LAWN MOWER (166)
W 45304,2,2 With LASER PACK-1 (167)
W 45306,2,2 With LASER PACK-2 (168)
W 45308,2,2 With PISTOL CLIP (169)
W 45310,2,2 With RIFLE CLIP (170)
W 45312,2,2 With KEY (171)
W 45314,2,2 With LASER PACK-3 (172)
W 45316,2,2 With COFFEE (173)
W 45318,2,2 With DEAD BODY (174)
W 45320,2,2 With ? (175)
W 45322,2,2 With ? (176)
N 45324 Type 3 (master droid).
W 45324,2,2 With nothing in use
W 45326,2,2 With LASER GUN (146)
W 45328,2,2 With LASER PISTOL (147)
W 45330,2,2 With LASER HEAD (148)
W 45332,2,2 With PISTOL (149)
W 45334,2,2 With AUTO- RIFLE (150)
W 45336,2,2 With ZEEKER (151)
W 45338,2,2 With BLAST TORCH (152)
W 45340,2,2 With LIGHT SABRE (153)
W 45342,2,2 With PHOTON (154)
W 45344,2,2 With DEAD BODY (155)
W 45346,2,2 With SENTRY DROID (156)
W 45348,2,2 With ANDROID (157)
W 45350,2,2 With MASTER DROID (158)
W 45352,2,2 With PATROL DROID (159)
W 45354,2,2 With COMBAT DROID (160)
W 45356,2,2 With COFFEE TOKEN (161)
W 45358,2,2 With CRATES (162)
W 45360,2,2 With DROID PROBE (163)
W 45362,2,2 With MEDI- PROBE (164)
W 45364,2,2 With DROID KEY (165)
W 45366,2,2 With LAWN MOWER (166)
W 45368,2,2 With LASER PACK-1 (167)
W 45370,2,2 With LASER PACK-2 (168)
W 45372,2,2 With PISTOL CLIP (169)
W 45374,2,2 With RIFLE CLIP (170)
W 45376,2,2 With KEY (171)
W 45378,2,2 With LASER PACK-3 (172)
W 45380,2,2 With COFFEE (173)
W 45382,2,2 With DEAD BODY (174)
W 45384,2,2 With ? (175)
W 45386,2,2 With ? (176)
b 45388 Damage table
D 45388 Used by the routine at #R31354. One row of eight bytes for each damage row (from a weapon's melee or fire damage, or a unit's unarmed damage), giving the base damage against each damage class. Units have damage class 0 (humans) or 1 (droids); terrain uses classes 0 to 7. Only the first three columns hold anything, so terrain of damage class 3 or more cannot be harmed.
B 45388,8,8 Row 0: class 0 5, class 1 4, class 2 0
B 45396,8,8 Row 1: class 0 20, class 1 14, class 2 20
B 45404,8,8 Row 2: class 0 22, class 1 17, class 2 12
B 45412,8,8 Row 3: class 0 16, class 1 14, class 2 10
B 45420,8,8 Row 4: class 0 26, class 1 20, class 2 14
B 45428,8,8 Row 5: class 0 18, class 1 18, class 2 12
B 45436,8,8 Row 6: class 0 24, class 1 24, class 2 14
B 45444,8,8 Row 7: class 0 8, class 1 7, class 2 6
B 45452,8,8 Row 8: class 0 60, class 1 70, class 2 90
B 45460,8,8 Row 9: class 0 0, class 1 0, class 2 0
B 45468,8,8 Row 10: class 0 26, class 1 22, class 2 16
B 45476,8,8 Row 11: class 0 6, class 1 2, class 2 0
B 45484,8,8 Row 12: class 0 30, class 1 18, class 2 16
B 45492,8,8 Row 13: class 0 10, class 1 7, class 2 5
B 45500,8,8 Row 14: class 0 0, class 1 0, class 2 0
B 45508,8,8 Row 15: class 0 0, class 1 0, class 2 0
S 45516,84,84
b 45600 Unused opportunity fire buffer
D 45600 The opportunity fire buffers are at 45600+500*(side+1); this block would belong to side -1, so it is never used.
S 45600,500,500
b 46100 Raiders' opportunity fire buffer
D 46100 Used by the routines at #R24956, #R41132 and #R41374. Up to 166 entries of (row, column, firer's code), filled with 255 at the start of each Raiders' turn.
B 46100,500,8*62,4
b 46600 Unit records
D 46600 Used by many routines (#R34782 finds a record). One record of 40 bytes for each of the 55 units, codes 200 to 254. The values here are those at load time. See #LINK(Units)(the units page) for a table of them all and an explanation of each byte.
D 46600 Julian Gollop's own label for this table was UNITS (see #LINK(Labels)(his names)).
N 46600 Unit 200: LEEDER KRENON (Raider, human).
B 46600,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46606,5,5 Action points 22/22, constitution 36/36, wound threshold 12
B 46611,7,7 Morale 250/250, armour 0, damage class 0, unarmed damage 11, weapon skill 6, strength 22
B 46618,3,3 Side 0, object in use nothing, map code under it 0
B 46621,8,8 Carries: PHOTON (154) x18, LIGHT SABRE (153)
B 46629,3,3 Arrives turn 0, area top row 25, left column 0
B 46632,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46637,3,3 Arrival area 11 rows by 3 columns, flags 00000000
N 46640 Unit 201: LEON TROTSKY (Raider, human).
B 46640,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46646,5,5 Action points 19/19, constitution 32/32, wound threshold 10
B 46651,7,7 Morale 230/230, armour 0, damage class 0, unarmed damage 11, weapon skill 2, strength 20
B 46658,3,3 Side 0, object in use nothing, map code under it 0
B 46661,8,8 Carries: LASER GUN (146) x6, LIGHT SABRE (153), LASER PACK-1 (167)
B 46669,3,3 Arrives turn 0, area top row 25, left column 0
B 46672,5,5 Stamina 180/180, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46677,3,3 Arrival area 11 rows by 3 columns, flags 00000000
N 46680 Unit 202: BILLY BRAGG (Raider, human).
B 46680,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46686,5,5 Action points 17/17, constitution 29/29, wound threshold 10
B 46691,7,7 Morale 220/220, armour 0, damage class 0, unarmed damage 11, weapon skill 1, strength 21
B 46698,3,3 Side 0, object in use nothing, map code under it 0
B 46701,8,8 Carries: LASER GUN (146) x6, LASER PISTOL (147) x10
B 46709,3,3 Arrives turn 0, area top row 25, left column 0
B 46712,5,5 Stamina 220/220, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46717,3,3 Arrival area 11 rows by 3 columns, flags 00000000
N 46720 Unit 203: ELANE FREUYH (Raider, human).
B 46720,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46726,5,5 Action points 18/18, constitution 26/26, wound threshold 9
B 46731,7,7 Morale 250/250, armour 0, damage class 0, unarmed damage 11, weapon skill 4, strength 16
B 46738,3,3 Side 0, object in use nothing, map code under it 0
B 46741,8,8 Carries: LASER GUN (146) x6, LIGHT SABRE (153), MEDI- PROBE (164)
B 46749,3,3 Arrives turn 0, area top row 25, left column 0
B 46752,5,5 Stamina 175/175, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46757,3,3 Arrival area 11 rows by 3 columns, flags 00000000
N 46760 Unit 204: JIM DIGRIZ (Raider, human).
B 46760,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46766,5,5 Action points 20/20, constitution 27/27, wound threshold 9
B 46771,7,7 Morale 200/200, armour 0, damage class 0, unarmed damage 11, weapon skill 3, strength 21
B 46778,3,3 Side 0, object in use nothing, map code under it 0
B 46781,8,8 Carries: LASER GUN (146) x6, LIGHT SABRE (153)
B 46789,3,3 Arrives turn 0, area top row 40, left column 4
B 46792,5,5 Stamina 190/190, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46797,3,3 Arrival area 5 rows by 6 columns, flags 00000000
N 46800 Unit 205: JILL (Raider, human).
B 46800,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46806,5,5 Action points 21/21, constitution 26/26, wound threshold 9
B 46811,7,7 Morale 180/180, armour 0, damage class 0, unarmed damage 11, weapon skill 1, strength 17
B 46818,3,3 Side 0, object in use nothing, map code under it 0
B 46821,8,8 Carries: LASER GUN (146) x6, LASER PACK-1 (167)
B 46829,3,3 Arrives turn 0, area top row 40, left column 4
B 46832,5,5 Stamina 170/170, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46837,3,3 Arrival area 5 rows by 6 columns, flags 00000000
N 46840 Unit 206: KURT LEVINE (Raider, human).
B 46840,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46846,5,5 Action points 18/18, constitution 33/33, wound threshold 11
B 46851,7,7 Morale 250/250, armour 0, damage class 0, unarmed damage 11, weapon skill 5, strength 22
B 46858,3,3 Side 0, object in use nothing, map code under it 0
B 46861,8,8 Carries: PHOTON (154) x18, LIGHT SABRE (153)
B 46869,3,3 Arrives turn 0, area top row 40, left column 4
B 46872,5,5 Stamina 240/240, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46877,3,3 Arrival area 5 rows by 6 columns, flags 00000000
N 46880 Unit 207: JOEY (Raider, human).
B 46880,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 46886,5,5 Action points 17/17, constitution 25/25, wound threshold 8
B 46891,7,7 Morale 240/240, armour 0, damage class 0, unarmed damage 11, weapon skill 1, strength 20
B 46898,3,3 Side 0, object in use nothing, map code under it 0
B 46901,8,8 Carries: LASER GUN (146) x6, LASER PACK-1 (167), LASER PACK-1 (167)
B 46909,3,3 Arrives turn 0, area top row 40, left column 4
B 46912,5,5 Stamina 200/200, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 46917,3,3 Arrival area 5 rows by 6 columns, flags 00000000
N 46920 Unit 208: COMBAT DROID (Raider, combat droid).
B 46920,6,6 Type 5, ammunition in use 4, value 8, size 17, leaves COMBAT DROID (160), movement class 1
B 46926,5,5 Action points 20/20, constitution 50/50, wound threshold 10
B 46931,7,7 Morale 255/255, armour 12, damage class 1, unarmed damage 11, weapon skill 0, strength 110
B 46938,3,3 Side 0, object in use BLAST TORCH (152), map code under it 0
B 46941,8,8 Carries: BLAST TORCH (152) x4
B 46949,3,3 Arrives turn 0, area top row 25, left column 0
B 46952,5,5 Stamina 190/190, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 46957,3,3 Arrival area 11 rows by 3 columns, flags 00001111
N 46960 Unit 209: COMBAT DROID (Raider, combat droid).
B 46960,6,6 Type 5, ammunition in use 4, value 8, size 17, leaves COMBAT DROID (160), movement class 1
B 46966,5,5 Action points 20/20, constitution 50/50, wound threshold 10
B 46971,7,7 Morale 255/255, armour 12, damage class 1, unarmed damage 11, weapon skill 0, strength 110
B 46978,3,3 Side 0, object in use BLAST TORCH (152), map code under it 0
B 46981,8,8 Carries: BLAST TORCH (152) x4
B 46989,3,3 Arrives turn 0, area top row 40, left column 4
B 46992,5,5 Stamina 190/190, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 46997,3,3 Arrival area 5 rows by 6 columns, flags 00001111
N 47000 Unit 210: TOPPER HENLEY (Raider, human).
B 47000,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47006,5,5 Action points 20/20, constitution 30/30, wound threshold 10
B 47011,7,7 Morale 220/220, armour 0, damage class 0, unarmed damage 11, weapon skill 4, strength 23
B 47018,3,3 Side 0, object in use nothing, map code under it 0
B 47021,8,8 Carries: PHOTON (154) x18, LIGHT SABRE (153), LASER PACK-3 (172)
B 47029,3,3 Arrives 2 turns after the defence lasers fall (102), area top row 4, left column 0
B 47032,5,5 Stamina 240/240, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47037,3,3 Arrival area 9 rows by 4 columns, flags 00000000
N 47040 Unit 211: OBIWAN KENOBI (Raider, human).
B 47040,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47046,5,5 Action points 16/16, constitution 34/34, wound threshold 11
B 47051,7,7 Morale 170/170, armour 0, damage class 0, unarmed damage 11, weapon skill 1, strength 24
B 47058,3,3 Side 0, object in use nothing, map code under it 0
B 47061,8,8 Carries: LASER GUN (146) x6, LASER PISTOL (147) x10, LASER PACK-1 (167)
B 47069,3,3 Arrives 2 turns after the defence lasers fall (102), area top row 4, left column 0
B 47072,5,5 Stamina 185/185, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47077,3,3 Arrival area 9 rows by 4 columns, flags 00000000
N 47080 Unit 212: JASPER PRUNE (Raider, human).
B 47080,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47086,5,5 Action points 19/19, constitution 27/27, wound threshold 9
B 47091,7,7 Morale 230/230, armour 0, damage class 0, unarmed damage 11, weapon skill 2, strength 17
B 47098,3,3 Side 0, object in use nothing, map code under it 0
B 47101,8,8 Carries: LASER GUN (146) x6, MEDI- PROBE (164)
B 47109,3,3 Arrives turn 0, area top row 4, left column 0
B 47112,5,5 Stamina 170/170, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47117,3,3 Arrival area 9 rows by 4 columns, flags 00000000
N 47120 Unit 213: NELSON SMITH (Raider, human).
B 47120,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47126,5,5 Action points 21/21, constitution 24/24, wound threshold 8
B 47131,7,7 Morale 200/200, armour 0, damage class 0, unarmed damage 11, weapon skill 0, strength 16
B 47138,3,3 Side 0, object in use nothing, map code under it 0
B 47141,8,8 Carries: LASER GUN (146) x6, LASER PACK-1 (167)
B 47149,3,3 Arrives turn 0, area top row 4, left column 0
B 47152,5,5 Stamina 190/190, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47157,3,3 Arrival area 9 rows by 4 columns, flags 00000000
N 47160 Unit 214: COMBAT DROID (Raider, combat droid).
B 47160,6,6 Type 5, ammunition in use 4, value 8, size 17, leaves COMBAT DROID (160), movement class 1
B 47166,5,5 Action points 20/20, constitution 50/50, wound threshold 10
B 47171,7,7 Morale 255/255, armour 12, damage class 1, unarmed damage 11, weapon skill 0, strength 110
B 47178,3,3 Side 0, object in use BLAST TORCH (152), map code under it 0
B 47181,8,8 Carries: BLAST TORCH (152) x4
B 47189,3,3 Arrives turn 0, area top row 4, left column 0
B 47192,5,5 Stamina 190/190, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47197,3,3 Arrival area 9 rows by 4 columns, flags 00001111
N 47200 Unit 215: ZEERA CAMAY (Raider, human).
B 47200,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47206,5,5 Action points 19/19, constitution 28/28, wound threshold 10
B 47211,7,7 Morale 250/250, armour 0, damage class 0, unarmed damage 11, weapon skill 7, strength 19
B 47218,3,3 Side 0, object in use nothing, map code under it 0
B 47221,8,8 Carries: PHOTON (154) x18, LASER PACK-3 (172), LIGHT SABRE (153)
B 47229,3,3 Arrives 4 turns after the defence lasers fall (104), area top row 38, left column 51
B 47232,5,5 Stamina 200/200, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47237,3,3 Arrival area 5 rows by 9 columns, flags 00000000
N 47240 Unit 216: SLARTY BARTFAST (Raider, human).
B 47240,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47246,5,5 Action points 17/17, constitution 29/29, wound threshold 10
B 47251,7,7 Morale 175/175, armour 0, damage class 0, unarmed damage 11, weapon skill 0, strength 21
B 47258,3,3 Side 0, object in use nothing, map code under it 0
B 47261,8,8 Carries: LASER GUN (146) x6, LASER PACK-1 (167), LASER PACK-1 (167)
B 47269,3,3 Arrives turn 0, area top row 38, left column 51
B 47272,5,5 Stamina 165/165, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47277,3,3 Arrival area 5 rows by 9 columns, flags 00000000
N 47280 Unit 217: DON CALONI (Raider, human).
B 47280,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47286,5,5 Action points 23/23, constitution 27/27, wound threshold 9
B 47291,7,7 Morale 230/230, armour 0, damage class 0, unarmed damage 11, weapon skill 1, strength 20
B 47298,3,3 Side 0, object in use nothing, map code under it 0
B 47301,8,8 Carries: LASER GUN (146) x6, LIGHT SABRE (153), LASER PACK-1 (167)
B 47309,3,3 Arrives turn 0, area top row 38, left column 51
B 47312,5,5 Stamina 195/195, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47317,3,3 Arrival area 5 rows by 9 columns, flags 00000000
N 47320 Unit 218: RITA RUMPOLE (Raider, human).
B 47320,6,6 Type 0, ammunition in use 0, value 12, size 8, leaves DEAD BODY (155), movement class 0
B 47326,5,5 Action points 24/24, constitution 26/26, wound threshold 8
B 47331,7,7 Morale 205/205, armour 0, damage class 0, unarmed damage 11, weapon skill 2, strength 18
B 47338,3,3 Side 0, object in use nothing, map code under it 0
B 47341,8,8 Carries: LASER GUN (146) x6, LIGHT SABRE (153), LASER PACK-1 (167)
B 47349,3,3 Arrives turn 0, area top row 38, left column 51
B 47352,5,5 Stamina 195/195, action points spent 0, stamina cost divisor 2, recovery divisor 1
B 47357,3,3 Arrival area 5 rows by 9 columns, flags 00000000
N 47360 Unit 219: COMBAT DROID (Raider, combat droid).
B 47360,6,6 Type 5, ammunition in use 4, value 8, size 17, leaves COMBAT DROID (160), movement class 1
B 47366,5,5 Action points 20/20, constitution 50/50, wound threshold 10
B 47371,7,7 Morale 255/255, armour 12, damage class 1, unarmed damage 11, weapon skill 0, strength 110
B 47378,3,3 Side 0, object in use BLAST TORCH (152), map code under it 0
B 47381,8,8 Carries: BLAST TORCH (152) x4
B 47389,3,3 Arrives turn 0, area top row 38, left column 51
B 47392,5,5 Stamina 190/190, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47397,3,3 Arrival area 5 rows by 9 columns, flags 00001111
N 47400 Unit 220: SENTRY DROID (Operative, sentry droid).
B 47400,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47406,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47411,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 1
B 47418,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47421,8,8 Carries: LASER HEAD (148) x255
B 47429,3,3 Arrives turn 0, area top row 5, left column 16
B 47432,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47437,3,3 Arrival area 1 rows by 13 columns, flags 00001111
N 47440 Unit 221: SENTRY DROID (Operative, sentry droid).
B 47440,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47446,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47451,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 1
B 47458,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47461,8,8 Carries: LASER HEAD (148) x255
B 47469,3,3 Arrives turn 0, area top row 13, left column 11
B 47472,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47477,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 47480 Unit 222: SENTRY DROID (Operative, sentry droid).
B 47480,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47486,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47491,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 1
B 47498,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47501,8,8 Carries: LASER HEAD (148) x255
B 47509,3,3 Arrives turn 0, area top row 30, left column 19
B 47512,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47517,3,3 Arrival area 2 rows by 18 columns, flags 00001111
N 47520 Unit 223: SENTRY DROID (Operative, sentry droid).
B 47520,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47526,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47531,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 3
B 47538,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47541,8,8 Carries: LASER HEAD (148) x255
B 47549,3,3 Arrives turn 0, area top row 30, left column 28
B 47552,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47557,3,3 Arrival area 16 rows by 19 columns, flags 00001111
N 47560 Unit 224: SENTRY DROID (Operative, sentry droid).
B 47560,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47566,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47571,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 2
B 47578,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47581,8,8 Carries: LASER HEAD (148) x255
B 47589,3,3 Arrives turn 0, area top row 13, left column 45
B 47592,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47597,3,3 Arrival area 14 rows by 32 columns, flags 00001111
N 47600 Unit 225: SENTRY DROID (Operative, sentry droid).
B 47600,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47606,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47611,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 2
B 47618,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47621,8,8 Carries: LASER HEAD (148) x255
B 47629,3,3 Arrives turn 0, area top row 3, left column 61
B 47632,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47637,3,3 Arrival area 43 rows by 17 columns, flags 00001111
N 47640 Unit 226: SENTRY DROID (Operative, sentry droid).
B 47640,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47646,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47651,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 47658,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47661,8,8 Carries: LASER HEAD (148) x255
B 47669,3,3 Arrives turn 0, area top row 13, left column 11
B 47672,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47677,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 47680 Unit 227: SENTRY DROID (Operative, sentry droid).
B 47680,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47686,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47691,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 47698,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47701,8,8 Carries: LASER HEAD (148) x255
B 47709,3,3 Arrives turn 0, area top row 3, left column 52
B 47712,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47717,3,3 Arrival area 1 rows by 24 columns, flags 00001111
N 47720 Unit 228: SENTRY DROID (Operative, sentry droid).
B 47720,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47726,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47731,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 5
B 47738,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47741,8,8 Carries: LASER HEAD (148) x255
B 47749,3,3 Arrives turn 0, area top row 8, left column 34
B 47752,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47757,3,3 Arrival area 8 rows by 10 columns, flags 00001111
N 47760 Unit 229: ANDROID (Operative, sentry droid).
B 47760,6,6 Type 1, ammunition in use 255, value 8, size 15, leaves SENTRY DROID (156), movement class 1
B 47766,5,5 Action points 12/12, constitution 50/50, wound threshold 8
B 47771,7,7 Morale 255/255, armour 4, damage class 1, unarmed damage 0, weapon skill 0, AI group 5
B 47778,3,3 Side 1, object in use LASER HEAD (148), map code under it 0
B 47781,8,8 Carries: LASER HEAD (148) x255
B 47789,3,3 Arrives turn 0, area top row 21, left column 29
B 47792,5,5 Stamina 197/200, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 47797,3,3 Arrival area 5 rows by 12 columns, flags 00001111
N 47800 Unit 230: ANDROID (Operative, android).
B 47800,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 47806,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 47811,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 1
B 47818,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 47821,8,8 Carries: LASER PISTOL (147) x255
B 47829,3,3 Arrives turn 0, area top row 13, left column 11
B 47832,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 47837,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 47840 Unit 231: ANDROID (Operative, android).
B 47840,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 47846,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 47851,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 1
B 47858,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 47861,8,8 Carries: LASER PISTOL (147) x255
B 47869,3,3 Arrives turn 0, area top row 11, left column 16
B 47872,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 47877,3,3 Arrival area 1 rows by 13 columns, flags 00001111
N 47880 Unit 232: ANDROID (Operative, android).
B 47880,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 47886,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 47891,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 1
B 47898,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 47901,8,8 Carries: LASER PISTOL (147) x255
B 47909,3,3 Arrives turn 0, area top row 34, left column 23
B 47912,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 47917,3,3 Arrival area 1 rows by 5 columns, flags 00001111
N 47920 Unit 233: ANDROID (Operative, android).
B 47920,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 47926,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 47931,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 1
B 47938,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 47941,8,8 Carries: LASER PISTOL (147) x255
B 47949,3,3 Arrives turn 0, area top row 30, left column 19
B 47952,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 47957,3,3 Arrival area 2 rows by 18 columns, flags 00001111
N 47960 Unit 234: ANDROID (Operative, android).
B 47960,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 47966,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 47971,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 3
B 47978,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 47981,8,8 Carries: LASER PISTOL (147) x255
B 47989,3,3 Arrives turn 0, area top row 30, left column 28
B 47992,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 47997,3,3 Arrival area 16 rows by 19 columns, flags 00001111
N 48000 Unit 235: ANDROID (Operative, android).
B 48000,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 48006,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 48011,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 2
B 48018,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 48021,8,8 Carries: LASER PISTOL (147) x255
B 48029,3,3 Arrives turn 0, area top row 13, left column 45
B 48032,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48037,3,3 Arrival area 14 rows by 32 columns, flags 00001111
N 48040 Unit 236: ANDROID (Operative, android).
B 48040,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 48046,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 48051,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 2
B 48058,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 48061,8,8 Carries: LASER PISTOL (147) x255
B 48069,3,3 Arrives turn 0, area top row 13, left column 45
B 48072,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48077,3,3 Arrival area 14 rows by 32 columns, flags 00001111
N 48080 Unit 237: ANDROID (Operative, android).
B 48080,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 48086,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 48091,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 4
B 48098,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 48101,8,8 Carries: LASER PISTOL (147) x255
B 48109,3,3 Arrives turn 0, area top row 13, left column 11
B 48112,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48117,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 48120 Unit 238: ANDROID (Operative, android).
B 48120,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 48126,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 48131,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 4
B 48138,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 48141,8,8 Carries: LASER PISTOL (147) x255
B 48149,3,3 Arrives turn 0, area top row 13, left column 45
B 48152,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48157,3,3 Arrival area 1 rows by 31 columns, flags 00001111
N 48160 Unit 239: ANDROID (Operative, android).
B 48160,6,6 Type 2, ammunition in use 255, value 12, size 5, leaves ANDROID (157), movement class 1
B 48166,5,5 Action points 18/18, constitution 36/36, wound threshold 10
B 48171,7,7 Morale 250/250, armour 0, damage class 1, unarmed damage 0, weapon skill 3, AI group 5
B 48178,3,3 Side 1, object in use LASER PISTOL (147), map code under it 0
B 48181,8,8 Carries: LASER PISTOL (147) x255
B 48189,3,3 Arrives turn 0, area top row 8, left column 34
B 48192,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48197,3,3 Arrival area 8 rows by 10 columns, flags 00001111
N 48200 Unit 240: ANDROID (Operative, patrol droid).
B 48200,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48206,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48211,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 1
B 48218,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48221,8,8 Carries: ZEEKER (151) x255
B 48229,3,3 Arrives turn 0, area top row 13, left column 11
B 48232,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48237,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 48240 Unit 241: PATROL DROID (Operative, patrol droid).
B 48240,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48246,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48251,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48258,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48261,8,8 Carries: ZEEKER (151) x255
B 48269,3,3 Arrives turn 0, area top row 30, left column 19
B 48272,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48277,3,3 Arrival area 2 rows by 18 columns, flags 00001111
N 48280 Unit 242: PATROL DROID (Operative, patrol droid).
B 48280,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48286,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48291,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48298,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48301,8,8 Carries: ZEEKER (151) x255
B 48309,3,3 Arrives turn 0, area top row 7, left column 26
B 48312,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48317,3,3 Arrival area 3 rows by 5 columns, flags 00001111
N 48320 Unit 243: PATROL DROID (Operative, patrol droid).
B 48320,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48326,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48331,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 3
B 48338,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48341,8,8 Carries: ZEEKER (151) x255
B 48349,3,3 Arrives turn 0, area top row 30, left column 28
B 48352,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48357,3,3 Arrival area 16 rows by 19 columns, flags 00001111
N 48360 Unit 244: PATROL DROID (Operative, patrol droid).
B 48360,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48366,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48371,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 2
B 48378,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48381,8,8 Carries: ZEEKER (151) x255
B 48389,3,3 Arrives turn 0, area top row 13, left column 45
B 48392,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48397,3,3 Arrival area 14 rows by 32 columns, flags 00001111
N 48400 Unit 245: PATROL DROID (Operative, patrol droid).
B 48400,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48406,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48411,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48418,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48421,8,8 Carries: ZEEKER (151) x255
B 48429,3,3 Arrives turn 0, area top row 3, left column 61
B 48432,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48437,3,3 Arrival area 43 rows by 17 columns, flags 00001111
N 48440 Unit 246: PATROL DROID (Operative, patrol droid).
B 48440,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48446,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48451,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48458,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48461,8,8 Carries: ZEEKER (151) x255
B 48469,3,3 Arrives turn 0, area top row 13, left column 11
B 48472,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48477,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 48480 Unit 247: PATROL DROID (Operative, patrol droid).
B 48480,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48486,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48491,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48498,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48501,8,8 Carries: ZEEKER (151) x255
B 48509,3,3 Arrives turn 0, area top row 3, left column 52
B 48512,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48517,3,3 Arrival area 1 rows by 24 columns, flags 00001111
N 48520 Unit 248: PATROL DROID (Operative, patrol droid).
B 48520,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48526,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48531,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48538,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48541,8,8 Carries: ZEEKER (151) x255
B 48549,3,3 Arrives turn 0, area top row 31, left column 45
B 48552,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48557,3,3 Arrival area 1 rows by 31 columns, flags 00001111
N 48560 Unit 249: PATROL DROID (Operative, patrol droid).
B 48560,6,6 Type 4, ammunition in use 255, value 8, size 3, leaves PATROL DROID (159), movement class 2
B 48566,5,5 Action points 24/24, constitution 8/8, wound threshold 2
B 48571,7,7 Morale 255/255, armour 0, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48578,3,3 Side 1, object in use ZEEKER (151), map code under it 0
B 48581,8,8 Carries: ZEEKER (151) x255
B 48589,3,3 Arrives turn 0, area top row 13, left column 45
B 48592,5,5 Stamina 206/220, action points spent 0, stamina cost divisor 4, recovery divisor 255
B 48597,3,3 Arrival area 1 rows by 31 columns, flags 00001111
N 48600 Unit 250: MASTER DROID (Operative, master droid).
B 48600,6,6 Type 3, ammunition in use 255, value 24, size 5, leaves MASTER DROID (158), movement class 1
B 48606,5,5 Action points 10/10, constitution 120/120, wound threshold 40
B 48611,7,7 Morale 250/250, armour 8, damage class 1, unarmed damage 0, weapon skill 0, AI group 1
B 48618,3,3 Side 1, object in use PISTOL (149), map code under it 0
B 48621,8,8 Carries: PISTOL (149) x255
B 48629,3,3 Arrives turn 0, area top row 13, left column 11
B 48632,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48637,3,3 Arrival area 11 rows by 18 columns, flags 00001111
N 48640 Unit 251: MASTER DROID (Operative, master droid).
B 48640,6,6 Type 3, ammunition in use 255, value 24, size 5, leaves MASTER DROID (158), movement class 1
B 48646,5,5 Action points 10/10, constitution 120/120, wound threshold 40
B 48651,7,7 Morale 250/250, armour 8, damage class 1, unarmed damage 0, weapon skill 0, AI group 2
B 48658,3,3 Side 1, object in use PISTOL (149), map code under it 0
B 48661,8,8 Carries: PISTOL (149) x255
B 48669,3,3 Arrives turn 0, area top row 13, left column 45
B 48672,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48677,3,3 Arrival area 14 rows by 32 columns, flags 00001111
N 48680 Unit 252: MASTER DROID (Operative, master droid).
B 48680,6,6 Type 3, ammunition in use 255, value 24, size 5, leaves MASTER DROID (158), movement class 1
B 48686,5,5 Action points 10/10, constitution 120/120, wound threshold 40
B 48691,7,7 Morale 250/250, armour 8, damage class 1, unarmed damage 0, weapon skill 0, AI group 4
B 48698,3,3 Side 1, object in use PISTOL (149), map code under it 0
B 48701,8,8 Carries: PISTOL (149) x255
B 48709,3,3 Arrives turn 0, area top row 13, left column 45
B 48712,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48717,3,3 Arrival area 1 rows by 31 columns, flags 00001111
N 48720 Unit 253: MASTER DROID (Operative, master droid).
B 48720,6,6 Type 3, ammunition in use 255, value 24, size 5, leaves MASTER DROID (158), movement class 1
B 48726,5,5 Action points 10/10, constitution 120/120, wound threshold 40
B 48731,7,7 Morale 250/250, armour 8, damage class 1, unarmed damage 0, weapon skill 0, AI group 5
B 48738,3,3 Side 1, object in use PISTOL (149), map code under it 0
B 48741,8,8 Carries: PISTOL (149) x255
B 48749,3,3 Arrives turn 0, area top row 8, left column 34
B 48752,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48757,3,3 Arrival area 8 rows by 10 columns, flags 00001111
N 48760 Unit 254: MASTER DROID (Operative, master droid).
B 48760,6,6 Type 3, ammunition in use 255, value 24, size 5, leaves MASTER DROID (158), movement class 1
B 48766,5,5 Action points 10/10, constitution 120/120, wound threshold 40
B 48771,7,7 Morale 250/250, armour 8, damage class 1, unarmed damage 0, weapon skill 0, AI group 5
B 48778,3,3 Side 1, object in use PISTOL (149), map code under it 0
B 48781,8,8 Carries: PISTOL (149) x255
B 48789,3,3 Arrives turn 0, area top row 8, left column 34
B 48792,5,5 Stamina 250/250, action points spent 0, stamina cost divisor 4, recovery divisor 1
B 48797,3,3 Arrival area 8 rows by 10 columns, flags 00001111
b 48800 Leftover bytes
D 48800 Nothing uses these 40 bytes, where a record for unit 255 would go. The second half is a piece of code from another version of the program: the stamina routine at #R25105, assembled for other addresses; see #LINK(Labels#scrap)(the page of Julian Gollop's own names).
B 48800,40,8
b 48840 Screen line address table
D 48840 Used by the routine at #R31890. The screen address of the first byte inside the border on each of the 176 pixel rows of the map window.
W 48840,352,8
S 49192,8,8
b 49200 Font
D 49200 Used by the routine at #R34852 (CHARS is set to #R48944, 256 bytes before this block). Characters 32 to 127.
D 49200 #HTML(<img class="font" src="../images/font.png" alt="The game's font">)
B 49200,8,8 space
B 49208,8,8 '!'
B 49216,8,8 '"'
B 49224,8,8 '#'
B 49232,8,8 '$'
B 49240,8,8 '%'
B 49248,8,8 '&'
B 49256,8,8 '''
B 49264,8,8 '('
B 49272,8,8 ')'
B 49280,8,8 '*'
B 49288,8,8 '+'
B 49296,8,8 ','
B 49304,8,8 '-'
B 49312,8,8 '.'
B 49320,8,8 '/'
B 49328,8,8 '0'
B 49336,8,8 '1'
B 49344,8,8 '2'
B 49352,8,8 '3'
B 49360,8,8 '4'
B 49368,8,8 '5'
B 49376,8,8 '6'
B 49384,8,8 '7'
B 49392,8,8 '8'
B 49400,8,8 '9'
B 49408,8,8 ':'
B 49416,8,8 ';'
B 49424,8,8 '<'
B 49432,8,8 '='
B 49440,8,8 '>'
B 49448,8,8 '?'
B 49456,8,8 '@'
B 49464,8,8 'A'
B 49472,8,8 'B'
B 49480,8,8 'C'
B 49488,8,8 'D'
B 49496,8,8 'E'
B 49504,8,8 'F'
B 49512,8,8 'G'
B 49520,8,8 'H'
B 49528,8,8 'I'
B 49536,8,8 'J'
B 49544,8,8 'K'
B 49552,8,8 'L'
B 49560,8,8 'M'
B 49568,8,8 'N'
B 49576,8,8 'O'
B 49584,8,8 'P'
B 49592,8,8 'Q'
B 49600,8,8 'R'
B 49608,8,8 'S'
B 49616,8,8 'T'
B 49624,8,8 'U'
B 49632,8,8 'V'
B 49640,8,8 'W'
B 49648,8,8 'X'
B 49656,8,8 'Y'
B 49664,8,8 'Z'
B 49672,8,8 '['
B 49680,8,8 '\'
B 49688,8,8 ']'
B 49696,8,8 '^'
B 49704,8,8 '_'
B 49712,8,8 '`'
B 49720,8,8 'a'
B 49728,8,8 'b'
B 49736,8,8 'c'
B 49744,8,8 'd'
B 49752,8,8 'e'
B 49760,8,8 'f'
B 49768,8,8 'g'
B 49776,8,8 'h'
B 49784,8,8 'i'
B 49792,8,8 'j'
B 49800,8,8 'k'
B 49808,8,8 'l'
B 49816,8,8 'm'
B 49824,8,8 'n'
B 49832,8,8 'o'
B 49840,8,8 'p'
B 49848,8,8 'q'
B 49856,8,8 'r'
B 49864,8,8 's'
B 49872,8,8 't'
B 49880,8,8 'u'
B 49888,8,8 'v'
B 49896,8,8 'w'
B 49904,8,8 'x'
B 49912,8,8 'y'
B 49920,8,8 'z'
B 49928,8,8 '{'
B 49936,8,8 '|'
B 49944,8,8 '}'
B 49952,8,8 '~'
B 49960,8,8 copyright sign
S 49968,32,32
b 50000 Map
D 50000 Used by many routines (#R33828 finds a cell). 50 rows of 80 cells, one map code per cell: 0 floor, 1 to 141 terrain, 146 to 174 objects, 200 to 254 units. At load time the map holds no units; they are placed when they arrive (#R40547).
D 50000 #HTML(<img class="map" src="../images/map_small.png" alt="The map at load time">)
D 50000 Julian Gollop's own label for this table was MAP (see #LINK(Labels)(his names)).
N 50000 Row 0.
B 50000,80,8
N 50080 Row 1.
B 50080,80,8
N 50160 Row 2.
B 50160,80,8
N 50240 Row 3.
B 50240,80,8
N 50320 Row 4.
B 50320,80,8
N 50400 Row 5.
B 50400,80,8
N 50480 Row 6.
B 50480,80,8
N 50560 Row 7.
B 50560,80,8
N 50640 Row 8.
B 50640,80,8
N 50720 Row 9.
B 50720,80,8
N 50800 Row 10.
B 50800,80,8
N 50880 Row 11.
B 50880,80,8
N 50960 Row 12.
B 50960,80,8
N 51040 Row 13.
B 51040,38,8*4,6
B 51078,1,1 Column 38: ISAAC computer (the Raiders win when it is destroyed)
B 51079,41,1,8
N 51120 Row 14.
B 51120,80,8
N 51200 Row 15.
B 51200,80,8
N 51280 Row 16.
B 51280,80,8
N 51360 Row 17.
B 51360,80,8
N 51440 Row 18.
B 51440,80,8
N 51520 Row 19.
B 51520,80,8
N 51600 Row 20.
B 51600,80,8
N 51680 Row 21.
B 51680,80,8
N 51760 Row 22.
B 51760,80,8
N 51840 Row 23.
B 51840,80,8
N 51920 Row 24.
B 51920,80,8
N 52000 Row 25.
B 52000,80,8
N 52080 Row 26.
B 52080,80,8
N 52160 Row 27.
B 52160,80,8
N 52240 Row 28.
B 52240,80,8
N 52320 Row 29.
B 52320,80,8
N 52400 Row 30.
B 52400,80,8
N 52480 Row 31.
B 52480,80,8
N 52560 Row 32.
B 52560,80,8
N 52640 Row 33.
B 52640,80,8
N 52720 Row 34.
B 52720,80,8
N 52800 Row 35.
B 52800,80,8
N 52880 Row 36.
B 52880,80,8
N 52960 Row 37.
B 52960,80,8
N 53040 Row 38.
B 53040,80,8
N 53120 Row 39.
B 53120,80,8
N 53200 Row 40.
B 53200,80,8
N 53280 Row 41.
B 53280,80,8
N 53360 Row 42.
B 53360,80,8
N 53440 Row 43.
B 53440,80,8
N 53520 Row 44.
B 53520,80,8
N 53600 Row 45.
B 53600,27,8*3,3
B 53627,1,1 Column 27: Defence laser
B 53628,18,4,8,6
B 53646,1,1 Column 46: Defence laser
B 53647,14,1,8,5
B 53661,1,1 Column 61: Defence laser
B 53662,18,2,8
N 53680 Row 46.
B 53680,80,8
N 53760 Row 47.
B 53760,80,8
N 53840 Row 48.
B 53840,80,8
N 53920 Row 49.
B 53920,80,8
b 54000 Tile graphic table
D 54000 Used by the routine at #R30620. For each map code, the address of its tile graphic (four characters) and its attribute. The entries for the units are changed by #R36939 when a human changes its object in use.
W 54000,2,2 Map code 0 (floor): #HTML(<img class="tile" src="../images/tiles/000.png" alt="">)
B 54002,1,1 Attribute 71 (bright white on black)
W 54003,2,2 Map code 1 (WALL): #HTML(<img class="tile" src="../images/tiles/001.png" alt="">)
B 54005,1,1 Attribute 69 (bright cyan on black)
W 54006,2,2 Map code 2 (WALL): #HTML(<img class="tile" src="../images/tiles/002.png" alt="">)
B 54008,1,1 Attribute 69 (bright cyan on black)
W 54009,2,2 Map code 3 (WALL): #HTML(<img class="tile" src="../images/tiles/003.png" alt="">)
B 54011,1,1 Attribute 69 (bright cyan on black)
W 54012,2,2 Map code 4 (WALL): #HTML(<img class="tile" src="../images/tiles/004.png" alt="">)
B 54014,1,1 Attribute 69 (bright cyan on black)
W 54015,2,2 Map code 5 (WALL): #HTML(<img class="tile" src="../images/tiles/005.png" alt="">)
B 54017,1,1 Attribute 69 (bright cyan on black)
W 54018,2,2 Map code 6 (WALL): #HTML(<img class="tile" src="../images/tiles/006.png" alt="">)
B 54020,1,1 Attribute 69 (bright cyan on black)
W 54021,2,2 Map code 7 (WALL): #HTML(<img class="tile" src="../images/tiles/007.png" alt="">)
B 54023,1,1 Attribute 69 (bright cyan on black)
W 54024,2,2 Map code 8 (WALL): #HTML(<img class="tile" src="../images/tiles/008.png" alt="">)
B 54026,1,1 Attribute 69 (bright cyan on black)
W 54027,2,2 Map code 9 (WALL): #HTML(<img class="tile" src="../images/tiles/009.png" alt="">)
B 54029,1,1 Attribute 69 (bright cyan on black)
W 54030,2,2 Map code 10 (WALL): #HTML(<img class="tile" src="../images/tiles/010.png" alt="">)
B 54032,1,1 Attribute 69 (bright cyan on black)
W 54033,2,2 Map code 11 (WALL): #HTML(<img class="tile" src="../images/tiles/011.png" alt="">)
B 54035,1,1 Attribute 69 (bright cyan on black)
W 54036,2,2 Map code 12 (WALL): #HTML(<img class="tile" src="../images/tiles/012.png" alt="">)
B 54038,1,1 Attribute 69 (bright cyan on black)
W 54039,2,2 Map code 13 (WALL): #HTML(<img class="tile" src="../images/tiles/013.png" alt="">)
B 54041,1,1 Attribute 69 (bright cyan on black)
W 54042,2,2 Map code 14 (WALL): #HTML(<img class="tile" src="../images/tiles/014.png" alt="">)
B 54044,1,1 Attribute 69 (bright cyan on black)
W 54045,2,2 Map code 15 (WALL): #HTML(<img class="tile" src="../images/tiles/015.png" alt="">)
B 54047,1,1 Attribute 69 (bright cyan on black)
W 54048,2,2 Map code 16 (WALL): #HTML(<img class="tile" src="../images/tiles/016.png" alt="">)
B 54050,1,1 Attribute 69 (bright cyan on black)
W 54051,2,2 Map code 17 (WALL): #HTML(<img class="tile" src="../images/tiles/017.png" alt="">)
B 54053,1,1 Attribute 69 (bright cyan on black)
W 54054,2,2 Map code 18 (WALL): #HTML(<img class="tile" src="../images/tiles/018.png" alt="">)
B 54056,1,1 Attribute 69 (bright cyan on black)
W 54057,2,2 Map code 19 (WALL): #HTML(<img class="tile" src="../images/tiles/019.png" alt="">)
B 54059,1,1 Attribute 69 (bright cyan on black)
W 54060,2,2 Map code 20 (WALL): #HTML(<img class="tile" src="../images/tiles/020.png" alt="">)
B 54062,1,1 Attribute 69 (bright cyan on black)
W 54063,2,2 Map code 21 (WALL): #HTML(<img class="tile" src="../images/tiles/021.png" alt="">)
B 54065,1,1 Attribute 69 (bright cyan on black)
W 54066,2,2 Map code 22 (WALL): #HTML(<img class="tile" src="../images/tiles/022.png" alt="">)
B 54068,1,1 Attribute 69 (bright cyan on black)
W 54069,2,2 Map code 23 (WALL): #HTML(<img class="tile" src="../images/tiles/023.png" alt="">)
B 54071,1,1 Attribute 69 (bright cyan on black)
W 54072,2,2 Map code 24 (WALL): #HTML(<img class="tile" src="../images/tiles/024.png" alt="">)
B 54074,1,1 Attribute 69 (bright cyan on black)
W 54075,2,2 Map code 25 (WALL): #HTML(<img class="tile" src="../images/tiles/025.png" alt="">)
B 54077,1,1 Attribute 69 (bright cyan on black)
W 54078,2,2 Map code 26 (WALL): #HTML(<img class="tile" src="../images/tiles/026.png" alt="">)
B 54080,1,1 Attribute 69 (bright cyan on black)
W 54081,2,2 Map code 27 (WALL): #HTML(<img class="tile" src="../images/tiles/027.png" alt="">)
B 54083,1,1 Attribute 69 (bright cyan on black)
W 54084,2,2 Map code 28 (WALL): #HTML(<img class="tile" src="../images/tiles/028.png" alt="">)
B 54086,1,1 Attribute 69 (bright cyan on black)
W 54087,2,2 Map code 29 (WALL): #HTML(<img class="tile" src="../images/tiles/029.png" alt="">)
B 54089,1,1 Attribute 69 (bright cyan on black)
W 54090,2,2 Map code 30 (WALL): #HTML(<img class="tile" src="../images/tiles/030.png" alt="">)
B 54092,1,1 Attribute 69 (bright cyan on black)
W 54093,2,2 Map code 31 (WALL): #HTML(<img class="tile" src="../images/tiles/031.png" alt="">)
B 54095,1,1 Attribute 69 (bright cyan on black)
W 54096,2,2 Map code 32 (WALL): #HTML(<img class="tile" src="../images/tiles/032.png" alt="">)
B 54098,1,1 Attribute 69 (bright cyan on black)
W 54099,2,2 Map code 33 (WALL): #HTML(<img class="tile" src="../images/tiles/033.png" alt="">)
B 54101,1,1 Attribute 69 (bright cyan on black)
W 54102,2,2 Map code 34 (WALL): #HTML(<img class="tile" src="../images/tiles/034.png" alt="">)
B 54104,1,1 Attribute 69 (bright cyan on black)
W 54105,2,2 Map code 35 (WALL): #HTML(<img class="tile" src="../images/tiles/035.png" alt="">)
B 54107,1,1 Attribute 69 (bright cyan on black)
W 54108,2,2 Map code 36 (WALL): #HTML(<img class="tile" src="../images/tiles/036.png" alt="">)
B 54110,1,1 Attribute 69 (bright cyan on black)
W 54111,2,2 Map code 37 (WALL): #HTML(<img class="tile" src="../images/tiles/037.png" alt="">)
B 54113,1,1 Attribute 69 (bright cyan on black)
W 54114,2,2 Map code 38 (DROID BAY): #HTML(<img class="tile" src="../images/tiles/038.png" alt="">)
B 54116,1,1 Attribute 68 (bright green on black)
W 54117,2,2 Map code 39 (DROID BAY): #HTML(<img class="tile" src="../images/tiles/039.png" alt="">)
B 54119,1,1 Attribute 68 (bright green on black)
W 54120,2,2 Map code 40 (DROID MEND): #HTML(<img class="tile" src="../images/tiles/040.png" alt="">)
B 54122,1,1 Attribute 122 (bright red on white)
W 54123,2,2 Map code 41 (PILLAR): #HTML(<img class="tile" src="../images/tiles/041.png" alt="">)
B 54125,1,1 Attribute 69 (bright cyan on black)
W 54126,2,2 Map code 42 (DEFENCE LASER): #HTML(<img class="tile" src="../images/tiles/042.png" alt="">)
B 54128,1,1 Attribute 86 (bright yellow on red)
W 54129,2,2 Map code 43 (SUIT RACK): #HTML(<img class="tile" src="../images/tiles/043.png" alt="">)
B 54131,1,1 Attribute 71 (bright white on black)
W 54132,2,2 Map code 44 (GAS CANNIS- TERS): #HTML(<img class="tile" src="../images/tiles/044.png" alt="">)
B 54134,1,1 Attribute 70 (bright yellow on black)
W 54135,2,2 Map code 45 (FUEL DRUMS): #HTML(<img class="tile" src="../images/tiles/045.png" alt="">)
B 54137,1,1 Attribute 67 (bright magenta on black)
W 54138,2,2 Map code 46 (MOON ROVER): #HTML(<img class="tile" src="../images/tiles/046.png" alt="">)
B 54140,1,1 Attribute 6 (yellow on black)
W 54141,2,2 Map code 47 (MOON ROVER): #HTML(<img class="tile" src="../images/tiles/047.png" alt="">)
B 54143,1,1 Attribute 6 (yellow on black)
W 54144,2,2 Map code 48 (MOON ROVER): #HTML(<img class="tile" src="../images/tiles/048.png" alt="">)
B 54146,1,1 Attribute 6 (yellow on black)
W 54147,2,2 Map code 49 (MOON ROVER): #HTML(<img class="tile" src="../images/tiles/049.png" alt="">)
B 54149,1,1 Attribute 6 (yellow on black)
W 54150,2,2 Map code 50 (LOO): #HTML(<img class="tile" src="../images/tiles/050.png" alt="">)
B 54152,1,1 Attribute 69 (bright cyan on black)
W 54153,2,2 Map code 51 (SPARE ENGINE): #HTML(<img class="tile" src="../images/tiles/051.png" alt="">)
B 54155,1,1 Attribute 70 (bright yellow on black)
W 54156,2,2 Map code 52 (WALL CONTROLS): #HTML(<img class="tile" src="../images/tiles/052.png" alt="">)
B 54158,1,1 Attribute 69 (bright cyan on black)
W 54159,2,2 Map code 53 (WALL CONTROLS): #HTML(<img class="tile" src="../images/tiles/053.png" alt="">)
B 54161,1,1 Attribute 69 (bright cyan on black)
W 54162,2,2 Map code 54 (WALL CONTROLS): #HTML(<img class="tile" src="../images/tiles/054.png" alt="">)
B 54164,1,1 Attribute 69 (bright cyan on black)
W 54165,2,2 Map code 55 (WALL CONTROLS): #HTML(<img class="tile" src="../images/tiles/055.png" alt="">)
B 54167,1,1 Attribute 69 (bright cyan on black)
W 54168,2,2 Map code 56 (SMALL CRATER): #HTML(<img class="tile" src="../images/tiles/056.png" alt="">)
B 54170,1,1 Attribute 7 (white on black)
W 54171,2,2 Map code 57 (LARGE CRATER): #HTML(<img class="tile" src="../images/tiles/057.png" alt="">)
B 54173,1,1 Attribute 7 (white on black)
W 54174,2,2 Map code 58 (LARGE CRATER): #HTML(<img class="tile" src="../images/tiles/058.png" alt="">)
B 54176,1,1 Attribute 7 (white on black)
W 54177,2,2 Map code 59 (LARGE CRATER): #HTML(<img class="tile" src="../images/tiles/059.png" alt="">)
B 54179,1,1 Attribute 7 (white on black)
W 54180,2,2 Map code 60 (LARGE CRATER): #HTML(<img class="tile" src="../images/tiles/060.png" alt="">)
B 54182,1,1 Attribute 7 (white on black)
W 54183,2,2 Map code 61 (AIRLOCK DOOR): #HTML(<img class="tile" src="../images/tiles/061.png" alt="">)
B 54185,1,1 Attribute 7 (white on black)
W 54186,2,2 Map code 62 (AIRLOCK DOOR): #HTML(<img class="tile" src="../images/tiles/062.png" alt="">)
B 54188,1,1 Attribute 7 (white on black)
W 54189,2,2 Map code 63 (SPARE TYRES): #HTML(<img class="tile" src="../images/tiles/063.png" alt="">)
B 54191,1,1 Attribute 70 (bright yellow on black)
W 54192,2,2 Map code 64 (SLIDING DOOR): #HTML(<img class="tile" src="../images/tiles/064.png" alt="">)
B 54194,1,1 Attribute 7 (white on black)
W 54195,2,2 Map code 65 (SLIDING DOOR): #HTML(<img class="tile" src="../images/tiles/065.png" alt="">)
B 54197,1,1 Attribute 7 (white on black)
W 54198,2,2 Map code 66 (SECURITY DOOR): #HTML(<img class="tile" src="../images/tiles/066.png" alt="">)
B 54200,1,1 Attribute 70 (bright yellow on black)
W 54201,2,2 Map code 67 (SECURITY DOOR): #HTML(<img class="tile" src="../images/tiles/067.png" alt="">)
B 54203,1,1 Attribute 70 (bright yellow on black)
W 54204,2,2 Map code 68 (DESK): #HTML(<img class="tile" src="../images/tiles/068.png" alt="">)
B 54206,1,1 Attribute 67 (bright magenta on black)
W 54207,2,2 Map code 69 (DESK): #HTML(<img class="tile" src="../images/tiles/069.png" alt="">)
B 54209,1,1 Attribute 67 (bright magenta on black)
W 54210,2,2 Map code 70 (CHAIR): #HTML(<img class="tile" src="../images/tiles/070.png" alt="">)
B 54212,1,1 Attribute 67 (bright magenta on black)
W 54213,2,2 Map code 71 (CHAIR): #HTML(<img class="tile" src="../images/tiles/071.png" alt="">)
B 54215,1,1 Attribute 67 (bright magenta on black)
W 54216,2,2 Map code 72 (CHAIR): #HTML(<img class="tile" src="../images/tiles/072.png" alt="">)
B 54218,1,1 Attribute 67 (bright magenta on black)
W 54219,2,2 Map code 73 (CHAIR): #HTML(<img class="tile" src="../images/tiles/073.png" alt="">)
B 54221,1,1 Attribute 67 (bright magenta on black)
W 54222,2,2 Map code 74 (WORK BENCH): #HTML(<img class="tile" src="../images/tiles/074.png" alt="">)
B 54224,1,1 Attribute 69 (bright cyan on black)
W 54225,2,2 Map code 75 (ANALYSER): #HTML(<img class="tile" src="../images/tiles/075.png" alt="">)
B 54227,1,1 Attribute 70 (bright yellow on black)
W 54228,2,2 Map code 76 (CHAIRS): #HTML(<img class="tile" src="../images/tiles/076.png" alt="">)
B 54230,1,1 Attribute 68 (bright green on black)
W 54231,2,2 Map code 77 (COFFEE MACHINE): #HTML(<img class="tile" src="../images/tiles/077.png" alt="">)
B 54233,1,1 Attribute 83 (bright magenta on red)
W 54234,2,2 Map code 78 (WINDOW): #HTML(<img class="tile" src="../images/tiles/078.png" alt="">)
B 54236,1,1 Attribute 71 (bright white on black)
W 54237,2,2 Map code 79 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/079.png" alt="">)
B 54239,1,1 Attribute 77 (bright cyan on blue)
W 54240,2,2 Map code 80 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/080.png" alt="">)
B 54242,1,1 Attribute 77 (bright cyan on blue)
W 54243,2,2 Map code 81 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/081.png" alt="">)
B 54245,1,1 Attribute 77 (bright cyan on blue)
W 54246,2,2 Map code 82 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/082.png" alt="">)
B 54248,1,1 Attribute 77 (bright cyan on blue)
W 54249,2,2 Map code 83 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/083.png" alt="">)
B 54251,1,1 Attribute 77 (bright cyan on blue)
W 54252,2,2 Map code 84 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/084.png" alt="">)
B 54254,1,1 Attribute 77 (bright cyan on blue)
W 54255,2,2 Map code 85 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/085.png" alt="">)
B 54257,1,1 Attribute 77 (bright cyan on blue)
W 54258,2,2 Map code 86 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/086.png" alt="">)
B 54260,1,1 Attribute 77 (bright cyan on blue)
W 54261,2,2 Map code 87 (WATER TANK): #HTML(<img class="tile" src="../images/tiles/087.png" alt="">)
B 54263,1,1 Attribute 77 (bright cyan on blue)
W 54264,2,2 Map code 88 (WATER PUMP): #HTML(<img class="tile" src="../images/tiles/088.png" alt="">)
B 54266,1,1 Attribute 69 (bright cyan on black)
W 54267,2,2 Map code 89 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/089.png" alt="">)
B 54269,1,1 Attribute 69 (bright cyan on black)
W 54270,2,2 Map code 90 (CONVEYOR BELT): #HTML(<img class="tile" src="../images/tiles/090.png" alt="">)
B 54272,1,1 Attribute 70 (bright yellow on black)
W 54273,2,2 Map code 91 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/091.png" alt="">)
B 54275,1,1 Attribute 69 (bright cyan on black)
W 54276,2,2 Map code 92 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/092.png" alt="">)
B 54278,1,1 Attribute 69 (bright cyan on black)
W 54279,2,2 Map code 93 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/093.png" alt="">)
B 54281,1,1 Attribute 69 (bright cyan on black)
W 54282,2,2 Map code 94 (CONVEYOR BELT): #HTML(<img class="tile" src="../images/tiles/094.png" alt="">)
B 54284,1,1 Attribute 70 (bright yellow on black)
W 54285,2,2 Map code 95 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/095.png" alt="">)
B 54287,1,1 Attribute 69 (bright cyan on black)
W 54288,2,2 Map code 96 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/096.png" alt="">)
B 54290,1,1 Attribute 69 (bright cyan on black)
W 54291,2,2 Map code 97 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/097.png" alt="">)
B 54293,1,1 Attribute 69 (bright cyan on black)
W 54294,2,2 Map code 98 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/098.png" alt="">)
B 54296,1,1 Attribute 69 (bright cyan on black)
W 54297,2,2 Map code 99 (EXTRACT MACHINE): #HTML(<img class="tile" src="../images/tiles/099.png" alt="">)
B 54299,1,1 Attribute 70 (bright yellow on black)
W 54300,2,2 Map code 100 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/tiles/100.png" alt="">)
B 54302,1,1 Attribute 69 (bright cyan on black)
W 54303,2,2 Map code 101 (PILE OF RUBBLE): #HTML(<img class="tile" src="../images/tiles/101.png" alt="">)
B 54305,1,1 Attribute 66 (bright red on black)
W 54306,2,2 Map code 102 (ALGAE TANK): #HTML(<img class="tile" src="../images/tiles/102.png" alt="">)
B 54308,1,1 Attribute 68 (bright green on black)
W 54309,2,2 Map code 103 (ALGAE TANK): #HTML(<img class="tile" src="../images/tiles/103.png" alt="">)
B 54311,1,1 Attribute 68 (bright green on black)
W 54312,2,2 Map code 104 (ALGAE TANK): #HTML(<img class="tile" src="../images/tiles/104.png" alt="">)
B 54314,1,1 Attribute 68 (bright green on black)
W 54315,2,2 Map code 105 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/105.png" alt="">)
B 54317,1,1 Attribute 70 (bright yellow on black)
W 54318,2,2 Map code 106 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/106.png" alt="">)
B 54320,1,1 Attribute 70 (bright yellow on black)
W 54321,2,2 Map code 107 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/107.png" alt="">)
B 54323,1,1 Attribute 70 (bright yellow on black)
W 54324,2,2 Map code 108 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/108.png" alt="">)
B 54326,1,1 Attribute 70 (bright yellow on black)
W 54327,2,2 Map code 109 (VID- SCREEN): #HTML(<img class="tile" src="../images/tiles/109.png" alt="">)
B 54329,1,1 Attribute 70 (bright yellow on black)
W 54330,2,2 Map code 110 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/110.png" alt="">)
B 54332,1,1 Attribute 70 (bright yellow on black)
W 54333,2,2 Map code 111 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/111.png" alt="">)
B 54335,1,1 Attribute 70 (bright yellow on black)
W 54336,2,2 Map code 112 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/112.png" alt="">)
B 54338,1,1 Attribute 70 (bright yellow on black)
W 54339,2,2 Map code 113 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/tiles/113.png" alt="">)
B 54341,1,1 Attribute 70 (bright yellow on black)
W 54342,2,2 Map code 114 (ISAAC COMP): #HTML(<img class="tile" src="../images/tiles/114.png" alt="">)
B 54344,1,1 Attribute 214 (flashing bright yellow on red)
W 54345,2,2 Map code 115 (BUSH): #HTML(<img class="tile" src="../images/tiles/115.png" alt="">)
B 54347,1,1 Attribute 68 (bright green on black)
W 54348,2,2 Map code 116 (TREE): #HTML(<img class="tile" src="../images/tiles/116.png" alt="">)
B 54350,1,1 Attribute 68 (bright green on black)
W 54351,2,2 Map code 117 (TREE): #HTML(<img class="tile" src="../images/tiles/117.png" alt="">)
B 54353,1,1 Attribute 68 (bright green on black)
W 54354,2,2 Map code 118 (TREE): #HTML(<img class="tile" src="../images/tiles/118.png" alt="">)
B 54356,1,1 Attribute 68 (bright green on black)
W 54357,2,2 Map code 119 (TREE): #HTML(<img class="tile" src="../images/tiles/119.png" alt="">)
B 54359,1,1 Attribute 68 (bright green on black)
W 54360,2,2 Map code 120 (FOUNTAIN): #HTML(<img class="tile" src="../images/tiles/120.png" alt="">)
B 54362,1,1 Attribute 5 (cyan on black)
W 54363,2,2 Map code 121 (FLOWER): #HTML(<img class="tile" src="../images/tiles/121.png" alt="">)
B 54365,1,1 Attribute 70 (bright yellow on black)
W 54366,2,2 Map code 122 (FLOWER): #HTML(<img class="tile" src="../images/tiles/122.png" alt="">)
B 54368,1,1 Attribute 67 (bright magenta on black)
W 54369,2,2 Map code 123 (FLOWER): #HTML(<img class="tile" src="../images/tiles/123.png" alt="">)
B 54371,1,1 Attribute 71 (bright white on black)
W 54372,2,2 Map code 124 (GRASS): #HTML(<img class="tile" src="../images/tiles/124.png" alt="">)
B 54374,1,1 Attribute 68 (bright green on black)
W 54375,2,2 Map code 125 (REACTOR): #HTML(<img class="tile" src="../images/tiles/125.png" alt="">)
B 54377,1,1 Attribute 214 (flashing bright yellow on red)
W 54378,2,2 Map code 126 (ACCESS WAY): #HTML(<img class="tile" src="../images/tiles/126.png" alt="">)
B 54380,1,1 Attribute 69 (bright cyan on black)
W 54381,2,2 Map code 127 (GENERA- TOR): #HTML(<img class="tile" src="../images/tiles/127.png" alt="">)
B 54383,1,1 Attribute 69 (bright cyan on black)
W 54384,2,2 Map code 128 (GENERA- TOR): #HTML(<img class="tile" src="../images/tiles/128.png" alt="">)
B 54386,1,1 Attribute 69 (bright cyan on black)
W 54387,2,2 Map code 129 (BED): #HTML(<img class="tile" src="../images/tiles/129.png" alt="">)
B 54389,1,1 Attribute 6 (yellow on black)
W 54390,2,2 Map code 130 (BED): #HTML(<img class="tile" src="../images/tiles/130.png" alt="">)
B 54392,1,1 Attribute 6 (yellow on black)
W 54393,2,2 Map code 131 (SHOWER): #HTML(<img class="tile" src="../images/tiles/131.png" alt="">)
B 54395,1,1 Attribute 5 (cyan on black)
W 54396,2,2 Map code 132 (BATH): #HTML(<img class="tile" src="../images/tiles/132.png" alt="">)
B 54398,1,1 Attribute 7 (white on black)
W 54399,2,2 Map code 133 (TABLE): #HTML(<img class="tile" src="../images/tiles/133.png" alt="">)
B 54401,1,1 Attribute 7 (white on black)
W 54402,2,2 Map code 134 (LOCKERS): #HTML(<img class="tile" src="../images/tiles/134.png" alt="">)
B 54404,1,1 Attribute 69 (bright cyan on black)
W 54405,2,2 Map code 135 (LOCKERS): #HTML(<img class="tile" src="../images/tiles/135.png" alt="">)
B 54407,1,1 Attribute 69 (bright cyan on black)
W 54408,2,2 Map code 136 (FOOD MACHINE): #HTML(<img class="tile" src="../images/tiles/136.png" alt="">)
B 54410,1,1 Attribute 6 (yellow on black)
W 54411,2,2 Map code 137 (MEDI- BE): #HTML(<img class="tile" src="../images/tiles/137.png" alt="">)
B 54413,1,1 Attribute 68 (bright green on black)
W 54414,2,2 Map code 138 (LIFE MONITORS): #HTML(<img class="tile" src="../images/tiles/138.png" alt="">)
B 54416,1,1 Attribute 69 (bright cyan on black)
W 54417,2,2 Map code 139 (CUPBOARD): #HTML(<img class="tile" src="../images/tiles/139.png" alt="">)
B 54419,1,1 Attribute 7 (white on black)
W 54420,2,2 Map code 140 (OPEN DOOR): #HTML(<img class="tile" src="../images/tiles/140.png" alt="">)
B 54422,1,1 Attribute 70 (bright yellow on black)
W 54423,2,2 Map code 141 (OPEN DOOR): #HTML(<img class="tile" src="../images/tiles/141.png" alt="">)
B 54425,1,1 Attribute 70 (bright yellow on black)
W 54426,2,2 Map code 142 (?): #HTML(<img class="tile" src="../images/tiles/142.png" alt="">)
B 54428,1,1 Attribute 69 (bright cyan on black)
W 54429,2,2 Map code 143 (?): #HTML(<img class="tile" src="../images/tiles/143.png" alt="">)
B 54431,1,1 Attribute 66 (bright red on black)
W 54432,2,2 Map code 144 (?): #HTML(<img class="tile" src="../images/tiles/144.png" alt="">)
B 54434,1,1 Attribute 71 (bright white on black)
W 54435,2,2 Map code 145 (?): #HTML(<img class="tile" src="../images/tiles/145.png" alt="">)
B 54437,1,1 Attribute 70 (bright yellow on black)
W 54438,2,2 Map code 146 (LASER GUN): #HTML(<img class="tile" src="../images/tiles/146.png" alt="">)
B 54440,1,1 Attribute 69 (bright cyan on black)
W 54441,2,2 Map code 147 (LASER PISTOL): #HTML(<img class="tile" src="../images/tiles/147.png" alt="">)
B 54443,1,1 Attribute 69 (bright cyan on black)
W 54444,2,2 Map code 148 (LASER HEAD): #HTML(<img class="tile" src="../images/tiles/148.png" alt="">)
B 54446,1,1 Attribute 71 (bright white on black)
W 54447,2,2 Map code 149 (PISTOL): #HTML(<img class="tile" src="../images/tiles/149.png" alt="">)
B 54449,1,1 Attribute 7 (white on black)
W 54450,2,2 Map code 150 (AUTO- RIFLE): #HTML(<img class="tile" src="../images/tiles/150.png" alt="">)
B 54452,1,1 Attribute 7 (white on black)
W 54453,2,2 Map code 151 (ZEEKER): #HTML(<img class="tile" src="../images/tiles/151.png" alt="">)
B 54455,1,1 Attribute 71 (bright white on black)
W 54456,2,2 Map code 152 (BLAST TORCH): #HTML(<img class="tile" src="../images/tiles/152.png" alt="">)
B 54458,1,1 Attribute 71 (bright white on black)
W 54459,2,2 Map code 153 (LIGHT SABRE): #HTML(<img class="tile" src="../images/tiles/153.png" alt="">)
B 54461,1,1 Attribute 71 (bright white on black)
W 54462,2,2 Map code 154 (PHOTON): #HTML(<img class="tile" src="../images/tiles/154.png" alt="">)
B 54464,1,1 Attribute 70 (bright yellow on black)
W 54465,2,2 Map code 155 (DEAD BODY): #HTML(<img class="tile" src="../images/tiles/155.png" alt="">)
B 54467,1,1 Attribute 70 (bright yellow on black)
W 54468,2,2 Map code 156 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/156.png" alt="">)
B 54470,1,1 Attribute 69 (bright cyan on black)
W 54471,2,2 Map code 157 (ANDROID): #HTML(<img class="tile" src="../images/tiles/157.png" alt="">)
B 54473,1,1 Attribute 69 (bright cyan on black)
W 54474,2,2 Map code 158 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/158.png" alt="">)
B 54476,1,1 Attribute 69 (bright cyan on black)
W 54477,2,2 Map code 159 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/159.png" alt="">)
B 54479,1,1 Attribute 69 (bright cyan on black)
W 54480,2,2 Map code 160 (COMBAT DROID): #HTML(<img class="tile" src="../images/tiles/160.png" alt="">)
B 54482,1,1 Attribute 69 (bright cyan on black)
W 54483,2,2 Map code 161 (COFFEE TOKEN): #HTML(<img class="tile" src="../images/tiles/161.png" alt="">)
B 54485,1,1 Attribute 67 (bright magenta on black)
W 54486,2,2 Map code 162 (CRATES): #HTML(<img class="tile" src="../images/tiles/162.png" alt="">)
B 54488,1,1 Attribute 6 (yellow on black)
W 54489,2,2 Map code 163 (DROID PROBE): #HTML(<img class="tile" src="../images/tiles/163.png" alt="">)
B 54491,1,1 Attribute 69 (bright cyan on black)
W 54492,2,2 Map code 164 (MEDI- PROBE): #HTML(<img class="tile" src="../images/tiles/164.png" alt="">)
B 54494,1,1 Attribute 70 (bright yellow on black)
W 54495,2,2 Map code 165 (DROID KEY): #HTML(<img class="tile" src="../images/tiles/165.png" alt="">)
B 54497,1,1 Attribute 69 (bright cyan on black)
W 54498,2,2 Map code 166 (LAWN MOWER): #HTML(<img class="tile" src="../images/tiles/166.png" alt="">)
B 54500,1,1 Attribute 7 (white on black)
W 54501,2,2 Map code 167 (LASER PACK-1): #HTML(<img class="tile" src="../images/tiles/167.png" alt="">)
B 54503,1,1 Attribute 70 (bright yellow on black)
W 54504,2,2 Map code 168 (LASER PACK-2): #HTML(<img class="tile" src="../images/tiles/168.png" alt="">)
B 54506,1,1 Attribute 70 (bright yellow on black)
W 54507,2,2 Map code 169 (PISTOL CLIP): #HTML(<img class="tile" src="../images/tiles/169.png" alt="">)
B 54509,1,1 Attribute 7 (white on black)
W 54510,2,2 Map code 170 (RIFLE CLIP): #HTML(<img class="tile" src="../images/tiles/170.png" alt="">)
B 54512,1,1 Attribute 7 (white on black)
W 54513,2,2 Map code 171 (KEY): #HTML(<img class="tile" src="../images/tiles/171.png" alt="">)
B 54515,1,1 Attribute 66 (bright red on black)
W 54516,2,2 Map code 172 (LASER PACK-3): #HTML(<img class="tile" src="../images/tiles/172.png" alt="">)
B 54518,1,1 Attribute 70 (bright yellow on black)
W 54519,2,2 Map code 173 (COFFEE): #HTML(<img class="tile" src="../images/tiles/173.png" alt="">)
B 54521,1,1 Attribute 7 (white on black)
W 54522,2,2 Map code 174 (DEAD BODY): #HTML(<img class="tile" src="../images/tiles/174.png" alt="">)
B 54524,1,1 Attribute 68 (bright green on black)
W 54525,2,2 Map code 175 (?): #HTML(<img class="tile" src="../images/tiles/175.png" alt="">)
B 54527,1,1 Attribute 6 (yellow on black)
W 54528,2,2 Map code 176 (?): #HTML(<img class="tile" src="../images/tiles/176.png" alt="">)
B 54530,1,1 Attribute 69 (bright cyan on black)
W 54531,2,2 Map code 177 (?): #HTML(<img class="tile" src="../images/tiles/177.png" alt="">)
B 54533,1,1 Attribute 70 (bright yellow on black)
W 54534,2,2 Map code 178 (?): #HTML(<img class="tile" src="../images/tiles/178.png" alt="">)
B 54536,1,1 Attribute 69 (bright cyan on black)
W 54537,2,2 Map code 179 (?): #HTML(<img class="tile" src="../images/tiles/179.png" alt="">)
B 54539,1,1 Attribute 7 (white on black)
W 54540,2,2 Map code 180 (?): #HTML(<img class="tile" src="../images/tiles/180.png" alt="">)
B 54542,1,1 Attribute 70 (bright yellow on black)
W 54543,2,2 Map code 181 (?): #HTML(<img class="tile" src="../images/tiles/181.png" alt="">)
B 54545,1,1 Attribute 70 (bright yellow on black)
W 54546,2,2 Map code 182 (?): #HTML(<img class="tile" src="../images/tiles/182.png" alt="">)
B 54548,1,1 Attribute 70 (bright yellow on black)
W 54549,2,2 Map code 183 (?): #HTML(<img class="tile" src="../images/tiles/183.png" alt="">)
B 54551,1,1 Attribute 7 (white on black)
W 54552,2,2 Map code 184 (?): #HTML(<img class="tile" src="../images/tiles/184.png" alt="">)
B 54554,1,1 Attribute 7 (white on black)
W 54555,2,2 Map code 185 (?): #HTML(<img class="tile" src="../images/tiles/185.png" alt="">)
B 54557,1,1 Attribute 7 (white on black)
W 54558,2,2 Map code 186 (?): #HTML(<img class="tile" src="../images/tiles/186.png" alt="">)
B 54560,1,1 Attribute 6 (yellow on black)
W 54561,2,2 Map code 187 (?): #HTML(<img class="tile" src="../images/tiles/187.png" alt="">)
B 54563,1,1 Attribute 69 (bright cyan on black)
W 54564,2,2 Map code 188 (?): #HTML(<img class="tile" src="../images/tiles/188.png" alt="">)
B 54566,1,1 Attribute 69 (bright cyan on black)
W 54567,2,2 Map code 189 (?): #HTML(<img class="tile" src="../images/tiles/189.png" alt="">)
B 54569,1,1 Attribute 69 (bright cyan on black)
W 54570,2,2 Map code 190 (?): #HTML(<img class="tile" src="../images/tiles/190.png" alt="">)
B 54572,1,1 Attribute 69 (bright cyan on black)
W 54573,2,2 Map code 191 (?): #HTML(<img class="tile" src="../images/tiles/191.png" alt="">)
B 54575,1,1 Attribute 69 (bright cyan on black)
W 54576,2,2 Map code 192 (?): #HTML(<img class="tile" src="../images/tiles/192.png" alt="">)
B 54578,1,1 Attribute 69 (bright cyan on black)
W 54579,2,2 Map code 193 (?): #HTML(<img class="tile" src="../images/tiles/193.png" alt="">)
B 54581,1,1 Attribute 69 (bright cyan on black)
W 54582,2,2 Map code 194 (?): #HTML(<img class="tile" src="../images/tiles/194.png" alt="">)
B 54584,1,1 Attribute 7 (white on black)
W 54585,2,2 Map code 195 (?): #HTML(<img class="tile" src="../images/tiles/195.png" alt="">)
B 54587,1,1 Attribute 68 (bright green on black)
W 54588,2,2 Map code 196 (?): #HTML(<img class="tile" src="../images/tiles/196.png" alt="">)
B 54590,1,1 Attribute 68 (bright green on black)
W 54591,2,2 Map code 197 (?): #HTML(<img class="tile" src="../images/tiles/197.png" alt="">)
B 54593,1,1 Attribute 68 (bright green on black)
W 54594,2,2 Map code 198 (?): #HTML(<img class="tile" src="../images/tiles/198.png" alt="">)
B 54596,1,1 Attribute 68 (bright green on black)
W 54597,2,2 Map code 199 (?): #HTML(<img class="tile" src="../images/tiles/199.png" alt="">)
B 54599,1,1 Attribute 68 (bright green on black)
W 54600,2,2 Map code 200 (LEEDER KRENON): #HTML(<img class="tile" src="../images/tiles/200.png" alt="">)
B 54602,1,1 Attribute 70 (bright yellow on black)
W 54603,2,2 Map code 201 (LEON TROTSKY): #HTML(<img class="tile" src="../images/tiles/201.png" alt="">)
B 54605,1,1 Attribute 70 (bright yellow on black)
W 54606,2,2 Map code 202 (BILLY BRAGG): #HTML(<img class="tile" src="../images/tiles/202.png" alt="">)
B 54608,1,1 Attribute 70 (bright yellow on black)
W 54609,2,2 Map code 203 (ELANE FREUYH): #HTML(<img class="tile" src="../images/tiles/203.png" alt="">)
B 54611,1,1 Attribute 70 (bright yellow on black)
W 54612,2,2 Map code 204 (JIM DIGRIZ): #HTML(<img class="tile" src="../images/tiles/204.png" alt="">)
B 54614,1,1 Attribute 70 (bright yellow on black)
W 54615,2,2 Map code 205 (JILL): #HTML(<img class="tile" src="../images/tiles/205.png" alt="">)
B 54617,1,1 Attribute 70 (bright yellow on black)
W 54618,2,2 Map code 206 (KURT LEVINE): #HTML(<img class="tile" src="../images/tiles/206.png" alt="">)
B 54620,1,1 Attribute 70 (bright yellow on black)
W 54621,2,2 Map code 207 (JOEY): #HTML(<img class="tile" src="../images/tiles/207.png" alt="">)
B 54623,1,1 Attribute 70 (bright yellow on black)
W 54624,2,2 Map code 208 (COMBAT DROID): #HTML(<img class="tile" src="../images/tiles/208.png" alt="">)
B 54626,1,1 Attribute 69 (bright cyan on black)
W 54627,2,2 Map code 209 (COMBAT DROID): #HTML(<img class="tile" src="../images/tiles/209.png" alt="">)
B 54629,1,1 Attribute 69 (bright cyan on black)
W 54630,2,2 Map code 210 (TOPPER HENLEY): #HTML(<img class="tile" src="../images/tiles/210.png" alt="">)
B 54632,1,1 Attribute 70 (bright yellow on black)
W 54633,2,2 Map code 211 (OBIWAN KENOBI): #HTML(<img class="tile" src="../images/tiles/211.png" alt="">)
B 54635,1,1 Attribute 70 (bright yellow on black)
W 54636,2,2 Map code 212 (JASPER PRUNE): #HTML(<img class="tile" src="../images/tiles/212.png" alt="">)
B 54638,1,1 Attribute 70 (bright yellow on black)
W 54639,2,2 Map code 213 (NELSON SMITH): #HTML(<img class="tile" src="../images/tiles/213.png" alt="">)
B 54641,1,1 Attribute 70 (bright yellow on black)
W 54642,2,2 Map code 214 (COMBAT DROID): #HTML(<img class="tile" src="../images/tiles/214.png" alt="">)
B 54644,1,1 Attribute 69 (bright cyan on black)
W 54645,2,2 Map code 215 (ZEERA CAMAY): #HTML(<img class="tile" src="../images/tiles/215.png" alt="">)
B 54647,1,1 Attribute 70 (bright yellow on black)
W 54648,2,2 Map code 216 (SLARTY BARTFAST): #HTML(<img class="tile" src="../images/tiles/216.png" alt="">)
B 54650,1,1 Attribute 70 (bright yellow on black)
W 54651,2,2 Map code 217 (DON CALONI): #HTML(<img class="tile" src="../images/tiles/217.png" alt="">)
B 54653,1,1 Attribute 70 (bright yellow on black)
W 54654,2,2 Map code 218 (RITA RUMPOLE): #HTML(<img class="tile" src="../images/tiles/218.png" alt="">)
B 54656,1,1 Attribute 70 (bright yellow on black)
W 54657,2,2 Map code 219 (COMBAT DROID): #HTML(<img class="tile" src="../images/tiles/219.png" alt="">)
B 54659,1,1 Attribute 69 (bright cyan on black)
W 54660,2,2 Map code 220 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/220.png" alt="">)
B 54662,1,1 Attribute 70 (bright yellow on black)
W 54663,2,2 Map code 221 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/221.png" alt="">)
B 54665,1,1 Attribute 70 (bright yellow on black)
W 54666,2,2 Map code 222 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/222.png" alt="">)
B 54668,1,1 Attribute 70 (bright yellow on black)
W 54669,2,2 Map code 223 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/223.png" alt="">)
B 54671,1,1 Attribute 69 (bright cyan on black)
W 54672,2,2 Map code 224 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/224.png" alt="">)
B 54674,1,1 Attribute 70 (bright yellow on black)
W 54675,2,2 Map code 225 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/225.png" alt="">)
B 54677,1,1 Attribute 70 (bright yellow on black)
W 54678,2,2 Map code 226 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/226.png" alt="">)
B 54680,1,1 Attribute 69 (bright cyan on black)
W 54681,2,2 Map code 227 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/227.png" alt="">)
B 54683,1,1 Attribute 68 (bright green on black)
W 54684,2,2 Map code 228 (SENTRY DROID): #HTML(<img class="tile" src="../images/tiles/228.png" alt="">)
B 54686,1,1 Attribute 68 (bright green on black)
W 54687,2,2 Map code 229 (ANDROID on the panel, but a sentry droid): #HTML(<img class="tile" src="../images/tiles/229.png" alt="">)
B 54689,1,1 Attribute 68 (bright green on black)
W 54690,2,2 Map code 230 (ANDROID): #HTML(<img class="tile" src="../images/tiles/230.png" alt="">)
B 54692,1,1 Attribute 68 (bright green on black)
W 54693,2,2 Map code 231 (ANDROID): #HTML(<img class="tile" src="../images/tiles/231.png" alt="">)
B 54695,1,1 Attribute 68 (bright green on black)
W 54696,2,2 Map code 232 (ANDROID): #HTML(<img class="tile" src="../images/tiles/232.png" alt="">)
B 54698,1,1 Attribute 68 (bright green on black)
W 54699,2,2 Map code 233 (ANDROID): #HTML(<img class="tile" src="../images/tiles/233.png" alt="">)
B 54701,1,1 Attribute 68 (bright green on black)
W 54702,2,2 Map code 234 (ANDROID): #HTML(<img class="tile" src="../images/tiles/234.png" alt="">)
B 54704,1,1 Attribute 68 (bright green on black)
W 54705,2,2 Map code 235 (ANDROID): #HTML(<img class="tile" src="../images/tiles/235.png" alt="">)
B 54707,1,1 Attribute 69 (bright cyan on black)
W 54708,2,2 Map code 236 (ANDROID): #HTML(<img class="tile" src="../images/tiles/236.png" alt="">)
B 54710,1,1 Attribute 68 (bright green on black)
W 54711,2,2 Map code 237 (ANDROID): #HTML(<img class="tile" src="../images/tiles/237.png" alt="">)
B 54713,1,1 Attribute 68 (bright green on black)
W 54714,2,2 Map code 238 (ANDROID): #HTML(<img class="tile" src="../images/tiles/238.png" alt="">)
B 54716,1,1 Attribute 69 (bright cyan on black)
W 54717,2,2 Map code 239 (ANDROID): #HTML(<img class="tile" src="../images/tiles/239.png" alt="">)
B 54719,1,1 Attribute 69 (bright cyan on black)
W 54720,2,2 Map code 240 (ANDROID on the panel, but a patrol droid): #HTML(<img class="tile" src="../images/tiles/240.png" alt="">)
B 54722,1,1 Attribute 69 (bright cyan on black)
W 54723,2,2 Map code 241 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/241.png" alt="">)
B 54725,1,1 Attribute 69 (bright cyan on black)
W 54726,2,2 Map code 242 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/242.png" alt="">)
B 54728,1,1 Attribute 69 (bright cyan on black)
W 54729,2,2 Map code 243 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/243.png" alt="">)
B 54731,1,1 Attribute 69 (bright cyan on black)
W 54732,2,2 Map code 244 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/244.png" alt="">)
B 54734,1,1 Attribute 69 (bright cyan on black)
W 54735,2,2 Map code 245 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/245.png" alt="">)
B 54737,1,1 Attribute 69 (bright cyan on black)
W 54738,2,2 Map code 246 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/246.png" alt="">)
B 54740,1,1 Attribute 69 (bright cyan on black)
W 54741,2,2 Map code 247 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/247.png" alt="">)
B 54743,1,1 Attribute 68 (bright green on black)
W 54744,2,2 Map code 248 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/248.png" alt="">)
B 54746,1,1 Attribute 68 (bright green on black)
W 54747,2,2 Map code 249 (PATROL DROID): #HTML(<img class="tile" src="../images/tiles/249.png" alt="">)
B 54749,1,1 Attribute 68 (bright green on black)
W 54750,2,2 Map code 250 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/250.png" alt="">)
B 54752,1,1 Attribute 68 (bright green on black)
W 54753,2,2 Map code 251 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/251.png" alt="">)
B 54755,1,1 Attribute 68 (bright green on black)
W 54756,2,2 Map code 252 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/252.png" alt="">)
B 54758,1,1 Attribute 68 (bright green on black)
W 54759,2,2 Map code 253 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/253.png" alt="">)
B 54761,1,1 Attribute 68 (bright green on black)
W 54762,2,2 Map code 254 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/254.png" alt="">)
B 54764,1,1 Attribute 68 (bright green on black)
W 54765,2,2 Map code 255 (MASTER DROID): #HTML(<img class="tile" src="../images/tiles/255.png" alt="">)
B 54767,1,1 Attribute 68 (bright green on black)
b 54768 Fire-mode tile graphic table
D 54768 Used by the routine at #R30620 in fire mode (#R39100). The same layout as #R54000; see #LINK(Graphics#fire)(the graphics page) for the map codes whose tiles differ. Because a shot stops at the first pixel already set on the screen, these tiles decide what blocks a shot.
W 54768,2,2 Map code 0 (floor): #HTML(<img class="tile" src="../images/fire/000.png" alt="">)
B 54770,1,1 Attribute 71 (bright white on black)
W 54771,2,2 Map code 1 (WALL): #HTML(<img class="tile" src="../images/fire/001.png" alt="">)
B 54773,1,1 Attribute 69 (bright cyan on black)
W 54774,2,2 Map code 2 (WALL): #HTML(<img class="tile" src="../images/fire/002.png" alt="">)
B 54776,1,1 Attribute 69 (bright cyan on black)
W 54777,2,2 Map code 3 (WALL): #HTML(<img class="tile" src="../images/fire/003.png" alt="">)
B 54779,1,1 Attribute 69 (bright cyan on black)
W 54780,2,2 Map code 4 (WALL): #HTML(<img class="tile" src="../images/fire/004.png" alt="">)
B 54782,1,1 Attribute 69 (bright cyan on black)
W 54783,2,2 Map code 5 (WALL): #HTML(<img class="tile" src="../images/fire/005.png" alt="">)
B 54785,1,1 Attribute 69 (bright cyan on black)
W 54786,2,2 Map code 6 (WALL): #HTML(<img class="tile" src="../images/fire/006.png" alt="">)
B 54788,1,1 Attribute 69 (bright cyan on black)
W 54789,2,2 Map code 7 (WALL): #HTML(<img class="tile" src="../images/fire/007.png" alt="">)
B 54791,1,1 Attribute 69 (bright cyan on black)
W 54792,2,2 Map code 8 (WALL): #HTML(<img class="tile" src="../images/fire/008.png" alt="">)
B 54794,1,1 Attribute 69 (bright cyan on black)
W 54795,2,2 Map code 9 (WALL): #HTML(<img class="tile" src="../images/fire/009.png" alt="">)
B 54797,1,1 Attribute 69 (bright cyan on black)
W 54798,2,2 Map code 10 (WALL): #HTML(<img class="tile" src="../images/fire/010.png" alt="">)
B 54800,1,1 Attribute 69 (bright cyan on black)
W 54801,2,2 Map code 11 (WALL): #HTML(<img class="tile" src="../images/fire/011.png" alt="">)
B 54803,1,1 Attribute 69 (bright cyan on black)
W 54804,2,2 Map code 12 (WALL): #HTML(<img class="tile" src="../images/fire/012.png" alt="">)
B 54806,1,1 Attribute 69 (bright cyan on black)
W 54807,2,2 Map code 13 (WALL): #HTML(<img class="tile" src="../images/fire/013.png" alt="">)
B 54809,1,1 Attribute 69 (bright cyan on black)
W 54810,2,2 Map code 14 (WALL): #HTML(<img class="tile" src="../images/fire/014.png" alt="">)
B 54812,1,1 Attribute 69 (bright cyan on black)
W 54813,2,2 Map code 15 (WALL): #HTML(<img class="tile" src="../images/fire/015.png" alt="">)
B 54815,1,1 Attribute 69 (bright cyan on black)
W 54816,2,2 Map code 16 (WALL): #HTML(<img class="tile" src="../images/fire/016.png" alt="">)
B 54818,1,1 Attribute 69 (bright cyan on black)
W 54819,2,2 Map code 17 (WALL): #HTML(<img class="tile" src="../images/fire/017.png" alt="">)
B 54821,1,1 Attribute 69 (bright cyan on black)
W 54822,2,2 Map code 18 (WALL): #HTML(<img class="tile" src="../images/fire/018.png" alt="">)
B 54824,1,1 Attribute 69 (bright cyan on black)
W 54825,2,2 Map code 19 (WALL): #HTML(<img class="tile" src="../images/fire/019.png" alt="">)
B 54827,1,1 Attribute 69 (bright cyan on black)
W 54828,2,2 Map code 20 (WALL): #HTML(<img class="tile" src="../images/fire/020.png" alt="">)
B 54830,1,1 Attribute 69 (bright cyan on black)
W 54831,2,2 Map code 21 (WALL): #HTML(<img class="tile" src="../images/fire/021.png" alt="">)
B 54833,1,1 Attribute 69 (bright cyan on black)
W 54834,2,2 Map code 22 (WALL): #HTML(<img class="tile" src="../images/fire/022.png" alt="">)
B 54836,1,1 Attribute 69 (bright cyan on black)
W 54837,2,2 Map code 23 (WALL): #HTML(<img class="tile" src="../images/fire/023.png" alt="">)
B 54839,1,1 Attribute 69 (bright cyan on black)
W 54840,2,2 Map code 24 (WALL): #HTML(<img class="tile" src="../images/fire/024.png" alt="">)
B 54842,1,1 Attribute 69 (bright cyan on black)
W 54843,2,2 Map code 25 (WALL): #HTML(<img class="tile" src="../images/fire/025.png" alt="">)
B 54845,1,1 Attribute 69 (bright cyan on black)
W 54846,2,2 Map code 26 (WALL): #HTML(<img class="tile" src="../images/fire/026.png" alt="">)
B 54848,1,1 Attribute 69 (bright cyan on black)
W 54849,2,2 Map code 27 (WALL): #HTML(<img class="tile" src="../images/fire/027.png" alt="">)
B 54851,1,1 Attribute 69 (bright cyan on black)
W 54852,2,2 Map code 28 (WALL): #HTML(<img class="tile" src="../images/fire/028.png" alt="">)
B 54854,1,1 Attribute 69 (bright cyan on black)
W 54855,2,2 Map code 29 (WALL): #HTML(<img class="tile" src="../images/fire/029.png" alt="">)
B 54857,1,1 Attribute 69 (bright cyan on black)
W 54858,2,2 Map code 30 (WALL): #HTML(<img class="tile" src="../images/fire/030.png" alt="">)
B 54860,1,1 Attribute 69 (bright cyan on black)
W 54861,2,2 Map code 31 (WALL): #HTML(<img class="tile" src="../images/fire/031.png" alt="">)
B 54863,1,1 Attribute 69 (bright cyan on black)
W 54864,2,2 Map code 32 (WALL): #HTML(<img class="tile" src="../images/fire/032.png" alt="">)
B 54866,1,1 Attribute 69 (bright cyan on black)
W 54867,2,2 Map code 33 (WALL): #HTML(<img class="tile" src="../images/fire/033.png" alt="">)
B 54869,1,1 Attribute 69 (bright cyan on black)
W 54870,2,2 Map code 34 (WALL): #HTML(<img class="tile" src="../images/fire/034.png" alt="">)
B 54872,1,1 Attribute 69 (bright cyan on black)
W 54873,2,2 Map code 35 (WALL): #HTML(<img class="tile" src="../images/fire/035.png" alt="">)
B 54875,1,1 Attribute 69 (bright cyan on black)
W 54876,2,2 Map code 36 (WALL): #HTML(<img class="tile" src="../images/fire/036.png" alt="">)
B 54878,1,1 Attribute 69 (bright cyan on black)
W 54879,2,2 Map code 37 (WALL): #HTML(<img class="tile" src="../images/fire/037.png" alt="">)
B 54881,1,1 Attribute 69 (bright cyan on black)
W 54882,2,2 Map code 38 (DROID BAY): #HTML(<img class="tile" src="../images/fire/038.png" alt="">)
B 54884,1,1 Attribute 71 (bright white on black)
W 54885,2,2 Map code 39 (DROID BAY): #HTML(<img class="tile" src="../images/fire/039.png" alt="">)
B 54887,1,1 Attribute 71 (bright white on black)
W 54888,2,2 Map code 40 (DROID MEND): #HTML(<img class="tile" src="../images/fire/040.png" alt="">)
B 54890,1,1 Attribute 71 (bright white on black)
W 54891,2,2 Map code 41 (PILLAR): #HTML(<img class="tile" src="../images/fire/041.png" alt="">)
B 54893,1,1 Attribute 69 (bright cyan on black)
W 54894,2,2 Map code 42 (DEFENCE LASER): #HTML(<img class="tile" src="../images/fire/042.png" alt="">)
B 54896,1,1 Attribute 86 (bright yellow on red)
W 54897,2,2 Map code 43 (SUIT RACK): #HTML(<img class="tile" src="../images/fire/043.png" alt="">)
B 54899,1,1 Attribute 71 (bright white on black)
W 54900,2,2 Map code 44 (GAS CANNIS- TERS): #HTML(<img class="tile" src="../images/fire/044.png" alt="">)
B 54902,1,1 Attribute 70 (bright yellow on black)
W 54903,2,2 Map code 45 (FUEL DRUMS): #HTML(<img class="tile" src="../images/fire/045.png" alt="">)
B 54905,1,1 Attribute 67 (bright magenta on black)
W 54906,2,2 Map code 46 (MOON ROVER): #HTML(<img class="tile" src="../images/fire/046.png" alt="">)
B 54908,1,1 Attribute 6 (yellow on black)
W 54909,2,2 Map code 47 (MOON ROVER): #HTML(<img class="tile" src="../images/fire/047.png" alt="">)
B 54911,1,1 Attribute 6 (yellow on black)
W 54912,2,2 Map code 48 (MOON ROVER): #HTML(<img class="tile" src="../images/fire/048.png" alt="">)
B 54914,1,1 Attribute 6 (yellow on black)
W 54915,2,2 Map code 49 (MOON ROVER): #HTML(<img class="tile" src="../images/fire/049.png" alt="">)
B 54917,1,1 Attribute 6 (yellow on black)
W 54918,2,2 Map code 50 (LOO): #HTML(<img class="tile" src="../images/fire/050.png" alt="">)
B 54920,1,1 Attribute 71 (bright white on black)
W 54921,2,2 Map code 51 (SPARE ENGINE): #HTML(<img class="tile" src="../images/fire/051.png" alt="">)
B 54923,1,1 Attribute 70 (bright yellow on black)
W 54924,2,2 Map code 52 (WALL CONTROLS): #HTML(<img class="tile" src="../images/fire/052.png" alt="">)
B 54926,1,1 Attribute 69 (bright cyan on black)
W 54927,2,2 Map code 53 (WALL CONTROLS): #HTML(<img class="tile" src="../images/fire/053.png" alt="">)
B 54929,1,1 Attribute 69 (bright cyan on black)
W 54930,2,2 Map code 54 (WALL CONTROLS): #HTML(<img class="tile" src="../images/fire/054.png" alt="">)
B 54932,1,1 Attribute 69 (bright cyan on black)
W 54933,2,2 Map code 55 (WALL CONTROLS): #HTML(<img class="tile" src="../images/fire/055.png" alt="">)
B 54935,1,1 Attribute 69 (bright cyan on black)
W 54936,2,2 Map code 56 (SMALL CRATER): #HTML(<img class="tile" src="../images/fire/056.png" alt="">)
B 54938,1,1 Attribute 71 (bright white on black)
W 54939,2,2 Map code 57 (LARGE CRATER): #HTML(<img class="tile" src="../images/fire/057.png" alt="">)
B 54941,1,1 Attribute 71 (bright white on black)
W 54942,2,2 Map code 58 (LARGE CRATER): #HTML(<img class="tile" src="../images/fire/058.png" alt="">)
B 54944,1,1 Attribute 71 (bright white on black)
W 54945,2,2 Map code 59 (LARGE CRATER): #HTML(<img class="tile" src="../images/fire/059.png" alt="">)
B 54947,1,1 Attribute 71 (bright white on black)
W 54948,2,2 Map code 60 (LARGE CRATER): #HTML(<img class="tile" src="../images/fire/060.png" alt="">)
B 54950,1,1 Attribute 71 (bright white on black)
W 54951,2,2 Map code 61 (AIRLOCK DOOR): #HTML(<img class="tile" src="../images/fire/061.png" alt="">)
B 54953,1,1 Attribute 7 (white on black)
W 54954,2,2 Map code 62 (AIRLOCK DOOR): #HTML(<img class="tile" src="../images/fire/062.png" alt="">)
B 54956,1,1 Attribute 7 (white on black)
W 54957,2,2 Map code 63 (SPARE TYRES): #HTML(<img class="tile" src="../images/fire/063.png" alt="">)
B 54959,1,1 Attribute 70 (bright yellow on black)
W 54960,2,2 Map code 64 (SLIDING DOOR): #HTML(<img class="tile" src="../images/fire/064.png" alt="">)
B 54962,1,1 Attribute 7 (white on black)
W 54963,2,2 Map code 65 (SLIDING DOOR): #HTML(<img class="tile" src="../images/fire/065.png" alt="">)
B 54965,1,1 Attribute 7 (white on black)
W 54966,2,2 Map code 66 (SECURITY DOOR): #HTML(<img class="tile" src="../images/fire/066.png" alt="">)
B 54968,1,1 Attribute 70 (bright yellow on black)
W 54969,2,2 Map code 67 (SECURITY DOOR): #HTML(<img class="tile" src="../images/fire/067.png" alt="">)
B 54971,1,1 Attribute 70 (bright yellow on black)
W 54972,2,2 Map code 68 (DESK): #HTML(<img class="tile" src="../images/fire/068.png" alt="">)
B 54974,1,1 Attribute 71 (bright white on black)
W 54975,2,2 Map code 69 (DESK): #HTML(<img class="tile" src="../images/fire/069.png" alt="">)
B 54977,1,1 Attribute 71 (bright white on black)
W 54978,2,2 Map code 70 (CHAIR): #HTML(<img class="tile" src="../images/fire/070.png" alt="">)
B 54980,1,1 Attribute 71 (bright white on black)
W 54981,2,2 Map code 71 (CHAIR): #HTML(<img class="tile" src="../images/fire/071.png" alt="">)
B 54983,1,1 Attribute 71 (bright white on black)
W 54984,2,2 Map code 72 (CHAIR): #HTML(<img class="tile" src="../images/fire/072.png" alt="">)
B 54986,1,1 Attribute 71 (bright white on black)
W 54987,2,2 Map code 73 (CHAIR): #HTML(<img class="tile" src="../images/fire/073.png" alt="">)
B 54989,1,1 Attribute 71 (bright white on black)
W 54990,2,2 Map code 74 (WORK BENCH): #HTML(<img class="tile" src="../images/fire/074.png" alt="">)
B 54992,1,1 Attribute 71 (bright white on black)
W 54993,2,2 Map code 75 (ANALYSER): #HTML(<img class="tile" src="../images/fire/075.png" alt="">)
B 54995,1,1 Attribute 70 (bright yellow on black)
W 54996,2,2 Map code 76 (CHAIRS): #HTML(<img class="tile" src="../images/fire/076.png" alt="">)
B 54998,1,1 Attribute 71 (bright white on black)
W 54999,2,2 Map code 77 (COFFEE MACHINE): #HTML(<img class="tile" src="../images/fire/077.png" alt="">)
B 55001,1,1 Attribute 83 (bright magenta on red)
W 55002,2,2 Map code 78 (WINDOW): #HTML(<img class="tile" src="../images/fire/078.png" alt="">)
B 55004,1,1 Attribute 71 (bright white on black)
W 55005,2,2 Map code 79 (WATER TANK): #HTML(<img class="tile" src="../images/fire/079.png" alt="">)
B 55007,1,1 Attribute 77 (bright cyan on blue)
W 55008,2,2 Map code 80 (WATER TANK): #HTML(<img class="tile" src="../images/fire/080.png" alt="">)
B 55010,1,1 Attribute 77 (bright cyan on blue)
W 55011,2,2 Map code 81 (WATER TANK): #HTML(<img class="tile" src="../images/fire/081.png" alt="">)
B 55013,1,1 Attribute 77 (bright cyan on blue)
W 55014,2,2 Map code 82 (WATER TANK): #HTML(<img class="tile" src="../images/fire/082.png" alt="">)
B 55016,1,1 Attribute 77 (bright cyan on blue)
W 55017,2,2 Map code 83 (WATER TANK): #HTML(<img class="tile" src="../images/fire/083.png" alt="">)
B 55019,1,1 Attribute 77 (bright cyan on blue)
W 55020,2,2 Map code 84 (WATER TANK): #HTML(<img class="tile" src="../images/fire/084.png" alt="">)
B 55022,1,1 Attribute 77 (bright cyan on blue)
W 55023,2,2 Map code 85 (WATER TANK): #HTML(<img class="tile" src="../images/fire/085.png" alt="">)
B 55025,1,1 Attribute 77 (bright cyan on blue)
W 55026,2,2 Map code 86 (WATER TANK): #HTML(<img class="tile" src="../images/fire/086.png" alt="">)
B 55028,1,1 Attribute 77 (bright cyan on blue)
W 55029,2,2 Map code 87 (WATER TANK): #HTML(<img class="tile" src="../images/fire/087.png" alt="">)
B 55031,1,1 Attribute 77 (bright cyan on blue)
W 55032,2,2 Map code 88 (WATER PUMP): #HTML(<img class="tile" src="../images/fire/088.png" alt="">)
B 55034,1,1 Attribute 69 (bright cyan on black)
W 55035,2,2 Map code 89 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/089.png" alt="">)
B 55037,1,1 Attribute 69 (bright cyan on black)
W 55038,2,2 Map code 90 (CONVEYOR BELT): #HTML(<img class="tile" src="../images/fire/090.png" alt="">)
B 55040,1,1 Attribute 71 (bright white on black)
W 55041,2,2 Map code 91 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/091.png" alt="">)
B 55043,1,1 Attribute 69 (bright cyan on black)
W 55044,2,2 Map code 92 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/092.png" alt="">)
B 55046,1,1 Attribute 69 (bright cyan on black)
W 55047,2,2 Map code 93 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/093.png" alt="">)
B 55049,1,1 Attribute 69 (bright cyan on black)
W 55050,2,2 Map code 94 (CONVEYOR BELT): #HTML(<img class="tile" src="../images/fire/094.png" alt="">)
B 55052,1,1 Attribute 71 (bright white on black)
W 55053,2,2 Map code 95 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/095.png" alt="">)
B 55055,1,1 Attribute 69 (bright cyan on black)
W 55056,2,2 Map code 96 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/096.png" alt="">)
B 55058,1,1 Attribute 69 (bright cyan on black)
W 55059,2,2 Map code 97 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/097.png" alt="">)
B 55061,1,1 Attribute 69 (bright cyan on black)
W 55062,2,2 Map code 98 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/098.png" alt="">)
B 55064,1,1 Attribute 69 (bright cyan on black)
W 55065,2,2 Map code 99 (EXTRACT MACHINE): #HTML(<img class="tile" src="../images/fire/099.png" alt="">)
B 55067,1,1 Attribute 70 (bright yellow on black)
W 55068,2,2 Map code 100 (PROCESS REDUCER): #HTML(<img class="tile" src="../images/fire/100.png" alt="">)
B 55070,1,1 Attribute 69 (bright cyan on black)
W 55071,2,2 Map code 101 (PILE OF RUBBLE): #HTML(<img class="tile" src="../images/fire/101.png" alt="">)
B 55073,1,1 Attribute 71 (bright white on black)
W 55074,2,2 Map code 102 (ALGAE TANK): #HTML(<img class="tile" src="../images/fire/102.png" alt="">)
B 55076,1,1 Attribute 68 (bright green on black)
W 55077,2,2 Map code 103 (ALGAE TANK): #HTML(<img class="tile" src="../images/fire/103.png" alt="">)
B 55079,1,1 Attribute 68 (bright green on black)
W 55080,2,2 Map code 104 (ALGAE TANK): #HTML(<img class="tile" src="../images/fire/104.png" alt="">)
B 55082,1,1 Attribute 68 (bright green on black)
W 55083,2,2 Map code 105 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/105.png" alt="">)
B 55085,1,1 Attribute 70 (bright yellow on black)
W 55086,2,2 Map code 106 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/106.png" alt="">)
B 55088,1,1 Attribute 70 (bright yellow on black)
W 55089,2,2 Map code 107 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/107.png" alt="">)
B 55091,1,1 Attribute 70 (bright yellow on black)
W 55092,2,2 Map code 108 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/108.png" alt="">)
B 55094,1,1 Attribute 70 (bright yellow on black)
W 55095,2,2 Map code 109 (VID- SCREEN): #HTML(<img class="tile" src="../images/fire/109.png" alt="">)
B 55097,1,1 Attribute 70 (bright yellow on black)
W 55098,2,2 Map code 110 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/110.png" alt="">)
B 55100,1,1 Attribute 70 (bright yellow on black)
W 55101,2,2 Map code 111 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/111.png" alt="">)
B 55103,1,1 Attribute 70 (bright yellow on black)
W 55104,2,2 Map code 112 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/112.png" alt="">)
B 55106,1,1 Attribute 70 (bright yellow on black)
W 55107,2,2 Map code 113 (CONTROL SYSTEM): #HTML(<img class="tile" src="../images/fire/113.png" alt="">)
B 55109,1,1 Attribute 70 (bright yellow on black)
W 55110,2,2 Map code 114 (ISAAC COMP): #HTML(<img class="tile" src="../images/fire/114.png" alt="">)
B 55112,1,1 Attribute 214 (flashing bright yellow on red)
W 55113,2,2 Map code 115 (BUSH): #HTML(<img class="tile" src="../images/fire/115.png" alt="">)
B 55115,1,1 Attribute 68 (bright green on black)
W 55116,2,2 Map code 116 (TREE): #HTML(<img class="tile" src="../images/fire/116.png" alt="">)
B 55118,1,1 Attribute 68 (bright green on black)
W 55119,2,2 Map code 117 (TREE): #HTML(<img class="tile" src="../images/fire/117.png" alt="">)
B 55121,1,1 Attribute 68 (bright green on black)
W 55122,2,2 Map code 118 (TREE): #HTML(<img class="tile" src="../images/fire/118.png" alt="">)
B 55124,1,1 Attribute 68 (bright green on black)
W 55125,2,2 Map code 119 (TREE): #HTML(<img class="tile" src="../images/fire/119.png" alt="">)
B 55127,1,1 Attribute 68 (bright green on black)
W 55128,2,2 Map code 120 (FOUNTAIN): #HTML(<img class="tile" src="../images/fire/120.png" alt="">)
B 55130,1,1 Attribute 71 (bright white on black)
W 55131,2,2 Map code 121 (FLOWER): #HTML(<img class="tile" src="../images/fire/121.png" alt="">)
B 55133,1,1 Attribute 71 (bright white on black)
W 55134,2,2 Map code 122 (FLOWER): #HTML(<img class="tile" src="../images/fire/122.png" alt="">)
B 55136,1,1 Attribute 71 (bright white on black)
W 55137,2,2 Map code 123 (FLOWER): #HTML(<img class="tile" src="../images/fire/123.png" alt="">)
B 55139,1,1 Attribute 71 (bright white on black)
W 55140,2,2 Map code 124 (GRASS): #HTML(<img class="tile" src="../images/fire/124.png" alt="">)
B 55142,1,1 Attribute 71 (bright white on black)
W 55143,2,2 Map code 125 (REACTOR): #HTML(<img class="tile" src="../images/fire/125.png" alt="">)
B 55145,1,1 Attribute 214 (flashing bright yellow on red)
W 55146,2,2 Map code 126 (ACCESS WAY): #HTML(<img class="tile" src="../images/fire/126.png" alt="">)
B 55148,1,1 Attribute 69 (bright cyan on black)
W 55149,2,2 Map code 127 (GENERA- TOR): #HTML(<img class="tile" src="../images/fire/127.png" alt="">)
B 55151,1,1 Attribute 69 (bright cyan on black)
W 55152,2,2 Map code 128 (GENERA- TOR): #HTML(<img class="tile" src="../images/fire/128.png" alt="">)
B 55154,1,1 Attribute 69 (bright cyan on black)
W 55155,2,2 Map code 129 (BED): #HTML(<img class="tile" src="../images/fire/129.png" alt="">)
B 55157,1,1 Attribute 71 (bright white on black)
W 55158,2,2 Map code 130 (BED): #HTML(<img class="tile" src="../images/fire/130.png" alt="">)
B 55160,1,1 Attribute 71 (bright white on black)
W 55161,2,2 Map code 131 (SHOWER): #HTML(<img class="tile" src="../images/fire/131.png" alt="">)
B 55163,1,1 Attribute 5 (cyan on black)
W 55164,2,2 Map code 132 (BATH): #HTML(<img class="tile" src="../images/fire/132.png" alt="">)
B 55166,1,1 Attribute 71 (bright white on black)
W 55167,2,2 Map code 133 (TABLE): #HTML(<img class="tile" src="../images/fire/133.png" alt="">)
B 55169,1,1 Attribute 71 (bright white on black)
W 55170,2,2 Map code 134 (LOCKERS): #HTML(<img class="tile" src="../images/fire/134.png" alt="">)
B 55172,1,1 Attribute 69 (bright cyan on black)
W 55173,2,2 Map code 135 (LOCKERS): #HTML(<img class="tile" src="../images/fire/135.png" alt="">)
B 55175,1,1 Attribute 69 (bright cyan on black)
W 55176,2,2 Map code 136 (FOOD MACHINE): #HTML(<img class="tile" src="../images/fire/136.png" alt="">)
B 55178,1,1 Attribute 6 (yellow on black)
W 55179,2,2 Map code 137 (MEDI- BE): #HTML(<img class="tile" src="../images/fire/137.png" alt="">)
B 55181,1,1 Attribute 71 (bright white on black)
W 55182,2,2 Map code 138 (LIFE MONITORS): #HTML(<img class="tile" src="../images/fire/138.png" alt="">)
B 55184,1,1 Attribute 69 (bright cyan on black)
W 55185,2,2 Map code 139 (CUPBOARD): #HTML(<img class="tile" src="../images/fire/139.png" alt="">)
B 55187,1,1 Attribute 7 (white on black)
W 55188,2,2 Map code 140 (OPEN DOOR): #HTML(<img class="tile" src="../images/fire/140.png" alt="">)
B 55190,1,1 Attribute 69 (bright cyan on black)
W 55191,2,2 Map code 141 (OPEN DOOR): #HTML(<img class="tile" src="../images/fire/141.png" alt="">)
B 55193,1,1 Attribute 69 (bright cyan on black)
W 55194,2,2 Map code 142 (?): #HTML(<img class="tile" src="../images/fire/142.png" alt="">)
B 55196,1,1 Attribute 69 (bright cyan on black)
W 55197,2,2 Map code 143 (?): #HTML(<img class="tile" src="../images/fire/143.png" alt="">)
B 55199,1,1 Attribute 69 (bright cyan on black)
W 55200,2,2 Map code 144 (?): #HTML(<img class="tile" src="../images/fire/144.png" alt="">)
B 55202,1,1 Attribute 69 (bright cyan on black)
W 55203,2,2 Map code 145 (?): #HTML(<img class="tile" src="../images/fire/145.png" alt="">)
B 55205,1,1 Attribute 69 (bright cyan on black)
W 55206,2,2 Map code 146 (LASER GUN): #HTML(<img class="tile" src="../images/fire/146.png" alt="">)
B 55208,1,1 Attribute 71 (bright white on black)
W 55209,2,2 Map code 147 (LASER PISTOL): #HTML(<img class="tile" src="../images/fire/147.png" alt="">)
B 55211,1,1 Attribute 71 (bright white on black)
W 55212,2,2 Map code 148 (LASER HEAD): #HTML(<img class="tile" src="../images/fire/148.png" alt="">)
B 55214,1,1 Attribute 71 (bright white on black)
W 55215,2,2 Map code 149 (PISTOL): #HTML(<img class="tile" src="../images/fire/149.png" alt="">)
B 55217,1,1 Attribute 71 (bright white on black)
W 55218,2,2 Map code 150 (AUTO- RIFLE): #HTML(<img class="tile" src="../images/fire/150.png" alt="">)
B 55220,1,1 Attribute 71 (bright white on black)
W 55221,2,2 Map code 151 (ZEEKER): #HTML(<img class="tile" src="../images/fire/151.png" alt="">)
B 55223,1,1 Attribute 71 (bright white on black)
W 55224,2,2 Map code 152 (BLAST TORCH): #HTML(<img class="tile" src="../images/fire/152.png" alt="">)
B 55226,1,1 Attribute 71 (bright white on black)
W 55227,2,2 Map code 153 (LIGHT SABRE): #HTML(<img class="tile" src="../images/fire/153.png" alt="">)
B 55229,1,1 Attribute 71 (bright white on black)
W 55230,2,2 Map code 154 (PHOTON): #HTML(<img class="tile" src="../images/fire/154.png" alt="">)
B 55232,1,1 Attribute 71 (bright white on black)
W 55233,2,2 Map code 155 (DEAD BODY): #HTML(<img class="tile" src="../images/fire/155.png" alt="">)
B 55235,1,1 Attribute 71 (bright white on black)
W 55236,2,2 Map code 156 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/156.png" alt="">)
B 55238,1,1 Attribute 71 (bright white on black)
W 55239,2,2 Map code 157 (ANDROID): #HTML(<img class="tile" src="../images/fire/157.png" alt="">)
B 55241,1,1 Attribute 71 (bright white on black)
W 55242,2,2 Map code 158 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/158.png" alt="">)
B 55244,1,1 Attribute 71 (bright white on black)
W 55245,2,2 Map code 159 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/159.png" alt="">)
B 55247,1,1 Attribute 71 (bright white on black)
W 55248,2,2 Map code 160 (COMBAT DROID): #HTML(<img class="tile" src="../images/fire/160.png" alt="">)
B 55250,1,1 Attribute 71 (bright white on black)
W 55251,2,2 Map code 161 (COFFEE TOKEN): #HTML(<img class="tile" src="../images/fire/161.png" alt="">)
B 55253,1,1 Attribute 71 (bright white on black)
W 55254,2,2 Map code 162 (CRATES): #HTML(<img class="tile" src="../images/fire/162.png" alt="">)
B 55256,1,1 Attribute 6 (yellow on black)
W 55257,2,2 Map code 163 (DROID PROBE): #HTML(<img class="tile" src="../images/fire/163.png" alt="">)
B 55259,1,1 Attribute 71 (bright white on black)
W 55260,2,2 Map code 164 (MEDI- PROBE): #HTML(<img class="tile" src="../images/fire/164.png" alt="">)
B 55262,1,1 Attribute 71 (bright white on black)
W 55263,2,2 Map code 165 (DROID KEY): #HTML(<img class="tile" src="../images/fire/165.png" alt="">)
B 55265,1,1 Attribute 71 (bright white on black)
W 55266,2,2 Map code 166 (LAWN MOWER): #HTML(<img class="tile" src="../images/fire/166.png" alt="">)
B 55268,1,1 Attribute 71 (bright white on black)
W 55269,2,2 Map code 167 (LASER PACK-1): #HTML(<img class="tile" src="../images/fire/167.png" alt="">)
B 55271,1,1 Attribute 71 (bright white on black)
W 55272,2,2 Map code 168 (LASER PACK-2): #HTML(<img class="tile" src="../images/fire/168.png" alt="">)
B 55274,1,1 Attribute 71 (bright white on black)
W 55275,2,2 Map code 169 (PISTOL CLIP): #HTML(<img class="tile" src="../images/fire/169.png" alt="">)
B 55277,1,1 Attribute 71 (bright white on black)
W 55278,2,2 Map code 170 (RIFLE CLIP): #HTML(<img class="tile" src="../images/fire/170.png" alt="">)
B 55280,1,1 Attribute 71 (bright white on black)
W 55281,2,2 Map code 171 (KEY): #HTML(<img class="tile" src="../images/fire/171.png" alt="">)
B 55283,1,1 Attribute 71 (bright white on black)
W 55284,2,2 Map code 172 (LASER PACK-3): #HTML(<img class="tile" src="../images/fire/172.png" alt="">)
B 55286,1,1 Attribute 71 (bright white on black)
W 55287,2,2 Map code 173 (COFFEE): #HTML(<img class="tile" src="../images/fire/173.png" alt="">)
B 55289,1,1 Attribute 71 (bright white on black)
W 55290,2,2 Map code 174 (DEAD BODY): #HTML(<img class="tile" src="../images/fire/174.png" alt="">)
B 55292,1,1 Attribute 71 (bright white on black)
W 55293,2,2 Map code 175 (?): #HTML(<img class="tile" src="../images/fire/175.png" alt="">)
B 55295,1,1 Attribute 6 (yellow on black)
W 55296,2,2 Map code 176 (?): #HTML(<img class="tile" src="../images/fire/176.png" alt="">)
B 55298,1,1 Attribute 69 (bright cyan on black)
W 55299,2,2 Map code 177 (?): #HTML(<img class="tile" src="../images/fire/177.png" alt="">)
B 55301,1,1 Attribute 70 (bright yellow on black)
W 55302,2,2 Map code 178 (?): #HTML(<img class="tile" src="../images/fire/178.png" alt="">)
B 55304,1,1 Attribute 69 (bright cyan on black)
W 55305,2,2 Map code 179 (?): #HTML(<img class="tile" src="../images/fire/179.png" alt="">)
B 55307,1,1 Attribute 7 (white on black)
W 55308,2,2 Map code 180 (?): #HTML(<img class="tile" src="../images/fire/180.png" alt="">)
B 55310,1,1 Attribute 70 (bright yellow on black)
W 55311,2,2 Map code 181 (?): #HTML(<img class="tile" src="../images/fire/181.png" alt="">)
B 55313,1,1 Attribute 70 (bright yellow on black)
W 55314,2,2 Map code 182 (?): #HTML(<img class="tile" src="../images/fire/182.png" alt="">)
B 55316,1,1 Attribute 70 (bright yellow on black)
W 55317,2,2 Map code 183 (?): #HTML(<img class="tile" src="../images/fire/183.png" alt="">)
B 55319,1,1 Attribute 7 (white on black)
W 55320,2,2 Map code 184 (?): #HTML(<img class="tile" src="../images/fire/184.png" alt="">)
B 55322,1,1 Attribute 7 (white on black)
W 55323,2,2 Map code 185 (?): #HTML(<img class="tile" src="../images/fire/185.png" alt="">)
B 55325,1,1 Attribute 7 (white on black)
W 55326,2,2 Map code 186 (?): #HTML(<img class="tile" src="../images/fire/186.png" alt="">)
B 55328,1,1 Attribute 6 (yellow on black)
W 55329,2,2 Map code 187 (?): #HTML(<img class="tile" src="../images/fire/187.png" alt="">)
B 55331,1,1 Attribute 69 (bright cyan on black)
W 55332,2,2 Map code 188 (?): #HTML(<img class="tile" src="../images/fire/188.png" alt="">)
B 55334,1,1 Attribute 69 (bright cyan on black)
W 55335,2,2 Map code 189 (?): #HTML(<img class="tile" src="../images/fire/189.png" alt="">)
B 55337,1,1 Attribute 69 (bright cyan on black)
W 55338,2,2 Map code 190 (?): #HTML(<img class="tile" src="../images/fire/190.png" alt="">)
B 55340,1,1 Attribute 69 (bright cyan on black)
W 55341,2,2 Map code 191 (?): #HTML(<img class="tile" src="../images/fire/191.png" alt="">)
B 55343,1,1 Attribute 69 (bright cyan on black)
W 55344,2,2 Map code 192 (?): #HTML(<img class="tile" src="../images/fire/192.png" alt="">)
B 55346,1,1 Attribute 69 (bright cyan on black)
W 55347,2,2 Map code 193 (?): #HTML(<img class="tile" src="../images/fire/193.png" alt="">)
B 55349,1,1 Attribute 69 (bright cyan on black)
W 55350,2,2 Map code 194 (?): #HTML(<img class="tile" src="../images/fire/194.png" alt="">)
B 55352,1,1 Attribute 7 (white on black)
W 55353,2,2 Map code 195 (?): #HTML(<img class="tile" src="../images/fire/195.png" alt="">)
B 55355,1,1 Attribute 68 (bright green on black)
W 55356,2,2 Map code 196 (?): #HTML(<img class="tile" src="../images/fire/196.png" alt="">)
B 55358,1,1 Attribute 68 (bright green on black)
W 55359,2,2 Map code 197 (?): #HTML(<img class="tile" src="../images/fire/197.png" alt="">)
B 55361,1,1 Attribute 68 (bright green on black)
W 55362,2,2 Map code 198 (?): #HTML(<img class="tile" src="../images/fire/198.png" alt="">)
B 55364,1,1 Attribute 68 (bright green on black)
W 55365,2,2 Map code 199 (?): #HTML(<img class="tile" src="../images/fire/199.png" alt="">)
B 55367,1,1 Attribute 68 (bright green on black)
W 55368,2,2 Map code 200 (LEEDER KRENON): #HTML(<img class="tile" src="../images/fire/200.png" alt="">)
B 55370,1,1 Attribute 70 (bright yellow on black)
W 55371,2,2 Map code 201 (LEON TROTSKY): #HTML(<img class="tile" src="../images/fire/201.png" alt="">)
B 55373,1,1 Attribute 70 (bright yellow on black)
W 55374,2,2 Map code 202 (BILLY BRAGG): #HTML(<img class="tile" src="../images/fire/202.png" alt="">)
B 55376,1,1 Attribute 70 (bright yellow on black)
W 55377,2,2 Map code 203 (ELANE FREUYH): #HTML(<img class="tile" src="../images/fire/203.png" alt="">)
B 55379,1,1 Attribute 70 (bright yellow on black)
W 55380,2,2 Map code 204 (JIM DIGRIZ): #HTML(<img class="tile" src="../images/fire/204.png" alt="">)
B 55382,1,1 Attribute 70 (bright yellow on black)
W 55383,2,2 Map code 205 (JILL): #HTML(<img class="tile" src="../images/fire/205.png" alt="">)
B 55385,1,1 Attribute 70 (bright yellow on black)
W 55386,2,2 Map code 206 (KURT LEVINE): #HTML(<img class="tile" src="../images/fire/206.png" alt="">)
B 55388,1,1 Attribute 70 (bright yellow on black)
W 55389,2,2 Map code 207 (JOEY): #HTML(<img class="tile" src="../images/fire/207.png" alt="">)
B 55391,1,1 Attribute 70 (bright yellow on black)
W 55392,2,2 Map code 208 (COMBAT DROID): #HTML(<img class="tile" src="../images/fire/208.png" alt="">)
B 55394,1,1 Attribute 6 (yellow on black)
W 55395,2,2 Map code 209 (COMBAT DROID): #HTML(<img class="tile" src="../images/fire/209.png" alt="">)
B 55397,1,1 Attribute 6 (yellow on black)
W 55398,2,2 Map code 210 (TOPPER HENLEY): #HTML(<img class="tile" src="../images/fire/210.png" alt="">)
B 55400,1,1 Attribute 70 (bright yellow on black)
W 55401,2,2 Map code 211 (OBIWAN KENOBI): #HTML(<img class="tile" src="../images/fire/211.png" alt="">)
B 55403,1,1 Attribute 70 (bright yellow on black)
W 55404,2,2 Map code 212 (JASPER PRUNE): #HTML(<img class="tile" src="../images/fire/212.png" alt="">)
B 55406,1,1 Attribute 70 (bright yellow on black)
W 55407,2,2 Map code 213 (NELSON SMITH): #HTML(<img class="tile" src="../images/fire/213.png" alt="">)
B 55409,1,1 Attribute 70 (bright yellow on black)
W 55410,2,2 Map code 214 (COMBAT DROID): #HTML(<img class="tile" src="../images/fire/214.png" alt="">)
B 55412,1,1 Attribute 6 (yellow on black)
W 55413,2,2 Map code 215 (ZEERA CAMAY): #HTML(<img class="tile" src="../images/fire/215.png" alt="">)
B 55415,1,1 Attribute 70 (bright yellow on black)
W 55416,2,2 Map code 216 (SLARTY BARTFAST): #HTML(<img class="tile" src="../images/fire/216.png" alt="">)
B 55418,1,1 Attribute 70 (bright yellow on black)
W 55419,2,2 Map code 217 (DON CALONI): #HTML(<img class="tile" src="../images/fire/217.png" alt="">)
B 55421,1,1 Attribute 70 (bright yellow on black)
W 55422,2,2 Map code 218 (RITA RUMPOLE): #HTML(<img class="tile" src="../images/fire/218.png" alt="">)
B 55424,1,1 Attribute 70 (bright yellow on black)
W 55425,2,2 Map code 219 (COMBAT DROID): #HTML(<img class="tile" src="../images/fire/219.png" alt="">)
B 55427,1,1 Attribute 6 (yellow on black)
W 55428,2,2 Map code 220 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/220.png" alt="">)
B 55430,1,1 Attribute 70 (bright yellow on black)
W 55431,2,2 Map code 221 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/221.png" alt="">)
B 55433,1,1 Attribute 70 (bright yellow on black)
W 55434,2,2 Map code 222 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/222.png" alt="">)
B 55436,1,1 Attribute 70 (bright yellow on black)
W 55437,2,2 Map code 223 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/223.png" alt="">)
B 55439,1,1 Attribute 7 (white on black)
W 55440,2,2 Map code 224 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/224.png" alt="">)
B 55442,1,1 Attribute 70 (bright yellow on black)
W 55443,2,2 Map code 225 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/225.png" alt="">)
B 55445,1,1 Attribute 70 (bright yellow on black)
W 55446,2,2 Map code 226 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/226.png" alt="">)
B 55448,1,1 Attribute 7 (white on black)
W 55449,2,2 Map code 227 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/227.png" alt="">)
B 55451,1,1 Attribute 68 (bright green on black)
W 55452,2,2 Map code 228 (SENTRY DROID): #HTML(<img class="tile" src="../images/fire/228.png" alt="">)
B 55454,1,1 Attribute 68 (bright green on black)
W 55455,2,2 Map code 229 (ANDROID on the panel, but a sentry droid): #HTML(<img class="tile" src="../images/fire/229.png" alt="">)
B 55457,1,1 Attribute 68 (bright green on black)
W 55458,2,2 Map code 230 (ANDROID): #HTML(<img class="tile" src="../images/fire/230.png" alt="">)
B 55460,1,1 Attribute 68 (bright green on black)
W 55461,2,2 Map code 231 (ANDROID): #HTML(<img class="tile" src="../images/fire/231.png" alt="">)
B 55463,1,1 Attribute 68 (bright green on black)
W 55464,2,2 Map code 232 (ANDROID): #HTML(<img class="tile" src="../images/fire/232.png" alt="">)
B 55466,1,1 Attribute 68 (bright green on black)
W 55467,2,2 Map code 233 (ANDROID): #HTML(<img class="tile" src="../images/fire/233.png" alt="">)
B 55469,1,1 Attribute 68 (bright green on black)
W 55470,2,2 Map code 234 (ANDROID): #HTML(<img class="tile" src="../images/fire/234.png" alt="">)
B 55472,1,1 Attribute 68 (bright green on black)
W 55473,2,2 Map code 235 (ANDROID): #HTML(<img class="tile" src="../images/fire/235.png" alt="">)
B 55475,1,1 Attribute 7 (white on black)
W 55476,2,2 Map code 236 (ANDROID): #HTML(<img class="tile" src="../images/fire/236.png" alt="">)
B 55478,1,1 Attribute 68 (bright green on black)
W 55479,2,2 Map code 237 (ANDROID): #HTML(<img class="tile" src="../images/fire/237.png" alt="">)
B 55481,1,1 Attribute 68 (bright green on black)
W 55482,2,2 Map code 238 (ANDROID): #HTML(<img class="tile" src="../images/fire/238.png" alt="">)
B 55484,1,1 Attribute 7 (white on black)
W 55485,2,2 Map code 239 (ANDROID): #HTML(<img class="tile" src="../images/fire/239.png" alt="">)
B 55487,1,1 Attribute 7 (white on black)
W 55488,2,2 Map code 240 (ANDROID on the panel, but a patrol droid): #HTML(<img class="tile" src="../images/fire/240.png" alt="">)
B 55490,1,1 Attribute 7 (white on black)
W 55491,2,2 Map code 241 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/241.png" alt="">)
B 55493,1,1 Attribute 7 (white on black)
W 55494,2,2 Map code 242 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/242.png" alt="">)
B 55496,1,1 Attribute 7 (white on black)
W 55497,2,2 Map code 243 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/243.png" alt="">)
B 55499,1,1 Attribute 7 (white on black)
W 55500,2,2 Map code 244 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/244.png" alt="">)
B 55502,1,1 Attribute 7 (white on black)
W 55503,2,2 Map code 245 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/245.png" alt="">)
B 55505,1,1 Attribute 7 (white on black)
W 55506,2,2 Map code 246 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/246.png" alt="">)
B 55508,1,1 Attribute 7 (white on black)
W 55509,2,2 Map code 247 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/247.png" alt="">)
B 55511,1,1 Attribute 68 (bright green on black)
W 55512,2,2 Map code 248 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/248.png" alt="">)
B 55514,1,1 Attribute 68 (bright green on black)
W 55515,2,2 Map code 249 (PATROL DROID): #HTML(<img class="tile" src="../images/fire/249.png" alt="">)
B 55517,1,1 Attribute 68 (bright green on black)
W 55518,2,2 Map code 250 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/250.png" alt="">)
B 55520,1,1 Attribute 68 (bright green on black)
W 55521,2,2 Map code 251 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/251.png" alt="">)
B 55523,1,1 Attribute 68 (bright green on black)
W 55524,2,2 Map code 252 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/252.png" alt="">)
B 55526,1,1 Attribute 68 (bright green on black)
W 55527,2,2 Map code 253 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/253.png" alt="">)
B 55529,1,1 Attribute 68 (bright green on black)
W 55530,2,2 Map code 254 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/254.png" alt="">)
B 55532,1,1 Attribute 68 (bright green on black)
W 55533,2,2 Map code 255 (MASTER DROID): #HTML(<img class="tile" src="../images/fire/255.png" alt="">)
b 55535 Tile graphics
D 55535 Used by the routine at #R30620 and others. Four characters (32 bytes) for each tile graphic, drawn as a 2x2 block (top left, top right, bottom left, bottom right). The first one is the blank floor tile.
B 55535,1,1 map codes 0, 38 to 40, 50, 56 to 60, 68 to 74, 76, 90, 94, 101, 120 to 124, 129 to 130, 132 to 133, 137, 146 to 161, 163 to 174 (floor, DROID BAY, DROID MEND, LOO, SMALL CRATER, LARGE CRATER, DESK, CHAIR, WORK BENCH, CHAIRS, CONVEYOR BELT, PILE OF RUBBLE, FOUNTAIN, FLOWER, GRASS, BED, BATH, TABLE, MEDI- BE, LASER GUN, LASER PISTOL, LASER HEAD, PISTOL, AUTO- RIFLE, ZEEKER, BLAST TORCH, LIGHT SABRE, PHOTON, DEAD BODY, SENTRY DROID, ANDROID, MASTER DROID, PATROL DROID, COMBAT DROID, COFFEE TOKEN, DROID PROBE, MEDI- PROBE, DROID KEY, LAWN MOWER, LASER PACK-1, LASER PACK-2, PISTOL CLIP, RIFLE CLIP, KEY, LASER PACK-3, COFFEE)
B 55536,31,8*3,7
B 55567,32,8 map code 1 (WALL)
B 55599,32,8 map code 2 (WALL)
B 55631,32,8 map code 3 (WALL)
B 55663,32,8 map code 4 (WALL)
B 55695,32,8 map code 5 (WALL)
B 55727,32,8 map code 6 (WALL)
B 55759,32,8 map code 7 (WALL)
B 55791,32,8 map code 8 (WALL)
B 55823,32,8 map code 9 (WALL)
B 55855,32,8 map code 10 (WALL)
B 55887,32,8 map code 11 (WALL)
B 55919,32,8 map code 12 (WALL)
B 55951,32,8 map code 13 (WALL)
B 55983,32,8 map code 14 (WALL)
B 56015,32,8 map code 15 (WALL)
B 56047,32,8 map code 16 (WALL)
B 56079,32,8 map code 17 (WALL)
B 56111,32,8 map code 18 (WALL)
B 56143,32,8 map code 19 (WALL)
B 56175,32,8 map code 20 (WALL)
B 56207,32,8 map code 21 (WALL)
B 56239,32,8 map code 22 (WALL)
B 56271,32,8 map code 23 (WALL)
B 56303,32,8 map code 24 (WALL)
B 56335,32,8 map code 25 (WALL)
B 56367,32,8 map code 26 (WALL)
B 56399,32,8 map code 27 (WALL)
B 56431,32,8 map code 28 (WALL)
B 56463,32,8 map code 29 (WALL)
B 56495,32,8 map code 30 (WALL)
B 56527,32,8 map code 31 (WALL)
B 56559,32,8 map code 32 (WALL)
B 56591,32,8 map code 33 (WALL)
B 56623,32,8 map code 34 (WALL)
B 56655,32,8 map code 35 (WALL)
B 56687,32,8 map code 36 (WALL)
B 56719,32,8 map code 37 (WALL)
B 56751,32,8 map code 38 (DROID BAY)
B 56783,32,8 map code 39 (DROID BAY)
B 56815,32,8 map code 40 (DROID MEND)
B 56847,32,8 map code 41 (PILLAR)
B 56879,32,8 map code 42 (DEFENCE LASER)
B 56911,32,8 map code 43 (SUIT RACK)
B 56943,32,8 map code 44 (GAS CANNIS- TERS)
B 56975,32,8 map code 45 (FUEL DRUMS)
B 57007,32,8 map code 46 (MOON ROVER)
B 57039,32,8 map code 47 (MOON ROVER)
B 57071,32,8 map code 48 (MOON ROVER)
B 57103,32,8 map code 49 (MOON ROVER)
B 57135,32,8 map code 50 (LOO)
B 57167,32,8 map code 51 (SPARE ENGINE)
B 57199,32,8 map code 52 (WALL CONTROLS)
B 57231,32,8 map code 53 (WALL CONTROLS)
B 57263,32,8 map code 54 (WALL CONTROLS)
B 57295,32,8 map code 55 (WALL CONTROLS)
B 57327,32,8 map code 56 (SMALL CRATER)
B 57359,32,8 map code 57 (LARGE CRATER)
B 57391,32,8 map code 58 (LARGE CRATER)
B 57423,32,8 map code 59 (LARGE CRATER)
B 57455,32,8 map code 60 (LARGE CRATER)
B 57487,32,8 map code 61 (AIRLOCK DOOR)
B 57519,32,8 map code 62 (AIRLOCK DOOR)
B 57551,32,8 map code 63 (SPARE TYRES)
B 57583,32,8 map code 64 (SLIDING DOOR)
B 57615,32,8 map code 65 (SLIDING DOOR)
B 57647,32,8 map code 66 (SECURITY DOOR)
B 57679,32,8 map code 67 (SECURITY DOOR)
B 57711,32,8 map code 68 (DESK)
B 57743,32,8 map code 69 (DESK)
B 57775,32,8 map code 70 (CHAIR)
B 57807,32,8 map code 71 (CHAIR)
B 57839,32,8 map code 72 (CHAIR)
B 57871,32,8 map code 73 (CHAIR)
B 57903,32,8 map code 74 (WORK BENCH)
B 57935,32,8 map code 75 (ANALYSER)
B 57967,32,8 map code 76 (CHAIRS)
B 57999,32,8 map code 77 (COFFEE MACHINE)
B 58031,32,8 map code 78 (WINDOW)
B 58063,32,8 map code 79 (WATER TANK)
B 58095,32,8 map code 80 (WATER TANK)
B 58127,32,8 map code 81 (WATER TANK)
B 58159,32,8 map code 82 (WATER TANK)
B 58191,32,8 map code 83 (WATER TANK)
B 58223,32,8 map code 84 (WATER TANK)
B 58255,32,8 map code 85 (WATER TANK)
B 58287,32,8 map code 86 (WATER TANK)
B 58319,32,8 map code 87 (WATER TANK)
B 58351,32,8 map code 88 (WATER PUMP)
B 58383,32,8 map code 89 (PROCESS REDUCER)
B 58415,32,8 map code 90 (CONVEYOR BELT)
B 58447,32,8 map code 91 (PROCESS REDUCER)
B 58479,32,8 map code 92 (PROCESS REDUCER)
B 58511,32,8 map code 93 (PROCESS REDUCER)
B 58543,32,8 map code 94 (CONVEYOR BELT)
B 58575,32,8 map code 95 (PROCESS REDUCER)
B 58607,32,8 map code 96 (PROCESS REDUCER)
B 58639,32,8 map code 97 (PROCESS REDUCER)
B 58671,32,8 map code 98 (PROCESS REDUCER)
B 58703,32,8 map code 99 (EXTRACT MACHINE)
B 58735,32,8 map code 100 (PROCESS REDUCER)
B 58767,32,8 map code 101 (PILE OF RUBBLE)
B 58799,32,8 map code 102 (ALGAE TANK)
B 58831,32,8 map code 103 (ALGAE TANK)
B 58863,32,8 map code 104 (ALGAE TANK)
B 58895,32,8 map code 105 (CONTROL SYSTEM)
B 58927,32,8 map code 106 (CONTROL SYSTEM)
B 58959,32,8 map code 107 (CONTROL SYSTEM)
B 58991,32,8 map code 108 (CONTROL SYSTEM)
B 59023,32,8 map code 109 (VID- SCREEN)
B 59055,32,8 map code 110 (CONTROL SYSTEM)
B 59087,32,8 map code 111 (CONTROL SYSTEM)
B 59119,32,8 map code 112 (CONTROL SYSTEM)
B 59151,32,8 map code 113 (CONTROL SYSTEM)
B 59183,32,8 map code 114 (ISAAC COMP)
B 59215,32,8 map code 115 (BUSH)
B 59247,32,8 map code 116 (TREE)
B 59279,32,8 map code 117 (TREE)
B 59311,32,8 map code 118 (TREE)
B 59343,32,8 map code 119 (TREE)
B 59375,32,8 map code 120 (FOUNTAIN)
B 59407,32,8 map code 121 (FLOWER)
B 59439,32,8 map code 122 (FLOWER)
B 59471,32,8 map code 123 (FLOWER)
B 59503,32,8 map code 124 (GRASS)
B 59535,32,8 map code 125 (REACTOR)
B 59567,32,8 map code 126 (ACCESS WAY)
B 59599,32,8 map code 127 (GENERA- TOR)
B 59631,32,8 map code 128 (GENERA- TOR)
B 59663,32,8 map code 129 (BED)
B 59695,32,8 map code 130 (BED)
B 59727,32,8 map code 131 (SHOWER)
B 59759,32,8 map code 132 (BATH)
B 59791,32,8 map code 133 (TABLE)
B 59823,32,8 map code 134 (LOCKERS)
B 59855,32,8 map code 135 (LOCKERS)
B 59887,32,8 map code 136 (FOOD MACHINE)
B 59919,32,8 map code 137 (MEDI- BE)
B 59951,32,8 map code 138 (LIFE MONITORS)
B 59983,32,8 map code 139 (CUPBOARD)
B 60015,32,8 map code 140 (OPEN DOOR)
B 60047,32,8 map code 141 (OPEN DOOR)
B 60079,32,8 map codes 142, 146 (LASER GUN)
B 60111,32,8 map codes 143, 171 (KEY)
B 60143,32,8 map codes 144, 153 (LIGHT SABRE)
B 60175,32,8 map codes 145, 155, 174 (DEAD BODY)
B 60207,32,8 map codes 200 to 207, 210 to 213, 215 to 218, 255 (Raider human); human holding nothing, LASER HEAD, ZEEKER, BLAST TORCH
B 60239,32,8 human holding COFFEE TOKEN, DROID KEY, LASER PACK-1, LASER PACK-2
B 60271,32,8 human holding LIGHT SABRE
B 60303,32,8 human holding LASER GUN
B 60335,32,8 human holding LASER PISTOL
B 60367,32,8 human holding DEAD BODY, DEAD BODY
B 60399,32,8 map code 147 (LASER PISTOL)
B 60431,32,8 terrain hit animation frame 1 (#R33384)
B 60463,32,8 terrain hit animation frame 2 (#R33384)
B 60495,32,8 terrain hit animation frame 3 (#R33384)
B 60527,32,8 terrain hit animation frame 4 (#R33384)
B 60559,32,8 human holding PISTOL
B 60591,32,8 human holding AUTO- RIFLE
B 60623,32,8 human holding PHOTON
B 60655,32,8 human holding DROID PROBE, MEDI- PROBE
B 60687,32,8 human holding LAWN MOWER
B 60719,32,8 human holding COFFEE
B 60751,32,8 map code 149 (PISTOL)
B 60783,32,8 map code 150 (AUTO- RIFLE)
B 60815,32,8 map codes 240 to 249 (Operative patrol droid)
B 60847,32,8 map codes 200 to 207, 210 to 213, 215 to 218, 230 to 239, 255 (Raider human, Operative android)
B 60879,32,8 map codes 220 to 229 (Operative sentry droid)
B 60911,32,8 map code 154 (PHOTON)
B 60943,32,8 map code 156 (SENTRY DROID)
B 60975,32,8 map code 157 (ANDROID)
B 61007,32,8 map code 158 (MASTER DROID)
B 61039,32,8 map code 159 (PATROL DROID)
B 61071,32,8 map code 160 (COMBAT DROID)
B 61103,32,8 map code 161 (COFFEE TOKEN)
B 61135,32,8 map codes 162, 175 (CRATES)
B 61167,32,8 map codes 163, 176 (DROID PROBE)
B 61199,32,8 map codes 164, 177 (MEDI- PROBE)
B 61231,32,8 map codes 165, 178 (DROID KEY)
B 61263,32,8 map codes 179, 208 to 209, 214, 219 (Raider combat droid)
B 61295,32,8 map codes 167, 180 (LASER PACK-1)
B 61327,32,8 map codes 168, 181 (LASER PACK-2)
B 61359,32,8 map codes 172, 182 (LASER PACK-3)
B 61391,32,8 map codes 169, 183 (PISTOL CLIP)
B 61423,32,8 map codes 170, 184 (RIFLE CLIP)
B 61455,32,8 map codes 173, 185 (COFFEE)
B 61487,32,8 map codes 166, 186 (LAWN MOWER)
B 61519,32,8 map codes 187, 220 to 229 (Operative sentry droid)
B 61551,32,8 map codes 188, 230 to 239 (Operative android)
B 61583,32,8 map code 189
B 61615,32,8 map codes 190, 240 to 249 (Operative patrol droid)
B 61647,32,8 map codes 191, 208 to 209, 214, 219 (Raider combat droid)
B 61679,32,8 map code 192
B 61711,32,8 map codes 193, 250 to 254 (Operative master droid)
B 61743,32,8 map codes 194, 250 to 254 (Operative master droid)
B 61775,32,8 map codes 118, 195 (TREE)
B 61807,32,8 map codes 119, 196 (TREE)
B 61839,32,8 map codes 117, 197 (TREE)
B 61871,32,8 map codes 116, 198 (TREE)
B 61903,32,8 map codes 115, 199 (BUSH)
B 61935,15,8,7 Unused
b 61950 Object type records
D 61950 Used by many routines (#R34811 finds a record). 16 bytes for each object code from 146: use flags, damage drop-off (or, for a clip, its size), range, base accuracy, accuracy per skill point, ammunition type, aimed and snap shot rates, weight, bulk, obstruction, melee damage row, fire damage row, melee rate, and two unused bytes. See #LINK(Objects)(the objects page) for what each byte does and a table of them all.
D 61950 Julian Gollop's own label for this table was OBJECT (see #LINK(Labels)(his names)).
B 61950,16,8 Object 146 (LASER GUN): flags 3, drop-off/size 255, range 255, accuracy 24+4/skill, ammo LASER PACK-1 (167), rates 8/16, weight 5, bulk 2, obstruction 1, melee row 0, fire row 2, melee rate 48
B 61966,16,8 Object 147 (LASER PISTOL): flags 3, drop-off/size 255, range 255, accuracy 16+2/skill, ammo LASER PACK-2 (168), rates 16/32, weight 2, bulk 1, obstruction 1, melee row 0, fire row 3, melee rate 40
B 61982,16,8 Object 148 (LASER HEAD): flags 3, drop-off/size 255, range 255, accuracy 35+0/skill, ammo LASER PACK-1 (167), rates 8/16, weight 24, bulk 5, obstruction 3, melee row 0, fire row 4, melee rate 16
B 61998,16,8 Object 149 (PISTOL): flags 3, drop-off/size 255, range 255, accuracy 55+0/skill, ammo PISTOL CLIP (169), rates 20/40, weight 30, bulk 2, obstruction 1, melee row 0, fire row 3, melee rate 40
B 62014,16,8 Object 150 (AUTO- RIFLE): flags 3, drop-off/size 6, range 255, accuracy 27+3/skill, ammo RIFLE CLIP (170), rates 10/16, weight 4, bulk 2, obstruction 1, melee row 0, fire row 6, melee rate 40
B 62030,16,8 Object 151 (ZEEKER): flags 3, drop-off/size 255, range 255, accuracy 40+0/skill, ammo LASER PACK-2 (168), rates 16/32, weight 6, bulk 1, obstruction 0, melee row 0, fire row 7, melee rate 20
B 62046,16,8 Object 152 (BLAST TORCH): flags 3, drop-off/size 255, range 5, accuracy 85+0/skill, ammo nothing, rates 11/16, weight 52, bulk 6, obstruction 2, melee row 0, fire row 8, melee rate 24
B 62062,16,8 Object 153 (LIGHT SABRE): flags 1, drop-off/size 0, range 0, accuracy 20+7/skill, ammo nothing, rates 0/0, weight 3, bulk 1, obstruction 0, melee row 1, fire row 9, melee rate 40
B 62078,16,8 Object 154 (PHOTON): flags 3, drop-off/size 255, range 255, accuracy 4+2/skill, ammo LASER PACK-3 (172), rates 32/64, weight 10, bulk 8, obstruction 2, melee row 0, fire row 10, melee rate 40
B 62094,16,8 Object 155 (DEAD BODY): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 35, bulk 10, obstruction 4, melee row 0, fire row 0, melee rate 0
B 62110,16,8 Object 156 (SENTRY DROID): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 80, bulk 10, obstruction 5, melee row 0, fire row 0, melee rate 0
B 62126,16,8 Object 157 (ANDROID): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 71, bulk 15, obstruction 4, melee row 0, fire row 0, melee rate 0
B 62142,16,8 Object 158 (MASTER DROID): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 210, bulk 18, obstruction 7, melee row 0, fire row 0, melee rate 0
B 62158,16,8 Object 159 (PATROL DROID): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 10, bulk 4, obstruction 2, melee row 0, fire row 0, melee rate 0
B 62174,16,8 Object 160 (COMBAT DROID): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 110, bulk 14, obstruction 6, melee row 0, fire row 0, melee rate 0
B 62190,16,8 Object 161 (COFFEE TOKEN): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 0, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62206,16,8 Object 162 (CRATES): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 50, bulk 20, obstruction 6, melee row 0, fire row 0, melee rate 0
B 62222,16,8 Object 163 (DROID PROBE): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 1, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62238,16,8 Object 164 (MEDI- PROBE): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 1, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62254,16,8 Object 165 (DROID KEY): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 1, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62270,16,8 Object 166 (LAWN MOWER): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 2, bulk 2, obstruction 1, melee row 0, fire row 0, melee rate 0
B 62286,16,8 Object 167 (LASER PACK-1): flags 0, drop-off/size 6, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 1, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62302,16,8 Object 168 (LASER PACK-2): flags 0, drop-off/size 10, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 1, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62318,16,8 Object 169 (PISTOL CLIP): flags 0, drop-off/size 8, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 0, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62334,16,8 Object 170 (RIFLE CLIP): flags 0, drop-off/size 14, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 0, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62350,16,8 Object 171 (KEY): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 0, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62366,16,8 Object 172 (LASER PACK-3): flags 0, drop-off/size 18, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 2, bulk 1, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62382,16,8 Object 173 (COFFEE): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 0, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62398,16,8 Object 174 (DEAD BODY): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 35, bulk 10, obstruction 4, melee row 0, fire row 0, melee rate 0
B 62414,16,8 Object 175 (?): flags 0, drop-off/size 0, range 0, accuracy 0+0/skill, ammo nothing, rates 0/0, weight 0, bulk 0, obstruction 0, melee row 0, fire row 0, melee rate 0
B 62430,10,8,2 Object 176 (no name): use flags 0, all zero
b 62440 Terrain records
D 62440 Used by many routines (#R34828 finds a record). Ten bytes for each map code from 0 to 145: the movement costs for movement classes 0, 1 and 2 (255 means impassable), damage class, toughness (255 means indestructible), value, line-of-sight flag (0 blocks the view), protection, the object that opens it, and the map code it becomes when opened. The record for map code 0 (floor) starts six bytes into the record of object 176. See #LINK(Terrain)(the terrain page).
D 62440 Julian Gollop's own label for this table was TERAIN (see #LINK(Labels)(his names)).
B 62440,6,6 Map code 0 (floor): costs 2/2/2, class 2, toughness 0, value 0 (these six bytes are also the end of the record for object 176)
B 62446,4,4 Floor continued: sight 1, protection 0, opened by 0, becomes 189
B 62450,10,8,2 Map code 1 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62460,10,8,2 Map code 2 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62470,10,8,2 Map code 3 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62480,10,8,2 Map code 4 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62490,10,8,2 Map code 5 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62500,10,8,2 Map code 6 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62510,10,8,2 Map code 7 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62520,10,8,2 Map code 8 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62530,10,8,2 Map code 9 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62540,10,8,2 Map code 10 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62550,10,8,2 Map code 11 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62560,10,8,2 Map code 12 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62570,10,8,2 Map code 13 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62580,10,8,2 Map code 14 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62590,10,8,2 Map code 15 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62600,10,8,2 Map code 16 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62610,10,8,2 Map code 17 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62620,10,8,2 Map code 18 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62630,10,8,2 Map code 19 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62640,10,8,2 Map code 20 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62650,10,8,2 Map code 21 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62660,10,8,2 Map code 22 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62670,10,8,2 Map code 23 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62680,10,8,2 Map code 24 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62690,10,8,2 Map code 25 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62700,10,8,2 Map code 26 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62710,10,8,2 Map code 27 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62720,10,8,2 Map code 28 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62730,10,8,2 Map code 29 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62740,10,8,2 Map code 30 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62750,10,8,2 Map code 31 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62760,10,8,2 Map code 32 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62770,10,8,2 Map code 33 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62780,10,8,2 Map code 34 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62790,10,8,2 Map code 35 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62800,10,8,2 Map code 36 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62810,10,8,2 Map code 37 (WALL): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62820,10,8,2 Map code 38 (DROID BAY): costs X/2/2, class 2, toughness 255, value 0, sight 1, protection 200
B 62830,10,8,2 Map code 39 (DROID BAY): costs X/2/2, class 2, toughness 255, value 0, sight 1, protection 200
B 62840,10,8,2 Map code 40 (DROID MEND): costs X/2/2, class 2, toughness 255, value 0, sight 1, protection 50
B 62850,10,8,2 Map code 41 (PILLAR): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62860,10,8,2 Map code 42 (DEFENCE LASER): costs X/X/X, class 2, toughness 7, value 8, sight 0, protection 0
B 62870,10,8,2 Map code 43 (SUIT RACK): costs X/X/X, class 2, toughness 18, value 0, sight 0, protection 0
B 62880,10,8,2 Map code 44 (GAS CANNIS- TERS): costs X/X/X, class 2, toughness 10, value 0, sight 0, protection 0
B 62890,10,8,2 Map code 45 (FUEL DRUMS): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 62900,10,8,2 Map code 46 (MOON ROVER): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 62910,10,8,2 Map code 47 (MOON ROVER): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 62920,10,8,2 Map code 48 (MOON ROVER): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 62930,10,8,2 Map code 49 (MOON ROVER): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 62940,10,8,2 Map code 50 (LOO): costs 2/X/2, class 2, toughness 20, value 0, sight 1, protection 0
B 62950,10,8,2 Map code 51 (SPARE ENGINE): costs X/X/X, class 2, toughness 28, value 0, sight 0, protection 0
B 62960,10,8,2 Map code 52 (WALL CONTROLS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62970,10,8,2 Map code 53 (WALL CONTROLS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62980,10,8,2 Map code 54 (WALL CONTROLS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 62990,10,8,2 Map code 55 (WALL CONTROLS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63000,10,8,2 Map code 56 (SMALL CRATER): costs 4/X/2, class 2, toughness 255, value 0, sight 1, protection 2
B 63010,10,8,2 Map code 57 (LARGE CRATER): costs 4/X/2, class 2, toughness 255, value 0, sight 1, protection 2
B 63020,10,8,2 Map code 58 (LARGE CRATER): costs 4/X/2, class 2, toughness 255, value 0, sight 1, protection 2
B 63030,10,8,2 Map code 59 (LARGE CRATER): costs 4/X/2, class 2, toughness 255, value 0, sight 1, protection 2
B 63040,10,8,2 Map code 60 (LARGE CRATER): costs 4/X/2, class 2, toughness 255, value 0, sight 1, protection 2
B 63050,10,8,2 Map code 61 (AIRLOCK DOOR): costs X/X/X, class 2, toughness 30, value 0, sight 0, protection 0
B 63060,10,8,2 Map code 62 (AIRLOCK DOOR): costs X/X/X, class 2, toughness 40, value 0, sight 0, protection 0
B 63070,10,8,2 Map code 63 (SPARE TYRES): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 63080,10,8,2 Map code 64 (SLIDING DOOR): costs 4/4/4, class 2, toughness 20, value 0, sight 0, protection 0
B 63090,10,8,2 Map code 65 (SLIDING DOOR): costs 4/4/4, class 2, toughness 20, value 0, sight 0, protection 0
B 63100,10,8,2 Map code 66 (SECURITY DOOR): costs X/X/X, class 2, toughness 40, value 0, sight 0, protection 0, opened by KEY (171) into 141
B 63110,10,8,2 Map code 67 (SECURITY DOOR): costs X/X/X, class 2, toughness 40, value 0, sight 0, protection 0, opened by KEY (171) into 140
B 63120,10,8,2 Map code 68 (DESK): costs 4/X/2, class 2, toughness 10, value 0, sight 1, protection 4
B 63130,10,8,2 Map code 69 (DESK): costs 4/X/2, class 2, toughness 8, value 0, sight 1, protection 4
B 63140,10,8,2 Map code 70 (CHAIR): costs 3/X/2, class 2, toughness 10, value 0, sight 1, protection 0
B 63150,10,8,2 Map code 71 (CHAIR): costs 3/X/2, class 2, toughness 10, value 0, sight 1, protection 0
B 63160,10,8,2 Map code 72 (CHAIR): costs 3/X/2, class 2, toughness 10, value 0, sight 1, protection 0
B 63170,10,8,2 Map code 73 (CHAIR): costs 3/X/2, class 2, toughness 10, value 0, sight 1, protection 0
B 63180,10,8,2 Map code 74 (WORK BENCH): costs 4/X/2, class 2, toughness 15, value 0, sight 1, protection 2
B 63190,10,8,2 Map code 75 (ANALYSER): costs X/X/X, class 2, toughness 6, value 0, sight 0, protection 0
B 63200,10,8,2 Map code 76 (CHAIRS): costs 4/X/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63210,10,8,2 Map code 77 (COFFEE MACHINE): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 63220,10,8,2 Map code 78 (WINDOW): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63230,10,8,2 Map code 79 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63240,10,8,2 Map code 80 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63250,10,8,2 Map code 81 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63260,10,8,2 Map code 82 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63270,10,8,2 Map code 83 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63280,10,8,2 Map code 84 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63290,10,8,2 Map code 85 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63300,10,8,2 Map code 86 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63310,10,8,2 Map code 87 (WATER TANK): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63320,10,8,2 Map code 88 (WATER PUMP): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63330,10,8,2 Map code 89 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63340,10,8,2 Map code 90 (CONVEYOR BELT): costs 3/X/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63350,10,8,2 Map code 91 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63360,10,8,2 Map code 92 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63370,10,8,2 Map code 93 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63380,10,8,2 Map code 94 (CONVEYOR BELT): costs 3/X/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63390,10,8,2 Map code 95 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63400,10,8,2 Map code 96 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63410,10,8,2 Map code 97 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63420,10,8,2 Map code 98 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63430,10,8,2 Map code 99 (EXTRACT MACHINE): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 63440,10,8,2 Map code 100 (PROCESS REDUCER): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63450,10,8,2 Map code 101 (PILE OF RUBBLE): costs 4/X/2, class 2, toughness 0, value 0, sight 1, protection 4
B 63460,10,8,2 Map code 102 (ALGAE TANK): costs X/X/X, class 2, toughness 10, value 0, sight 0, protection 0
B 63470,10,8,2 Map code 103 (ALGAE TANK): costs X/X/X, class 2, toughness 10, value 0, sight 0, protection 0
B 63480,10,8,2 Map code 104 (ALGAE TANK): costs X/X/X, class 2, toughness 10, value 0, sight 0, protection 0
B 63490,10,8,2 Map code 105 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 12, value 0, sight 0, protection 0
B 63500,10,8,2 Map code 106 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 12, value 0, sight 0, protection 0
B 63510,10,8,2 Map code 107 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 12, value 0, sight 0, protection 0
B 63520,10,8,2 Map code 108 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 12, value 0, sight 0, protection 0
B 63530,10,8,2 Map code 109 (VID- SCREEN): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 63540,10,8,2 Map code 110 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 63550,10,8,2 Map code 111 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 63560,10,8,2 Map code 112 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 63570,10,8,2 Map code 113 (CONTROL SYSTEM): costs X/X/X, class 2, toughness 8, value 0, sight 0, protection 0
B 63580,10,8,2 Map code 114 (ISAAC COMP): costs X/X/X, class 2, toughness 12, value 50, sight 0, protection 0
B 63590,10,8,2 Map code 115 (BUSH): costs 5/X/2, class 2, toughness 8, value 0, sight 0, protection 2
B 63600,10,8,2 Map code 116 (TREE): costs 2/2/2, class 2, toughness 20, value 0, sight 0, protection 0
B 63610,10,8,2 Map code 117 (TREE): costs 2/2/2, class 2, toughness 20, value 0, sight 0, protection 0
B 63620,10,8,2 Map code 118 (TREE): costs 2/2/2, class 2, toughness 20, value 0, sight 0, protection 0
B 63630,10,8,2 Map code 119 (TREE): costs 2/2/2, class 2, toughness 20, value 0, sight 0, protection 0
B 63640,10,8,2 Map code 120 (FOUNTAIN): costs X/X/X, class 2, toughness 24, value 0, sight 1, protection 0
B 63650,10,8,2 Map code 121 (FLOWER): costs 2/2/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63660,10,8,2 Map code 122 (FLOWER): costs 2/2/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63670,10,8,2 Map code 123 (FLOWER): costs 2/2/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63680,10,8,2 Map code 124 (GRASS): costs 2/3/2, class 2, toughness 0, value 0, sight 1, protection 0
B 63690,10,8,2 Map code 125 (REACTOR): costs X/X/X, class 2, toughness 10, value 50, sight 0, protection 0
B 63700,10,8,2 Map code 126 (ACCESS WAY): costs X/X/X, class 2, toughness 20, value 0, sight 0, protection 0
B 63710,10,8,2 Map code 127 (GENERA- TOR): costs X/X/X, class 2, toughness 17, value 0, sight 0, protection 0
B 63720,10,8,2 Map code 128 (GENERA- TOR): costs X/X/X, class 2, toughness 17, value 0, sight 0, protection 0
B 63730,10,8,2 Map code 129 (BED): costs 4/X/2, class 2, toughness 10, value 0, sight 1, protection 0
B 63740,10,8,2 Map code 130 (BED): costs 4/X/2, class 2, toughness 10, value 0, sight 1, protection 0
B 63750,10,8,2 Map code 131 (SHOWER): costs 2/X/2, class 2, toughness 10, value 0, sight 0, protection 2
B 63760,10,8,2 Map code 132 (BATH): costs 3/X/2, class 2, toughness 19, value 0, sight 1, protection 0
B 63770,10,8,2 Map code 133 (TABLE): costs 6/X/2, class 2, toughness 14, value 0, sight 1, protection 1
B 63780,10,8,2 Map code 134 (LOCKERS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63790,10,8,2 Map code 135 (LOCKERS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63800,10,8,2 Map code 136 (FOOD MACHINE): costs X/X/X, class 2, toughness 23, value 0, sight 0, protection 0
B 63810,10,8,2 Map code 137 (MEDI- BE): costs 4/X/2, class 2, toughness 15, value 0, sight 1, protection 0
B 63820,10,8,2 Map code 138 (LIFE MONITORS): costs X/X/X, class 2, toughness 255, value 0, sight 0, protection 0
B 63830,10,8,2 Map code 139 (CUPBOARD): costs 5/X/2, class 2, toughness 10, value 0, sight 0, protection 0
B 63840,10,8,2 Map code 140 (OPEN DOOR): costs 2/2/2, class 2, toughness 40, value 0, sight 0, protection 0, opened by KEY (171) into 67
B 63850,10,8,2 Map code 141 (OPEN DOOR): costs 2/2/2, class 2, toughness 40, value 0, sight 0, protection 0, opened by KEY (171) into 66
B 63860,10,8,2 Map code 142 (?): costs 0/0/0, class 0, toughness 0, value 0, sight 0, protection 0
B 63870,10,8,2 Map code 143 (?): costs 0/0/0, class 0, toughness 0, value 0, sight 0, protection 0
B 63880,10,8,2 Map code 144 (?): costs 0/0/0, class 0, toughness 0, value 0, sight 0, protection 0
B 63890,10,8,2 Map code 145 (?): costs X/0/0, class 0, toughness 0, value 0, sight 0, protection 0
b 63900 Object table
D 63900 Used by the routines at #R35811, #R37118 and #R37678. The objects lying on the map: 200 entries of five bytes (object code, row, column, terrain under it, ammunition); an entry whose first byte is 0 is free. At load time seven are in use.
D 63900 Julian Gollop's own label for this table was LOCOBJ (see #LINK(Labels)(his names)).
B 63900,5,5 COFFEE TOKEN at row 16, column 18, on floor, ammunition 0
B 63905,5,5 COFFEE TOKEN at row 35, column 10, on floor, ammunition 0
B 63910,5,5 COFFEE TOKEN at row 37, column 40, on floor, ammunition 0
B 63915,5,5 COFFEE TOKEN at row 34, column 55, on floor, ammunition 0
B 63920,5,5 LAWN MOWER at row 24, column 73, on floor, ammunition 0
B 63925,5,5 MEDI- PROBE at row 6, column 73, on floor, ammunition 0
B 63930,5,5 COFFEE TOKEN at row 17, column 52, on floor, ammunition 0
B 63935,965,5 Free entries
b 64900 Unused
D 64900 Zeros up to the end of the code block (65534).
S 64900,635,635
i 65535
