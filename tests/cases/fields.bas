' The newer fields, with the keyboard, the mouse, disabled and with bad values.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM SHARED at AS LONG, shown AS LONG
DIM SHARED last AS STRING
DIM i AS LONG, s AS STRING, r AS STRING, x AS DOUBLE, n AS LONG, ink AS _UNSIGNED LONG
Form "fields", 460, 420
FormFont "builtin"
FormTheme "light"
at = 1
DO WHILE FormOpen
    NextAt 20, 20, 300: NextId "w" + LTRIM$(STR$(at))
    IF shown = 0 THEN s = ""
    SELECT CASE at
        CASE 1: s = SearchBox("", s): last = "search [" + s + "]": IF s = "ab" AND IsChanged THEN _ECHO "found"
        CASE 2: s = PasswordBox("Password", s): last = "password [" + s + "]"
        CASE 3: s = TagBox("Tags", s): Tell "tags [" + s + "]"
        CASE 4: s = MultiComboBox("Days", "Mon|Tue|Wed", s): Tell "days " + s
        CASE 5: n = FindComboBox("Fruit", "Apple|Mango|มะม่วง|Melon", n): Tell "fruit" + STR$(n)
        CASE 6: IF shown = 0 THEN s = "23:55"
            s = TimeBox("At", s): Tell "time " + s
        CASE 7: IF shown = 0 THEN s = "2026-04-10|2026-04-12"
            s = DateRangeBox("Days", s): Tell "days " + s
        CASE 8: IF shown = 0 THEN s = "20|80"
            s = RangeBar("Price", s, 0, 100, 10): Tell "range " + s
        CASE 9: IF shown = 0 THEN x = 5
            NextHeight 150: x = TallSlider("High", x, 0, 10): Tell "tall" + STR$(x)
        CASE 10: x = KnobBox("Turn", x, 0, 10): Tell "knob" + STR$(x)
        CASE 11: s = PinBox("Code", s, 4): IF IsEntered THEN _ECHO "pin [" + s + "]"
        CASE 12: IF shown = 0 THEN ink = _RGB32(255, 0, 0)
            ink = ColorPicker("Ink", ink): Tell "ink " + HEX$(ink)
        CASE 13: NextGrow 4: s = TextArea("Notes", s): last = "notes" + STR$(LEN(s)) + STR$(WidgetHeight)
        CASE 14: NextState "error", "Too short": s = TextBox("Name", s): last = "name [" + s + "]"
        CASE 15: NextDisabled: s = TagBox("Tags", s): Tell "no"
            NextAt 20, 100, 300: NextDisabled: s = PinBox("Code", s, 4): Tell "no"
        CASE 16
            ' values that make no sense
            IF shown = 0 THEN
                r = TimeBox("", "99:99") + "/" + DateRangeBox("", "2026-13-01|x") + "/" + RangeBar("", "90|10", 0, 100) + "/" + RangeBar("", "", 5, 5)
                r = r + "/" + STR$(TallSlider("", 99, 0, 10)) + STR$(KnobBox("", -9, 0, 10)) + "/" + PinBox("", "12345678", 4) + "/" + MultiComboBox("", "", "111")
                r = r + STR$(FindComboBox("", "a|b", 77)) + "/" + TagBox("", "||") + "/" + FileField("", "no such file") + DropArea("Drop")
                _ECHO r
            END IF
    END SELECT
    IF shown = 0 THEN SetFocus
    IF FormKey("F9") THEN Done
    shown = shown + 1
    IF shown = 4 THEN OPEN "fk_fields." + LTRIM$(STR$(at)) FOR OUTPUT AS #1: CLOSE #1
LOOP
FOR i = 1 TO at: KILL "fk_fields." + LTRIM$(STR$(i)): NEXT
SYSTEM

' One widget after the other has the keyboard; F9 goes on. The file tells the input script
' that the next one is there.
SUB Done
    IF last <> "" THEN _ECHO last: last = ""
    at = at + 1: shown = -1
    IF at > 16 THEN at = 16: FormClose
END SUB

SUB Tell (text AS STRING)
    IF IsChanged THEN _ECHO text
END SUB
