# Start-up, difficulty level and the turn loop (24700-25251)
c 24700 Start the game: ask for the difficulty level
@ 24700 start
@ 24700 org
D 24700 The BASIC loader runs this with RANDOMIZE USR 24700 straight after loading. It clears the screen, asks for a difficulty level from 1 to 8, and then takes units out of the game for any level below 8.
D 24700 Each level below 8 removes one group of four units from the table at #R24785: three Operatives and one Raider. A unit is removed by setting its arrival turn (byte 29 of its record) to 255. The game ends at turn 80 (see #R30002), so that turn itself never comes, but a Raider can still turn up once the defence lasers have fallen; see #LINK(Bugs#comeback)(the bugs page). So level 8 plays with every unit, and level 1 removes 21 Operatives and 7 Raiders. See #LINK(Trivia#difficulty)(the difficulty level fact).
D 24700 When this routine returns, BASIC line 5 calls #R24900 over and over, once for each game turn.
  24700 Clear the screen
  24703 Set bit 3 of FLAGS2 (CAPS LOCK on), so the ROM returns upper case letters
  24708 Print position: row 10, column 6
  24714 Attribute: bright yellow ink on black
  24719 Print message 110 ("WHAT DIFFICULTY LEVEL DO YOU WANT?")
  24724 Attribute: bright green ink on black
  24729 Print position: row 12, column 6
  24735 Print message 111 ("(PRESS 1 TO 8)")
  24740 Read the keyboard (ROM KEYBOARD routine): A=key code
  24743,8 Wait for a key from '1' to '8'
  24751 Save the key
  24752 Make the 'key accepted' sound (#R42551)
  24758 Restore the key
  24759 B=key code
  24760 A=8-level (56 is the code for '8')
  24762 A=8-level
  24763 Return if the level is 8 (keep every unit)
  24764,4 A=number of units to remove (4 for each level below 8)
  24768 B=number of units to remove
  24769 HL=table of addresses of arrival turns at #R24785
  24772 Save the table pointer
  24773,3 DE=address of the next unit's arrival turn
  24776 HL=address of the arrival turn
  24777 Set it to 255 (the unit never arrives)
  24779 Restore the table pointer
  24780,2 Move to the next table entry
  24782 Loop back until every chosen unit has been removed
  24784 Return to BASIC
w 24785 Difficulty level table
D 24785 Used by the routine at #R24700. Addresses of the arrival turns (byte 29 of the unit records) of the units removed at lower difficulty levels, in groups of four. Level 7 removes the first group, level 6 the first two groups, and so on down to level 1, which removes all seven.
N 24785 Group 1: Master droid (250), Patrol droid (241), Sentry droid (224), Nelson Smith (213, a Raider).
N 24793 Group 2: Sentry droid (220), Android (232), Patrol droid (249), Leon Trotsky (201, a Raider).
N 24801 Group 3: Master droid (254), Android (233), Patrol droid (244), Jim Digriz (204, a Raider).
N 24809 Group 4: Patrol droid (246), Android (237), Sentry droid (227), Slarty Bartfast (216, a Raider).
N 24817 Group 5: Master droid (252), Android (230), Sentry droid (228), Billy Bragg (202, a Raider).
N 24825 Group 6: Patrol droid (240), Android (235), Sentry droid (225), Rita Rumpole (218, a Raider).
N 24833 Group 7: Master droid (253), Patrol droid (247), Android (238), Obiwan Kenobi (211, a Raider).
B 24841,59,8
N 24841 Unused (the table has room for more entries than the 28 that level 1 needs).
c 24900 Play one game turn
D 24900 BASIC line 5 (RANDOMIZE USR 24900: GO TO 5) calls this routine again and again, so each call plays one complete game turn: the Raiders' turn and then the Operatives' turn (#R24956). The game never returns to BASIC for good; it ends with a jump to the ROM reset at address 0 (see #R30002).
D 24900 On the very first call the turn number is still 0, so the routine first puts every unit whose arrival turn is 0 onto the map (#R40547), the Raiders first and then the Operatives.
  24900 Disable interrupts
  24901 Save IX and IY, which BASIC needs
  24905 A=turn number
  24908 Is this the first turn (turn number 0)?
  24909 Jump if not
  24911 Side 0 (the Raiders)
  24913 Set the current side
  24916 Put the Raiders who arrive on turn 0 onto the map
  24919 Side 1 (the Operatives)
  24921 Set the current side
  24924 Put the Operatives who arrive on turn 0 onto the map
  24927 Side 0 again
  24929 Set the current side
  24932 Draw the border around the map window
  24935 Draw the map window
  24938 Check whether the Raiders' reinforcements are due
  24941 Play the turn for both sides
  24944,6 Point CHARS back at the ROM character set (15360) for BASIC
  24950 Restore IY and IX
  24954 Enable interrupts
  24955 Return to BASIC (which calls this routine again)
c 24956 Play the turn for both sides
D 24956 Used by the routine at #R24900. This routine adds 1 to the turn number and then plays one turn for each side in turn, starting with the Raiders.
D 24956 At the start of a side's turn, every unit of that side that is on the map gets its action points back. A unit gets its maximum action points (byte 6), halved if it is wounded (#R38158) and halved again if its stamina is below 32. Its stamina then changes by the action points it saved minus the action points it spent last turn (see #LINK(Units#stamina)(the units page)), and its opportunity fire flags are cleared.
D 24956 For the Raiders, the opportunity fire buffer at #R46100 is cleared and the routine allows 166 entries in it. The human player then plays (#R30646). For the Operatives the computer plays (#R25621). After each side, #R30002 checks whether the game is over.
  24956 B=number of sides (2)
  24960 Start with side 0 (the Raiders)
  24965 Add 1 to the turn number
  24969 Save the side counter
  24970 A=current side
  24973 Is it the Raiders?
  24974 Jump if not (only the Raiders have an opportunity fire buffer)
  24976 A=1
  24977 B=1 (side 0 + 1)
  24978 HL=45600 (the buffers are at 45600+500*(side+1): the Raiders' is at #R46100)
  24984 Add 500 (once for the Raiders)
  24987 Set the buffer pointer
  24990 DE=buffer+1
  24995 Fill the 500-byte buffer with 255 (empty)
  25002 The buffer has room for 166 cells (3 bytes each)
  25004 Set the number of opportunity fire cells left
  25007 Clear the message area of the side panel
  25010 Attribute: bright white ink on black
  25015 A=29+side: message 29 ("THE RAIDERS") or 30 ("THE OPERATIVES")
  25018 A=29+side
  25020 Print position: row 0, column 24
  25026 Print the side's name
  25029 B=55 (number of units)
  25031,5 Start with unit 200
  25036 Save the unit counter
  25037,6 Point IX at the unit's record
  25043 A=unit's side
  25046,4 Compare the unit's side with the side whose turn it is
  25050 Jump if not
  25053 Clear the stamina change
  25058 A=unit's maximum action points
  25061 Is the unit dead or not in use (0 action points)?
  25062 Jump if so
  25065 Action point allowance x2
  25067 Store it
  25070 Make this the current unit
  25074 Double the action points the unit spent last turn
  25078 Is the unit wounded?
  25081 A=1 if it is
  25084 Is it wounded?
  25085 Jump if not
  25087 Halve the allowance for a wounded unit
  25092 A=action points spent (doubled)
  25095 Compare with the allowance
  25098 Has the unit spent less than the allowance?
  25099 Jump if less
  25101 Otherwise A=allowance
  25102 Limit the points spent to it
  25105 A=action points spent (doubled)
  25108 B=unit's stamina cost divisor
  25111 C=action points spent / stamina cost divisor (rounded)
  25114,3 A=-C (stamina lost)
  25117 Store the stamina change
  25120 A=allowance
  25126 A=allowance - points spent (the points saved)
  25127 B=unit's stamina recovery divisor
  25130 C=points saved / stamina recovery divisor (rounded)
  25133 A=stamina gained
  25134 HL=stamina change
  25137 Add the stamina lost
  25138 Store the stamina change
  25139 Offset 32: the unit's stamina (byte 33) and maximum stamina (byte 32)
  25144 Add the stamina change to the unit's stamina, keeping it between 0 and the maximum
  25147 A=unit's stamina
  25150 Is it 32 or more?
  25152 Jump if so
  25154 Halve the allowance for a tired unit
  25159 A=allowance (doubled)
  25162 Halve it
  25164 Set the unit's action points for this turn
  25167 Clear the action points spent this turn
  25172 Clear bit 6 of the unit's flags
  25176 Clear bit 7 of the unit's flags (opportunity fire set)
  25180 Move to the next unit
  25184 Restore the unit counter
  25185 Decrease it
  25186 Jump back until every unit has been done
  25189 B=255 (pause length)
  25191 Pause for a moment
  25205 Make the 'new turn' sound (#R42701)
  25211 Show the cursor cell information and the turn controls
  25214 Draw the map window
  25217 Put any units that arrive on this turn onto the map
  25220 Draw the map window again
  25223 A=current side
  25226 Is it the Raiders?
  25227 Jump if so
  25229 Let the computer play the Operatives' turn
  25232 Jump forward
  25234 Let the human player play the Raiders' turn
  25237 Check whether the game is over
  25240 Move to the next side
  25244 Restore the side counter
  25245 Decrease it
  25246 Jump back until both sides have played
  25249 Return
