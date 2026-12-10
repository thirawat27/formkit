' A shop form: products in a table, a form to change them, styles of its own.
'
'   qbit install formkit
'   qb run examples/shop.bas

'$IMPORT:'formkit'

CONST MaxItems = 200
DIM items(1 TO MaxItems, 1 TO 4) AS STRING, shown(1 TO MaxItems, 1 TO 4) AS STRING
count = 5
FOR i = 1 TO count: READ items(i, 1), items(i, 2), items(i, 3), items(i, 4): NEXT
DATA ข้าวหอมมะลิ 5 กก.,ของแห้ง,24,185
DATA น้ำปลาแท้,เครื่องปรุง,60,32
DATA ปลากระป๋อง,ของแห้ง,120,21
DATA ผักบุ้งจีน,ของสด,18,15
DATA ไข่ไก่ เบอร์ 2,ของสด,45,118

kinds$ = "ของแห้ง|เครื่องปรุง|ของสด"
kind = 1: price = 10

Form "ร้านลุงหนวด", 860, 560
FormResizable
FormSetColor "accent", _RGB32(0, 121, 107)
FormStyle "*", "round:8"
FormStyle "Heading", "text:accent"

DO WHILE FormOpen
    SELECT CASE MenuBar("ไฟล์:บันทึก=Ctrl+S,-,ออก|มุมมอง:สว่าง,มืด")
        CASE "ไฟล์:บันทึก": Toast "บันทึกแล้ว"
        CASE "ไฟล์:ออก": FormClose
        CASE "มุมมอง:สว่าง": FormTheme "light": FormSetColor "accent", _RGB32(0, 121, 107)
        CASE "มุมมอง:มืด": FormTheme "dark": FormSetColor "accent", _RGB32(77, 208, 190)
    END SELECT

    ColumnAt 20, 48, FormWidth - 40
    Heading "สินค้าในร้าน"
    NextHint "ค้นหาชื่อสินค้า"
    NextWidth 260
    find$ = TextBox("", find$)
    SameLine
    total = 0
    FOR i = 1 TO count: total = total + VAL(items(i, 3)) * VAL(items(i, 4)): NEXT
    Label "มูลค่ารวม" + STR$(total) + " บาท"

    ' the rows that match, and which item each one is
    n = 0
    FOR i = 1 TO count
        IF find$ = "" OR INSTR(items(i, 1), find$) > 0 THEN
            n = n + 1
            FOR j = 1 TO 4: shown(n, j) = items(i, j): NEXT
            IF i = chosen THEN row = n
        END IF
    NEXT
    top = WidgetY + WidgetHeight + 14
    ColumnAt 20, top, FormWidth - 340
    NextHeight FormHeight - top - 20
    row = TableBox("สินค้า|หมวด:120|เหลือ:70>|ราคา:80>", shown(), n, row)
    IF IsChanged THEN
        FOR i = 1 TO count
            IF items(i, 1) = shown(row, 1) THEN chosen = i
        NEXT
        what$ = items(chosen, 1): qty = VAL(items(chosen, 3)): price = VAL(items(chosen, 4))
        FOR i = 1 TO 3
            IF items(chosen, 2) = KindName$(i) THEN kind = i
        NEXT
    END IF

    PanelAt "รายละเอียด", FormWidth - 300, top, 280, 330
    what$ = TextBox("ชื่อสินค้า", what$)
    kind = ComboBox("หมวด", kinds$, kind)
    RowOf 2
    qty = NumberBox("จำนวน", qty, 0, 9999)
    price = NumberBox("ราคา", price, 0, 99999, .5)
    SkipDown 6
    RowOf 3
    NextDisabled what$ = ""
    IF PrimaryButton("เพิ่ม") THEN
        count = count + 1: chosen = count
        GOSUB Keep
        Toast "เพิ่ม " + what$ + " แล้ว"
    END IF
    NextDisabled chosen = 0
    IF Button("แก้ไข") THEN GOSUB Keep: Toast "แก้ไขแล้ว"
    NextDisabled chosen = 0
    NextStyle "text:#C62828 border:#C62828"
    IF Button("ลบ") THEN
        IF AskBox("ลบสินค้า", "ลบ " + items(chosen, 1) + " ออกจากร้านไหม", "ลบ|ยกเลิก") = 1 THEN
            FOR i = chosen TO count - 1
                FOR j = 1 TO 4: items(i, j) = items(i + 1, j): NEXT
            NEXT
            count = count - 1: chosen = 0: row = 0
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
        CASE 1: KindName$ = "ของแห้ง"
        CASE 2: KindName$ = "เครื่องปรุง"
        CASE 3: KindName$ = "ของสด"
    END SELECT
END FUNCTION
