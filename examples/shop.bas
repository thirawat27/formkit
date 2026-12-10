' A shop form: products in a table, a form to change them, styles of its own.
'
'   qbit install formkit
'   qb run examples/shop.bas

'$IMPORT:'formkit'

CONST MaxItems = 200
DIM items(1 TO MaxItems, 1 TO 4) AS STRING, shown(1 TO MaxItems, 1 TO 4) AS STRING
count = 9
FOR i = 1 TO count: READ items(i, 1), items(i, 2), items(i, 3), items(i, 4): NEXT
DATA Jasmine rice 5 kg,Pantry,24,185
DATA Fish sauce,Sauces,60,32
DATA Canned tuna,Pantry,120,21
DATA Morning glory,Fresh,18,15
DATA Eggs (tray of 30),Fresh,45,118
DATA Coconut milk,Pantry,72,28
DATA Chilli paste,Sauces,33,45
DATA Limes 1 kg,Fresh,26,60
DATA Oyster sauce,Sauces,41,39

kind = 1: price = 10

Form "Corner Shop", 860, 520
FormResizable
FormSetColor "accent", _RGB32(0, 121, 107)
FormStyle "*", "round:8"
FormStyle "Heading", "text:accent"

DO WHILE FormOpen
    SELECT CASE MenuBar("File:Save=Ctrl+S,-,Exit|View:Light,Dark")
        CASE "File:Save": Toast "Saved"
        CASE "File:Exit": FormClose
        CASE "View:Light": FormTheme "light": FormSetColor "accent", _RGB32(0, 121, 107)
        CASE "View:Dark": FormTheme "dark": FormSetColor "accent", _RGB32(77, 208, 190)
    END SELECT

    total = 0
    FOR i = 1 TO count: total = total + VAL(items(i, 3)) * VAL(items(i, 4)): NEXT
    StatusBar LTRIM$(STR$(count)) + " products|Stock value:" + STR$(total)

    ColumnAt 20, 48, FormWidth - 40
    Heading "Products"
    NextHint "Find a product"
    NextList "Rice|Sauce|Tuna|Eggs|Milk|Limes"
    NextWidth 260
    find$ = TextBox("", find$)

    ' the rows that match, and the one that is being changed
    n = 0: row = 0
    FOR i = 1 TO count
        IF find$ = "" OR INSTR(LCASE$(items(i, 1)), LCASE$(find$)) > 0 THEN
            n = n + 1
            FOR j = 1 TO 4: shown(n, j) = items(i, j): NEXT
            IF i = chosen THEN row = n
        END IF
    NEXT
    top = WidgetY + WidgetHeight + 14
    ColumnAt 20, top, FormWidth - 340
    NextHeight SpaceBelow
    row = TableBox("Product|Category:120|Stock:70>|Price:80>", shown(), n, row)
    IF IsChanged THEN
        FOR i = 1 TO count
            IF items(i, 1) = shown(row, 1) THEN chosen = i
        NEXT
        what$ = items(chosen, 1): qty = VAL(items(chosen, 3)): price = VAL(items(chosen, 4))
        FOR i = 1 TO 3
            IF items(chosen, 2) = KindName$(i) THEN kind = i
        NEXT
    END IF

    PanelAt "Details", FormWidth - 300, top, 280, 310
    what$ = TextBox("Product", what$)
    kind = ComboBox("Category", "Pantry|Sauces|Fresh", kind)
    RowOf 2
    qty = NumberBox("Stock", qty, 0, 9999)
    price = NumberBox("Price", price, 0, 99999)
    SkipDown 6
    RowOf 3
    NextDisabled what$ = ""
    NextIcon "add"
    IF PrimaryButton("Add") THEN
        IF count < MaxItems THEN count = count + 1: chosen = count: GOSUB Keep: Toast "Added " + what$
    END IF
    NextDisabled chosen = 0
    IF Button("Update") THEN GOSUB Keep: Toast "Updated"
    NextDisabled chosen = 0
    NextStyle "text:#C62828 border:#C62828"
    IF Button("Delete") THEN
        IF AskBox("Delete", "Delete " + items(chosen, 1) + "?", "Delete|Cancel", "warning") = 1 THEN
            FOR i = chosen TO count - 1
                FOR j = 1 TO 4: items(i, j) = items(i + 1, j): NEXT
            NEXT
            count = count - 1: chosen = 0
        END IF
    END IF
LOOP
SYSTEM

Keep:
items(chosen, 1) = what$
items(chosen, 2) = KindName$(kind)
items(chosen, 3) = LTRIM$(STR$(qty))
items(chosen, 4) = LTRIM$(STR$(price))
RETURN

FUNCTION KindName$ (k)
    SELECT CASE k
        CASE 1: KindName$ = "Pantry"
        CASE 2: KindName$ = "Sauces"
        CASE 3: KindName$ = "Fresh"
    END SELECT
END FUNCTION
