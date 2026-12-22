' Shortcuts with the Thai keyboard, and lines and cursor places inside Thai words.
'$IMPORT:'formkit'
$CONSOLE
DIM w AS LONG
Form "thai", 400, 300
FormFont "builtin"
s$ = "one two"
DO WHILE FormOpen
    NextAt 10, 10, 200
    s$ = TextBox("", s$)
    IF IsChanged THEN _ECHO "[" + s$ + "]"
    IF FormKey("Ctrl+S") THEN _ECHO "save"
    IF FormKey("Ctrl+Shift+S") THEN _ECHO "save as"
    IF FormKey("Alt+F") THEN _ECHO "file"
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_thai.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
' a line never starts with a vowel or sign that belongs to the letter before it
FOR w = 24 TO 80 STEP 8
    fkWrap "กำกะกาทำทะทาๆฯ", 1, w
    t$ = ""
    FOR i = 1 TO fkgLineN: t$ = t$ + "/" + MID$("กำกะกาทำทะทาๆฯ", fkgLineA(fkgWrap, i), fkgLineL(fkgWrap, i)): NEXT
    _ECHO t$
NEXT
KILL "formkit_thai.ready"
SYSTEM
