' A shop form: products in a table, a form to change them, styles of its own, and a
' PromptPay QR code to pay with (siamtext makes its text, codemark the picture).
'
'   qbit install formkit siamtext codemark
'   qb run examples/shop.bas

'$IMPORT:'formkit'
'$IMPORT:'formkit_more'
'$IMPORT:'siamtext'
'$IMPORT:'formkit_extra'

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
payTo$ = "081-234-5678" ' the number that gets the money

Form "Corner Shop", 860, 520
FormResizable
FormSetColor "accent", _RGB32(0, 121, 107)
FormStyle "*", "round:8"
FormStyle "Heading", "text:accent"

DO WHILE FormOpen
    SELECT CASE MenuBar("File:Save=Ctrl+S,Sell...=F8,-,Exit|View:Light,Dark")
        CASE "File:Save": Toast "Saved"
        CASE "File:Sell...": IF chosen THEN GOSUB Sell ELSE Toast "Choose a product first"
        CASE "File:Exit": FormClose
        CASE "View:Light": FormTheme "light", _RGB32(0, 121, 107)
        CASE "View:Dark": FormTheme "dark", _RGB32(77, 208, 190)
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
    findBottom = WidgetY + WidgetHeight
    SameLine
    NextDisabled chosen = 0
    NextIcon "cart"
    IF Button("Sell...") THEN GOSUB Sell

    ' the rows that match, and the one that is being changed
    n = 0: row = 0
    FOR i = 1 TO count
        IF find$ = "" OR INSTR(LCASE$(items(i, 1)), LCASE$(find$)) > 0 THEN
            n = n + 1
            FOR j = 1 TO 4: shown(n, j) = items(i, j): NEXT
            IF i = chosen THEN row = n
        END IF
    NEXT
    top = findBottom + 14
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

' What one customer takes, and the code that a banking app reads.
Sell:
many = 1: paid = 0
DO WHILE DialogOpen("Sell " + items(chosen, 1), 380, 500)
    RowOf 2
    many = NumberBox("How many", many, 1, 999)
    payTo$ = TextBox("PromptPay number", payTo$)
    sum# = many * VAL(items(chosen, 4))
    AlignItems "center"
    ok = PromptPayBox(payTo$, sum#, 240, ThaiMoney(sum#) + " baht to " + ThaiPhoneFormat(payTo$))
    AlignItems "left"
    RowOf 2
    NextDisabled many > VAL(items(chosen, 3))
    NextTip "Only" + STR$(VAL(items(chosen, 3))) + " in stock"
    IF PrimaryButton("Paid") THEN paid = -1: DialogClose
    IF Button("Cancel") THEN DialogClose
LOOP
IF paid THEN
    qty = VAL(items(chosen, 3)) - many
    items(chosen, 3) = LTRIM$(STR$(qty))
    Toast "Sold" + STR$(many) + " for " + ThaiMoney(sum#) + " baht"
END IF
RETURN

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
