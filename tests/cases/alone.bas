' formkit_extra works without another import, and gets no name of formkit_more in the way.
OPTION _EXPLICIT
'$IMPORT:'formkit_extra'
$CONSOLE
DIM x AS LONG, df AS LONG
REDIM cells(1 TO 1, 1 TO 1) AS STRING
df = DF_ParseCSV("Month,Sales" + CHR$(10) + "Jan,12" + CHR$(10) + "Feb,18")
FrameCells df, cells()
_ECHO FrameHeads(df) + STR$(LEN(ThaiText("กินข้าว")) > LEN("กินข้าว"))
Form "alone", 300, 400
FormFont "builtin"
DO WHILE FormOpen
    x = x + 1
    NextAt 10, 10, 200: QrBox "https://qbnex.dev", "", 200
    IF x = 2 THEN _SOURCE _DEST: _ECHO "white" + STR$(_GREEN32(POINT(12, 12))) + STR$(WidgetWidth)
    NextAt 10, 230, 280, 140: BarcodeBox "12345", "code128"
    IF x = 3 THEN FormClose
LOOP
SYSTEM
