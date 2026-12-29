# End of the game, pictures, reinforcements and tile drawing (30002-30645)
c 30002 Check whether the game is over
D 30002 Used by the routine at #R24956 after each side's turn. The checks are made in this order:
D 30002 #LIST { If the turn number is 80, the Raiders lose. } { If no Raider is on the map, the Raiders lose. } { If the ISAAC computer at row 13, column 38 (map address #R51078) has been destroyed, the Raiders win. } LIST#
D 30002 Because the turn limit is checked first, destroying the computer during the Raiders' 80th turn still loses the game; see #LINK(Bugs#turn80)(the bugs page). Either way the game ends by clearing the screen, drawing a picture (#R30211 or #R30376) and playing a tune, waiting for a key, and then resetting the Spectrum with a jump to address 0.
  30002 A=turn number
  30005 Is it turn 80?
  30007 Jump if so (the Raiders lose)
  30009,6 Start at the top left of the map
  30015 HL=scan pointer
  30018 A=map code
  30019 Is it a unit?
  30021 Jump if not
  30023 Point IX at the unit's record
  30026 A=unit's side
  30029 Is it a Raider?
  30030 Jump if so (at least one Raider is left)
  30032 HL=scan pointer
  30035 Move to the next cell
  30036 Store the scan pointer
  30039,6 Has the scan reached the end of the map (54000)?
  30045 Jump back if not
N 30047 The Raiders have lost.
  30047 Clear the screen
  30050,6 The 'RAIDERS LOSE' picture
  30056 Draw it
  30059 Play the end-of-game tune
  30062 Wait until no key is pressed
  30065 Wait for a key press
  30068 Reset the Spectrum
  30071 HL=map address of the ISAAC computer
  30074 A=map code there
  30075 Is it still the ISAAC computer (114)?
  30077 Return if so (the game goes on)
N 30078 The Raiders have won.
  30078 Clear the screen
  30081,6 The 'RAIDERS WIN' picture
  30087 Draw it
  30090 Play the end-of-game tune
  30093 Wait until no key is pressed
  30096 Wait for a key press
  30099 Reset the Spectrum
c 30102 Clear the screen
D 30102 Used by the routines at #R24700 and #R30002. Fills the display file and the attribute file with 0 (black ink on black paper).
  30102,9 HL=16384 (start of the display file), DE=16385, BC=6911
  30111 Clear the first byte
  30113 Copy it to the rest of the display file and attributes
  30115 Return
c 30116 Play the end-of-game tune
D 30116 Used by the routine at #R30002. Plays a fixed series of the game's sound effects.
  30116 The 'key accepted' sound
  30122 The 'no ammunition' sound
  30128 Sound effect at #R42687
  30134 The 'weapon loaded' sound
  30140 The 'new turn' sound
  30146 B=12 (repeats)
  30148 Save the counter
  30149 The 'shot hits' sound
  30155 Restore the counter
  30156 Loop back 12 times
  30158 The 'unit dies' sound
  30164 Return
w 30165 End-of-game picture pointer
D 30165 Used by the routine at #R30167.
c 30167 Draw an end-of-game picture
D 30167 Used by the routine at #R30002. The picture is 165 map codes (11 rows of 15), drawn with the map's own tile graphics. The routine writes 15 tiles on each row, but the map window and its border are only 11 tiles wide, so the right-hand part spills into the side panel.
D 30167 On entry, #R30165 holds the address of the picture.
  30167,6 Start at the top left of the map window
  30173 B=165 (tiles)
  30175 Save the counter
  30176 HL=picture pointer
  30179 A=next map code
  30180 Move the pointer on
  30181 Store it
  30184 Draw the tile
  30187 A=tile column
  30190 Move one column right
  30191 Store it
  30194 Has the row of 15 tiles been drawn?
  30196 Jump if not
  30198 A=0
  30200 Back to the first column
  30203 HL=tile row
  30206 Move down a row
  30207 Restore the counter
  30208 Loop back for all 165 tiles
  30210 Return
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
  30541 A=map code at row 45, column 27
  30544 Is the defence laser still there?
  30546 Return if so
  30547 A=map code at row 45, column 46
  30550 Is the defence laser still there?
  30552 Return if so
  30553 A=map code at row 45, column 61
  30556 Is the defence laser still there?
  30558 Return if so
  30559 B=55 (units)
  30561,5 Start with unit 200
  30566 Save the counter
  30567 A=unit code
  30570 Point IX at the unit's record
  30573 A=unit's side
  30576 Is it a Raider?
  30577 Jump if not
  30579 A=unit's arrival turn
  30582 Is it 100 or more (a reinforcement)?
  30584 Jump if not
  30586 A=arrival turn
  30589 Take away 100
  30591,4 Add the current turn
  30595 Set the unit's arrival turn
  30598 Move to the next unit
  30602 Restore the counter
  30603 Loop back for all 55 units
  30605 Return
b 30606 Scores
D 30606 The routine at #R40294 adds to these scores whenever a unit is killed or a piece of terrain destroyed, but nothing ever reads them; see #LINK(Trivia#scores)(the trivia page).
W 30606,2 Raiders' score
W 30608,2 Operatives' score
B 30610,8,8 Unused
W 30618,2 Address of the tile graphic table in use (#R54000 normally, #R54768 in fire mode)
c 30620 Draw a map tile
D 30620 Used by many routines. Draws the 16x16 tile for a map code at a position in the map window. Each entry in the tile graphic table (normally #R54000) is three bytes: the address of the tile's four characters (32 bytes) and the attribute byte.
R 30620 A Map code
R 30620 I:33466 Tile position (row, column) in the map window
  30620,3 DE=map code
  30623 HL=address of the tile graphic table
  30626 HL=table+code (the entries are 3 bytes each)
  30627 HL=table+2*code
  30628 HL=table+3*code
  30629 E=low byte of the graphic address
  30630 Move to the high byte
  30631 D=high byte
  30632 Move to the attribute
  30633 A=attribute
  30634 HL=graphic address
  30635 Point CHARS at the tile's characters
  30638 Set the print attribute
  30641 Draw the tile
  30644 Return
b 30645 Turn number
D 30645 Incremented at the start of each game turn by #R24956. The game ends when it reaches 80 (#R30002).
