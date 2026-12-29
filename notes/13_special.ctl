# Opportunity fire, special objects, unit details, coffee and sound (41095-42922)
c 41095 Find the cell under the fire-mode cursor
D 41095 Used by the routines at #R41132 and #R42050.
R 41095 O:41093 Row and column of the cell
  41095 A=pixel row of the cursor
  41098,8 A=row/16
  41106 HL=top row of the window
  41109 Add it
  41110 Store the row
  41113 A=pixel column of the cursor
  41116,8 A=column/16
  41124 HL=left column of the window
  41127 Add it
  41128 Store the column
  41131 Return
c 41132 Set opportunity fire
D 41132 Used by the routine at #R39196 when U is pressed. The cells along a line from the firer to the cell under the cursor (the line stops there; tested, log ai17.txt) are added to the Raiders' opportunity fire buffer at #R46100, three bytes each (row, column, firer's code), and the unit's 'opportunity fire' flag (bit 7 of its flags) is set, which ends its control for the turn. When an Operative later moves into one of those cells, the firer takes a snap shot at it (#R41374).
D 41132 The buffer has room for 166 cells a turn for the whole side. When it is full, 'NO MORE OPPORTUNITY FIRE AVAILABLE' is shown. The line also stops when it goes off the map.
R 41132 IX Address of the unit's record
  41132 A=cells left in the buffer
  41135 Is the buffer full?
  41136 Jump if so
  41139,15 Clear the line variables
  41154 Set the unit's opportunity fire flag
  41158 Find the cell under the cursor
  41161 HL=window origin when fire mode was entered
  41164 DE=firer's cursor position
  41168 HL=firer's cell
  41169 Make it the target cell
  41172 A=firer's row
  41175 Line starts at the firer's row
  41178 Also the current row
  41181 A=firer's column
  41184 Line starts at the firer's column
  41187 Also the current column
  41190 A=row of the cell under the cursor
  41193 Line ends there
  41196 A=column of the cell under the cursor
  41199 Line ends there
  41202 Set up the line
  41205 HL=length along the long axis
  41208 Double it
  41209 DE=length along the short axis
  41213 Add it
  41214 That is the length of the line: it ends at the cursor cell and does not go beyond it (tested, log ai17.txt)
  41217 Update the error term
  41220 Jump if this is a diagonal step
  41222 A=current row
  41225 Add the straight row step
  41229 Store it
  41232 A=current column
  41235 Add the straight column step
  41239 Store it
  41242,6 Add 2 to the distance
  41250 Jump forward
  41252,7 Add 3 to the distance
  41261 A=current row
  41264 Add the diagonal row step
  41268 Store it
  41271 Add the cell (with the new row and the old column) to the buffer
  41274 Jump if the buffer is now full
  41276 A=current column
  41279 Add the diagonal column step
  41283 Store it
  41286 Add the cell to the buffer
  41289 Jump if the buffer is now full
  41291 Is the line still within its length?
  41294 Jump back if so
  41296 Wait until no key is pressed
  41299 Return
  41300 Clear the side panel
  41303 Attribute: bright white ink on black
  41305 Set the print attribute
  41308 Print position: row 0, column 24
  41311 Set the message print position
  41314 Message 42 ("NO MORE OPPORTUNITY FIRE AVAILABLE")
  41316 Print it
  41319 B=255
  41321,12 Pause
  41333 Loop back
  41335 Show the fire panel
  41338 Return
c 41339 Add a cell to the opportunity fire buffer
D 41339 Used by the routine at #R41132.
R 41339 O:F Zero flag set if the buffer is now full
  41339 HL=buffer pointer
  41342 A=current row
  41345 Store it
  41346 Move to the next byte
  41347 A=current column
  41350 Store it
  41351 Move to the next byte
  41352 A=firer's code
  41355 Store it
  41356 Move to the next entry
  41357 Store the buffer pointer
  41360,4 One cell fewer left
  41364 Return
