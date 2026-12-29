' Ticked lists, trees, grids, dates, colours, masks and suggestions.
'$IMPORT:'formkit'
$CONSOLE
DIM jobs(1 TO 3) AS STRING, tree(0 TO 4) AS STRING, cells(1 TO 3, 1 TO 3) AS STRING, ink AS _UNSIGNED LONG
FOR i = 1 TO 3: jobs(i) = "job" + STR$(i): NEXT
tree(0) = "A": tree(1) = " B": tree(2) = "  C": tree(3) = " D": tree(4) = "E"
FOR i = 1 TO 3: FOR j = 1 TO 3: cells(i, j) = CHR$(64 + i) + CHR$(48 + j): NEXT: NEXT
Form "controls", 640, 520
FormFont "builtin"
node = -1: day$ = "2024-02-28": ink = _RGB32(255, 255, 255)
DO WHILE FormOpen
    NextAt 10, 10, 200: NextHeight 100
    ticks$ = CheckListBox(jobs(), 3, ticks$)
    IF IsChanged THEN _ECHO "ticks " + ticks$
    NextAt 220, 10, 200: NextHeight 200
    node = TreeBox(tree(), 5, node)
    IF IsChanged THEN _ECHO "node" + STR$(node)
    NextAt 10, 230, 300: NextHeight 150
    row = GridBox("One|Two|Fixed!", cells(), 3, row)
    IF IsChanged THEN _ECHO "grid" + STR$(row) + STR$(GridColumn) + " " + cells(1, 1) + " " + cells(1, 2) + " " + cells(1, 3) + " " + cells(2, 1) + " " + cells(2, 2)
    NextAt 430, 10, 200
    day$ = DateBox("", day$)
    IF IsChanged THEN _ECHO "day " + day$
    NextAt 430, 60, 200
    ink = ColorBox("", ink)
    IF IsChanged THEN _ECHO "ink " + HEX$(ink)
    NextAt 430, 110, 200
    NextMask "(###) AA-#": NextId "mask"
    m$ = TextBox("", m$)
    IF IsChanged THEN
        _ECHO "mask " + m$
        masks = masks + 1 ' the next key waits for this file: two in one frame would be one change
        OPEN "formkit_controls.mask" + LTRIM$(STR$(masks)) FOR OUTPUT AS #1: CLOSE #1
    END IF
    NextAt 430, 160, 200
    NextList "Apple|Apricot|Banana": NextId "fruit"
    f$ = TextBox("", f$)
    IF IsChanged THEN _ECHO "fruit " + f$
    NextAt 330, 230, 100
    IF Button("Menu") THEN _ECHO "never"
    pick$ = PopupMenu("Cut|-|Delete=Del")
    IF pick$ <> "" THEN _ECHO "popup " + pick$
    NextAt 330, 280
    IF LinkText("link") THEN _ECHO "link"
    NextAt 330, 320, 200
    IF ExpandBox("more", more) <> more THEN more = NOT more: _ECHO "more" + STR$(more)
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_controls.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_controls.ready"
FOR i = 1 TO masks: KILL "formkit_controls.mask" + LTRIM$(STR$(i)): NEXT
SYSTEM
