' Back from a dialog as if no time had passed; dialogs that are left in the middle, a
' message higher than the window, and what a click or a key does at the edge of a list.
'$IMPORT:'formkit'
$CONSOLE
DIM three(1 TO 3) AS STRING, tree(1 TO 60) AS STRING
FOR i = 1 TO 3: three(i) = "a" + STR$(i): NEXT
tree(1) = "Root": FOR i = 2 TO 60: tree(i) = " child" + STR$(i): NEXT
FOR i = 1 TO 60: tall$ = tall$ + "line" + STR$(i) + CHR$(10): NEXT
Form "returns", 400, 400
FormFont "builtin"
node = 1
DO WHILE FormOpen
    NextAt 10, 10, 200
    s$ = TextBox("", s$)
    IF IsChanged THEN _ECHO "typed " + s$
    IF FormKey("F2") THEN MsgBox "m", tall$: _ECHO "told": back = frames + 1
    ' an OK in the middle of a function, called from another dialog
    IF FormKey("F4") THEN
        DO WHILE DialogOpen("Outer", 300, 200)
            IF FormKey("F3") THEN _ECHO "asked " + Ask$(300)
            who$ = TextBox("Name", who$)
        LOOP
        _ECHO "outer closed " + who$
    END IF
    ' and one in the middle of the main loop
    IF FormKey("F7") THEN
        DO WHILE DialogOpen("Short", 300, 200)
            IF PrimaryButton("OK") THEN EXIT DO
        LOOP
        _ECHO "left"
    END IF
    NextAt 10, 60, 200: NextHeight 140
    ticks$ = CheckListBox(three(), 3, ticks$)
    IF IsChanged THEN _ECHO "ticks " + ticks$
    NextAt 10, 210, 200: NextHeight 100
    node = TreeBox(tree(), 60, node)
    IF IsChanged THEN _ECHO "node" + STR$(node)
    ' the chosen row can be seen: its mark is at the left edge
    IF FormKey("F6") THEN
        _SOURCE _DEST: seen = 0
        FOR y = 215 TO 305: IF POINT(12, y) = FormColor("accent") THEN seen = -1
        NEXT
        _ECHO "seen" + STR$(seen)
    END IF
    NextAt 10, 330, 200
    NextEnter "left"
    PanelBox "p", 50
        IF frames > 0 AND back = frames THEN _ECHO "in its place" + STR$(WidgetX = 10)
    PanelEnd
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_returns.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
KILL "formkit_returns.ready"
SYSTEM

FUNCTION Ask$ (w)
    DO WHILE DialogOpen("Inner", w, 150)
        IF PrimaryButton("OK") THEN Ask$ = "yes": EXIT FUNCTION
    LOOP
END FUNCTION
