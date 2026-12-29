# The human player's turn and unit movement (30646-31154)
c 30646 Play the Raiders' turn
D 30646 Used by the routine at #R24956. The player moves the cursor around the map (#R34024) and presses a key:
D 30646 #TABLE(default) { =h Key | =h Action } { 0 | End the turn } { J | Centre the map window on the cursor (#R36121) } { N | Select the next unit with action points left (#R35943) } { I | Show information about the unit under the cursor (#R42066) } { S | Select the unit under the cursor and control it (#R30694) } TABLE#
D 30646 Cursor movement (Q, W, E, A, D, Z, X and C) is handled inside #R34024.
  30646 Wait for a key, moving the cursor if a direction key is pressed
  30649 A=key code
  30652 Is it '0' (end the turn)?
  30654 Jump if so
  30656 Is it 'J' (centre)?
  30658 Centre the map window on the cursor if so
  30661 A=key code
  30664 Is it 'N' (next unit)?
  30666 Select the next unit if so
  30669 A=key code
  30672 Is it 'I' (information)?
  30674 Show information about the unit under the cursor if so
  30677 A=key code
  30680 Is it 'S' (select)?
  30682 Select the unit under the cursor if so
  30685 Jump back for the next key
  30687 Make the 'key accepted' sound
  30690 Call it to end the turn
  30693 Return
