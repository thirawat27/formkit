' formkit_extra: codes, tables and charts of a dataframe, Thai lines between words.
' needs: qbit install formkit codemark dataframe siamtext
OPTION _EXPLICIT
'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
'$IMPORT:'dataframe'
'$IMPORT:'formkit_extra'
$CONSOLE
DIM x AS LONG, df AS LONG, row AS LONG, i AS LONG, thai AS STRING, dots AS LONG
REDIM cells(1 TO 1, 1 TO 1) AS STRING
OPEN "fk_frame.csv" FOR OUTPUT AS #1
PRINT #1, "Month:=,Sales,Costs": PRINT #1, "ม.ค.,12,8": PRINT #1, "ก.พ.,18,": PRINT #1, "Mar,9.5,7"
CLOSE #1
df = DF_ReadCSV("fk_frame.csv")
FrameCells df, cells()
_ECHO FrameHeads(df)
_ECHO FrameSeries(df, "Sales|Costs")
_ECHO FrameSeries(df, "Month:=") + " / " + cells(3, 1) + cells(3, 2) + STR$(UBOUND(cells, 1)) + STR$(UBOUND(cells, 2))
thai = "โปรแกรมคอมพิวเตอร์ต้องอ่านได้สบายตา"
_ECHO STR$(LEN(ThaiText(thai)) > LEN(thai)) + STR$(ThaiText("plain text") = "plain text") + STR$(LEN(ThaiText("")))
Form "ecosystem", 500, 640
FormFont "builtin"
FormTheme "dark"
DO WHILE FormOpen
    x = x + 1
    NextAt 10, 10, 200: QrBox "https://qbnex.dev", "Scan", 200
    _SOURCE _DEST
    ' dark on white in a dark theme too
    IF x = 2 THEN _ECHO "corner" + STR$(_GREEN32(POINT(12, 12))) + STR$(WidgetWidth) + STR$(WidgetHeight > 200)
    NextAt 220, 10, 270: BarcodeBox "885123456789", "ean13", 80
    IF x = 2 THEN
        dots = 0
        FOR i = WidgetX TO WidgetX + WidgetWidth - 2: IF POINT(i, 40) <> POINT(i + 1, 40) THEN dots = dots + 1
        NEXT
        _ECHO "edges of the bars" + STR$(dots)
    END IF
    NextAt 220, 100, 270: BarcodeBox "12", "ean8": NextAt 220, 200, 41: BarcodeBox STRING$(99, "x")
    NextAt 10, 240, 100: QrBox STRING$(9000, "x"), "too much", 90
    IF x = 1 THEN _ECHO "pay" + STR$(PromptPayBox("081-234-5678", 120)) + STR$(PromptPayBox("123", 5)) + STR$(PromptPayBox("081-234-5678", -5)) + STR$(PromptPayBox("081-234-5678", 120, 0, "120 baht"))
    NextAt 10, 360, 480, 120: row = DataBox(FrameHeads(df), cells(), DF_Rows(df), row, "sort")
    NextAt 10, 490, 480, 140: FrameChart "bar", df, "Sales", "Sales|Costs"
    IF x = 3 THEN FormClose
LOOP
KILL "fk_frame.csv"
SYSTEM
