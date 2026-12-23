' Layout, colours and styles, looked at through the pixels on the window.
OPTION _EXPLICIT
'$IMPORT:'formkit'
$CONSOLE
DIM x AS LONG, y AS LONG, i AS LONG, t AS STRING, title AS STRING, b AS LONG, ink AS _UNSIGNED LONG, was AS STRING, white AS LONG
Form "looks", 400, 300
FormFont "builtin"
FormStyle "Button", "fill:#F80 text:white border:none round:0"
FormStyle "button", "width:80"
DO WHILE FormOpen
    x = x + 1
    ColumnAt 10, 10, 200
    b = Button("One"): Tell "one"
    NextStyle "fill:#00FF00"
    b = Button("Two"): Tell "two"
    b = Button("Three"): Tell "three"
    RowOf 2
    NextWidth 0
    b = CheckBox("a", 0): Tell "left"
    b = CheckBox("b", 0): Tell "right"
    Label "under": Tell "label"
    SameLine
    Label "beside": Tell "beside"
    FormSetColor "accent", _RGB32(1, 2, 3)
    _ECHO HEX$(FormColor("accent")) + " " + HEX$(FormColor("ink"))
    FormTheme "dark"
    _ECHO HEX$(FormColor("back"))
    FormTheme "light"
    _ECHO STR$(FormTextWidth("12345"))
    ' the theme and its accent in one, also from a LONG, where white is -1
    was = HEX$(FormColor("accent"))
    FormTheme "dark", _RGB32(77, 208, 190)
    _ECHO HEX$(FormColor("back")) + " " + HEX$(FormColor("accent"))
    white = _RGB32(255, 255, 255)
    FormTheme "light", white
    _ECHO HEX$(FormColor("back")) + " " + HEX$(FormColor("accent"))
    FormTheme "light"
    _ECHO "as it was" + STR$(HEX$(FormColor("accent")) = was)
    FormClose
LOOP
_ECHO "closed" + STR$(x)
SYSTEM

SUB Tell (which AS STRING)
    DIM p AS _UNSIGNED LONG
    _SOURCE _DEST
    p = POINT(WidgetX + 2, WidgetY + 4)
    _ECHO which + STR$(WidgetX) + STR$(WidgetY) + STR$(WidgetWidth) + STR$(WidgetHeight) + " " + HEX$(p)
END SUB
