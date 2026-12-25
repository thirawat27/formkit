' Grids, rows with shares, flowing rows and the sides of a column.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM b AS LONG, i AS LONG, x AS LONG
Form "layouts", 420, 600
FormFont "builtin"
DO WHILE FormOpen
    x = x + 1
    IF x = 1 THEN
        ColumnAt 10, 10, 330
        _ECHO "grid": LayoutGap 10
        GridOf 3, 30
        FOR i = 1 TO 2: b = Button("g"): Tell: NEXT
        NextSpan 2: b = Button("wide"): Tell
        NextSpan 1, 2: b = Button("high"): Tell
        NextSpan 99: b = Button("too wide"): Tell
        GridEnd
        b = Button("under"): Tell
        _ECHO "shares"
        RowWidths "50 *40-60 2* *": FOR i = 1 TO 4: b = Button("r"): Tell: NEXT
        RowWidths "25% *": FOR i = 1 TO 2: b = Button("r"): Tell: NEXT
        RowWidths "": b = Button("no widths"): Tell
        _ECHO "flow"
        FlowRow: FOR i = 1 TO 4: NextWidth 100: b = Button("f"): Tell: NEXT: FlowEnd
        _ECHO "sides"
        AlignItems "center": b = Button("mid"): Tell
        AlignItems "right": b = Button("end"): Tell
        AlignItems "left": b = Button("left"): Tell
        _ECHO "room" + STR$(RoomWidth) + STR$(BreakAt("100|200|400")) + STR$(BreakAt("")) + STR$(BreakAt("500"))
        GridFit 100: b = Button("fit"): Tell: GridEnd
        GridOf 0: b = Button("none"): Tell: GridEnd: GridEnd
        NextState "error", "This is wrong and the message is a long one, so that it has two lines"
        b = Button("state"): Tell
        b = Button("after"): Tell
        FormClose
    END IF
LOOP
SYSTEM

SUB Tell
    _ECHO STR$(WidgetX) + STR$(WidgetY) + STR$(WidgetWidth) + STR$(WidgetHeight)
END SUB
