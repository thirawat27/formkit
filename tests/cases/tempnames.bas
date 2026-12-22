' Names for files of a moment: two programs that ask at the same time once got the same
' one, and read or deleted the file of the other.
$CONSOLE:ONLY
'$IMPORT:'formkit'
DIM n(1 TO 30) AS STRING, i AS LONG, j AS LONG, same AS LONG, there AS LONG, folders AS LONG
FOR i = 1 TO 30
    n(i) = fkTempFile$(".lst")
NEXT
FOR i = 1 TO 30
    FOR j = 1 TO i - 1
        IF n(i) = n(j) THEN same = same + 1
    NEXT
    IF _FILEEXISTS(n(i)) THEN there = there + 1: KILL n(i)
    IF _DIREXISTS(LEFT$(n(i), LEN(n(i)) - 4)) THEN folders = folders + 1
NEXT
PRINT "same names:"; same; " files:"; there; " folders left:"; folders
SYSTEM
