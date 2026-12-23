' What is pressed before the window is closed still counts when the program was
' busy and gets the keys and the close together.
'$IMPORT:'formkit'
$CONSOLE
Form "last keys", 300, 200
FormFont "builtin"
DO WHILE FormOpen
    NextAt 10, 10, 200
    s$ = TextBox("", s$)
    IF IsChanged THEN _ECHO "typed " + s$
    IF FormKey("F2") THEN _ECHO "F2"
    IF FormKey("F3") THEN _ECHO "F3"
    IF FormKey("F4") THEN _ECHO "F4"
    frames = frames + 1
    IF frames = 3 THEN
        OPEN "formkit_lastkeys.ready" FOR OUTPUT AS #1: CLOSE #1
        _DELAY 1.5
    END IF
LOOP
KILL "formkit_lastkeys.ready"
SYSTEM
