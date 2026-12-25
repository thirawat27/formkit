' Themes, measures, classes, states and widgets by their id.
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
$CONSOLE
DIM x AS LONG, b AS LONG, i AS LONG, t AS STRING, back AS STRING, list AS STRING
Form "themes", 400, 500
FormFont "builtin"
FormTheme "light"
FormStyle "button", "fill:#112233 border:none round:0"
FormStyle "#pay", "fill:#00AA00"
FormClass "danger", "fill:#AA0000 hover.fill:#FF0000 off.fill:#777777"
FormClass "wide", "width:150"
DO WHILE FormOpen
    x = x + 1
    IF x = 1 THEN
        ColumnAt 10, 10, 300
        b = Button("Plain"): Tell "plain"
        NextId "pay": b = Button("Pay"): Tell "by id"
        NextClass "danger wide": b = Button("Delete"): Tell "two classes"
        NextClass "danger": NextDisabled: b = Button("Off"): Tell "disabled"
        NextStyle "class:danger fill:#0000AA": b = Button("Own"): Tell "own style wins"
        NextClass "nobody": b = Button("None"): Tell "unknown class"
        NextStyle "padding:20 size:30 color:??? hover. :: fill:": b = Button("Odd"): Tell "odd words"
        ' every theme has colours of its own
        list = "light|dark|paper|forest|ocean|rose|night|coal|contrast"
        FOR i = 1 TO ItemCount(list)
            FormTheme ItemOf(list, i)
            IF INSTR(t, HEX$(FormColor("back")) + HEX$(FormColor("accent"))) THEN _ECHO "twice " + ItemOf(list, i)
            t = t + HEX$(FormColor("back")) + HEX$(FormColor("accent")) + " "
        NEXT
        ' measures
        FormTheme "light"
        _ECHO "height" + STR$(FormSize("height"))
        FormDensity "compact": _ECHO "compact" + STR$(FormSize("height"))
        FormDensity "roomy": _ECHO "roomy" + STR$(FormSize("height"))
        FormSetSize "height", 40: _ECHO "set" + STR$(FormSize("height"))
        FormSetSize "height", -5: FormSetSize "nothing", 3: _ECHO "odd" + STR$(FormSize("height") > 0) + STR$(FormSize("nothing"))
        FormDensity "normal"
        ' a theme as text goes there and back
        FormSetColor "accent", _RGB32(1, 2, 3): FormSetSize "gap", 21
        back = FormThemeText
        FormTheme "dark": FormDensity "compact"
        _ECHO "set" + STR$(FormSetTheme(back)) + " " + HEX$(FormColor("accent")) + STR$(FormSize("gap")) + STR$(FormThemeText = back)
        ' also through a file
        _ECHO "save" + STR$(FormSaveTheme("fk_theme.txt"))
        FormTheme "dark"
        _ECHO "load" + STR$(FormLoadTheme("fk_theme.txt")) + STR$(FormThemeText = back)
        _ECHO "no file" + STR$(FormLoadTheme("fk_nothing.txt")) + STR$(FormSaveTheme("no/such/folder/x.txt")) + STR$(FormThemeText = back)
        _ECHO "nonsense" + STR$(FormSetTheme("hello" + CHR$(10) + "accent = purple-ish" + CHR$(10) + CHR$(0) + CHR$(255) + "===")) + " " + HEX$(FormColor("accent"))
        _ECHO "empty" + STR$(FormSetTheme("")) + STR$(FormThemeText = back)
        _ECHO "lists" + STR$(ItemCount("")) + STR$(ItemCount("a")) + STR$(ItemCount("a||b")) + "[" + ItemOf("a|b", 0) + ItemOf("a|b", 9) + "]"
        FormClose
    END IF
LOOP
KILL "fk_theme.txt"
SYSTEM

SUB Tell (which AS STRING)
    _SOURCE _DEST
    _ECHO which + STR$(WidgetWidth) + STR$(WidgetHeight) + " " + HEX$(POINT(WidgetX + 2, WidgetY + 4))
END SUB
