'===============================================================================
' formkit_frames ('$IMPORT:'formkit_frames')
'===============================================================================
' A dataframe in the tables and charts of formkit:
'
'   df& = DF_ReadCsv("sales.csv")
'   FrameCells df&, cells$()
'   row = TableBox(FrameHeads(df&), cells$(), DF_Rows(df&), row)
'
' Names that start with fkx are the module's own and may change.
'===============================================================================

'$IMPORT:'formkit'
'$IMPORT:'dataframe'

' The headings of all columns for TableBox and DataBox; numbers stand on the right.
FUNCTION FrameHeads$ (df AS LONG)
    DIM i AS LONG, one AS STRING, r AS STRING
    ' rows and columns of a dataframe are counted from 0
    FOR i = 0 TO DF_Cols&(df) - 1
        one = DF_Name$(df, i)
        IF i > 0 THEN r = r + "|"
        ' these letters have a meaning in a heading
        r = r + fkSwapChar$(fkSwapChar$(fkSwapChar$(one, "|", " "), ":", " "), "=", " ")
        IF fkxIsNumber%(df, one) THEN r = r + ">"
    NEXT
    FrameHeads$ = r
END FUNCTION

' Copies a dataframe into cells$(), which is made as big as needed. Do it once, and again
' after the dataframe changed: not in every frame.
SUB FrameCells (df AS LONG, cells() AS STRING)
    DIM i AS LONG, j AS LONG, one AS STRING
    REDIM cells(1 TO fkMost&(DF_Rows&(df), 1), 1 TO fkMost&(DF_Cols&(df), 1)) AS STRING
    FOR j = 1 TO DF_Cols&(df)
        one = DF_Name$(df, j - 1)
        FOR i = 1 TO DF_Rows&(df): cells(i, j) = DF_GetText$(df, i - 1, one): NEXT
    NEXT
END SUB

' Columns as the values of ChartBox: FrameSeries(df&, "Sales|Costs") is
' "Sales:12|18|9;Costs:8|9|7". One name alone gives only the list, for labels too.
FUNCTION FrameSeries$ (df AS LONG, columns AS STRING)
    DIM i AS LONG, j AS LONG, n AS LONG, one AS STRING, r AS STRING, item AS STRING
    n = fkCount&(columns)
    FOR i = 1 TO n
        one = fkItem$(columns, i)
        IF i > 1 THEN r = r + ";"
        IF n > 1 THEN r = r + fkSwapChar$(fkSwapChar$(one, ":", " "), ";", " ") + ":"
        FOR j = 0 TO DF_Rows&(df) - 1
            item = fkSwapChar$(fkSwapChar$(DF_GetText$(df, j, one), "|", " "), ";", " ")
            ' a missing number is 0, so that the others keep their places
            IF item = "" THEN IF fkxIsNumber%(df, one) THEN item = "0"
            IF j > 0 THEN r = r + "|"
            r = r + item
        NEXT
    NEXT
    FrameSeries$ = r
END FUNCTION

' A chart of a dataframe: labels is the column under the axis, columns those that are drawn.
'   FrameChart "bar", df&, "Month", "Sales|Costs"
SUB FrameChart (kind AS STRING, df AS LONG, labels AS STRING, columns AS STRING)
    ChartBox kind, FrameSeries$(df, labels), FrameSeries$(df, columns)
END SUB

FUNCTION fkxIsNumber% (df AS LONG, column AS STRING)
    DIM t AS STRING
    t = LCASE$(DF_Type$(df, column))
    fkxIsNumber% = (t <> "" AND t <> "text" AND t <> "string")
END FUNCTION
