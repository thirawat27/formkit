' A tool bar that is wider than its window, keys for the program while a menu is open, and the
' font for other letters.
OPTION _EXPLICIT
'$IMPORT:'formkit'
$CONSOLE
DIM SHARED at AS LONG, shown AS LONG
DIM s AS STRING, r AS STRING, downs AS LONG, i AS LONG
Form "bars", 260, 300
FormFont "builtin"
at = 1
DO WHILE FormOpen
    NextId "menu": s = MenuBar("File:One,Two")
    IF s <> "" THEN _ECHO "menu " + s
    NextId "bar": s = ToolBar("new:New|open:|-|cut:Cut|Paste|-|save:|Print")
    IF s <> "" THEN _ECHO "bar " + s
    IF FormKey("Down") THEN downs = downs + 1: _ECHO "down" + STR$(downs)
    IF FormKey("F5") THEN _ECHO "F5"
    IF FormKey("Ctrl+S") THEN _ECHO "Ctrl+S"
    IF at = 7 AND shown = 0 THEN
        ' a font that is not there takes nothing away
        r = STR$(FormTextWidth("abc"))
        FormSpareFont "no such font.ttf"
        r = r + STR$(FormTextWidth("abc"))
        FormSpareFont ""
        FormText 10, 200, "ら漢 abc ไทย", _RGB32(0, 0, 0)
        _ECHO "font" + r + STR$(FormTextWidth("漢") > 0)
    END IF
    IF FormKey("F9") THEN Done
    shown = shown + 1
    IF shown = 4 THEN OPEN "fk_bars." + LTRIM$(STR$(at)) FOR OUTPUT AS #1: CLOSE #1
LOOP
FOR i = 1 TO at: KILL "fk_bars." + LTRIM$(STR$(i)): NEXT
SYSTEM

' F9 goes on to the next step. The file tells the input script that it is there.
SUB Done
    at = at + 1: shown = -1
    IF at > 7 THEN at = 7: FormClose
END SUB
