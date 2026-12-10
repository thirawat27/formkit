# formkit

ทำโปรแกรมหน้าต่าง มีปุ่ม ช่องกรอก รายการ ตาราง เมนู และกล่องข้อความ ด้วยคำสั่ง BASIC ธรรมดาของ
[QBNex](https://github.com/thirawat27/QBNex) เขียนด้วยภาษา QBNex ล้วน ไฟล์เดียว ไม่มีไลบรารีภายนอก
ใช้ได้เหมือนกันบน Windows, Linux และ macOS

[English](README.md)

![ฟอร์มร้านค้าที่ทำด้วย formkit](docs/shop.png)

```basic
'$IMPORT:'formkit'

Form "สวัสดี", 360, 200

DO WHILE FormOpen
    who$ = TextBox("ชื่อของคุณ", who$)
    IF PrimaryButton("ทักทาย") THEN MsgBox "สวัสดี", "สวัสดีคุณ " + who$
LOOP
SYSTEM
```

ครบทั้งโปรแกรมแล้ว ลูปทำงานทุกเฟรมและบอกว่าในหน้าต่างมีอะไรบ้าง วิดเจ็ตคืนค่าของมันกลับมา
จะเปลี่ยนหรือไม่ก็ตาม ไม่มีอีเวนต์ ไม่มีแฮนเดิล ไม่ต้องตั้งค่าอะไรก่อน

## ติดตั้ง

```sh
qbit install formkit          # จากทะเบียนกลาง เมื่อขึ้นทะเบียนแล้ว
qbit install ./formkit        # หรือจากสำเนาของ repo นี้
```

`qbit update formkit` อัปเดตเป็นรุ่นใหม่ ดู package อื่นได้ที่ [ทะเบียนของ qbit](https://github.com/thirawat27/qbit-registry)

## วิดเจ็ต

![วิดเจ็ตพื้นฐานทั้งหมด](docs/widgets.png)

| | |
|---|---|
| `IF Button("บันทึก") THEN` | ปุ่ม ส่วน `PrimaryButton` คือปุ่มหลัก |
| `ok = CheckBox("ยอมรับ", ok)` | ได้ 0 หรือ -1 ส่วน `SwitchBox` เป็นสวิตช์เปิดปิด |
| `size = RadioButton("ใหญ่", size, 2)` | เลือกหนึ่งจากหลายข้อ แต่ละข้อมีเลขของตัวเอง |
| `v = SliderBar("เสียง", v, 0, 100, [step])` | แถบเลื่อน |
| `page = TabBar("หน้าแรก\|ตั้งค่า", page)` | แท็บ นับจาก 1 |
| `city = ComboBox("จังหวัด", "กรุงเทพฯ\|ภูเก็ต", city)` | ช่องเลือกจากรายการ นับจาก 1 |
| `s$ = TextBox("ชื่อ", s$)` | ช่องกรอกหนึ่งบรรทัด |
| `n = NumberBox("จำนวน", n, 0, 99, [step])` | ช่องตัวเลขพร้อมปุ่มบวกลบ |
| `s$ = TextArea("บันทึก", s$)` | ช่องกรอกหลายบรรทัด |
| `i = ListBox(items$(), count, i)` | รายการ ได้ลำดับที่เลือก |
| `row = TableBox("ชื่อ\|เหลือ:60>", cells$(), count, row)` | ตาราง `:60` คือความกว้าง `>` คือชิดขวา |
| `SELECT CASE MenuBar("ไฟล์:ใหม่=Ctrl+N,-,ออก")` | ได้ `"ไฟล์:ใหม่"` เมื่อเลือกหรือกดคีย์ลัด |
| `Label` `Heading` `SmallText` `Paragraph` | ข้อความ |
| `PictureBox image&` · `ProgressBar .4` · `DividerLine` | รูป แถบความคืบหน้า เส้นคั่น |

ถามเรื่องวิดเจ็ตที่เพิ่งวาดได้ด้วย `IsChanged`, `IsEntered` (กด Enter หรือดับเบิลคลิก), `IsHovered`,
`HeaderClicked`, `WidgetX`, `WidgetY`, `WidgetWidth`, `WidgetHeight` และ `SetFocus` ให้มันรับคีย์บอร์ด

## กล่องข้อความ

```basic
MsgBox "เสร็จแล้ว", "บันทึกไฟล์แล้ว"
IF AskBox("ลบ", "ลบไฟล์นี้ไหม", "ลบ|ยกเลิก") = 1 THEN KILL f$
n$ = InputBox("ชื่อ", "คุณชื่ออะไร")
IF IsCancelled THEN ...
Toast "บันทึกแล้ว"           ' หายไปเอง
```

## จัดวาง

ปกติวิดเจ็ตเรียงลงมาเอง

```basic
RowOf 3                    ' สามตัวถัดไปอยู่แถวเดียวกัน
RowWidths "120 * 80"       ' กำหนดความกว้างเอง * คือที่เหลือ
SameLine                   ' อยู่ข้างตัวก่อน (ช่องกรอกกินเต็มแถว ให้กำหนด NextWidth ก่อน)
PanelAt "รายละเอียด", 16, 60, 300, 400   ' กล่อง ของที่ตามมาอยู่ข้างใน
ColumnAt 340, 60, 200      ' คอลัมน์ไม่มีกล่อง
NextAt 10, 10, 120         ' วางตรงจุดนี้
```

คำสั่งที่มีผลกับตัวถัดไปตัวเดียว: `NextWidth`, `NextHeight`, `NextDisabled`, `NextHint`, `NextTip`,
`NextPassword`, `NextReadOnly`, `NextMaxLen`, `NextAlign`, `NextColor`, `NextStyle`, `NextId`

## แต่งเองได้อิสระ

**ทั้งโปรแกรม**

```basic
FormTheme "dark"                          ' หรือ "light"
FormSetColor "accent", _RGB32(0, 121, 107)
FormStyle "*", "round:8"                  ' ทุกวิดเจ็ต
FormStyle "Button", "fill:#FF8800 text:white border:none round:17"
```

**ตัวเดียว**

```basic
NextStyle "text:#C62828 border:#C62828"
IF Button("ลบ") THEN ...
```

ใช้ได้: `fill` พื้น, `text` ตัวหนังสือ, `border` ขอบ, `accent` สีเด่น, `muted` ชื่อช่อง, `good` สวิตช์,
`round` ความมนของมุม, `font` (`normal` `bold` `small` `title`), `width`, `height`
สีเขียนเป็น `#RRGGBB`, `#RGB`, `white`, `black`, `none` หรือชื่อสีของธีม: `back` `face` `ink`
`muted` `line` `accent` `good`

**สร้างวิดเจ็ตของตัวเอง** `CustomBox` จองที่และดูแลเมาส์กับคีย์บอร์ดให้ ส่วนหน้าตาวาดเองด้วย `FormBox`,
`FormLine`, `FormText` หรือคำสั่งวาดของ BASIC

```basic
FUNCTION ColorBox% (id$, ink~&)
    ColorBox% = CustomBox(id$, 40, 40)
    IF IsHovered THEN edge~& = FormColor("ink") ELSE edge~& = FormColor("line")
    FormBox WidgetX, WidgetY, WidgetWidth, WidgetHeight, ink~&, 8, edge~&
END FUNCTION
```

![การแต่งและวิดเจ็ตที่สร้างเอง](docs/custom.png)

## ภาษาไทย

ข้อความเป็น UTF-8 สระและวรรณยุกต์อยู่ถูกที่ เคอร์เซอร์ไม่หยุดกลางตัวอักษร และตัดบรรทัดภาษาไทยได้
บน Linux ต้องมีฟอนต์ไทย เช่น `fonts-noto-core` หรือ `fonts-thai-tlwg`

คำอธิบายของทุกคำสั่งอยู่ใน `bas/formkit.bas` และตัวอย่างอยู่ใน `examples/`

## สัญญาอนุญาต

[MIT](LICENSE): ใช้ แก้ไข และขายสิ่งที่ทำจากมันได้ ขอแค่เก็บประกาศลิขสิทธิ์และข้อความใบอนุญาตไว้กับสำเนาของ formkit