b 41365 Saved state for opportunity fire
D 41365 Used by the routines at #R41374 and #R41493.
B 41365,1 Code of the moving unit
W 41366,2 Address of the moving unit's record
W 41368,2 Moving unit's position
W 41370,2 Window origin
W 41372,2 Cursor position
c 41374 Check for opportunity fire at a moving unit
D 41374 Used by the routine at #R26258 each time an Operative moves. Every entry in the opportunity fire buffers of the other sides is compared with the unit's new cell, and each firer whose line covers the cell gets a chance to shoot (#R41493).
D 41374 In practice only the Raiders have a buffer (#R46100). The buffer for side n is at 45600+500*(n+1), so the routine would look for an Operatives' buffer at 46600, where the unit records are; it never does, because only the Operatives' moves are checked.
  41374 Set the target cell from the cursor (the unit's new cell)
  41377 A=moving unit's code
  41380 Save it
  41383 HL=address of its record
  41386 Save it
  41389 HL=its position
  41392 Save it
  41395 HL=window origin
  41398 Save it
  41401 HL=cursor position
  41404 Save it
  41407 A=number of sides
  41410 B=number of sides
  41411 A=0
  41413 Start with side 0
  41416 Save the counter
  41417 A=side to check
  41420 HL=side whose turn it is
  41423 Is it the moving unit's own side?
  41424 Jump if so
  41426 B=side
  41427 B=side+1
  41428 DE=500
  41431 HL=45600
  41434 HL=45600+500*(side+1)
  41435 Loop back
  41437 Store the buffer pointer
  41440 B=166 (entries)
  41442 Save the counter
  41443 HL=buffer pointer
  41446 A=row of the entry
  41447 Is it the end of the entries in use?
  41449 Jump if so
  41451 C=row
  41452 A=row of the moving unit
  41455 Do they match?
  41456 Jump if not
  41458 Move to the column
  41459 C=column
  41460 A=column of the moving unit
  41463 Do they match?
  41464 Jump if not
  41466 Let the firer shoot
  41469 HL=buffer pointer
  41472,3 Move to the next entry
  41475 Point at the next entry
  41476 Store the buffer pointer
  41479 Restore the counter
  41480 Loop back for all 166 entries
  41482 Move to the next side
  41486 Restore the counter
  41487 Loop back for each side
  41489 Return
  41490 Discard the counter
  41491 Jump back to the next side
c 41493 Take an opportunity shot
D 41493 Used by the routine at #R41374. The firer named in the buffer entry shoots a snap shot at the moving unit if it is alive, its weapon has ammunition, and it has enough action points for a snap shot. If it fires, it pays the snap shot cost as usual (#R39348) and keeps the rest, so it fires again each time the moving unit steps into another cell of its line while it can afford a shot. If it is dead, has no ammunition or cannot afford the shot, it loses all its remaining action points (tested, log oppfire_ap.txt: with 30 action points and a snap cost of 9 Leon Trotsky fired three times as a droid walked three cells of his line and kept 3; with 19 he fired twice and the third cell took his last action point away).
D 41493 The view moves to the firer, the shot is fired as if the player had aimed a snap shot at the moving unit (#R39348), and then everything is put back as it was for the computer's move.
  41493 HL=buffer pointer
  41496,2 Move to the firer's code
  41498 A=firer's code
  41499 Make it the current unit
  41502 Point IX at its record
  41505 Store the address of its record
  41509 A=firer's constitution
  41512 Is the firer dead?
  41513 Jump if so
  41515 A=ammunition in its weapon
  41518 Is there any?
  41519 Jump if not
  41521 A=firer's object in use
  41524 Point IX at its record
  41527 Store the address of the weapon's record
  41531 IX=address of the firer's record
  41535 IY=address of the weapon's record
  41539 A=firer's maximum action points
  41542 B=weapon's snap shot rate
  41545 C=snap shot cost
  41548 A=firer's action points
  41551 Take away the cost
  41552 Jump if the firer can afford it
  41554 A=0
  41556 Take away all the firer's action points
  41559 A=moving unit's code
  41562 Make it the current unit again
  41565 HL=address of its record
  41568 Make it current again
  41571 IX=same
  41575 Return
  41576 Point at the map
  41579 BC=4000 (cells)
  41582 D=map code
  41583 A=firer's code
  41586 Is the firer here?
  41587 Jump if so
  41589 Move to the next cell
  41590 Count down
  41591,3 Jump back until the whole map has been searched
  41595,3
  41599 DE=50000
  41602 Clear the carry flag
  41603 HL=offset into the map
  41605 DE=80
  41608 C=0 (rows)
  41610 Clear the carry flag
  41611 Take away a row
  41613 Jump if the result went below 0
  41615 Count the row
  41616 Jump back
  41618 HL=column
  41619 A=row
  41620 Put it in the window origin
  41623 A=column
  41624 Put it in the window origin
  41627,3 Cursor at the top left of the window
  41630 Set the cursor position
  41633 Centre the window on the firer
  41636 Enter fire mode
  41639 HL=saved window origin (showing the moving unit)
  41642 Restore it
  41645 A=saved cursor row
  41648,10 A=16*row+8 (the middle of the moving unit's tile)
  41658 Make it the cursor row
  41661 A=saved cursor column
  41664,10 A=16*column+8
  41674 Make it the cursor column
  41677 Show the fire panel
  41680 Fire a snap shot
  41683 A=moving unit's code
  41686 Make it the current unit again
  41689 HL=address of its record
  41692 Make it current again
  41695 HL=its position
  41698 Restore it
  41701 HL=saved window origin
  41704 Restore it
  41707 HL=saved cursor position
  41710 Restore it
  41713 A=0
  41715 Leave fire mode
  41718,8 Restore the normal cursor limits
  41728 Use the normal tile graphic table
  41734 Draw the map window
  41737 Show the moving unit's panel
  41740 Return
b 41741 Opportunity fire check variables
D 41741 Used by the routine at #R41374.
B 41741,1 Side being checked
W 41742,2 Buffer pointer
c 41744 Use a special object or move
D 41744 Used by the routines at #R38483 (when a direction key is pressed) and #R42000 (which jumps back to the ending at #R41983). Some objects do something when the unit holding them moves into a cell:
D 41744 #TABLE(default) { =h Object in use | =h Effect } { MEDI-PROBE (164) | Moving into a unit that is not a droid heals it (#R42000) } { DROID PROBE (163) | Moving into a droid repairs it (#R42000) } { DROID KEY (165) | Moving into a droid switches it off, or on again if it is off, for a fifth of the unit's maximum action points } { LAWN MOWER (166) | Mows the flower or grass the unit is standing on (map codes 121 to 124), which becomes floor, and then the move goes ahead as usual. The mowing costs nothing } { COFFEE TOKEN (161) | Moving into a coffee machine (map code 77) turns the token into a cup of COFFEE, for a third of the unit's maximum action points } TABLE#
D 41744 In every other case the move goes ahead as usual (#R38583). A droid here means a unit with bit 0 of its flags set. See #LINK(Objects#special)(the objects page).
  41744 IX=address of the unit's record
  41748 A=unit's object in use
  41751 Is it the MEDI-PROBE?
  41753 Jump if not
  41755 HL=map address of the target cell
  41758 A=map code there
  41759 Is it a unit?
  41761 Jump if not (an ordinary move)
  41764 Store the patient's code
  41767 Point IX at its record
  41770 Is it a droid?
  41774 Jump if so (an ordinary move, which means an attack if it is an enemy)
  41777 Heal it
  41780 Is it the DROID PROBE?
  41782 Jump if not
  41784 HL=map address of the target cell
  41787 A=map code there
  41788 Is it a unit?
  41790 Jump if not
  41793 Store the droid's code
  41796 Point IX at its record
  41799 Is it a droid?
  41803 Jump if not
  41806 Repair it
  41809 Is it the DROID KEY?
  41811 Jump if not
  41813 HL=map address of the target cell
  41816 A=map code there
  41817 Is it a unit?
  41819 Jump if not
  41822 Point IX at its record
  41825 Store the address of its record
  41829 Is it a droid?
  41833 Jump if not
  41836 IX=address of the unit's record
  41840 A=unit's maximum action points
  41843 B=5
  41845 C=a fifth of them
  41848 B=cost
  41849 Can the unit afford it?
  41852 Jump if not
  41855 A=action points left
  41858 Set the unit's action points
  41861 IX=address of the droid's record
  41865 Is the droid switched off (bit 4 of its flags)?
  41869 Jump if so
  41871 Switch it off
  41875 Jump forward
  41877 Switch it on again
  41881 Make the 'droid switched on' sound (#R42637)
  41887 Jump forward
  41889 Is it the LAWN MOWER?
  41891 Jump if not
  41893 A=map code under the unit
  41896 Is it below 121?
  41898 Jump if so (an ordinary move)
  41901 Is it 125 or more?
  41903 Jump if so (an ordinary move)
  41906 A=0
  41908 Mow it: the unit now stands on floor
  41911 Make the mowing sound (#R42647)
  41917 Jump forward to an ordinary move
  41919 Is it the COFFEE TOKEN?
  41921 Jump if not
  41923 HL=map address of the target cell
  41926 A=map code there
  41927 Is it a coffee machine (77)?
  41929 Jump if not
  41931 A=unit's maximum action points
  41934 B=3
  41936 C=a third of them
  41939 B=cost
  41940 Can the unit afford it?
  41943 Jump if not
  41945 A=action points left
  41948 Set the unit's action points
  41951 A=173 (COFFEE)
  41953 It becomes the object in use
  41956 HL=address of the unit's record
  41959,4 Point HL at byte 19
  41963 DE=2
  41966 Move to the next slot
  41967 A=object in the slot
  41968 Is it the COFFEE TOKEN?
  41970 Jump back if not
  41972 Turn it into COFFEE
  41974 Change the unit's tile
  41977 Make the coffee machine sound (#R42671)
  41983 Wait until no key is pressed
  41986 IX=address of the unit's record
  41990 Finish (show the panel, put the cursor back)
  41993 IX=address of the unit's record
  41997 Open a door or move as usual
c 42000 Heal or repair a unit with a probe
D 42000 Used by the routine at #R41744. Using a MEDI-PROBE or DROID PROBE takes all the unit's action points, so it can only be done when the unit has its full maximum. The patient gains a random amount of constitution from 0 to 8, up to its maximum.
  42000 IX=address of the unit's record
  42004 B=unit's maximum action points (the cost)
  42007 Can the unit afford it?
  42010 Jump if not
  42012 A=0
  42014 The unit has no action points left
  42017 A=patient's code
  42020 Point IX at its record
  42023 A=9
  42025 Set the random number range
  42028 A=random number from 0 to 8
  42031 Store it as the amount to add
  42034 Offset 8: constitution
  42039 Add it to the patient's constitution
  42042 Make the healing sound (#R42621)
  42048 Jump back to finish
c 42050 Show the details of the unit under the fire-mode cursor
D 42050 Used by the routine at #R39196 when I is pressed.
  42050 Find the cell under the fire-mode cursor
  42053 HL=that cell
  42056 Make it the target cell
  42059 Show the details of the unit there
  42062 Show the fire panel again
  42065 Return
c 42066 Show the details of the unit under the cursor
D 42066 Used by the routine at #R30646 when I is pressed.
  42066 Set the target cell from the cursor
  42069 Show the details of the unit there
  42072 Show the cursor cell information again
  42075 Return
c 42076 Show the selected unit's details
D 42076 Used by the routine at #R38483 when I is pressed.
  42076 Set the target cell from the cursor (the unit's cell)
  42079 Show the details of the unit there
  42082 Show the unit's panel again
  42085 Return
c 42086 Show the details of a unit
D 42086 Used by the routines at #R42050, #R42066 and #R42076. If the target cell holds a unit, its name and side are shown with its morale, stamina and constitution (each as current and maximum), armour, action points (current and maximum) and weapon skill. The panel stays until every key has been released and then a key is pressed and released. This works for enemy units too.
  42086 Draw the map window
  42089 DE=target cell
  42093 HL=its map address
  42096 Store it
  42099 A=map code there
  42100 Is it a unit?
  42102 Jump if so
  42104 Return
  42105 Point IX at the unit's record
  42108 Clear the side panel
  42111 Attribute: bright green ink on black
  42113 Set the print attribute
  42116 Print position: row 6, column 24
  42119 Set the message print position
  42122 Message 43 (the labels)
  42124 Print it
  42127 Attribute: bright magenta ink on black
  42129 Set the print attribute
  42132 Print position: row 22, column 24
  42135 Set the message print position
  42138 Message 44 ("Press Any Key")
  42140 Print it
  42143 Attribute: bright cyan ink on black
  42145 Set the print attribute
  42148 HL=map address of the unit
  42151 A=unit code
  42152 Print position: row 0, column 24
  42155 Print the unit's name
  42158 Attribute: yellow ink on black
  42160 Set the print attribute
  42163 Print position: row 2, column 24
  42166 Set the message print position
  42169 A=unit's side
  42172 Message 29 or 30 ("THE RAIDERS" or "THE OPERATIVES")
  42174 Print it
  42177 Attribute: bright yellow ink on black
  42179 Set the print attribute
  42182 Print position: row 7, column 24
  42185 Set the print position
  42188 A=morale
  42191 Print it
  42194 Print position: row 7, column 28
  42197 Set the print position
  42200 A=maximum morale
  42203 Print it
  42206 Print position: row 9, column 24
  42209 Set the print position
  42212 A=stamina
  42215 Print it
  42218 Print position: row 9, column 28
  42221 Set the print position
  42224 A=maximum stamina
  42227 Print it
  42230 Print position: row 12, column 24
  42233 Set the print position
  42236 A=constitution
  42239 Print it
  42242 Print position: row 12, column 28
  42245 Set the print position
  42248 A=maximum constitution
  42251 Print it
  42254 Print position: row 14, column 24
  42257 Set the print position
  42260 A=armour
  42263 Print it
  42266 Print position: row 17, column 24
  42269 Set the print position
  42272 A=action points
  42275 Print them
  42278 Print position: row 17, column 28
  42281 Set the print position
  42284 A=maximum action points
  42287 Print them
  42290 Print position: row 20, column 24
  42293 Set the print position
  42296 A=weapon skill
  42299 Print it
  42302 Wait until no key is pressed
  42305 Wait for a key press
  42308 Wait until it is released
  42311 A=0
  42313 Clear the flash phase
  42316 IX=address of the current unit's record
  42320 Return
c 42321 Offer the selected unit a drink of coffee
D 42321 Used by the routine at #R30694. A unit holding COFFEE that still has all its action points is asked 'DO YOU WANT TO DRINK THE COFFEE?'. Pressing Y drinks it: morale goes up by a random amount from 0 to 19 and stamina by a random amount from 0 to 9 (each up to its maximum), the coffee is gone, and the unit has no action points left. N leaves the coffee for later.
  42321 Draw the map window
  42324 A=unit's action points
  42327 Has it all its action points?
  42330 Return if not
  42331 A=unit's object in use
  42334 Is it COFFEE (173)?
  42336 Return if not
  42337 Clear the side panel
  42340 Attribute: bright cyan ink on black
  42342 Set the print attribute
  42345 Print position: row 0, column 24
  42348 Set the message print position
  42351 Message 46 ("DO YOU WANT TO DRINK THE COFFEE? (Press Y=Yes, N=No)")
  42353 Print it
  42356 Scan the keyboard (ROM KEY-SCAN)
  42359 A=key number
  42360 Is it N (key 8)?
  42362 Jump if so
  42364 Is it Y (key 2)?
  42366 Jump back if not
  42368 Clear the side panel
  42371 Attribute: bright white ink on black
  42373 Set the print attribute
  42376 Print position: row 0, column 24
  42379 Set the message print position
  42382 Message 45 ("YOU DRINK THE COFFEE")
  42384 Print it
  42387 A=20
  42389 Set the random number range
  42392 A=random number from 0 to 19
  42395 Store it as the amount to add
  42398 Offset 11: morale
  42403 Add it to the unit's morale
  42406 A=10
  42408 Set the random number range
  42411 A=random number from 0 to 9
  42414 Store it as the amount to add
  42417 Offset 32: stamina
  42422 Add it to the unit's stamina
  42425 A=0
  42427 No object in use
  42431 HL=address of the unit's record
  42434,4 Point HL at byte 19
  42438 DE=2
  42441 Move to the next slot
  42442 A=object in the slot
  42443 Is it the COFFEE?
  42445 Jump back if not
  42447 Empty the slot
  42449 A=0
  42451 The unit has no action points left
  42454 Make the drinking sound (#R42659)
  42460 Change the unit's tile
  42463 Show the unit's panel
  42466 Return
b 42467 Leftover code
D 42467 Nothing uses these 16 bytes, which are code: a CALL to #R35921 followed by a JP into the middle of the unit selection routine (#R30754), and the stump of a routine that would have followed a line across the map: it fetches the target cell, stores HL at its own address, calls the next instruction and returns. The 2 Players tape keeps a longer version of it; see #LINK(Labels#draft)(the page of Julian Gollop's own names). See #LINK(Trivia#leftovers)(the trivia page).
B 42467,16,8
b 42483 Sound effects
D 42483 Used by the routine at #R42767. Each sound effect is: the number of steps, the number of sweeps in each step, a delay scale, the number of half-cycles n, and then n pairs of (delay, change). In each sweep the speaker is toggled n times, after delay x scale loops each time; after each step every delay has its change added to it. The routine always copies 20 bytes, so a definition can run on into the next one.
B 42483,8,8 Footstep (#R31053)
B 42491,14,8 Shot hits (#R40229) and the end-of-game tune
B 42505,14,8 Explosion (#R31806)
B 42519,18,8 Unused sound effect
B 42537,14,8 Terrain hit (#R33384)
B 42551,12,8 Key accepted (#R24700, #R30646)
B 42563,10,8 Object dropped (#R37174)
B 42573,10,8 Object picked up (#R37965)
B 42583,20,8 Unit dies (#R31394)
B 42603,12,8 No ammunition to load (#R40370): its fifth pair is the first two bytes of the next sound
B 42615,6,8 Object changed (#R36635)
B 42621,16,8 Probe used (#R42000)
B 42637,10,8 Droid switched on (#R41744)
B 42647,12,8 Lawn mower (#R41744)
B 42659,12,8 Coffee drunk (#R42321)
B 42671,16,8 Coffee machine (#R41744)
B 42687,14,8 End-of-game tune only (#R30116)
B 42701,16,8 New turn (#R24956)
B 42717,12,8 Weapon loaded (#R40370)
B 42729,8,8 Unit selected (#R30694)
B 42737,20,8 Sound workspace (a copy of the effect being played)
B 42757,1 Speaker state (bit 4)
c 42758 Copy a sound effect to the workspace
D 42758 Used by the routines at #R33384, #R40229 and #R42767.
R 42758 HL Address of the sound effect
  42758 DE=sound workspace
  42761 BC=20 (bytes)
  42764 Copy the definition
  42766 Return
c 42767 Play a sound effect
D 42767 Used by many routines. The entry point at #R42770 plays the sound already in the workspace again.
R 42767 HL Address of the sound effect
  42767 Copy the sound effect to the workspace
  42770 A=number of steps
  42773 B=steps
  42774 Save the step counter
  42775 A=number of sweeps
  42778 B=sweeps
  42779 Save the sweep counter
  42780 A=number of half-cycles
  42783 B=half-cycles
  42784 Point at the first (delay, change) pair
  42787 DE=2
  42790 Save the half-cycle counter
  42791 B=delay
  42792 A=delay scale
  42795 C=scale
  42796 Count down
  42797 Loop back
  42799 Loop back delay times
  42801 A=speaker state
  42804 Toggle the speaker bit
  42806 Store it
  42809 Send it to the speaker
  42811 Restore the half-cycle counter
  42812 Move to the next pair
  42813 Loop back for all the half-cycles
  42815 Restore the sweep counter
  42816 Loop back for all the sweeps
  42818 Point at the first pair
  42821 A=number of half-cycles
  42824 B=half-cycles
  42825 DE=2
  42828 A=delay
  42829 Move to the change
  42830 Add it
  42831 Back to the delay
  42832 Store the new delay
  42833 Move to the next pair
  42834 Loop back for all the pairs
  42836 Restore the step counter
  42837 Loop back for all the steps
  42839 Return
b 42840 Shot sound variables
D 42840 Used by the routines at #R32341 and #R42843.
B 42840,1 Pitch (the delay grows by 1 each tick, from 1 to 131)
W 42841,2 Timer
c 42843 Make a tick of the shot sound
D 42843 Used by the routines at #R32341 and #R32509. Each tick plays cycles of the shot's whine, each one slightly lower than the last, until their delays add up to 130. The pitch carries on from one tick to the next, so the whine falls as the shot travels; once the delay reaches 131 it stays there, and each tick then ends with a short pause.
  42843 HL=0
  42846 Reset the timer
  42849 A=16 (speaker bit on)
  42851 Send it to the speaker
  42853 A=pitch
  42856 B=delay
  42857 Wait
  42858 Loop back
  42860 A=pitch
  42863,3 DE=pitch
  42866 HL=timer
  42869 Add the pitch
  42870 Store the timer
  42873,3 DE=130
  42876 Clear the carry flag
  42877 Has the timer reached 130?
  42879 Jump if so
  42881 A=0 (speaker bit off)
  42883 Send it to the speaker
  42885 A=pitch
  42888 B=delay
  42889 Wait
  42890 Loop back
  42892 HL=pitch
  42895 Lower the pitch
  42896 A=new pitch
  42897 Has it reached 132?
  42899 Jump back if not
  42901 A=131
  42903 Keep it at 131
  42906 Jump back
  42908 A=pitch
  42911 Is it 131?
  42913 Return if not
  42914 B=255
  42916,4 Pause
  42920 Loop back
  42922 Return