c 30694 Select and control the unit under the cursor
D 30694 Used by the routine at #R30646 when S is pressed. Nothing happens unless the cursor is on a unit of the player's side with action points left, which has not set opportunity fire this turn (bit 7 of its flags) and has not been deactivated by a droid key (bit 4).
D 30694 The selected unit's panel is shown and the unit is controlled by #R38483 until it has no action points left, is killed, or the player presses K. While the unit is selected it flashes: it is drawn for a while and then blanked out for a while.
D 30694 If the unit holds a cup of coffee and has all its action points, the player is first asked whether it should drink it (#R42321).
  30694 A=map code under the cursor
  30697 Is it a unit?
  30699 Return if not
  30700 Is it a unit of the current side with action points left?
  30703 Return if not
  30704 A=unit code
  30707 Make it the current unit
  30710 Point IX at the unit's record
  30713 Store the address of its record
  30717 Has the unit set opportunity fire?
  30721 Return if so
  30722 Has the unit been deactivated by a droid key?
  30726 Return if so
  30727 Centre the map window on the cursor
  30730 Make the 'unit selected' sound (#R42729)
  30736 Offer the unit a drink if it holds a cup of coffee
  30739 Check whether the unit is burdened
  30742 Check whether the unit is wounded
  30745 Show the unit's panel
  30748 Remember the cursor position and the unit's map address
  30751 Remember the unit's position and action points
  30754 Draw the map window
  30757 B=80 (delay loop: show the unit for a while)
  30759 Save the counter
  30760 Read a key and carry out the unit's action
  30763 Remember the cursor position and the unit's map address
  30766 Jump if the action ended the unit's control
  30768 IX=address of the unit's record
  30772 Has the unit set opportunity fire?
  30776 Jump if so
  30778 Pause
  30781 Restore the counter
  30782 Loop back
  30784 A=0 (black ink on black paper)
  30786 Set the print attribute
  30789,6 Point CHARS at the blank floor tile (#R55535)
  30795 HL=cursor position
  30798 Make it the tile position
  30801 Blank out the unit
  30804 B=40 (delay loop: keep it blank for a while)
  30806 Save the counter
  30807 Read a key and carry out the unit's action
  30810 Remember the cursor position and the unit's map address
  30813 Jump if the action ended the unit's control
  30815 IX=address of the unit's record
  30819 Has the unit set opportunity fire?
  30823 Jump if so
  30825 Pause
  30828 Restore the counter
  30829 Loop back
  30831 Jump back to show the unit again
  30833 Discard the counter
  30834 IX=address of the unit's record
  30838 A=unit's action points
  30841 Is there just 1 left?
  30843 Jump if not
  30845 A=0
  30847 Throw away the last action point (nothing costs only 1)
  30850 Draw the map window, and continue into #R30853
c 30853 Show the cursor information and the turn controls
D 30853 Used by the routines at #R24956, #R35943 and #R42066. The routine at #R30694 also runs on into it when a unit's control ends. Prints the panel labels and the turn controls (message 4) on the right of the screen, and what is under the cursor.
  30853 Print the cursor information panel labels
  30856 Attribute: cyan ink on black
  30858 Set the print attribute
  30861 Print position: row 17, column 24
  30864 Set the message print position
  30867 Print message 4 (the turn controls: "S=SELECT 0=END TURN N=NEXT UNIT I=INFO J=CENTRE")
  30869 Print it
  30872 Show what is under the cursor
  30875 Return
c 30876 Check whether the current unit can move to a cell
D 30876 Used by the routines at #R26258 and #R38583. Works out whether the current unit can move into the target cell (#R35804) and how many action points it would cost.
D 30876 #TABLE(default) { =h Status | =h Meaning } { 0 | The cell holds an enemy unit (the move becomes a melee attack) } { 1 | The terrain is impassable for this unit's movement class } { 2 | Not enough action points } { 3 | The cell holds an enemy, but the unit is standing on another unit, so it cannot attack } { 4 | The cell holds a friendly unit and the two together are too large to squeeze past each other } { 5 | The move is possible } TABLE#
D 30876 The cost is the terrain's movement cost for the unit's movement class (from the terrain record, #R62440), plus the obstruction of the object shown in the cell if there are objects there (#R35811), plus 1 for a diagonal move. The total is doubled if the unit is burdened (#R37888). A friendly unit in the way does not block the move if the two units' sizes add up to less than 21; the cost is then worked out for the terrain under the friendly unit.
R 30876 I:35804 Row and column of the target cell
R 30876 I:34192 1 for a diagonal move
R 30876 O:35808 Movement cost
R 30876 O:35809 Movement status
  30876 A=0
  30878 Start with a cost of 0
  30881 DE=target cell
  30885 HL=map address of the target cell
  30888 Store it
  30891 A=map code there
  30892 Store it
  30895 Is it a unit?
  30897 Jump if not
  30899 Point IX at the unit's record
  30902 A=unit's side
  30905 HL=side whose turn it is
  30908 Is it a friendly unit?
  30909 Jump if so
  30911 A=0
  30913 Status 0: attack the enemy
  30916 IX=address of the current unit's record
  30920 A=map code under the current unit
  30923 Is the current unit standing on another unit?
  30925 Return if not
  30926 A=3
  30928 Status 3: no attack from on top of another unit
  30931 Return
  30932 A=map code under the friendly unit
  30935 Use that as the map code of the target cell
  30938 B=friendly unit's size
  30941 IX=address of the current unit's record
  30945 A=current unit's size
  30948 Add the friendly unit's size
  30949 Is the total less than 21?
  30951 Jump if so
  30953 A=4
  30955 Status 4: too large to squeeze past
  30958 Return
  30959 A=map code of the target cell
  30962 Is it an object?
  30964 Jump if not
  30966 Point IX at the object's record
  30969 A=object's obstruction
  30972 Start the cost with it
  30975 Collect the objects in the cell
  30978 A=terrain under the objects
  30981 Use that as the map code of the target cell
  30984 A=map code of the target cell
  30987 Point IY at its terrain record
  30990 IX=address of the current unit's record
  30994 A=unit's movement class
  30997,3 DE=movement class
  31000 Point IY at the movement cost for that class
  31002 A=movement cost
  31005 Is it 255 (impassable)?
  31007 Jump if not
  31009 A=1
  31011 Status 1: impassable
  31014 Return
  31015 HL=cost so far
  31018 Add the movement cost
  31019 Store the cost
  31020 A=diagonal move flag
  31023 Is this a diagonal move?
  31024 Jump if not
  31026 Add 1 for a diagonal move
  31027 A=burdened flag
  31030 Is the unit burdened?
  31031 Jump if not
  31033 Double the cost
  31035 A=unit's action points
  31038 Has the unit enough?
  31039 Jump if so
  31041 A=2
  31043 Status 2: not enough action points
  31046 Return
  31047 A=5
  31049 Status 5: the move is possible
  31052 Return
c 31053 Move the current unit to the target cell
D 31053 Used by the routine at #R38583 after #R30876 has found that the move is possible. Takes away the cost, moves the unit on the map and plays the footstep sound. A unit left with fewer than 2 action points loses them; if it then stands on another unit it is put back where it was before the move (#R36194).
R 31053 O:F Zero flag set if the unit's control should continue (it has action points and is alive)
  31053 IX=address of the current unit's record
  31057 A=unit's action points
  31060 HL=movement cost
  31063 Take it away
  31064 Store the action points left
  31067 A=action points spent this turn
  31070 HL=movement cost
  31073 Add the cost
  31074 Store it
  31077 HL=map address of the unit's old cell
  31080 A=map code under the unit
  31083 Put it back in the old cell
  31084 HL=map address of the new cell
  31087 A=map code there
  31088 Remember it as the map code under the unit
  31091 A=unit code
  31094 Put the unit in the new cell
  31095 Centre the map window on the unit
  31098 Make the footstep sound (#R42483)
  31104 A=unit's action points
  31107 Are there 2 or more left?
  31109 Jump if so
  31111 A=0
  31113 Take away the last action point
  31116 A=map code under the unit
  31119 Is the unit standing on another unit?
  31121 If so, put it back where it was before the move
  31124,3 Three NOPs: something has been taken out here
  31127 A=1
  31129 Reset the zero flag (end the unit's control)
  31130 Return
  31131 Remember the cursor position and the unit's map address
  31134 A=map code under the unit
  31137 Is the unit standing on another unit?
  31139 Jump if so
  31141 Remember the unit's position and action points
  31144,3 Three more NOPs
  31147 A=unit's constitution
  31150 Is the unit dead?
  31151 Jump if so
  31153 Set the zero flag (carry on controlling the unit)
  31154 Return
