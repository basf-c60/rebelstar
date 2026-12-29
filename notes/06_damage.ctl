# Damage, death, explosions and pixel plotting (31394-32052)
c 31394 Deal damage to a unit
D 31394 Used by the routines at #R38807 and #R39348 (which also fires opportunity shots for #R41493). The damage done is the sum of two random numbers from 0 to the base damage, less the target's armour (byte 13 of its record) and less the protection of the terrain it stands on (byte 7 of the terrain record). If either subtraction leaves nothing, no damage is done. The damage is never more than the target's constitution.
D 31394 The explosion is drawn (#R31806) and the damage is taken off the target's constitution. If the target survives, it also loses morale: 16 times (8*damage/maximum constitution), rounded down, but never more morale than it has.
D 31394 If the constitution reaches 0 the target dies (#R31518): its body or wreck and everything it carried are left in its cell (droids keep their carried objects, which vanish with them), its value (byte 2 of its record) is added to the score of the killer's side, the killer gains morale equal to the dead unit's value, every unit on the dead unit's side loses a quarter of the value in morale, and every unit on the other side (the killer too) gains the same. All 55 units are changed, even those that are dead or have not arrived. Nothing in the game uses morale except to show it: see #LINK(Units#morale)(the units page).
R 31394 A Base damage (from the damage table)
R 31394 I:31388 Code of the target unit
R 31394 I:35804 Row and column of the target
  31394 Is the base damage 0?
  31395 Return if so
  31396 A=base damage+1
  31397 Set the random number range (0 to the base damage)
  31400 First random number
  31403 B=first number
  31404 Second random number
  31407 Add them
  31408 Store the damage
  31411 A=target unit's code
  31414 Point IX at the target's record
  31417 Store the address of its record
  31421 A=damage
  31424 Take away the target's armour
  31427 Return if the armour stops it all
  31428 Return if nothing is left
  31429 Store the damage
  31432 Find the terrain under the target
  31435 A=map code of that terrain
  31438 Point IY at its terrain record
  31441 A=damage
  31444 Take away the terrain's protection
  31447 Return if the protection stops it all
  31448 Return if nothing is left
  31449 Store the damage
  31452 IX=address of the target's record
  31456 Is the damage less than the target's constitution?
  31459 Jump if so
  31461 Otherwise the damage is the whole constitution
  31464 Store the damage
  31467 Draw the explosion
  31470 A=target's constitution
  31473 HL=damage
  31476 Take it away
  31477 Store the constitution left
  31480 Is the target dead?
  31481 Jump if so
  31483 A=damage
  31486 B=target's maximum constitution
  31489 C=8*damage/maximum constitution
  31492 A=8*damage/maximum constitution
  31493,8 A=16*C (morale lost)
  31501 Is that less than the target's morale?
  31504 Jump if so
  31506 Otherwise take away all its morale
  31509 B=morale lost
  31510 A=target's morale
  31513 Take away the morale lost
  31514 Store the morale left
  31517 Return
N 31518 The target unit dies.
  31518 Find the terrain under the target
  31521 DE=target cell
  31525 HL=its map address
  31528 Store it
  31531 A=terrain under the target
  31534 Take the unit off the map
  31535 IX=address of the target's record
  31539 A=object left when the unit dies (body or wreck)
  31542 Is there one?
  31543 Jump if not
  31545 It is the object to put down
  31548 A=0
  31550 With no ammunition
  31553 Add it to the objects in the cell
  31556 Does the unit keep its carried objects when it dies (bit 3 of its flags)?
  31560 Jump if so (they vanish with it)
  31562 HL=address of the target's record
  31565,4 Point at its first carried object
  31569 Store the inventory pointer
  31572 B=4 (carried objects)
  31574 Save the counter
  31575 HL=inventory pointer
  31578 A=carried object
  31579 Is the slot empty?
  31580 Jump if so
  31582 It is the object to put down
  31585 Move to its ammunition
  31586 A=ammunition
  31587 Store it
  31590 Add the object to the objects in the cell
  31593 HL=inventory pointer
  31596,2 Move to the next slot
  31598 Store the inventory pointer
  31601 Restore the counter
  31602 Loop back for all four slots
  31604 Collect the objects in the cell
  31607 A=first object found
  31610 Are there any?
  31611 Jump if not
  31613 Find the object to show in the cell
  31616 A=that object
  31619 HL=map address of the target
  31622 Show it on the map
  31623 IX=address of the target's record
  31627 A=dead unit's value
  31630 Store it as the amount to add
  31633 IX=address of the current unit's record (the killer)
  31637 B=value
  31638 A=killer's side
  31641 Score for the killer's side
  31644 A=value
  31645 Add the value to the killer's side's score
  31648 Offset 11: morale
  31653 Add the value to the killer's morale
  31656 A=value
  31659,4 A=value/4
  31663 Store the morale change
  31666 B=55 (units)
  31668,5 Start with unit 200 (36632 is the unit counter here)
  31673 Save the counter
  31674 A=unit code
  31677 Point IX at the unit's record
  31680 A=unit's side
  31683 IY=address of the dead unit's record
  31687 Is the unit on the dead unit's side?
  31690 Jump if so
  31692,6 Morale change: +value/4
  31698 Offset 11: morale
  31703 Add it to the unit's morale
  31706 Jump forward
  31708,5 Morale change: -value/4
  31716 Offset 11: morale
  31721 Take it from the unit's morale
  31724 Move to the next unit
  31728 Restore the counter
  31729 Loop back for all 55 units
  31731 Draw the map window
  31734 Make the 'unit dies' sound (#R42583)
  31740 Return
b 31741 Explosion graphics
D 31741 Used by the routine at #R31806. Two frames, each four characters (a 16x16 tile).
D 31741 #HTML(<img class="tile" src="../images/explosion.png" alt="The two explosion frames">)
B 31741,32,8 Frame 1
B 31773,32,8 Frame 2
B 31805,1 Map code under the explosion
c 31806 Draw an explosion
D 31806 Used by the routine at #R31394. The explosion is drawn at the cursor position, (damage+1)/2 times, so bigger hits flash longer. Each time the two frames are shown with a sound, and the map tile is put back.
R 31806 I:31393 Damage
  31806 Draw the map window
  31809 DE=cursor position
  31813 HL=window origin
  31816 Add them
  31817 DE=cell under the cursor
  31818 HL=its map address
  31821 A=map code there
  31822 Store it
  31825 A=damage
  31828 Add 1
  31829 Halve it
  31831 B=number of flashes
  31832 Save the counter
  31833 DE=cursor position
  31837 Make it the tile position
  31841,6 Point CHARS at frame 1
  31847 Attribute: bright yellow ink on black
  31849 Set the print attribute
  31852 Draw frame 1
  31855 Make the explosion sound (#R42505)
  31861,6 Point CHARS at frame 2
  31867 Draw frame 2
  31870 Play the sound again
  31873 A=map code under the explosion
  31876 Draw the map tile again
  31879 Play the sound again
  31882 Restore the counter
  31883 Loop back
  31885 Return
b 31886 Pixel plotting variables
D 31886 Used by the routine at #R31890.
B 31886,1 Pixel column (0-175 across the map window)
B 31887,1 Pixel row (0-175 down the map window)
B 31888,1 Non-zero if the pixel was already set
B 31889,1 Plot mode: 0 set, 1 reset, 2 invert
c 31890 Plot a pixel in the map window
D 31890 Used by the routines at #R32053, #R32509 and #R32978. The screen address of each pixel row of the map window comes from the table at #R48840. In mode 0 the routine also notes whether the pixel was already set, which is how a shot finds out that it has hit something.
R 31890 I:31886 Pixel column
R 31890 I:31887 Pixel row
R 31890 I:31889 Plot mode
R 31890 O:31888 Non-zero if the pixel was already set (mode 0)
  31890 H=0
  31892 A=pixel row
  31895 L=pixel row
  31896 HL=2*row
  31897 DE=48840 (screen line address table)
  31900 Point at the row's entry
  31901 E=low byte of the screen address
  31902 Move to the high byte
  31903 D=high byte
  31904 A=pixel column
  31907,6 A=column/8 (the character column)
  31913,3 HL=A
  31916 HL=screen address of the byte
  31917 A=pixel column
  31920 A=column mod 8
  31922 Add 1
  31923 B=number of shifts
  31924 Set the carry flag
  31925 A=0
  31927 Shift the carry bit into place
  31928 Loop back
  31930 B=pixel mask
  31931 A=plot mode
  31934 Is it 1 (reset)?
  31936 Jump if so
  31938 Is it 2 (invert)?
  31940 Jump if so
  31942 A=pixel mask
  31943 Is the pixel already set?
  31944 Store the result
  31947 A=pixel mask
  31948 Set the pixel
  31949 Store the byte
  31950 Return
  31951 A=pixel mask
  31952 Invert it
  31954 Reset the pixel
  31955 Store the byte
  31956 Return
  31957 A=pixel mask
  31958 Invert the pixel
  31959 Store the byte
  31960 Return
b 31961 Shot trail buffer
D 31961 Used by the routines at #R32053, #R32341 and #R32562. The last 44 pixels of a shot's path, two bytes each (column, row), so that the trail can be rubbed out behind the shot. 255 marks an empty entry and 254 the end of the buffer.
B 31961,88,8
B 32049,1 End of the buffer (254)
B 32050,1 Unused
W 32051,2 Trail buffer pointer
c 32053 Move a shot one pixel along
D 32053 Used by the routine at #R32341. Plots the shot's new pixel (noting whether it was already set, which means the shot has hit something) and rubs out the pixel at the far end of its trail.
R 32053 I:31886 Pixel column of the shot
R 32053 I:31887 Pixel row of the shot
R 32053 O:31888 Non-zero if the shot has hit something
  32053 HL=trail buffer pointer
  32056 A=pixel column
  32059 Store it in the buffer
  32060 Move to the next byte
  32061 A=pixel row
  32064 Store it in the buffer
  32065 Move to the next entry
  32066 Store the pointer
  32069 A=next byte
  32070 Is it the end of the buffer?
  32072 Jump if not
  32074,6 Go back to the start of the buffer
  32080 A=0
  32082 Mode 0: set the pixel
  32085 Plot the shot's pixel
  32088 HL=trail buffer pointer
  32091 A=column of the oldest pixel in the trail
  32092 Store it
  32095 Move to its row
  32096 A=row of the oldest pixel
  32097 Store it
  32100 Is the entry empty?
  32102 Return if so
  32103 A=1
  32105 Mode 1: reset the pixel
  32108 Rub out the oldest pixel
  32111 Return
