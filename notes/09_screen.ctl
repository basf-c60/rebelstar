# Printing, the border, tiles and the map window (33464-34023)
b 33464 Screen variables
D 33464 Used by many routines.
B 33464,1 Top row of the map window (0-39)
B 33465,1 Left column of the map window (0-69)
B 33466,1 Tile row in the map window (0-10)
B 33467,1 Tile column in the map window (0-10)
B 33468,1 Print row (0-23)
B 33469,1 Print column (0-31)
B 33470,1 Border attribute
B 33471,1 Print attribute
W 33472,2 Work pointer (used by many routines)
W 33474,48,2 Screen address of the first pixel line of each character row (0-23)
c 33522 Print a character
D 33522 Used by many routines. Copies the eight bytes of a character from the character set that CHARS (23606) points at to the screen and sets its attribute. Both the font and the tiles are drawn this way: each tile is four characters.
R 33522 A Character code
R 33522 I:33468 Print position (row, column)
R 33522 I:33471 Attribute
  33522 Save HL, DE and AF
  33525 DE=print position
  33529 A=column
  33530,2 DE=row
  33532,5 Point at the row's entry in the screen address table
  33537 E=low byte of the address
  33538 Move to the high byte
  33539 D=high byte
  33540,3 HL=column
  33543 HL=screen address of the character cell
  33544 Restore the character code
  33545 Save the screen address
  33546 DE=CHARS
  33550,6 HL=8*character code
  33556 Point at the character's bytes
  33557 DE=screen address
  33558 B=8 (pixel lines)
  33560 A=byte of the character
  33561 Put it on the screen
  33562 Move down a pixel line
  33563 Move to the next byte
  33564 Loop back for all eight
  33566 HL=screen address below the cell
  33567 Back to the last pixel line of the cell
  33568,9 HL=attribute address of the cell
  33577 A=attribute
  33580 Set it
  33581 Restore DE and HL
  33583 Return
b 33584 Border graphics
D 33584 Used by the routine at #R33648. Eight characters: the left and right edges, the top and bottom edges, and the four corners of the border round the map window.
D 33584 #HTML(<img class="tile" src="../images/border.png" alt="The border characters">)
B 33584,64,8
c 33648 Draw the border around the map window
D 33648 Used by the routine at #R24900.
  33648 Save the registers
  33652 Save CHARS
  33658,6 Point CHARS at the border graphics
  33664 A=border attribute
  33667 Make it the print attribute
  33670 B=22 (character rows down each side)
  33672 Save the counter
  33673,3 A=row (1-22)
  33676 H=row
  33677 L=0
  33679 Set the print position (column 0)
  33682,2 Character 1 (the left edge)
  33684 Print it
  33687 Column 23
  33689 Set the print position
  33692,2 Character 3 (the right edge)
  33694 Print it
  33697 Restore the counter
  33698 Loop back for all 22 rows
  33700 B=22 (character columns along the top and bottom)
  33702 Save the counter
  33703,2 A=23-B (unused)
  33705 Subtract the counter
  33706 L=column (22 down to 1)
  33707 H=0 (row 0)
  33709 Set the print position
  33712,2 Character 0 (the top edge)
  33714 Print it
  33717 Row 23
  33719 Set the print position
  33722,2 Character 2 (the bottom edge)
  33724 Print it
  33727 Restore the counter
  33728 Loop back for all 22 columns
  33730,3 Top left corner
  33733 Set the print position
  33736,2 Character 4
  33738 Print it
  33741 Top right corner
  33743 Set the print position
  33746,2 Character 5
  33748 Print it
  33751 Bottom right corner
  33753 Set the print position
  33756,2 Character 7
  33758 Print it
  33761 Bottom left corner
  33763 Set the print position
  33766,2 Character 6
  33768 Print it
  33771,6 Restore CHARS
  33777 Restore the registers
  33781 Return
