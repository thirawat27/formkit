' What NextMask makes of typed, pasted and deleted characters when the mask has digits
' of its own.
'$IMPORT:'formkit'
$CONSOLE
Lay "", "6", 1, "+66 ## ###"
Lay "+66 6", "+66 61", 6, "+66 ## ###"
Lay "+66 6", "+66 ", 4, "+66 ## ###"
' pasted: laid out, with the sign, with too many digits, and without what the mask begins with
Lay "", "+66 61 234", 10, "+66 ## ###"
Lay "+66 12 3", "+66 61 234", 10, "+66 ## ###"
Lay "", "+6661234", 8, "+66 ## ###"
Lay "", "6661234", 7, "+66 ## ###"
Lay "", "66123", 5, "+66 ## ###"
' in the middle: Backspace over a digit and over a sign, and two typed digits
Lay "+66 61 234", "+66 6 234", 5, "+66 ## ###"
Lay "+66 61 234", "+66 61234", 6, "+66 ## ###"
Lay "+66 61 234", "+66 6961 234", 7, "+66 ## ###"
' the mask starts with a digit, or has one between
Lay "", "8", 1, "08# ###"
Lay "", "081 234", 7, "08# ###"
Lay "5", "56", 2, "#6#-6#"
Lay "566-6", "566-66", 6, "#6#-6#"
Lay "566-66", "566-6", 5, "#6#-6#"
' a text of the program that is not laid out yet
Lay "6612", "66123", 5, "+66 ## ###"
SYSTEM

SUB Lay (before AS STRING, after AS STRING, caret AS LONG, mask AS STRING)
    DIM s AS STRING
    s = after: fkgS = 1: fkgsCaret(1) = caret
    fkLayMask s, before, mask
    _ECHO "[" + before + "] [" + after + "] -> [" + s + "]" + STR$(fkgsCaret(1))
END SUB
