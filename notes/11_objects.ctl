# Objects: finding, changing, dropping and picking up (35811-38182)
c 35811 Collect the objects in a cell
D 35811 Used by many routines. Objects lying on the map are kept in the object table at #R63900: 200 entries of five bytes (object code, row, column, terrain under the object, ammunition). The map itself shows only one of them (#R37049); this routine looks through the whole table for the objects in the target cell.
D 35811 Up to 20 objects are copied as (object code, ammunition) pairs into the list at #R35758, which has room for 20, and the terrain under them is put in #R35757. Only the first ten pairs of the list are cleared beforehand, and the routines that use the list look at no more than ten entries.
R 35811 I:34014 Cursor position (the target cell is worked out from it)
R 35811 O:35757 Terrain under the objects
R 35811 O:35758 List of (object, ammunition) pairs, ending with 0
R 35811 O:35810 Number of objects
  35811,13 Clear the list at #R35758
  35824 A=0
  35826 No objects found yet
  35829 Set the target cell from the cursor
  35832 Point at the list
  35835 Set the list pointer
  35838 Point at the object table
  35841 Set the table pointer
  35844 B=200 (entries)
  35846 Save the counter
  35847 IX=table pointer
  35851 A=object code
  35854 Is the entry in use?
  35855 Jump if not
  35857 A=target row
  35860 Is the object in that row?
  35863 Jump if not
  35865 A=target column
  35868 Is the object in that column?
  35871 Jump if not
  35873 A=terrain under the object
  35876 Store it
  35879 HL=list pointer
  35882 A=object code
  35885 Add it to the list
  35886 Move to the next byte
  35887 A=object's ammunition
  35890 Add it to the list
  35891 Move to the next pair
  35892 Store the list pointer
  35895 A=number of objects found
  35898 Count this one
  35899 Store the count
  35902 Has it reached 20?
  35904 Jump if so (stop looking)
  35906,3 Move to the next table entry
  35911 Store the table pointer
  35915 Restore the counter
  35916 Loop back for all 200 entries
  35918 Return
  35919 Discard the counter
  35920 Return
c 35921 Set the target cell from the cursor
D 35921 Used by many routines.
R 35921 O:35804 Row and column of the cell under the cursor
  35921 DE=cursor position
  35925 HL=window origin
  35928 Add them
  35929 Store the target cell
  35932 Return
