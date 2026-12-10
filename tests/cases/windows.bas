' Bars, panels, windows of your own and the file dialogs.
'$IMPORT:'formkit'
$CONSOLE
Form "windows", 640, 480
FormFont "builtin"
FormWord "Cancel", "Nope"
page = 1: splitX = 300
DO WHILE FormOpen
    SELECT CASE MenuBar("File:Open=F4")
        CASE "File:Open"
            f$ = OpenBox("Open", "*.fkt")
            _ECHO "open [" + MID$(f$, _INSTRREV(f$, "fk_")) + "]" + STR$(_FILEEXISTS(f$)) + STR$(IsCancelled)
    END SELECT
    t$ = ToolBar("new:New|-|save:|Text")
    IF t$ <> "" THEN _ECHO "tool " + t$
    page = SideBar("home:Home|Other", page, 120)
    IF IsChanged THEN _ECHO "page" + STR$(page)
    StatusBar "one|two"
    IF FormTimer(.05) THEN ticks = ticks + 1
    IF frames = 1 THEN
        RowOf 2
        PanelBox "Left", 100
            Label "x"
            _ECHO "left" + STR$(WidgetX) + STR$(WidgetY) + STR$(WidgetWidth)
        PanelEnd
        PanelBox "Right"
            Label "x"
            _ECHO "right" + STR$(WidgetX) + STR$(WidgetY) + STR$(WidgetWidth) + STR$(SpaceBelow)
        PanelEnd
    END IF
    ColumnAt 140, 100, 150
    ScrollBox 100
    FOR i = 1 TO 10
        IF Button("b" + STR$(i)) THEN _ECHO "button" + STR$(i)
    NEXT
    ScrollEnd
    splitX = SplitBar(splitX, 100, 300, 250, 400)
    IF IsChanged THEN _ECHO "split" + STR$(splitX)

    IF FormKey("F2") THEN
        DO WHILE DialogOpen("Mine", 300, 200)
            who$ = TextBox("Name", who$)
            IF Button("Ask") THEN _ECHO "ask" + STR$(AskBox("Sure", "Really?"))
            IF PrimaryButton("Done") THEN DialogClose
        LOOP
        _ECHO "dialog " + who$
    END IF
    IF FormKey("F3") THEN
        f$ = SaveBox("Save", "fk_a.fkt")
        _ECHO "save [" + MID$(f$, _INSTRREV(f$, "fk_")) + "]" + STR$(IsCancelled)
        IF f$ <> "" THEN OPEN f$ FOR OUTPUT AS #2: PRINT #2, "x": CLOSE #2
    END IF
    IF FormKey("F6") THEN MsgBox "Icon", "With an icon", "warning": _ECHO "told"
    frames = frames + 1
    IF frames = 3 THEN OPEN "formkit_windows.ready" FOR OUTPUT AS #1: CLOSE #1
LOOP
IF ticks > 5 THEN _ECHO "timer"
KILL "fk_a.fkt"
KILL "formkit_windows.ready"
SYSTEM
