# Fire mode: variables, the fire panel and shot deviation (33023-33463)
b 33023 Fire mode variables
D 33023 Used by the fire mode routines (#R39100, #R39196, #R39348).
B 33023,1 Fire mode flag (1 while aiming)
B 33024,2 Unused
W 33026,2 Window origin when fire mode was entered
B 33028,1 Pixel column of the firer in the map window
B 33029,1 Pixel row of the firer in the map window
W 33030,2 Cursor position (row, column) of the firer when fire mode was entered
W 33032,2 Address of the record of the object in use (the weapon)
B 33034,1 Damage lost over the distance of the shot
W 33035,2 Saved window origin
W 33037,2 Saved cursor position
c 33039 Convert the fire-mode cursor to map pixel coordinates
D 33039 Used by the routines at #R39100 and #R39348. In fire mode the cursor position (#R34014) is in pixels within the map window, so the map pixel position is 16 times the window origin plus the cursor position.
R 33039 O:33080 Map pixel column
R 33039 O:33082 Map pixel row
  33039 A=left column of the window
  33042,7 HL=16*left column
  33049 A=pixel column of the cursor
  33052,4 Add it
  33056 Store the map pixel column
  33059 A=top row of the window
  33062,7 HL=16*top row
  33069 A=pixel row of the cursor
  33072,4 Add it
  33076 Store the map pixel row
  33079 Return
b 33080 Fire panel variables
D 33080 Used by the routines at #R33039, #R33087 and #R39348.
W 33080,2 Map pixel column
W 33082,2 Map pixel row
B 33084,1 Chance to hit (per cent)
B 33085,1 Cost of an aimed shot
B 33086,1 Cost of a snap shot
c 33087 Show the fire panel
D 33087 Used by the routines at #R25811, #R39196, #R39348, #R41132, #R41493 and #R42050. Prints the fire mode panel on the right of the screen and works out the shot figures:
D 33087 #LIST { Chance to hit (per cent) = weapon's base accuracy + weapon's accuracy bonus per skill point x unit's weapon skill } { Aimed shot cost = 8 x unit's maximum action points / weapon's aimed shot rate } { Snap shot cost = 8 x unit's maximum action points / weapon's snap shot rate } LIST#
D 33087 The loop that multiplies the accuracy bonus by the weapon skill runs 256 times when the skill is 0. Because 256 times anything is 0 in eight bits, this still gives the right answer.
  33087 Attribute: bright green ink on black
  33089 Set the print attribute
  33092 Print position: row 0, column 24
  33095 Set the message print position
  33098 Message 34 (the panel labels: "% Chance On Target", "AMMO:", "ACTION POINTS:")
  33100 Print it
  33103 Attribute: cyan ink on black
  33105 Set the print attribute
  33108 Message 35 (the fire mode keys)
  33110 Print it
  33113 Attribute: white ink on black
  33115 Set the print attribute
  33118 Print position: row 15, column 24
  33121 Set the message print position
  33124 Message 36 ("Cost=" twice)
  33126 Print it
  33129 Attribute: bright yellow ink on black
  33131 Set the print attribute
  33134 IX=address of the current unit's record
  33138 A=unit's object in use
  33141 Print position: row 0, column 24
  33144 Print the weapon's name
  33147 B=unit's weapon skill
  33150 IX=address of the weapon's record
  33154 A=0
  33156 Add the weapon's accuracy bonus once for each skill point
  33159 Loop back
  33161 Add the weapon's base accuracy
  33164 Store the chance to hit
  33167 Print position: row 4, column 24
  33170 Set the print position
  33173 Print the chance to hit
  33176 B=weapon's aimed shot rate
  33179 IX=address of the unit's record
  33183 A=unit's maximum action points
  33186 C=8*maximum action points/aimed shot rate
  33189 A=aimed shot cost
  33190 Store it
  33193 Print position: row 15, column 29
  33196 Set the print position
  33199 Print the aimed shot cost
  33202 A=unit's maximum action points
  33205 IX=address of the weapon's record
  33209 B=weapon's snap shot rate
  33212 C=8*maximum action points/snap shot rate
  33215 A=snap shot cost
  33216 Store it
  33219 Print position: row 18, column 29
  33222 Set the print position
  33225 Print the snap shot cost
  33228 Print position: row 6, column 24
  33231 IX=address of the unit's record
  33235 Set the print position
  33238 A=ammunition in the weapon
  33241 Print it
  33244 Print position: row 9, column 24
  33247 Set the print position
  33250 A=unit's action points
  33253 Print them
  33256 Return
c 33257 Deviate one coordinate of a missed shot
D 33257 Used by the routine at #R39348 when a shot misses. The coordinate moves by D/(65+R) pixels (rounded, but with the rounding test the wrong way round), where D is an eighth of the maximum deviation (#R33340) and R is a random number from 0 to 84+1.5 x the chance to hit. A better chance to hit therefore means a smaller miss. Whether the coordinate moves up or down (left or right) is decided by a second random number from 0 to 99 (below 50 means minus).
R 33257 I:33342 Coordinate (map pixels)
R 33257 O:HL New coordinate
  33257 HL=chance to hit
  33260 B=chance to hit
  33261 A=85
  33263 Add the chance
  33264 Halve the chance
  33266 Add half the chance
  33267 Set the random number range
  33270 A=random number
  33273 Add 65 (in one byte: wraps round to 0 or a small number when the random number is 191 or more; see #LINK(Bugs#deviation)(the bugs page))
  33275,3 DE=divisor
  33278 HL=maximum deviation
  33281,12 Divide it by 8
  33293 C=0
  33295 Clear the carry flag
  33296 Take away the divisor
  33298 Jump if the result went below 0
  33300 Count the subtraction
  33301 Jump back
  33303 HL=remainder
  33304 DE=divisor/2
  33308 Clear the carry flag
  33309 Compare the remainder with half the divisor
  33311 Jump if the remainder is at least half (no rounding up)
  33313 Round the result up (when the remainder is below half: the test is the wrong way round)
  33314,3 DE=deviation
  33317 HL=coordinate
  33320 A=100
  33322 Set the random number range
  33325 A=random number from 0 to 99
  33328 Is it 50 or more?
  33330 Jump if not
  33332 Move the coordinate one way
  33333 Return
  33334 Clear the carry flag
  33335 Move the coordinate the other way
  33337 Return
b 33338 Shot deviation variables
D 33338 Used by the routines at #R33257 and #R39348.
W 33338,2 Length of the shot (twice the longer distance plus the shorter one, in map pixels)
W 33340,2 Maximum deviation
W 33342,2 Coordinate to deviate
B 33344,1 How far the roll missed by (roll-chance+1)
c 33345 Find the cell where a shot stopped
D 33345 Used by the routine at #R39348. Turns the shot's last pixel position in the map window into a cell, sets it as the target cell and returns its map address.
R 33345 O:HL Map address of the cell
  33345 A=pixel row of the shot
  33348,8 A=row/16
  33356 Put it in the cursor position
  33359 A=pixel column of the shot
  33362,8 A=column/16
  33370 Put it in the cursor position
  33373 Set the target cell from the cursor
  33376 DE=target cell
  33380 HL=its map address
  33383 Return
c 33384 Draw the 'hit' animation
D 33384 Used by the routine at #R38962 when a unit attacks a piece of terrain. Draws four frames (#R60431) at the cursor, each with a burst of the sound at #R42537.
  33384 Attribute: bright white ink on black
  33386 Set the print attribute
  33389 HL=sound effect data at 42537
  33392 Copy it to the sound workspace
  33395 B=4 (frames)
  33397 Point at the first frame
  33400 Save the counter
  33401 Save the frame address
  33402 Point CHARS at the frame
  33405 HL=cursor position
  33408 Make it the tile position
  33411 Draw the frame
  33414 Play the sound
  33417 Restore the frame address
  33418,3 Move to the next frame
  33421 Point at the next frame
  33422 Restore the counter
  33423 Loop back for all four frames
  33425 Return
c 33426 Check whether the fire-mode cursor is on the firer
D 33426 Used by the routines at #R39196, #R39330 and #R39348. A unit cannot aim at itself.
R 33426 O:A Map code of the cell under the cursor
R 33426 O:F Zero flag set if it is the current unit
  33426 A=pixel row of the cursor
  33429,8 A=row/16
  33437 E=cursor cell row
  33438 A=pixel column of the cursor
  33441,8 A=column/16
  33449 D=cursor cell column
  33450 HL=window origin
  33453 Add the cursor cell
  33454 DE=cell
  33455 HL=its map address
  33458 A=map code there
  33459 HL=current unit's code
  33462 Is it the current unit?
  33463 Return
