' The shortest formkit program that does something.
'
'   qbit install formkit
'   qb run examples/hello.bas

'$IMPORT:'formkit'

Form "Hello", 360, 200

DO WHILE FormOpen
    who$ = TextBox("Your name", who$)
    IF PrimaryButton("Say hello") THEN MsgBox "Hello", "Hello, " + who$ + "!"
LOOP
SYSTEM
