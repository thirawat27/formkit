' The newer buttons and choices, with the keyboard, the mouse, disabled and with bad values.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM SHARED at AS LONG, shown AS LONG
DIM i AS LONG, v AS LONG, s AS STRING, r AS STRING, chips AS STRING, stars AS LONG, page AS LONG, d AS LONG
Form "choices", 460, 300
FormFont "builtin"
at = 1: chips = "red|green|blue": v = 1: stars = 2: page = 3
DO WHILE FormOpen
    NextAt 20, 20, 300: NextId "w" + LTRIM$(STR$(at))
    SELECT CASE at
        CASE 1: IF IconButton("star", "Best") THEN _ECHO "icon"
        CASE 2: v = ToggleButton("Bold", v): Tell "toggle" + STR$(v)
        CASE 3: v = SegmentBar("Day|Week|Month", v): Tell "segment" + STR$(v)
        CASE 4: s = ButtonGroup("Cut|Copy|Paste"): IF s <> "" THEN _ECHO "group " + s
        CASE 5: s = SplitButton("Save", "Save as...|Export"): IF s <> "" THEN _ECHO "split " + s
        CASE 6: s = DropButton("More", "One|[x]Two|-|Sub{Three;Four}"): IF s <> "" THEN _ECHO "drop " + s
        CASE 7: chips = ChipBox(chips): Tell "chips " + chips + STR$(ClosedItem)
        CASE 8: stars = RatingBox("Stars", stars): Tell "stars" + STR$(stars)
        CASE 9: page = PageBar(page, 9): Tell "page" + STR$(page)
        CASE 10: s = STR$(StepBar("One|Two|Three", 3)): Tell "step" + s
        CASE 11: d = CrumbBar("Home|Docs|File"): IF d THEN _ECHO "crumb" + STR$(d)
        CASE 12: NextDisabled: v = SegmentBar("Day|Week|Month", v): Tell "no"
        CASE 13
            ' values and lists that are not there
            r = STR$(SegmentBar("", 5)) + STR$(SegmentBar("a|b", 99)) + STR$(RatingBox("", -4)) + STR$(PageBar(50, 0)) + STR$(StepBar("", 2)) + STR$(CrumbBar(""))
            r = r + ButtonGroup("") + ChipBox("") + SplitButton("", "") + DropButton("", "")
            IF shown = 0 THEN _ECHO "bad" + r
    END SELECT
    IF shown = 0 THEN SetFocus
    IF FormKey("F9") THEN Done
    shown = shown + 1
    IF shown = 4 THEN OPEN "fk_choices." + LTRIM$(STR$(at)) FOR OUTPUT AS #1: CLOSE #1
LOOP
FOR i = 1 TO at: KILL "fk_choices." + LTRIM$(STR$(i)): NEXT
SYSTEM

' One widget after the other has the keyboard; F9 goes on. The file tells the input script
' that the next one is there.
SUB Done
    at = at + 1: shown = -1
    IF at > 13 THEN at = 13: FormClose
END SUB

SUB Tell (text AS STRING)
    IF IsChanged THEN _ECHO text
END SUB