b 35933 Turn variables
D 35933 Used by many routines.
B 35933,1 Side whose turn it is (0 Raiders, 1 Operatives)
W 35934,2 Saved cursor position
W 35936,2 Saved window origin
W 35938,2 Map address of the current unit
B 35940,1 Number of sides (2)
W 35941,2 Map pointer for 'next unit' (#R35943)
c 35943 Select the next unit
D 35943 Used by the routine at #R30646 when N is pressed. Searches the map onwards from where the last search stopped for a unit of the current side with action points left, and centres the window on it. The search wraps round from the bottom right of the map to the top left and gives up after 4000 cells.
  35943 BC=4000 (cells)
  35946 Save the counter
  35947 HL=map pointer
  35950 Move to the next cell
  35951 Store the pointer
  35954 A=map code
  35955 Is it a unit?
  35957 Jump if not
  35959 Point IX at the unit's record
  35962 A=unit's side
  35965 HL=side whose turn it is
  35968 Is it on the current side?
  35969 Jump if not
  35971 A=unit's action points
  35974 Has it any left?
  35975 Jump if not
  35977 HL=map pointer
  35980 Get the unit's row and column
  35983,3 Cursor at the top left of the window
  35986 Set the cursor position
  35989 Centre the window on the unit
  35992 Show the cursor cell information
  35995 Discard the counter
  35996 Wait until no key is pressed
  35999 Return
  36000 HL=map pointer
  36003 Clear the carry flag
  36004 DE=53999 (the last cell)
  36007 Is the pointer at the last cell?
  36009 Jump if not
  36011 HL=49999 (one before the first cell)
  36014 Wrap round
  36017 Restore the counter
  36018 Count down
  36019 A=high byte of the counter
  36020 Is it 0?
  36021 Jump back if not
  36023 A=low byte of the counter
  36024 Is it 0?
  36025 Jump back if not
  36027 Return
c 36028 Get the row and column of a map address
D 36028 Used by many routines.
R 36028 HL Map address
R 36028 O:35804 Row and column
  36028 Clear the carry flag
  36029 DE=50000
  36032 HL=offset into the map
  36034 DE=80 (cells in a row)
  36037 B=0 (rows)
  36039 Take away a row
  36041 Jump if the result went below 0
  36043 Count the row
  36044 Jump back
  36046 HL=column
  36047 A=row
  36048 Store the row
  36051 A=column
  36052 Store the column
  36055 Return
b 36056 Action point allowance
D 36056 Used by the routine at #R24956 (twice the action points a unit gets for the turn).
B 36056,1
B 36057,2 Unused
c 36059 Check whether the unit under the cursor can be played
D 36059 Used by the routines at #R25621 and #R30694.
R 36059 I:34661 Map code of a unit
R 36059 O:F Zero flag reset if the unit is on the current side and has action points left
  36059 A=unit code
  36062 Point IX at the unit's record
  36065 A=unit's side
  36068 HL=side whose turn it is
  36071 Is it on the current side?
  36072 Jump if so
  36074 Set the zero flag (no)
  36075 Return
  36076 A=unit's action points
  36079 Has it any left?
  36080 Return (zero flag set) if not
  36081 A=1
  36083 Reset the zero flag (yes)
  36084 Return
c 36085 Restore the saved cursor position and window origin
D 36085 Used by many routines. Puts back the view saved by #R36098.
  36085 HL=saved cursor position
  36088 Restore it
  36091 HL=saved window origin
  36094 Restore it
  36097 Return
c 36098 Save the cursor position and window origin
D 36098 Used by many routines. Also notes the map address of the cell under the cursor (the current unit's cell).
  36098 HL=cursor position
  36101 Save it
  36104 DE=window origin
  36108 Save it
  36112 Add them
  36113 DE=cell under the cursor
  36114 HL=its map address
  36117 Store it as the current unit's map address
  36120 Return
c 36121 Centre the map window on the cursor
D 36121 Used by many routines. The window is moved so that the target cell is in its middle (or as near as the edges of the map allow), and the cursor is put on that cell.
D 36121 The entry point at #R36124 centres the window on the cell already in #R35804.
  36121 Set the target cell from the cursor
  36124 HL=target cell
  36127 A=column
  36128 Is it 5 or more?
  36130 Jump if so
  36133 Otherwise use 5
  36135 Is it less than 74?
  36137 Jump if so
  36140 Otherwise use 74
  36142 Take away 5
  36144 That is the window's left column
  36147 B=left column
  36148 A=target column
  36149 Take away the left column
  36150 That is the cursor column
  36153 A=row
  36154 Is it 5 or more?
  36156 Jump if so
  36159 Otherwise use 5
  36161 Is it less than 44?
  36163 Jump if so
  36166 Otherwise use 44
  36168 Take away 5
  36170 That is the window's top row
  36173 B=top row
  36174 A=target row
  36175 Take away the top row
  36176 That is the cursor row
  36179 Timer 1: draw the cursor straight away
  36182 Set it
  36185 A=0
  36187 Cursor phase
  36190 Draw the map window
  36193 Return
c 36194 Put the current unit back where it started its move
D 36194 Used by the routines at #R25811, #R26258, #R31053 and #R38483. A unit may move through a friendly unit but may not stop on top of one. When a unit ends its control (or runs out of action points) while it stands on another unit, it is moved back to the cell and given back the action points it had when #R36259 last noted them.
R 36194 O:F Zero flag set
  36194 IX=address of the current unit's record
  36198 Set the target cell from the cursor
  36201 DE=target cell
  36205 HL=its map address (where the unit is now)
  36208 DE=position noted by #R36259
  36212 Move the window origin there (#R36121 puts it right below)
  36216 A=map code under the unit
  36219 Put it back in the cell
  36220 HL=map address of the noted position
  36223 A=map code there
  36224 Remember it as the map code under the unit
  36227 A=unit code
  36230 Put the unit back in the noted cell
  36231,3 Cursor at the top left of the window
  36234 Set the cursor position
  36237 A=action points noted
  36240 Give them back
  36243 Note the position and action points again
  36246 Centre the window on the cursor
  36249 Show the unit's action points and protection
  36252 Wait until no key is pressed
  36255 A=0
  36257 Set the zero flag
  36258 Return
c 36259 Note the current unit's position and action points
D 36259 Used by many routines, whenever the unit is not standing on another unit.
  36259 Set the target cell from the cursor
  36262 HL=target cell
  36265 Note it
  36268 IX=address of the current unit's record
  36272 A=unit's action points
  36275 Note them
  36278 Return
b 36279 Noted position and action points
D 36279 Used by the routines at #R36194 and #R36259.
W 36279,2 Position (row, column)
B 36281,1 Action points
c 36282 Print a number
D 36282 Used by many routines. Prints a number from 0 to 255 in three character cells: one or two digits followed by spaces, or three digits. The entry point at #R36357 prints a two-digit number.
R 36282 A Number
R 36282 I:33468 Print position
  36282 Is it less than 10?
  36284 Jump if not
  36286 A=digit
  36288 Print it
  36291 A=' '
  36293,4 Move one column right
  36297 Set the print position
  36300 Print a space
  36303 A=' '
  36305 Move one column right
  36306 Set the print position
  36309 Print a space
  36312 Return
  36313 Is it less than 100?
  36315 Jump if not
  36317 Print the two digits
  36320 Move one column right
  36321 Set the print position
  36324 A=' '
  36326 Print a space
  36329 Return
  36330 Is it 200 or more?
  36332 Jump if not
  36334 Take away 200
  36336 C=last two digits
  36337 A='2'
  36339 Jump forward
  36341 Take away 100
  36343 C=last two digits
  36344 A='1'
  36346 Print the hundreds digit
  36349 HL=print position
  36352 Move one column right
  36353 Set the print position
  36356 A=last two digits
  36357 B=0 (tens)
  36359 Is it less than 10?
  36361 Jump if so
  36364 Take away 10
  36366 Count the ten
  36367 Jump back
  36369 C=units
  36370 A=tens
  36371 A=tens digit
  36373 HL=print position
  36376 Print it
  36379 A=units
  36380 A=units digit
  36382 Move one column right
  36383 Set the print position
  36386 Print it
  36389 Return
c 36390 Show the current unit's panel
D 36390 Used by many routines. Prints the unit's name, its morale and stamina as words, its action points and protection, the unit control keys, and WOUNDED! or BURDENED where they apply.
D 36390 Morale and stamina are shown as one of six words, picked by dividing the value (limited to 160) by 32: PANICKED, SCARED, AFRAID, NERVOUS, OK, GREAT for morale, and FEEBLE, WEAK, TIRED, TIRING, OK, GREAT for stamina.
  36390 Attribute: bright green ink on black
  36392 Set the print attribute
  36395 Print position: row 0, column 24
  36398 Set the message print position
  36401 Message 5 (the labels "MORALE:", "STAMINA:", "ACTION POINTS:", "PROTEC:")
  36403 Print it
  36406 Attribute: bright white ink on black
  36408 Set the print attribute
  36411 A=unit code
  36414 Print position: row 0, column 24
  36417 Print the unit's name
  36420 Attribute: cyan ink on black
  36422 Set the print attribute
  36425 Print position: row 11, column 24
  36428 Set the message print position
  36431 Message 6 (the unit control keys)
  36433 Print it
  36436 IX=address of the unit's record
  36440 Attribute: bright yellow ink on black
  36442 Set the print attribute
  36445 Print position: row 3, column 24
  36448 Set the message print position
  36451 A=unit's morale
  36454 Is it less than 160?
  36456 Jump if so
  36458 Otherwise use 160
  36460,10 Divide by 32 (0-5)
  36470 Messages 7 to 12 (PANICKED to GREAT)
  36472 Print the morale word
  36475 Print position: row 5, column 24
  36478 Set the message print position
  36481 A=unit's stamina
  36484 Is it less than 160?
  36486 Jump if so
  36488 Otherwise use 160
  36490,10 Divide by 32 (0-5)
  36500 Messages 13 to 18 (FEEBLE to GREAT)
  36502 Print the stamina word
  36505 Print the action points and protection
  36508 Attribute: flashing bright yellow ink on red
  36510 Set the print attribute
  36513 A=wounded flag
  36516 Is the unit wounded?
  36517 Jump if not
  36519 Print position: row 11, column 24
  36522 Set the message print position
  36525 Message 27 ("WOUNDED!")
  36527 Print it
  36530 Attribute: 205 (flashing bright cyan ink on blue)
  36532 Set the print attribute
  36535 A=burdened flag
  36538 Is the unit burdened?
  36539 Return if not
  36540 Print position: row 12, column 24
  36543 Set the message print position
  36546 Message 28 ("BURDENED")
  36548 Print it
  36551 Return
c 36552 Show the current unit's action points and protection
D 36552 Used by many routines. The protection shown is that of the terrain under the unit (byte 7 of its terrain record), or of the terrain under the objects if the unit stands on objects.
  36552,3 Point CHARS at the game's font
  36555 Set it
  36558 IX=address of the unit's record
  36562 Attribute: bright white ink on black
  36564 Set the print attribute
  36567 Print position: row 8, column 24
  36570 Set the print position
  36573 A=unit's action points
  36576 Print them
  36579 A=map code under the unit
  36582 Is it an object?
  36584 Jump if not
  36586 Collect the objects in the cell
  36589 A=terrain under them
  36592 Point IY at the terrain's record
  36595 Print position: row 10, column 24
  36598 Set the print position
  36601 A=terrain's protection
  36604 Print it
  36607 IY=0
  36611 Return
c 36612 Divide A by B and round
D 36612 Used by many routines, mostly to work out an action cost as a fraction of a unit's maximum action points.
R 36612 A Dividend
R 36612 B Divisor
R 36612 O:C A/B rounded to the nearest whole number (halves round up)
  36612 C=0
  36614 Is A less than B?
  36615 Jump if so
  36617 Take B away
  36618 Count it
  36619 Jump back
  36621,3 B=(B+1)/2
  36624 Is the remainder less than half of B?
  36625 Return if so
  36626 Otherwise round up
  36627 Return
b 36628 Inventory variables
D 36628 Used by the routines at #R31394, #R36635, #R37049 and #R37429.
W 36628,2 Inventory pointer
W 36630,2 Work variable
W 36632,2 Work variable
B 36634,1 Unused
c 36635 Change the object in use
D 36635 Used by the routine at #R38483 when O is pressed. Shows the object in use and the (up to) four objects the unit carries, and waits for a key:
D 36635 #LIST { 1 to 4 make that carried object the object in use. This costs a tenth of the unit's maximum action points (rounded) if nothing is in use, or a fifth if another object is in use. } { 0 puts the object in use away, for a tenth of the maximum action points. } { K returns without doing anything. } LIST#
D 36635 The object in use is not a separate thing: it is a copy of one of the carried objects (its code goes in byte 19 of the unit's record and its ammunition in byte 1), so choosing an object does not take it out of the inventory. Afterwards the unit's tile is changed to show the unit holding the object (#R36939). Units with bit 2 of their flags set (all the droids) cannot change their object.
  36635 Draw the map window
  36638 IX=address of the unit's record
  36642 Can the unit change its object (bit 2 of its flags)?
  36646 Return if not
  36647 Attribute: bright green ink on black
  36649 Set the print attribute
  36652 Print position: row 0, column 24
  36655 Set the message print position
  36658 Message 19 ("OBJECT IN USE:", "Ammo:")
  36660 Print it
  36663 Attribute: bright cyan ink on black
  36665 Set the print attribute
  36668 Message 20 ("Which do you want to use? Press1-4 0=None K=Return")
  36670 Print it
  36673 Attribute: bright white ink on black
  36675 Set the print attribute
  36678 Message 21 ("(1)" to "(4)")
  36680 Print it
  36683 Attribute: bright yellow ink on black
  36685 Set the print attribute
  36688 Print position: row 2, column 24
  36691 A=unit's object in use
  36694 Is there one?
  36695 Jump if not
  36697 Print its name
  36700 Print position: row 4, column 28
  36703 Set the print position
  36706 A=its ammunition
  36709 Print it
  36712 IX=address of the unit's record
  36716 HL=same
  36719,4 Point at the first carried object
  36723 Store the inventory pointer
  36726 Print position: row 13, column 24 (first slot's name)
  36729 Store it
  36732 Print position: row 12, column 27 (first slot's ammunition)
  36735 Store it
  36738 B=4 (slots)
  36740 Save the counter
  36741 HL=inventory pointer
  36744 B=object code
  36745 Move to its ammunition
  36746 A=ammunition
  36747 Store it
  36750 Move to the next slot
  36751 Store the inventory pointer
  36754 A=object code
  36755 Is the slot empty?
  36756 Jump if so
  36758 HL=name print position
  36761 Print the object's name
  36764 HL=ammunition print position
  36767 Set the print position
  36770 Attribute: white ink on black
  36772 Set the print attribute
  36775 A=ammunition
  36778 Print it
  36781 Attribute: bright yellow ink on black
  36783 Set the print attribute
  36786 HL=name print position
  36789,4 Move down three rows
  36793 Store it
  36796 HL=ammunition print position
  36799 Move down three rows
  36800 Store it
  36803 Restore the counter
  36804 Loop back for all four slots
  36806 Read the keyboard (ROM KEYBOARD routine): A=key code
  36809 Is it 'K'?
  36811 Jump if so (return)
  36814 Is a key pressed?
  36815 Jump back if not
  36817 Store the key
  36820 Is it '0'?
  36822 Jump if not
  36824 A=unit's maximum action points
  36827 B=10
  36829 C=a tenth of them
  36832 B=cost
  36833 Can the unit afford it?
  36836 Jump if not
  36839 A=0
  36841 No ammunition in use
  36844 No object in use
  36847 Jump forward
  36850 Is the key above '4'?
  36852 Jump back if so
  36854 Is it below '1'?
  36856 Jump back if so
  36858 Store the key
  36861 B=10 (cost: a tenth of the action points)
  36863 A=unit's object in use
  36866 Is there one?
  36867 Jump if not
  36869 B=5 (cost: a fifth of the action points)
  36871 A=unit's maximum action points
  36874 C=cost
  36877 B=cost
  36878 Can the unit afford it?
  36881 Jump if not
  36884 Jump back if the carry flag is set (it never is here)
  36886 A=key
  36889 A=slot number (0-3)
  36891 A=2*slot
  36893 Add 21 (the first slot's offset in the record)
  36895,3 DE=offset of the slot
  36898 HL=address of the unit's record
  36902 HL=address of the record
  36905 Point at the slot
  36906 A=object in the slot
  36907 Make it the object in use
  36910 Move to its ammunition
  36911 A=ammunition
  36912 Copy it to the object in use
  36915 Make the 'object changed' sound (#R42615)
  36921 A=action points left
  36924 Set the unit's action points
  36927 Change the unit's tile to show the object
  36930 Show the unit's panel
  36933 Wait until no key is pressed
  36936 A=255
  36938 Return
c 36939 Change a unit's tile to show its object in use
D 36939 Used by many routines. Each unit code has its own entry in the tile graphic table at #R54000, and this routine points it at the right picture for the unit's type and the object in use, taken from the table at #R45132 (32 two-byte entries for each unit type: the first for no object, then one for each object code from 146 up).
  36939 A=unit code
  36942,3 DE=unit code
  36945 HL=0
  36948,3 HL=3*unit code
  36951 DE=54000 (the tile graphic table)
  36954 Point at the unit code's entry
  36955 Store it
  36958 IX=address of the unit's record
  36962 A=unit's object in use
  36965 Is there one?
  36966 Jump if not (use entry 0)
  36968 A=object code-145 (entries 1 up)
  36970,3 DE=entry number
  36973 A=unit's type
  36976,9 HL=64*type
  36985,2 Add 2*entry number
  36987 DE=45132 (the unit graphics table)
  36990 Point at the entry
  36991 E=low byte of the graphic address
  36992 Move to the high byte
  36993 D=high byte
  36994 HL=address of the unit code's tile entry
  36997 Store the low byte
  36998 Move to the high byte
  36999 Store the high byte
  37000 Draw the map window
  37003 Return
c 37004 Find the terrain in the target cell
D 37004 Used by the routines at #R31394 and #R37174. Looks past any unit and objects in the target cell to the terrain underneath.
R 37004 I:35804 Row and column of the target cell
R 37004 O:35807 Map code of the terrain (0-145)
  37004 DE=target cell
  37008 HL=its map address
  37011 A=map code
  37012 Is it a unit?
  37014 Jump if not
  37016 Point IX at the unit's record
  37019 A=map code under the unit
  37022 Is it an object?
  37024 Jump if so
  37026 Store the terrain
  37029 Return
  37030 Is it an object?
  37032 Jump if so
  37034 Store the terrain
  37037 Return
  37038 Collect the objects in the cell
  37041 A=terrain under them
  37044 Store it
  37047 Return
b 37048 Object shown in a cell
D 37048 Set by the routine at #R37049.
c 37049 Choose the object to show in a cell
D 37049 Used by many routines after #R35811. Of the objects in the cell, the one shown on the map is the one with the highest obstruction (byte 10 of its record); when several share the highest obstruction, the first one in the list wins.
R 37049 I:35758 List of objects in the cell
R 37049 O:37048 Object to show (0 if there are none)
  37049 Point at the list
  37052 Set the pointer
  37055 A=first object
  37058 Start with it
  37061 B=10 (list entries)
  37063 Save the counter
  37064 HL=pointer
  37067 A=object code
  37068 Is the entry empty?
  37069 Jump if so
  37071 Point IX at the object's record
  37074 A=its obstruction
  37077 Store it
  37080 A=object chosen so far
  37083 Point IX at its record
  37086 A=obstruction of the object chosen so far
  37089 HL=obstruction of this object
  37092 Is this object's obstruction higher?
  37093 Jump if so
  37095 HL=pointer
  37098,2 Move to the next pair
  37100 Store the pointer
  37103 Restore the counter
  37104 Loop back for all ten entries
  37106 Return
  37107 HL=pointer
  37110 A=this object
  37111 Choose it instead
  37114 Jump back
b 37116 Object being moved
D 37116 Used by the routines that put objects down and pick them up.
B 37116,1 Object code
B 37117,1 Ammunition
c 37118 Put an object in the object table
D 37118 Used by the routines at #R31394 and #R37174. Puts the object in #R37116 (with the ammunition in #R37117) into the first free entry of the object table at #R63900, at the target cell and with the terrain in #R35807 under it. If all 200 entries are in use, the object simply disappears.
  37118 Point at the object table
  37121 Set the table pointer
  37124 B=200 (entries)
  37126 Save the counter
  37127 HL=table pointer
  37130 A=object code
  37131 Is the entry free?
  37132 Jump if not
  37134 A=object code to put down
  37137 Store it
  37138 Move to the row
  37139 A=target row
  37142 Store it
  37143 Move to the column
  37144 A=target column
  37147 Store it
  37148 Move to the terrain byte
  37149 A=terrain in the cell
  37152 Store it
  37153 Move to the ammunition byte
  37154 A=ammunition
  37157 Store it
  37158 Restore the counter
  37159 Return
  37160 HL=table pointer
  37163,3 Move to the next entry
  37166 Point at the next entry
  37167 Store the table pointer
  37170 Restore the counter
  37171 Loop back for all 200 entries
  37173 Return
c 37174 Drop the object in use
D 37174 Used by the routine at #R38483 when M is pressed. The unit puts down its object in use in its own cell. It costs a tenth of the unit's maximum action points (rounded). There must be room in the cell (#R37429): fewer than ten objects, and their total bulk with the new object less than 21; otherwise the message 'NO ROOM TO DROP OBJECT' appears and nothing happens (the action points are not spent).
D 37174 The object leaves the inventory (#R37317), the cell's displayed object is chosen again (#R37049), and the unit's tile and burden are updated. Units with bit 1 of their flags set (all the droids) cannot drop or pick up objects.
R 37174 O:A 255 if the object was dropped, 250 if not
  37174 Draw the map window
  37177 IX=address of the unit's record
  37181 Can the unit drop objects (bit 1 of its flags)?
  37185 Return if not
  37186 A=unit's object in use
  37189 Is there one?
  37190 Jump if not
  37192 It is the object to put down
  37195 B=10
  37197 A=unit's maximum action points
  37200 C=a tenth of them
  37203 B=cost
  37204 Can the unit afford it?
  37207 Jump if so
  37209 Show the unit's panel
  37212 Jump forward
  37214 Is there room in the cell?
  37217 Jump if so
  37219 Clear the side panel
  37222 Attribute: bright white ink on black
  37224 Set the print attribute
  37227 Print position: row 0, column 24
  37230 Set the message print position
  37233 Message 22 ("NO ROOM TO DROP OBJECT")
  37235 Print it
  37238 B=255
  37240,12 Pause
  37252 Loop back
  37254 Show the unit's panel
  37257 Jump forward
  37259 IX=address of the unit's record
  37263 A=ammunition in the object in use
  37266 It is the ammunition of the object to put down
  37269 Find the terrain in the unit's cell
  37272 Put the object in the object table
  37275 Collect the objects in the cell
  37278 Choose the object to show
  37281 Take the object out of the inventory
  37284 A=object to show
  37287 Make it the map code under the unit
  37290 A=action points left
  37293 Set the unit's action points
  37296 Change the unit's tile (it now holds nothing)
  37299 Check whether the unit is still burdened
  37302 Show the unit's panel
  37305 Make the 'object dropped' sound (#R42563)
  37311 A=255
  37313 Return
  37314 A=250
  37316 Return
c 37317 Take the object in use out of the inventory
D 37317 Used by the routine at #R37174. Finds the first slot holding the object in use with the same ammunition, empties it, and clears the object in use.
  37317 HL=address of the unit's record
  37320 IX=same
  37324,4 Point at the first slot
  37328 Store the pointer
  37331 B=4 (slots)
  37333 Save the counter
  37334 A=object in use
  37337 HL=pointer
  37340 Is it in this slot?
  37341 Jump if not
  37343 Move to the slot's ammunition
  37344 A=ammunition of the object in use
  37347 Does it match?
  37348 Jump if not
  37350 Empty the ammunition byte
  37352 Back to the object byte
  37353 Empty the slot
  37355 A=0
  37357 No object in use
  37360 No ammunition in use
  37363 Restore the counter
  37364 Return
  37365 HL=pointer
  37368,2 Move to the next slot
  37370 Store the pointer
  37373 Restore the counter
  37374 Loop back for all four slots
  37376 Return
b 37377 Action points left after an action
D 37377 Set by the routine at #R37378.
c 37378 Check whether the current unit can afford an action
D 37378 Used by many routines. If the unit has fewer action points than the cost, the message 'NOT ENOUGH ACTION POINTS' is shown for a moment. Note that the action points are not taken away here: the caller does that afterwards with the value left in #R37377.
R 37378 B Cost in action points
R 37378 IX Address of the unit's record
R 37378 O:37377 Action points left after paying the cost
R 37378 O:F Zero flag set if the unit cannot afford it
  37378 A=unit's action points
  37381 Has it enough?
  37382 Jump if so
  37384 Clear the side panel
  37387 Print position: row 0, column 24
  37390 Set the message print position
  37393 Attribute: bright white ink on black
  37395 Set the print attribute
  37398 Message 1 ("NOT ENOUGH ACTION POINTS")
  37400 Print it
  37403 B=255
  37405,12 Pause
  37417 Loop back
  37419 Set the zero flag (no)
  37420 Return
  37421 A=action points left
  37422 Store them
  37425 A=1
  37427 Reset the zero flag (yes)
  37428 Return
c 37429 Check whether there is room to drop an object
D 37429 Used by the routine at #R37174. There is room if the cell holds fewer than ten objects and their total bulk (byte 9 of each object's record), including the object being dropped, is less than 21.
R 37429 I:37116 Object being dropped
R 37429 O:F Zero flag reset if there is room
  37429 Collect the objects in the cell
  37432 Point at the list
  37435 Set the pointer
  37438 A=0
  37440 Total bulk 0
  37443 Number of objects 0
  37446 B=10 (list entries)
  37448 Save the counter
  37449 HL=pointer
  37452 A=object code
  37453 Is the entry empty?
  37454 Jump if so
  37456 HL=number of objects
  37459 Count this one
  37460 Point IX at the object's record
  37463 A=its bulk
  37466 HL=total bulk
  37469 Add it
  37470 Store the total
  37471 HL=pointer
  37474,2 Move to the next pair
  37476 Store the pointer
  37479 Restore the counter
  37480 Loop back for all ten entries
  37482 A=number of objects
  37485 Are there ten already?
  37487 Jump if so (no room)
  37489 A=object being dropped
  37492 Point IX at its record
  37495 A=its bulk
  37498 HL=total bulk
  37501 Add it
  37502 Is the total 21 or more?
  37504 Jump if so (no room)
  37506 A=255
  37508 Reset the zero flag (room)
  37509 Return
  37510 A=0
  37512 Set the zero flag (no room)
  37513 Return
b 37514 Pick-up list variables
D 37514 Used by the routines at #R37517 and #R37965.
B 37514,1 Number of the next object in the list (1 up)
W 37515,2 List pointer
c 37517 List the objects that can be picked up
D 37517 Used by the routine at #R37965. Shows up to seven of the objects in the unit's cell, numbered from 1, each with its ammunition, and then 'Press1-n' where n is the number of objects.
  37517 Draw the map window
  37520 Attribute: bright cyan ink on black
  37522 Set the print attribute
  37525 Print position: row 0, column 24
  37528 Set the message print position
  37531 Message 24 ("Press1- K=Return")
  37533 Print it
  37536 Point at the list of objects in the cell
  37539 Set the list pointer
  37542 A=1
  37544 Start numbering at 1
  37547 Print position: row 3, column 24
  37550 Store it
  37553 B=7 (at most seven objects)
  37555 Save the counter
  37556 HL=list pointer
  37559 A=object code
  37560 Is the list finished?
  37561 Jump if so
  37563 Point IX at the object's record
  37566 Attribute: bright green ink on black
  37568 Set the print attribute
  37571 HL=print position
  37574 Set the message print position
  37577 Message 23 ("( ):")
  37579 Print it
  37582 HL=print position
  37585,3 One column right (inside the brackets)
  37588 Move the print position one column right
  37589 Set the print position
  37592 HL=number of the object
  37595 A=number
  37596 Count it
  37597 A=digit
  37599 Print it
  37602 HL=list pointer
  37605 Move to the ammunition
  37606 A=ammunition
  37607 HL=print position
  37610,3 Four columns right
  37613 Move the print position four columns right
  37614 Set the print position
  37617 Print the ammunition
  37620 Attribute: bright yellow ink on black
  37622 Set the print attribute
  37625 HL=list pointer
  37628 A=object code
  37629,2 Move to the next pair
  37631 Store the list pointer
  37634 HL=print position
  37637 Move down a row
  37638 Set the message print position
  37641,2 Move down two more rows
  37643 Store the print position
  37646 HL=message print position
  37649 Print the object's name
  37652 Restore the counter
  37653 Loop back for up to seven objects
  37655 Jump forward
  37657 Discard the counter
  37658 Attribute: bright cyan ink on black
  37660 Set the print attribute
  37663 Print position: row 0, column 31 (after 'Press1-')
  37666 Set the print position
  37669 A=number of the next object
  37672 A=digit of the last object's number
  37674 Print it
  37677 Return
c 37678 Take an object out of the object table
D 37678 Used by the routine at #R37965. Removes the first entry for the object in #R37116 with the ammunition in #R37117 at the target cell.
  37678 Point at the object table
  37681 Set the table pointer
  37684 B=200 (entries)
  37686 Save the counter
  37687 HL=table pointer
  37690 A=object code wanted
  37693 Is this it?
  37694 Jump if not
  37696 Move to the row
  37697 A=target row
  37700 Does it match?
  37701 Jump if not
  37703 Move to the column
  37704 A=target column
  37707 Does it match?
  37708 Jump if not
  37710,2 Move to the ammunition
  37712 A=ammunition wanted
  37715 Does it match?
  37716 Jump if not
  37718 HL=table pointer
  37721 Free the entry
  37723 Restore the counter
  37724 Return
  37725 Restore the counter
  37726 HL=table pointer
  37729,3 Move to the next entry
  37732 Point at the next entry
  37733 Store the table pointer
  37736 Loop back for all 200 entries
  37738 Return
b 37739 Total weight carried
D 37739 Set by the routine at #R37804.
c 37740 Check whether the current unit has a free inventory slot
D 37740 Used by the routine at #R37965. If all four slots are full, the message 'YOU ALREADY CARRY FOUR THINGS' is shown for a moment.
R 37740 O:F Zero flag set if all four slots are full
  37740 HL=address of the unit's record
  37743 IX=same
  37747,4 Point at the first slot
  37751 B=4 (slots)
  37753 A=object in the slot
  37754 Is the slot empty?
  37755 Jump if so
  37757,2 Move to the next slot
  37759 Loop back for all four slots
  37761 Clear the side panel
  37764 Attribute: bright white ink on black
  37766 Set the print attribute
  37769 Print position: row 0, column 24
  37772 Set the message print position
  37775 Message 25 ("YOU ALREADY CARRY FOUR THINGS")
  37777 Print it
  37780 B=255
  37782,12 Pause
  37794 Loop back
  37796 Set the zero flag (no free slot)
  37797 Return
  37798 A=255
  37800 Reset the zero flag (a free slot)
  37801 Return
w 37802 Address of the current unit's record
D 37802 Used by many routines.
c 37804 Work out the total weight the current unit carries
D 37804 Used by the routines at #R37853 and #R37888. Adds up the weights (byte 8 of each object's record) of the four carried objects. The object in use is one of them, so it is not counted twice.
R 37804 O:37739 Total weight
R 37804 O:IX Address of the unit's record
  37804 A=0
  37806 Start the total at 0
  37809 HL=address of the unit's record
  37812,4 Point at the first slot
  37816 Store the pointer
  37819 B=4 (slots)
  37821 Save the counter
  37822 HL=pointer
  37825 A=object in the slot
  37826,2 Move to the next slot
  37828 Store the pointer
  37831 Is the slot empty?
  37832 Jump if so
  37834 Point IX at the object's record
  37837 A=its weight
  37840 HL=total weight
  37843 Add it
  37844 Store the total
  37845 Restore the counter
  37846 Loop back for all four slots
  37848 IX=address of the unit's record
  37852 Return
c 37853 Check whether the current unit can lift an object
D 37853 Used by the routine at #R37965. A unit can pick up an object if the total weight it would then carry is less than twice its strength (byte 17 of its record). Above its strength it is burdened (#R37888) but can still carry the load.
R 37853 I:37116 Object to pick up
R 37853 O:F Zero flag set if the unit can lift it
  37853 Work out the total weight carried
  37856 A=object to pick up
  37859 Point IX at its record
  37862 A=its weight
  37865 HL=total weight carried
  37868 Add it
  37869 IX=address of the unit's record
  37873 B=unit's strength
  37876 Double it
  37878 Is the new total less than twice the strength?
  37879 Jump if so
  37881 A=1
  37883 Reset the zero flag (too heavy)
  37884 Return
  37885 Set the zero flag (it can be lifted)
  37886 Return
b 37887 Burdened flag
D 37887 Set by the routine at #R37888. A burdened unit pays double for every move (#R30876).
c 37888 Check whether the current unit is burdened
D 37888 Used by many routines. A unit is burdened if the total weight it carries is at least its strength (byte 17 of its record).
R 37888 O:37887 1 if the unit is burdened, 0 if not
  37888 Work out the total weight carried
  37891 A=total weight
  37894 Is it less than the unit's strength?
  37897 Jump if not
  37899 A=0
  37900 Not burdened
  37903 Return
  37904 A=1
  37906 Burdened
  37909 Return
c 37910 Put the object being picked up into a free inventory slot
D 37910 Used by the routine at #R37965. The object (and its ammunition) goes into the first empty slot and also becomes the object in use.
  37910 HL=address of the unit's record
  37913 IX=same
  37917,4 Point at the first slot
  37921 Store the pointer
  37924 B=4 (slots)
  37926 Save the counter
  37927 HL=pointer
  37930 A=object in the slot
  37931,2 Move to the next slot
  37933 Store the pointer
  37936 Is the slot empty?
  37937 Jump if not
  37939 HL=pointer
  37942 Back to the empty slot's ammunition byte
  37943 A=ammunition of the object
  37946 Store it in the slot
  37947 Make it the ammunition in use
  37950 Back to the empty slot's object byte
  37951 A=object code
  37954 Store it in the slot
  37955 Make it the object in use
  37958 Restore the counter
  37959 Return
  37960 Restore the counter
  37961 Loop back for all four slots
  37963 Return
b 37964 Terrain under the objects being picked up
D 37964 Used by the routine at #R37965.
c 37965 Pick up an object
D 37965 Used by the routine at #R38483 when P is pressed. Lists the objects in the unit's cell (#R37517) and waits for a number key (or K to cancel). Picking up an object:
D 37965 #LIST { needs a free inventory slot (#R37740), } { costs a quarter of the unit's maximum action points (rounded), } { and is refused with 'OBJECT IS TOO HEAVY TO CARRY' if the total weight would reach twice the unit's strength (#R37853). } LIST#
D 37965 The object goes into the inventory and becomes the object in use (#R37910), and leaves the object table (#R37678). The cell then shows the next object chosen by #R37049, or the terrain if no objects are left. Units with bit 1 of their flags set (all the droids) cannot pick up objects.
  37965 IX=address of the unit's record
  37969 Can the unit pick up objects (bit 1 of its flags)?
  37973 Return if not
  37974 Collect the objects in the cell
  37977 A=terrain under them
  37980 Store it
  37983 A=first object
  37986 Are there any?
  37987 Return if not
  37988 Clear the side panel
  37991 List the objects
  37994 Read the keyboard (ROM KEYBOARD routine): A=key code
  37997 Is it 'K'?
  37999 Jump if so
  38002 Is it below '1'?
  38004 Jump back if so
  38006 HL=number after the last object listed
  38009 A=number pressed
  38011 Is it one of the numbers listed?
  38012 Jump back if not
  38014 A=list entry (0 up)
  38015,5 DE=2*entry
  38020 Point at the list
  38023 Point at the chosen pair
  38024 A=object code
  38025 It is the object to pick up
  38028 Move to the ammunition
  38029 A=ammunition
  38030 Store it
  38033 Has the unit a free slot?
  38036 Jump if not
  38039 A=unit's maximum action points
  38042 B=4
  38044 C=a quarter of them
  38047 B=cost
  38048 Can the unit afford it?
  38051 Jump if not
  38054 Can the unit lift the object?
  38057 IX=address of the unit's record
  38061 Jump if so
  38063 Clear the side panel
  38066 Attribute: bright white ink on black
  38068 Set the print attribute
  38071 Print position: row 0, column 24
  38074 Set the message print position
  38077 Message 26 ("OBJECT IS TOO HEAVY TO CARRY")
  38079 Print it
  38082 B=255
  38084,12 Pause
  38096 Loop back
  38098 Jump forward
  38100 Put the object in a free slot and in use
  38103 Check whether the unit is now burdened
  38106 Take the object out of the object table
  38109 Collect the objects left in the cell
  38112 Choose the object to show
  38115 Make the 'object picked up' sound (#R42573)
  38121 IX=address of the unit's record
  38125 A=object to show
  38128 Make it the map code under the unit
  38131 Are there any objects left?
  38132 Jump if so
  38134 A=terrain under the objects
  38137 Make it the map code under the unit
  38140 A=action points left
  38143 Set the unit's action points
  38146 Show the unit's panel
  38149 Change the unit's tile to show the object
  38152 Wait until no key is pressed
  38155 A=255
  38157 Return
c 38158 Check whether the current unit is wounded
D 38158 Used by many routines. A unit is wounded if its constitution (byte 9) is below its wound threshold (byte 10). A wounded unit gets half its action points at the start of each turn (#R24956).
R 38158 O:38182 1 if the unit is wounded, 0 if not
  38158 IX=address of the unit's record
  38162 A=unit's constitution
  38165 Is it below the wound threshold?
  38168 Jump if so
  38170 A=0
  38172 Not wounded
  38175 Return
  38176 A=1
  38178 Wounded
  38181 Return
b 38182 Wounded flag
D 38182 Set by the routine at #R38158.
