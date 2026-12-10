' Every widget of formkit in one window.
'
'   qbit install .
'   qb run examples/gallery.bas

'$IMPORT:'formkit'

DIM stock(1 TO 40, 1 TO 3) AS STRING, cities(1 TO 8) AS STRING
FOR i = 1 TO 40
    stock(i, 1) = "Item" + STR$(i)
    stock(i, 2) = LTRIM$(STR$((i * 37) MOD 90 + 1))
    stock(i, 3) = LTRIM$(STR$((i * 53) MOD 400 + 10)) + ".00"
NEXT
stock(1, 1) = "ข้าวหอมมะลิ": stock(2, 1) = "น้ำปลา": stock(3, 1) = "ปี่พาทย์"
FOR i = 1 TO 8: READ cities(i): NEXT
DATA กรุงเทพฯ,เชียงใหม่,ขอนแก่น,ภูเก็ต,นครศรีธรรมราช,อุบลราชธานี,พิษณุโลก,ชลบุรี

volume = 40: qty = 3: size = 2: city = 2: thing = 1: page = 1: news = -1
note$ = "Type here." + CHR$(10) + "พิมพ์ภาษาไทยได้ ทั้งที่นี่และในช่องด้านบน"

Form "formkit gallery", 900, 640
FormResizable

DO WHILE FormOpen
    SELECT CASE MenuBar("File:New=Ctrl+N,Open=Ctrl+O,-,Exit|View:Light,Dark|Help:About")
        CASE "File:New": who$ = "": note$ = ""
        CASE "File:Open": Toast "Nothing to open yet"
        CASE "File:Exit": FormClose
        CASE "View:Light": FormTheme "light"
        CASE "View:Dark": FormTheme "dark"
        CASE "Help:About": MsgBox "About", "formkit: windows in plain BASIC."
    END SELECT

    page = TabBar("Form|Lists|Custom", page)
    top = WidgetY + WidgetHeight + 14

    SELECT CASE page
        CASE 1
            PanelAt "Fields", 16, top, 424, 480
            NextHint "ชื่อ-นามสกุล"
            who$ = TextBox("Name", who$)
            RowOf 2
            NextPassword
            secret$ = TextBox("Password", secret$)
            qty = NumberBox("Quantity", qty, 0, 99)
            city = ComboBox("Province", "กรุงเทพฯ|เชียงใหม่|ขอนแก่น|ภูเก็ต", city)
            NextHeight 130
            note$ = TextArea("Notes", note$)
            RowOf 3
            IF PrimaryButton("Save") THEN Toast "Saved " + who$
            IF Button("Ask") THEN
                IF AskBox("Delete", "Delete this record? This cannot be undone.", "Delete|Cancel") = 1 THEN Toast "Deleted"
            END IF
            NextDisabled
            IF Button("Disabled") THEN Toast "Never shown"

            PanelAt "Choices", 456, top, 428, 480
            agree = CheckBox("I agree", agree)
            news = SwitchBox("Send me news", news)
            RowOf 3
            size = RadioButton("Small", size, 1)
            size = RadioButton("Medium", size, 2)
            size = RadioButton("Large", size, 3)
            volume = SliderBar("Volume", volume, 0, 100)
            ProgressBar volume / 100
            DividerLine
            Label "ที่นี่ น้ำ ผู้ใหญ่ ปี่ ป้า ฟื้น กตัญญู"
            SmallText "Small text for the details."
            Paragraph "A paragraph is broken into lines that fit the panel. ข้อความยาว ๆ จะตัดบรรทัดให้เองตามความกว้างของกล่อง"

        CASE 2
            PanelAt "Stock", 16, top, 560, 480
            NextHeight 420
            item = TableBox("Name|Qty:80>|Price:110>", stock(), 40, item)
            IF IsEntered THEN MsgBox "Stock", "You chose " + stock(item, 1)
            PanelAt "Cities", 592, top, 292, 480
            NextHeight 300
            thing = ListBox(cities(), 8, thing)
            Label cities(thing)

        CASE 3
            PanelAt "Styles", 16, top, 424, 480
            NextStyle "fill:#FF8800 text:white border:none round:17"
            IF Button("Orange pill") THEN Toast "Orange"
            NextStyle "fill:#C62828"
            IF PrimaryButton("Danger") THEN Toast "Careful"
            NextStyle "fill:#12182F text:#8CFF5A border:#8CFF5A round:0 font:bold"
            cmd$ = TextBox("", cmd$)
            NextStyle "accent:#B0208A"
            agree = CheckBox("Pink tick", agree)
            PanelAt "A widget of your own", 456, top, 428, 480
            RowOf 5
            FOR i = 1 TO 5
                IF StarBox(i, stars) THEN stars = i
            NEXT
            Label "Stars:" + STR$(stars)
    END SELECT
LOOP
SYSTEM

' A star to click, drawn with FormLine.
FUNCTION StarBox% (n, lit)
    StarBox% = CustomBox("star" + STR$(n), 0, 60)
    IF n <= lit OR IsHovered THEN c~& = _RGB32(240, 170, 0) ELSE c~& = FormColor("line")
    x = WidgetX + WidgetWidth / 2: y = WidgetY + 30
    FOR a = 0 TO 4
        t = a * 2.51327 - 1.5708
        FormLine x + 22 * COS(t), y + 22 * SIN(t), x + 22 * COS(t + 2.51327), y + 22 * SIN(t + 2.51327), c~&, 3
    NEXT
END FUNCTION
