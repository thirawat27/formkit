'===============================================================================
' formkit_thai ('$IMPORT:'formkit_thai')
'===============================================================================
' Thai lines that end between words, for formkit, with the words of siamtext:
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_thai'
'   Paragraph ThaiText("...")
'
' Names that start with fkx are the module's own and may change.
'===============================================================================

'$IMPORT:'formkit'
'$IMPORT:'siamtext_words'

' the texts that ThaiText was asked for last, as they were and with their marks
DIM SHARED fkxText(0 TO 63) AS STRING, fkxMarked(0 TO 63) AS STRING, fkxTextN AS LONG

' The same text with an invisible space (U+200B) after every Thai word, so that all widgets
' with more than one line break it between words: Paragraph ThaiText("..."). The words are
' looked up once and kept, so it may be asked for in every frame. Do not use it for a
' text that the user changes, for the spaces would stay in it.
FUNCTION ThaiText$ (text AS STRING)
    DIM i AS LONG, n AS LONG, from AS LONG, r AS STRING, mark AS STRING
    FOR i = 0 TO 63
        IF LEN(fkxText(i)) = LEN(text) THEN IF fkxText(i) = text THEN ThaiText$ = fkxMarked(i): EXIT FUNCTION
    NEXT
    REDIM places(1 TO 1) AS LONG
    mark = CHR$(226) + CHR$(128) + CHR$(139)
    n = ThaiBreaks&(text, places()): from = 1
    FOR i = 1 TO n
        r = r + MID$(text, from, places(i) - from + 1): from = places(i) + 1
        ' only between two letters: a space or the end of a line is a place already
        IF from <= LEN(text) THEN IF ASC(text, places(i)) > 127 THEN r = r + mark
    NEXT
    r = r + MID$(text, from)
    fkxText(fkxTextN) = text: fkxMarked(fkxTextN) = r: fkxTextN = (fkxTextN + 1) MOD 64
    ThaiText$ = r
END FUNCTION
