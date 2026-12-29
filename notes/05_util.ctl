# Keys, random numbers and arithmetic (31155-31393)
c 31155 Wait until no key is pressed
D 31155 Used by many routines. While it waits, the routine keeps adding 1 to one byte of the random pool at #R31223 and moving on to the next byte (#R31259), so how long the player holds a key down stirs the pool used by the random number routine (#R31304). (Tested, log keywait.txt: it returned at once with no key held and was still waiting after 100 frames with a key held.)
  31155 Save the registers
  31159 HL=random pool pointer
  31162 Stir the pool byte
  31163 Scan the keyboard (ROM KEY-SCAN)
  31166 A=key number
  31167 Is it 255 (no key pressed)?
  31169 Jump back if not (a key is still down)
  31171 Move the random pool pointer on
  31174 Restore the registers
  31178 Return
c 31179 Wait for a key press
D 31179 Used by the routines at #R30002 and #R42086. Stirs the random pool in the same way as #R31155.
  31179 Save the registers
  31183 HL=random pool pointer
  31186 Stir the pool byte
  31187 Scan the keyboard (ROM KEY-SCAN)
  31190 A=key number
  31191 Is it 255 (no key pressed)?
  31193 Jump back if so
  31195 Move the random pool pointer on
  31198 Restore the registers
  31202 Return
c 31203 Unused border flash routine
D 31203 Nothing calls this routine. It would set the border to the colour in A, wait about a quarter of a second and set the border back to black. See #LINK(Trivia#leftovers)(the trivia page).
R 31203 A Border colour
  31203 Save HL, DE and BC
  31206 Set the border colour
  31208 B=255
  31210 Pause
  31213 Loop back 255 times
  31215 A=0
  31217 Set the border to black
  31219 Restore BC, DE and HL
  31222 Return
b 31223 Random pool
D 31223 32 bytes that #R31155 and #R31179 stir while waiting for keys and that #R31304 adds into each random number. At load time they are all 0.
B 31223,32,8
B 31255,2 Unused (the end of the pool: when a pointer reaches 31255 it goes back to 31223)
W 31257,2 Random pool pointer used while waiting for keys
c 31259 Move the key-wait random pool pointer on
D 31259 Used by the routines at #R31155 and #R31179. The pointer at #R31257 goes round the 32 bytes of the pool.
  31259 HL=pointer
  31262 Move to the next byte
  31263 Store the pointer
  31266 Clear the carry flag
  31267 DE=31255 (end of the pool)
  31270 Has the pointer reached the end?
  31272 Return if not
  31273 Back to the start of the pool
  31276 Store the pointer
  31279 Return
w 31280 Random pool pointer used by the random number routine
D 31280 Used by the routines at #R31282 and #R31304.
c 31282 Move the random-number pool pointer on
D 31282 Used by the routine at #R31304. The pointer at #R31280 goes round the 32 bytes of the pool.
  31282 HL=pointer
  31285 Move to the next byte
  31286 Store the pointer
  31289 Clear the carry flag
  31290 DE=31255 (end of the pool)
  31293 Has the pointer reached the end?
  31295 Return if not
  31296 Back to the start of the pool
  31299 Store the pointer
  31302 Return
b 31303 Random number range
D 31303 Set before each call to #R31304. The AI also uses it to count the enemies a unit can see (#R27111).
c 31304 Generate a random number
D 31304 Used by many routines. Returns a number from 0 to N-1, where N is the value in #R31303.
D 31304 Each attempt adds up the R register, a byte of the ROM picked by R (from 1536 to 1663), the current byte of the random pool (which is then incremented) and the low byte of the FRAMES counter. If the total (modulo 256) is below N it is the result; otherwise the routine tries again, up to 255 times. If every attempt fails, the result is N/2, so for small ranges the middle value turns up more often than the others. See #LINK(Random#fallback)(the random numbers page).
R 31304 I:31303 Range N
R 31304 O:A Random number from 0 to N-1
  31304 Save HL, DE and BC
  31307 B=255 (attempts)
  31309 Save the counter
  31310 A=R register
  31312,3 HL=1536+R
  31315 B=ROM byte
  31316 A=R register again
  31318 Add the ROM byte
  31319 HL=random pool pointer
  31322 Add the pool byte
  31323 Stir the pool byte
  31324 HL=FRAMES
  31327 Add its low byte
  31328 HL=range
  31331 Is the total below the range?
  31332 Jump if so
  31334 Restore the counter
  31335 Loop back for another attempt
  31337 A=range
  31340 Halve it: give up and use the middle value
  31342 Jump forward
  31344 Discard the counter
  31345 Save the result
  31346 Move the random pool pointer on
  31349 Restore the result
  31350 Restore BC, DE and HL
  31353 Return
c 31354 Look up the damage table
D 31354 Used by the routines at #R38807, #R38962 and #R39348. Gives the base damage that a weapon's damage row does against a target's damage class, from the table at #R45388 (eight bytes a row).
R 31354 A Damage row (from the weapon, or the unit's unarmed damage)
R 31354 B Target's damage class
R 31354 O:A Base damage
  31354,6 HL=8*damage row
  31360,4 Add the damage class
  31364 DE=45388 (the damage table)
  31367 Point at the table entry
  31368 A=base damage
  31369 Return
c 31370 Divide 8*A by B
D 31370 Used by many routines, mostly to work out action point costs: the cost of an action done at a rate of B per 8 turns' worth of action points is 8*(maximum action points)/B.
R 31370 A Dividend/8
R 31370 B Divisor
R 31370 O:C 8*A/B, rounded down
  31370,6 HL=8*A
  31376,3 DE=divisor
  31379 Clear the carry flag
  31380 C=0
  31382 Take away the divisor
  31384 Return if the result went below 0
  31385 Count the subtraction
  31386 Jump back
b 31388 Damage variables
D 31388 Used by the routines at #R31394, #R38807 and #R39348.
B 31388,1 Target unit's code
W 31389,2 Address of the target unit's record
W 31391,2 Map address of the target
B 31393,1 Damage