c 33782 Draw a tile in the map window
D 33782 Used by many routines. Prints characters 0 to 3 of the graphics that CHARS points at as a 2x2 block at a tile position in the map window (tile row r, column c is at character row 2r+1, column 2c+1, inside the border).
R 33782 I:33466 Tile position (row, column)
  33782 HL=tile position
  33785 H=2*column
  33787 Add 1 for the border
  33788 L=2*row
  33790 Add 1 for the border
  33791 Set the print position
  33794 Character 0 (top left)
  33796 Print it
  33799 One column right
  33800 Set the print position
  33803 Character 1 (top right)
  33805 Print it
  33808 One column left
  33809 One row down
  33810 Set the print position
  33813 Character 2 (bottom left)
  33815 Print it
  33818 One column right
  33819 Set the print position
  33822 Character 3 (bottom right)
  33824 Print it
  33827 Return
c 33828 Get the map address of a cell
D 33828 Used by many routines. The map at #R50000 is 80 cells wide and 50 high, one byte per cell.
R 33828 E Row (0-49)
R 33828 D Column (0-79)
R 33828 O:HL 50000+80*row+column
  33828,9 HL=64*row
  33837 A=column
  33838 D=0, so DE=row
  33840 B=16
  33842 Add the row 16 more times (HL=80*row)
  33843 Loop back
  33845 DE=column
  33846 Add it
  33847,3 DE=50000 (the map)
  33850 Add it
  33851 Return
c 33852 Draw the map window
D 33852 Used by many routines. Draws the 11x11 cells of the map whose top left corner is at the window origin (#R33464), a row at a time.
  33852 DE=window origin
  33856 HL=its map address
  33859 Store it
  33862 B=11 (rows)
  33864 Save the counter
  33865,3 A=tile row (0-10)
  33868 Set the tile row
  33871 A=0
  33873 Start at tile column 0
  33876 B=11 (columns)
  33878 Save the counter
  33879 HL=map pointer
  33882 A=map code
  33883 Move to the next cell
  33884 Store the map pointer
  33887 Draw the tile
  33890 HL=tile position
  33893 Move one column right
  33894 Store it
  33897 Restore the counter
  33898 Loop back for all 11 columns
  33900 HL=map pointer
  33903,3 Move to the start of the next row (80-11=69 cells on)
  33906 Point at the start of the next row
  33907 Store the map pointer
  33910 Restore the counter
  33911 Loop back for all 11 rows
  33913 Return
c 33914 Draw the map window a column at a time
D 33914 Used by the routine at #R34502 after the window has scrolled sideways. Draws the same 11x11 cells as #R33852, but column by column.
  33914 DE=window origin
  33918 HL=its map address
  33921 Store it
  33924 B=11 (columns)
  33926 Save the counter
  33927,3 A=tile column (0-10)
  33930 Set the tile column
  33933 A=0
  33935 Start at tile row 0
  33938 B=11 (rows)
  33940 Save the counter
  33941 HL=map pointer
  33944 A=map code
  33945,3 DE=80
  33948 Move down a row
  33949 Store the map pointer
  33952 Draw the tile
  33955 HL=tile position
  33958 Move one row down
  33959 Store it
  33962 Restore the counter
  33963 Loop back for all 11 rows
  33965 HL=map pointer
  33968,3 DE=879 (11 rows less one cell)
  33971 Clear the carry flag
  33972 Move back to the top of the next column
  33974 Store the map pointer
  33977 Restore the counter
  33978 Loop back for all 11 columns
  33980 Return
b 33981 Cursor graphic
D 33981 Used by the routine at #R34556. Four characters: a square bracket in each corner of the tile.
D 33981 #HTML(<img class="tile" src="../images/cursor.png" alt="The cursor">)
B 33981,32,8
b 34013 Cursor variables
D 34013 Used by the cursor and keyboard routines.
B 34013,1 Information shown flag (1 while the cursor cell's information is on the panel)
B 34014,1 Cursor row in the map window (0-10, or a pixel row in fire mode)
B 34015,1 Cursor column in the map window (0-10, or a pixel column in fire mode)
W 34016,2 Address of the cursor graphic
W 34018,2 Previous cursor position
B 34020,1 Key code (from the ROM KEY-SCAN routine)
W 34021,2 Cursor flash timer
B 34023,1 Cursor flash phase
