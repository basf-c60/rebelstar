# Controlling a unit: moving, melee, doors and fire mode (38483-40546)
c 38483 Carry out one key press for the selected unit
D 38483 Used by the routine at #R30694 while a unit is selected. The keys are:
D 38483 #TABLE(default) { =h Key | =h Action } { O | Change the object in use (#R36635) } { M | Drop the object in use (#R37174) } { P | Pick up an object (#R37965) } { F | Fire mode (#R39196) } { L | Load the weapon (#R40370) } { I | Show the unit's details (#R42076) } { K | End the unit's control } { Q W E A D Z X C | Move, open a door, attack or use a special object (#R41744) } TABLE#
D 38483 None of the first six works while the unit is passing through (standing on) another unit. If K is pressed then, the unit is first put back where it started its move (#R36194).
R 38483 O:F Zero flag reset if the unit's control should end
  38483 Scan the keyboard (ROM KEY-SCAN)
  38486 A=key number
  38487 Store it
  38490 IX=address of the unit's record
  38494 A=map code under the unit
  38497 Is the unit standing on another unit?
  38499 A=key number
  38502 Jump if so (only K and the direction keys work)
  38504 Is it O (key 26)?
  38506 Change the object in use if so
  38509 Is it M (key 16)?
  38511 Drop the object in use if so
  38514 Is it P (key 34)?
  38516 Pick up an object if so
  38519 Is it F (key 14)?
  38521 Enter fire mode if so
  38524 Is it L (key 25)?
  38526 Load the weapon if so
  38529 Is it I (key 18)?
  38531 Show the unit's details if so
  38534 Is it K (key 17)?
  38536 Jump if not
  38538 IX=address of the unit's record
  38542 A=map code under the unit
  38545 Is the unit standing on another unit?
  38547 Put it back where it started its move if so
  38550 A=1
  38552 Reset the zero flag (end the unit's control)
  38553 Return
  38554 A=key number
  38557 Move the cursor if it is a direction key
  38560 A='cursor moved' flag
  38563 Was it a direction key?
  38564 Jump if not
  38567 Set the target cell (the cell the cursor has moved to)
  38570 DE=target cell
  38574 HL=its map address
  38577 Store it
  38580 Check for a special object in use, then try to move
c 38583 Open a door or try to move into the target cell
D 38583 Used by the routines at #R38483, #R38962 and #R41744 (the first two jump to the shared endings at #R38663, #R38709 and #R38730). Some terrain can be opened with an object: if the target cell's terrain record names an object (byte 8) and the unit's object in use is that object, the terrain is replaced by the map code in byte 9 (an open door) for a quarter of the unit's maximum action points. See #LINK(Objects#keys)(the objects page) for the doors and keys.
D 38583 Otherwise the move is checked (#R30876): an enemy in the cell is attacked (#R38807), impassable terrain is attacked (#R38962), a possible move is made (#R31053), and anything else shows a message for a moment.
  38583 HL=map address of the target cell
  38586 A=map code there
  38587 Is it a unit or an object?
  38589 Jump if so
  38591 Point IY at its terrain record
  38594 A=object that opens the terrain
  38597 Can it be opened?
  38598 Jump if not
  38600 IX=address of the unit's record
  38604 Is the unit holding the right object?
  38607 Jump if not
  38609 A=unit's maximum action points
  38612 B=4
  38614 C=a quarter of them
  38617 B=cost
  38618 Can the unit afford it?
  38621 Jump if not
  38623 A=map code of the opened terrain
  38626 HL=map address of the cell
  38629 Open it
  38630 A=action points left
  38633 Set the unit's action points
  38636 Draw the map window
  38639 Wait until no key is pressed
  38642 Jump forward
  38644 Check whether the unit can move there
  38647 A=movement status
  38650 Is there an enemy in the cell?
  38651 Attack it if so
  38654 Is the move possible?
  38656 Jump if so
  38658 Is the terrain impassable?
  38660 Attack the terrain if so
  38663 A=message number (status-1)
  38664 Store it
  38667 Clear the side panel
  38670 Draw the map window
  38673 Print position: row 0, column 24
  38676 Set the message print position
  38679 Attribute: bright white ink on black
  38681 Set the print attribute
  38684 A=message number: 0 ("YOU CANT MOVE THERE!"), 1 ("NOT ENOUGH ACTION POINTS"), 2 ("NO COMBAT, YOU ARE MOVING PAST A FRIENDLY UNIT") or 3 ("YOU ARE TOO LARGE TO SQUEEZE PAST")
  38687 Print it
  38690 B=255
  38692,12 Pause
  38704 Loop back
  38706 Wait until no key is pressed
  38709 Show the unit's panel
  38712 Put the cursor back on the unit
  38715 Set the zero flag (carry on controlling the unit)
  38716 Jump forward
  38718 Move the unit
  38721 Save the result
  38722 Show the unit's action points and protection
  38725 Wait until no key is pressed
  38728 Restore the result
  38729 Return
  38730 IX=address of the unit's record
  38734 A=map code under the unit
  38737 Is the unit standing on another unit?
  38739 If not, note the unit's position and action points
  38742 A=0
  38744 Set the zero flag (carry on controlling the unit)
  38745 Return
c 38746 Get the current unit's melee figures
D 38746 Used by the routines at #R38807 and #R38962. A unit fights with its object in use if it has one that can be used in melee (bit 0 of the object's use flags), and otherwise with its bare hands.
D 38746 #TABLE(default) { =h | =h With an object | =h Unarmed } { Damage row | object's melee damage (byte 11) | unit's unarmed damage (byte 15) } { Rate (attacks per 8 turns' action points) | object's melee rate (byte 13) | 40 } { Chance to hit (per cent) | object's base accuracy (byte 3) + unit's weapon skill | 20 + 2 x unit's weapon skill } TABLE#
R 38746 O:A Damage row
R 38746 O:B Melee rate
R 38746 O:38961 Chance to hit
  38746 IX=address of the unit's record
  38750 A=unit's object in use
  38753 Is there one?
  38754 Jump if not
  38756 Point IX at the object's record
  38759 Can it be used in melee?
  38763 Jump if not
  38765 E=object's melee damage
  38768 B=object's melee rate
  38771 A=object's base accuracy
  38774 IX=address of the unit's record
  38778 Add the unit's weapon skill
  38781 That is the chance to hit
  38784 A=damage row
  38785 Return
  38786 IX=address of the unit's record
  38790 A=20
  38792 Add the unit's weapon skill
  38795 Add it again
  38798 That is the chance to hit
  38801 A=unit's unarmed damage
  38804 B=40 (melee rate)
  38806 Return
c 38807 Attack an enemy unit in melee
D 38807 Used by the routine at #R38583 when the unit moves into an enemy. The attack costs 8 x maximum action points / melee rate. A random number from 0 to 99 below the chance to hit (#R38746) means a hit, which deals the damage from the damage table for the melee damage row and the target's damage class (#R31394).
R 38807 O:F Zero flag reset if the unit has no action points left (its control ends)
  38807 Draw the map window
  38810 Get the melee figures
  38813 Save the damage row
  38814 IX=address of the unit's record
  38818 A=unit's maximum action points
  38821 C=attack cost
  38824 A=unit's action points
  38827 Has it enough?
  38828 Jump if so
  38830 Clear the side panel
  38833 Attribute: bright white ink on black
  38835 Set the print attribute
  38838 Print position: row 0, column 24
  38841 Set the message print position
  38844 Message 1 ("NOT ENOUGH ACTION POINTS")
  38846 Print it
  38849 B=255
  38851,12 Pause
  38863 Loop back
  38865 Put the cursor back on the unit
  38868 Show the unit's panel
  38871 Wait until no key is pressed
  38874 Discard the damage row
  38875 A=0
  38877 Set the zero flag (carry on)
  38878 Return
  38879 Pay the cost
  38880 Store the action points left
  38883 A=action points spent this turn
  38886 Add the cost
  38887 Store it
  38890 DE=target cell
  38894 HL=its map address
  38897 A=enemy's code
  38898 Store it
  38901 Point IX at the enemy's record
  38904 Store the address of its record
  38908 A=100
  38910 Set the random number range
  38913 A=random number from 0 to 99
  38916 HL=chance to hit
  38919 Is it a hit?
  38920 Jump if so
  38922 Jump back (a miss)
  38924 Restore the damage row
  38925 B=enemy's damage class
  38928 A=base damage
  38931 Deal the damage
  38934 Put the cursor back on the unit
  38937 Show the unit's panel
  38940 Wait until no key is pressed
  38943 IX=address of the unit's record
  38947 A=unit's action points
  38950 Has it any left?
  38951 Jump if not
  38953 A=0
  38955 Set the zero flag (carry on)
  38956 Return
  38957 A=255
  38959 Reset the zero flag (end the unit's control)
  38960 Return
b 38961 Melee chance to hit
D 38961 Set by the routine at #R38746.
c 38962 Attack a piece of terrain
D 38962 Used by the routine at #R38583 when the terrain in the target cell is impassable. Terrain with a toughness (byte 4 of its record) of 255 cannot be damaged, and a unit standing on another unit cannot attack; both give 'YOU CANT MOVE THERE!'.
D 38962 The attack costs the same as a melee attack (#R38746). The terrain is destroyed (replaced by floor, map code 0) if the sum of two random numbers from 0 to the base damage (the damage table entry for the melee damage row and the terrain's damage class) is at least its toughness. The attacker then gains the terrain's value (byte 5) in morale, and the side is meant to score it too; see #LINK(Bugs#score)(the bugs page).
  38962 A=map code under the unit
  38965 Is the unit standing on another unit?
  38967 Jump if so
  38969 DE=target cell
  38973 HL=its map address
  38976 A=map code there
  38977 Is it terrain?
  38979 Jump if so
  38981 A=1 (message 0: "YOU CANT MOVE THERE!")
  38983 Show it
  38986 Store the map address
  38989 Point IY at the terrain's record
  38992 A=terrain's toughness
  38995 Can it be damaged?
  38997 Jump if not
  38999 Get the melee figures
  39002 Save the damage row
  39003 A=unit's maximum action points
  39006 C=attack cost
  39009 A=unit's action points
  39012 Has it enough?
  39013 Jump if so
  39015 Discard the damage row
  39016 A=2 (message 1: "NOT ENOUGH ACTION POINTS")
  39018 Show it
  39021 Pay the cost
  39022 Store the action points left
  39025 A=action points spent this turn
  39028 Add the cost
  39029 Store it
  39032 Restore the damage row
  39033 B=terrain's damage class
  39036 A=base damage
  39039 Add 1
  39040 Set the random number range (0 to the base damage)
  39043 First random number
  39046 C=first number
  39047 Second random number
  39050 Add them
  39051 Is the total below the terrain's toughness?
  39054 Jump if so (the terrain survives)
  39057 A=terrain's value (but this is overwritten at once)
  39060 A=side whose turn it is
  39063 Score for this side
  39066 Add A (the side number, not the value) to the side's score
  39069 A=unit's morale
  39072 Add the terrain's value
  39075 Is it more than the unit's maximum morale?
  39078 Jump if not
  39080 Otherwise use the maximum
  39083 Store the morale
  39086 HL=map address of the terrain
  39089 Replace it with floor
  39091 Draw the 'hit' animation
  39094 Draw the map window
  39097 Jump back to finish
c 39100 Enter fire mode
D 39100 Used by the routines at #R25811, #R39196 and #R41493. In fire mode the cursor moves a pixel at a time within the map window, and the map is drawn with the fire-mode tile graphic table (#R54768). The fire-mode cursor starts at the middle of the firer's tile.
  39100 IX=address of the unit's record
  39104 A=1
  39106 Set the fire mode flag
  39109 HL=window origin
  39112 Save it
  39115 HL=cursor position
  39118 Save it
  39121 A=cursor column
  39124,10 A=16*column+8 (pixel column of the middle of the tile)
  39134 Store it as the firer's pixel column
  39137 Make it the cursor column
  39140 A=cursor row
  39143,10 A=16*row+8 (pixel row of the middle of the tile)
  39153 Store it as the firer's pixel row
  39156 Make it the cursor row
  39159 Work out the map pixel position
  39162 HL=map pixel column
  39165 Make it the start of the line of fire
  39168 HL=map pixel row
  39171 Make it the start of the line of fire
  39174 A=167
  39176 Highest cursor position (pixels)
  39179 A=8
  39181 Lowest cursor position (pixels)
  39184 A=0
  39186 Clear the flash phase
  39189 Use the fire-mode tile graphic table
  39195 Return
c 39196 Fire mode
D 39196 Used by the routine at #R38483 when F is pressed. The unit's object in use must be a weapon that can fire (bits 0 and 1 of its use flags). The player moves the box cursor with the direction keys and presses:
D 39196 #TABLE(default) { =h Key | =h Action } { 1 | Aimed shot (#R39330) } { 2 | Snap shot (#R39348): half the chance to hit } { U | Opportunity fire (#R39320): fire at any enemy that moves along the line to the cursor } { I | Show the details of the unit under the cursor (#R42050) } { K | Leave fire mode } TABLE#
  39196 IX=address of the unit's record
  39200 A=unit's weapon skill
  39203 Is it 255 (cannot fire)?
  39205 Return if so
  39206 A=unit's object in use
  39209 Is there one?
  39210 Return if not
  39211 Point IX at the object's record
  39214 Store the address of the weapon's record
  39218 Is it a weapon (bit 0)?
  39222 Return if not
  39223 Can it fire (bit 1)?
  39227 Return if not
  39228 Enter fire mode
  39231 Draw the map window
  39234 Show the fire panel
  39237 Read the keyboard once and handle the cursor
  39240 Scan the keyboard (ROM KEY-SCAN)
  39243 A=key number
  39244 Is it '2' (key 28)?
  39246 Jump if so
  39248 Is it '1' (key 36)?
  39250 Jump if so
  39252 Is it 'U' (key 10)?
  39254 Jump if so
  39256 Is it 'I' (key 18)?
  39258 Show the details of the unit under the cursor if so
  39261 Is it 'K' (key 17)?
  39263 Jump if so
  39265 Jump back for the next key
  39267 Fire an aimed shot
  39270 Jump back
  39272 Fire a snap shot
  39275 Jump back
  39277 A=0
  39279 Leave fire mode
  39282,8 Restore the normal cursor limits
  39292 HL=saved window origin
  39295 Restore it
  39298 HL=saved cursor position
  39301 Restore it
  39304 Use the normal tile graphic table
  39310 Draw the map window
  39313 Show the unit's panel
  39316 Wait until no key is pressed
  39319 Return
  39320 Is the cursor on the firer?
  39323 Jump back if so
  39325 Set opportunity fire along the line to the cursor
  39328 Leave fire mode
c 39330 Fire an aimed shot
D 39330 Used by the routine at #R39196.
  39330 Is the cursor on the firer?
  39333 Return if so
  39334 A=aimed shot cost
  39337 B=cost
  39338 IX=address of the unit's record
  39342 Can the unit afford it?
  39345 Return if not
  39346 Fire
c 39348 Fire a snap shot
D 39348 Used by the routines at #R25811, #R39196, #R39330 and #R41493. A snap shot has half the chance to hit of an aimed shot. The entry point at #R39372 fires a shot whose cost has already been checked.
D 39348 One round of ammunition is used. A random number from 0 to 99 below the chance to hit means the shot goes where the cursor is; otherwise the end point is moved (#R33257) by an amount that grows with the length of the shot and with how badly the roll missed. The shot then travels pixel by pixel (#R32341) and stops at the first pixel already set on the screen (the firer's own tile is blanked first), at the edge of the map, or at the end of the weapon's range (16 x byte 2 of its record, where a straight pixel counts 2 and a diagonal one 3).
D 39348 If it stops on a unit, that unit takes the damage table entry for the weapon's fire damage row and the unit's damage class, less one point for every 8 x (byte 1 of the weapon's record) of distance (#R31394). If it stops on terrain, the terrain is destroyed if two random numbers from 0 to one less than that damage add up to at least its toughness. Objects are not harmed. The action points are taken only after the shot.
  39348 Is the cursor on the firer?
  39351 Return if so
  39352 A=snap shot cost
  39355 B=cost
  39356 IX=address of the unit's record
  39360 Can the unit afford it?
  39363 Return if not
  39364 A=chance to hit
  39367 Halve it for a snap shot
  39369 Store it
  39372 IX=address of the unit's record
  39376 A=ammunition in the weapon
  39379 Is there any?
  39380 Jump if so
  39382 Clear the side panel
  39385 Attribute: bright white ink on black
  39387 Set the print attribute
  39390 Print position: row 0, column 24
  39393 Set the message print position
  39396 Message 39 ("NO AMMO IN WEAPON")
  39398 Print it
  39401 B=255
  39403 Save the counter
  39404,12 Pause
  39416 Restore the counter
  39417 Loop back
  39419 Return
  39420 HL=cursor position (the target)
  39423 Save it
  39426 HL=window origin
  39429 Save it
  39432 HL=address of the unit's record
  39435,4 Point HL at byte 19
  39439 Move to the next object byte
  39440 Move to the next object byte (slots at bytes 21, 23, 25, 27)
  39441 A=object in the slot
  39442 Is it the object in use?
  39445 Jump back if not
  39447 Move to its ammunition
  39448 A=ammunition
  39449 Does it match?
  39452 Jump back if not
  39454 Use a round from the slot
  39455 And from the object in use
  39458 IX=address of the weapon's record
  39462 A=weapon's range
  39465,7 HL=16*range
  39472 Store the range of the shot
  39475 Work out the map pixel position of the cursor
  39478 HL=map pixel column
  39481 Make it the end of the line of fire
  39484 HL=map pixel row
  39487 Make it the end of the line of fire
  39490 HL=window origin when fire mode was entered
  39493 Put the window back there (on the firer)
  39496 A=firer's pixel column
  39499 Start the shot there
  39502 A=firer's pixel row
  39505 Start the shot there
  39508 Draw the map window
  39511 Attribute: bright white ink on black
  39513 Set the print attribute
  39516 HL=firer's cursor position
  39519 Make it the tile position
  39522,6 Point CHARS at the blank floor tile
  39528 Blank out the firer (so the shot does not hit it)
  39531 A=100
  39533 Set the random number range
  39536 A=random number from 0 to 99
  39539 HL=chance to hit
  39542 Is it below the chance to hit?
  39543 Jump if so (on target)
  39546 Take away the chance
  39547 Add 1
  39548 That is how badly the shot missed
  39551 HL=start column
  39554 DE=end column
  39558 Clear the carry flag
  39559 HL=start column-end column
  39561 Jump if negative
  39563 Store the column distance
  39566 Jump forward
  39568,10 Column distance=end column-start column
  39578 Store it
  39581 HL=start row
  39584 DE=end row
  39588 Clear the carry flag
  39589 HL=start row-end row
  39591 Jump if negative
  39593 Store the row distance
  39596 Jump forward
  39598,10 Row distance=end row-start row
  39608 Store it
  39611 HL=row distance
  39614 DE=column distance
  39618 Clear the carry flag
  39619 Is the row distance the smaller?
  39621 Jump if so
  39623 HL=row distance
  39626 DE=column distance
  39630 HL=2*row distance
  39631 Add the column distance
  39632 Store the length of the shot
  39635 Jump forward
  39637 HL=column distance
  39640 DE=row distance
  39644 HL=2*column distance
  39645 Add the row distance
  39646 Store the length of the shot
  39649 A=how badly the shot missed
  39652 Halve it
  39654 Add 1
  39655 B=multiplier
  39656 DE=length of the shot
  39660 HL=0
  39663 HL=length*multiplier
  39664 Loop back
  39666 That is the maximum deviation
  39669 HL=end column
  39672 Make it the coordinate to deviate
  39675 Deviate it
  39678 Store the new end column
  39681 HL=end row
  39684 Make it the coordinate to deviate
  39687 Deviate it
  39690 Store the new end row
  39693 Attribute: flashing bright yellow ink on red
  39695 Set the print attribute
  39698 Print position: row 10, column 24
  39701 Set the message print position
  39704 Message 38 ("**OFF*** *TARGET*")
  39706 Print it
  39709 Jump forward
  39711 Attribute: flashing bright cyan ink on blue
  39713 Set the print attribute
  39716 Print position: row 10, column 24
  39719 Set the message print position
  39722 Message 37 ("***ON*** *TARGET*")
  39724 Print it
  39727 Draw the shot
  39730 A=non-zero if it hit something
  39733 Did it?
  39734 Jump if not
  39737 Use the normal tile graphic table
  39743 IX=address of the weapon's record
  39747 A=weapon's damage drop-off distance
  39750,6 HL=8*drop-off distance
  39756 DE=same
  39757 HL=distance travelled
  39760 C=0
  39762 Clear the carry flag
  39763 Take away 8*drop-off distance
  39765 Jump if the result went below 0
  39767 Count it
  39768 Jump back
  39770 A=damage lost
  39771 Store it
  39774 HL=map address of the cell where the shot stopped
  39777 Save it
  39778 Draw the 'shot hits' animation
  39781 Restore the map address
  39782 A=map code there
  39783 Is it a unit?
  39785 Jump if so
  39788 Is it an object?
  39790 Jump if so (objects are not harmed)
  39792 Point IY at the terrain's record
  39795 IX=address of the weapon's record
  39799 A=weapon's fire damage row
  39802 B=terrain's damage class
  39805 A=base damage
  39808 HL=damage lost
  39811 Take it away
  39812 Jump if nothing is left
  39814 Set the random number range (0 to damage-1)
  39817 First random number
  39820 B=first number
  39821 Second random number
  39824 Add them
  39825 Is the total below the terrain's toughness?
  39828 Jump if so (the terrain survives)
  39830 DE=target cell
  39834 HL=its map address
  39837 Replace the terrain with floor
  39839 IX=address of the firer's record
  39843 A=terrain's value
  39846 Store it as the amount to add
  39849 Offset 11: morale
  39854 Add the value to the firer's morale
  39857 A=terrain's value (but this is overwritten at once)
  39860 A=firer's side
  39863 Score for this side
  39866 Add A (the side number, not the value) to the side's score
  39869 Jump forward
  39871 Store the target unit's code
  39874 Point IX at the target's record
  39877 IY=address of the weapon's record
  39881 A=weapon's fire damage row
  39884 B=target's damage class
  39887 A=base damage
  39890 HL=damage lost
  39893 Take it away
  39894 Jump if nothing is left
  39896 Deal the damage
  39899 Draw the map window
  39902 B=255
  39904,12 Pause
  39916 Loop back
  39918 A=action points left after the shot
  39921 IX=address of the firer's record
  39925 Pay for the shot
  39928 A=0
  39930 Clear the flash phase
  39933 A='computer is firing' flag
  39936 Is the computer firing?
  39937 Jump if so
  39939 HL=saved cursor position (the target)
  39942 Restore it
  39945 HL=saved window origin
  39948 Restore it
  39951 Use the fire-mode tile graphic table
  39957 Draw the map window
  39960 Show the fire panel
  39963 Return
  39964 Use the fire-mode tile graphic table
  39970 Show the fire panel
  39973 Return
b 39974 'Computer is firing' flag
D 39974 Set by the routine at #R25811 while an Operative fires, and checked by #R39348.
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
B 40199,2 Unused
W 40201,26,2 The frames in order: 1, 2, 3, 4, 5, then 2, 3, 4, 5 twice more, then 6
W 40227,2 Frame pointer
c 40229 Draw the 'shot hits' animation
D 40229 Used by the routine at #R39348. Draws the thirteen frames at the cursor, each with a burst of the sound at #R42491, and finishes with a blank tile (the map is redrawn afterwards).
  40229 Draw the map window
  40232 HL=cursor position
  40235 Make it the tile position
  40238 Attribute: bright white ink on black
  40240 Set the print attribute
  40243 Point at the frame table
  40246 Set the frame pointer
  40249 HL=sound effect data at 42491
  40252 Copy it to the sound workspace
  40255 B=13 (frames)
  40257 Save the counter
  40258 HL=frame pointer
  40261 A=low byte of the frame's address
  40262 Put it in CHARS
  40265 Move to the high byte
  40266 A=high byte
  40267 Put it in CHARS
  40270 Move to the next frame
  40271 Store the frame pointer
  40274 Draw the frame
  40277 Play the sound
  40280 Restore the counter
  40281 Loop back for all thirteen frames
  40283,6 Point CHARS at the blank tile
  40289 Draw it
  40292 Return
b 40293 Side to score
D 40293 Used by the routine at #R40294.
c 40294 Add to a side's score
D 40294 Used by the routines at #R31394, #R38962 and #R39348. Adds A to the word at #R30606 (Raiders) or #R30608 (Operatives). Nothing reads the scores.
R 40294 A Points to add
R 40294 I:40293 Side
  40294 HL=side
  40297,3 DE=side
  40300 Point at the scores
  40303 Point at the side's score
  40304 HL=30606+2*side
  40305 Save the address
  40306 E=low byte of the score
  40307 Move to the high byte
  40308 D=high byte
  40309,3 HL=points
  40312 Add the score
  40313 DE=new score
  40314 Restore the address
  40315 Store the low byte
  40316 Move to the high byte
  40317 Store the high byte
  40318 Return
b 40319 Figure adjustment variables
D 40319 Used by the routine at #R40321.
B 40319,1 Amount to add (signed)
B 40320,1 Offset of the maximum in the unit's record (the current value is the next byte)
c 40321 Adjust one of a unit's figures
D 40321 Used by many routines. Adds a signed amount to one of a unit's figures, keeping the result between 0 and the maximum stored in the byte before it. The offset in #R40320 is 8 for constitution, 11 for morale and 32 for stamina.
R 40321 IX Address of the unit's record
R 40321 I:40319 Amount to add (-128 to 127)
R 40321 I:40320 Offset of the maximum
  40321 Store the record address
  40325 HL=same
  40328,6 DE=offset
  40334 Point at the maximum
  40335 A=amount
  40338 Is it negative?
  40339 Jump if so
  40342 Point at the current value
  40343 Add the amount
  40344 Jump unless the total went past 255
  40346 Back to the maximum
  40347 A=maximum
  40348 Jump forward
  40350 Back to the maximum
  40351 Is the total more than the maximum?
  40352 Jump if not
  40354 Otherwise use the maximum
  40355 Move to the current value
  40356 Store it
  40357 Return
  40358 A=amount to take away
  40360 Move to the current value
  40361 B=amount
  40362 A=current value
  40363 Take the amount away
  40364 Jump unless it went below 0
  40366 Otherwise use 0
  40368 Store it
  40369 Return
c 40370 Load the weapon
D 40370 Used by the routine at #R38483 when L is pressed. Loading costs half the unit's maximum action points (rounded). The unit must carry a clip of the right ammunition type (byte 5 of the weapon's record): the clip is used up and the weapon's ammunition is set to the clip's size (byte 1 of the clip's record), whatever was left in it before. See #LINK(Objects#ammo)(the objects page).
R 40370 O:A 0
  40370 IX=address of the unit's record
  40374 A=unit's object in use
  40377 Is there one?
  40378 Return if not
  40379 Point IX at the object's record
  40382 Store the address of the weapon's record
  40386 Can it fire (bit 1)?
  40390 Return if not
  40391 IX=address of the unit's record
  40395 A=unit's maximum action points
  40398 B=2
  40400 C=half of them
  40403 B=cost
  40404 Can the unit afford it?
  40407 Jump if so
  40409 Show the unit's panel
  40412 A=0
  40414 Return
  40415 IY=address of the weapon's record
  40419 HL=address of the unit's record
  40422,4 Point HL at byte 19
  40426 B=4 (slots)
  40428 Move to the next slot
  40429 Point at the next slot's object
  40430 A=object in the slot
  40431 Is the slot empty?
  40432 Jump if so
  40434 Is it the weapon's ammunition type?
  40437 Jump if so
  40439 Loop back for all four slots
  40441 Clear the side panel
  40444 Attribute: bright white ink on black
  40446 Set the print attribute
  40449 Print position: row 0, column 24
  40452 Set the message print position
  40455 Message 40 ("NO AMMO TO LOAD")
  40457 Print it
  40460 Make the 'no ammunition' sound (#R42603)
  40466 Show the unit's panel
  40469 A=0
  40471 Return
  40472 Use up the clip (empty the slot)
  40474 Point IX at the clip's record
  40477 C=clip's size
  40480 IX=address of the unit's record
  40484 HL=same
  40487,4 Point HL at byte 19
  40491 Move to the next object byte
  40492 Move to the next object byte
  40493 A=object in the slot
  40494 Is it the object in use?
  40497 Jump back if not
  40499 Move to its ammunition
  40500 A=ammunition
  40501 Does it match?
  40504 Jump back if not
  40506 Load the weapon in the slot
  40507 Load the object in use
  40510 A=action points left
  40513 Set the unit's action points
  40516 Clear the side panel
  40519 Attribute: bright white ink on black
  40521 Set the print attribute
  40524 Print position: row 0, column 24
  40527 Set the message print position
  40530 Message 41 ("WEAPON IS LOADED")
  40532 Print it
  40535 Make the 'weapon loaded' sound (#R42717)
  40541 Show the unit's panel
  40544 A=0
  40546 Return
c 40547 Put the units that arrive this turn onto the map
D 40547 Used by the routines at #R24900 and #R24956. Every unit of the current side whose arrival turn (byte 29) is the current turn is placed at a random cell in its arrival area: row = top row (byte 30) + a random number below the height (byte 37), column = left column (byte 31) + a random number below the width (byte 38).
D 40547 The cell must not hold a unit, and its terrain must be passable for the unit's movement class. A cell holding an object is tested with whatever the object table happens to hold where its terrain record would be. If all 255 tries fail, the routine returns with the unit counter still on the stack, so the RET jumps to a nonsense address; see #LINK(Bugs#arrival)(the bugs page).
  40547 A=200 (first unit)
  40549 Set the current unit
  40552 B=55 (units)
  40554 Save the counter
  40555 A=unit code
  40558 Point IX at the unit's record
  40561 A=unit's side
  40564 HL=side whose turn it is
  40567 Is the unit on the current side?
  40568 Jump if not
  40570 A=unit's arrival turn
  40573 HL=turn number
  40576 Does it arrive this turn?
  40577 Jump if not
  40579 B=255 (tries)
  40581 Save the counter
  40582 A=height of the arrival area
  40585 Set the random number range
  40588 A=random number below the height
  40591 Add the top row
  40594 Store the row
  40597 A=width of the arrival area
  40600 Set the random number range
  40603 A=random number below the width
  40606 Add the left column
  40609 Store the column
  40612 DE=chosen cell
  40616 HL=its map address
  40619 A=map code there
  40620 Store the map address
  40623 Remember the map code as the one under the unit
  40626 Is there a unit there?
  40628 Jump if so (try again)
  40630 Point IY at the terrain's record
  40633,5 DE=unit's movement class
  40638 Point IY at the movement cost
  40640 A=movement cost
  40643 Is the terrain impassable?
  40645 Jump if so (try again)
  40647 Discard the counter
  40648 HL=map address of the cell
  40651 A=unit code
  40654 Put the unit there
  40655 Move to the next unit
  40659 Restore the counter
  40660 Loop back for all 55 units
  40662 Return
  40663 Restore the try counter
  40664 Try again (up to 255 times)
  40666 Return with the unit counter still on the stack (a bug)
