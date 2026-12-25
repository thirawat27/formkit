# formkit

ทำโปรแกรมหน้าต่าง มีปุ่ม ช่องกรอก รายการ ต้นไม้ ตาราง กราฟ เมนู กล่องข้อความ และแอนิเมชัน ด้วยคำสั่ง BASIC ธรรมดาของ
[QBNex](https://github.com/thirawat27/QBNex) เขียนด้วยภาษา QBNex ล้วน ไม่ใช้ไลบรารีเนทีฟ
ใช้ได้เหมือนกันบน Windows, Linux และ macOS

[English](README.md)

<p align="center"><img src="docs/images/motion.gif" width="760" alt="พาชมตัวอย่าง gallery"></p>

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
qbit install formkit          # จากทะเบียนกลาง
qbit install ./formkit        # หรือจากสำเนาของ repo นี้
```

`qbit update formkit` อัปเดตเป็นรุ่นใหม่ package ที่ formkit ใช้จะติดตั้งมาให้เอง ได้แก่
[siamtext](https://github.com/thirawat27/siamtext), [codemark](https://github.com/thirawat27/codemark) และ
[dataframe](https://github.com/thirawat27/dataframe) ซึ่งใช้เฉพาะในโมดูลเสริม `formkit_more` กับ `formkit_extra`
โปรแกรมที่ไม่ได้ import สองโมดูลนี้จะไม่มีส่วนเหล่านั้นติดไป
ดู package อื่นได้ที่ [ทะเบียนของ qbit](https://github.com/thirawat27/qbit-registry)

## ตัวอย่าง

<table align="center">
  <tr>
    <td width="50%" align="center"><a href="docs/images/catalog.png"><img src="docs/images/catalog.png" width="100%" alt="catalog"></a><br><b><a href="examples/catalog.bas">catalog</a></b><br>ทุกส่วนทีละหน้า พร้อมตัวแต่งธีม</td>
    <td width="50%" align="center"><a href="docs/images/catalog-table.png"><img src="docs/images/catalog-table.png" width="100%" alt="catalog: ตาราง"></a><br><b><a href="examples/catalog.bas">catalog: ตาราง</a></b><br>เรียง ค้นหา ติ๊ก แบ่งหน้า และกราฟในช่อง</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/catalog-charts.png"><img src="docs/images/catalog-charts.png" width="100%" alt="catalog: กราฟ"></a><br><b><a href="examples/catalog.bas">catalog: กราฟ</a></b><br>แท่งซ้อน จุด เรดาร์ แท่งเทียน แผนที่ความร้อน</td>
    <td width="50%" align="center"><a href="docs/images/catalog-board.png"><img src="docs/images/catalog-board.png" width="100%" alt="catalog: กระดาน"></a><br><b><a href="examples/catalog.bas">catalog: กระดาน</a></b><br>การ์ดที่ลากข้ามคอลัมน์ได้</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/catalog-icons.png"><img src="docs/images/catalog-icons.png" width="100%" alt="catalog: ไอคอน"></a><br><b><a href="examples/catalog.bas">catalog: ไอคอน</a></b><br>ไอคอนของ Alovira 1,865 ตัว ค้นหาและคัดลอกชื่อได้</td>
    <td width="50%" align="center"><a href="docs/images/dashboard.png"><img src="docs/images/dashboard.png" width="100%" alt="dashboard"></a><br><b><a href="examples/dashboard.bas">dashboard</a></b><br>กราฟและตารางจาก dataframe ในธีมมืด</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/shop.png"><img src="docs/images/shop.png" width="100%" alt="shop"></a><br><b><a href="examples/shop.bas">shop</a></b><br>ค้นหา แก้รายการ และขายด้วย QR พร้อมเพย์</td>
    <td width="50%" align="center"><a href="docs/images/notepad.png"><img src="docs/images/notepad.png" width="100%" alt="notepad"></a><br><b><a href="examples/notepad.bas">notepad</a></b><br>เมนู แถบเครื่องมือ ไฟล์ และกล่องถาม</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/calculator.png"><img src="docs/images/calculator.png" width="100%" alt="calculator"></a><br><b><a href="examples/calculator.bas">calculator</a></b><br>ปุ่มแต่งสีและใช้แป้นพิมพ์ได้</td>
    <td width="50%" align="center"><a href="docs/images/charts.png"><img src="docs/images/charts.png" width="100%" alt="gallery: กราฟ"></a><br><b><a href="examples/gallery.bas">gallery: กราฟ</a></b><br>แท่ง เส้น พื้นที่ วงกลม และวงแหวน</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/lists.png"><img src="docs/images/lists.png" width="100%" alt="gallery: รายการ"></a><br><b><a href="examples/gallery.bas">gallery: รายการ</a></b><br>รายการ ช่องติ๊ก ต้นไม้ และเมนู</td>
    <td width="50%" align="center"><a href="docs/images/input.png"><img src="docs/images/input.png" width="100%" alt="gallery: ช่องกรอก"></a><br><b><a href="examples/gallery.bas">gallery: ช่องกรอก</a></b><br>ข้อความ รูปแบบ วันที่ และสี</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/tables.png"><img src="docs/images/tables.png" width="100%" alt="gallery: ตาราง"></a><br><b><a href="examples/gallery.bas">gallery: ตาราง</a></b><br>ตารางไว้ดูและตารางที่แก้ได้</td>
    <td width="50%" align="center"><a href="docs/images/windows.png"><img src="docs/images/windows.png" width="100%" alt="gallery: หน้าต่าง"></a><br><b><a href="examples/gallery.bas">gallery: หน้าต่าง</a></b><br>กล่องถาม ไฟล์ และหน้าต่างย่อย</td>
  </tr>
  <tr>
    <td width="50%" align="center"><a href="docs/images/animation.png"><img src="docs/images/animation.png" width="100%" alt="gallery: แอนิเมชัน"></a><br><b><a href="examples/gallery.bas">gallery: แอนิเมชัน</a></b><br>การเลื่อน สไปรต์ และสัญลักษณ์กำลังทำงาน</td>
  </tr>
</table>

## วิดเจ็ต

ตัวที่ใช้บ่อย ส่วนคำสั่งทั้งหมดอยู่ใน [docs/reference.md](docs/reference.md) และตารางเทียบกับคอนโทรลของ
Visual Basic อยู่ใน [docs/from-visual-basic.md](docs/from-visual-basic.md)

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
| `row = GridBox("ชื่อ\|เหลือ", cells$(), count, row)` | ตารางที่แก้ในช่องได้ |
| `ticks$ = CheckListBox(items$(), count, ticks$)` | รายการที่ติ๊กได้ทุกแถว |
| `i = TreeBox(items$(), count, i)` | ต้นไม้ จำนวนช่องว่างหน้าข้อความคือระดับ |
| `day$ = DateBox("วันที่", day$)` | เลือกวันจากปฏิทิน `FormYears "BE"` แสดงปี พ.ศ. |
| `ink~& = ColorBox("สี", ink~&)` | เลือกสีจากจานสี |
| `ChartBox "bar", "ม.ค.\|ก.พ.", "12\|18"` | กราฟ มี `line` `area` `pie` `ring` `stack` `hbar` `combo` `scatter` `radar` `candle` `heat` ด้วย |
| `SELECT CASE ToolBar("new:ใหม่\|save:บันทึก")` | แถบปุ่มมีไอคอนใต้เมนู |
| `page = SideBar("home:หน้าแรก\|chart:ยอดขาย", page)` | เมนูหน้าทางซ้าย |
| `StatusBar "พร้อม\|บรรทัด 3"` | แถบสถานะด้านล่าง |
| `pick$ = PopupMenu("ตัด\|คัดลอก")` | เมนูคลิกขวาของตัวที่เพิ่งวาด |
| `SELECT CASE MenuBar("ไฟล์:ใหม่=Ctrl+N,-,ออก")` | ได้ `"ไฟล์:ใหม่"` เมื่อเลือกหรือกดคีย์ลัด |
| `Label` `Heading` `SmallText` `Paragraph` | ข้อความ |
| `PictureBox image&` · `ProgressBar .4` · `DividerLine` | รูป แถบความคืบหน้า เส้นคั่น |

สำหรับโปรแกรมที่ใหญ่ขึ้น เพิ่มบรรทัด `'$IMPORT:'formkit_more'` แล้วใช้ได้:

| | |
|---|---|
| **ปุ่ม** | `IconButton` `ToggleButton` `SegmentBar` `ButtonGroup` `SplitButton` `DropButton` `FloatButton` `ChipBox` `RatingBox` |
| **ช่องกรอก** | `SearchBox` `PasswordBox` `TagBox` `FindComboBox` `MultiComboBox` `TimeBox` `DateRangeBox` `PinBox` `FileField` `DropArea` และ `NextState "error", text$` บอกว่ากรอกผิดตรงไหน |
| **ปรับค่า** | `RangeBar` `TallSlider` `KnobBox` `ColorPicker` |
| **ข้อมูล** | `DataBox` (เรียง ค้นหา ติ๊ก แบ่งหน้า มีแถบและป้ายในช่อง) `TreeTable` `CheckTreeBox` `PropertyBox` `TransferBox` `OrderBox` `KanbanBox` `MonthBox` |
| **แสดงผล** | `StatCard` `Badge` `AvatarBox` `AlertBar` `ProgressRing` `GaugeBox` `SparkLine` `StepBar` `TimelineBox` `CrumbBar` `PageBar` `SkeletonBox` `EmptyBox` |
| **ข้อความและรูป** | `MarkdownBox` `CodeView` `ImageView` `CarouselBox` |
| **กล่องจัดวาง** | `CardBox` `AccordionBox` `TabStrip` `SplitBox` `WizardBox` `DrawerOpen` `PopoverOpen` `FootBox` |
| **ทั้งโปรแกรม** | `CommandBox` (Ctrl+K) `Notify` `NoticeButton` `ToastBox` `ShortcutBox` |

โปรแกรมที่ใช้แค่บางส่วนคอมไพล์เร็วขึ้นได้ด้วย[โมดูลที่เล็กกว่า](docs/reference.md#reference) เช่น `formkit_data`

ส่วน `'$IMPORT:'formkit_extra'` มี `QrBox`, `BarcodeBox`, `PromptPayBox`, `ThaiText`, `FrameCells` และ `FrameChart` และ `'$IMPORT:'formkit_icons'`
เพิ่ม[ไอคอน](docs/reference.md#more-icons)อีก 1,865 ตัว ใช้ได้ทุกที่ที่ใส่ชื่อไอคอน ทั้งยังนำ path ของไอคอน SVG ใดก็ได้มาใช้ได้

ถามเรื่องวิดเจ็ตที่เพิ่งวาดได้ด้วย `IsChanged`, `IsEntered` (กด Enter หรือดับเบิลคลิก), `IsHovered`,
`HeaderClicked`, `WidgetX`, `WidgetY`, `WidgetWidth`, `WidgetHeight` และ `SetFocus` ให้มันรับคีย์บอร์ด

ปุ่ม Tab ลูกศร Space และ Enter ใช้ได้กับช่องกรอก ปุ่ม และรายการทุกแบบ แต่ Tab ไม่ไปที่ `MenuBar`, `ToolBar`
และ `SplitBar` ให้ตั้งคีย์ลัดแทน ด้วย `=Ctrl+N` ในเมนูหรือ `FormKey` คีย์ลัดใช้ได้แม้แป้นพิมพ์เป็นภาษาไทยอยู่

`NumberBox` และ `GridBox` คืนค่าที่พิมพ์ทันที กด Ctrl+S แล้วจึงได้ค่าล่าสุด เปลี่ยนแถวหรือเปลี่ยนหน้าก็ไม่หาย
ช่องของ `GridBox` ให้ `IsChanged` เมื่อแก้เสร็จ และกด Esc เพื่อกลับเป็นข้อความเดิม

## กล่องข้อความ

```basic
MsgBox "เสร็จแล้ว", "บันทึกไฟล์แล้ว"
IF AskBox("ลบ", "ลบไฟล์นี้ไหม", "ลบ|ยกเลิก") = 1 THEN KILL f$
n$ = InputBox("ชื่อ", "คุณชื่ออะไร")
IF IsCancelled THEN ...
Toast "บันทึกแล้ว"           ' หายไปเอง
f$ = OpenBox("เปิดไฟล์", "*.txt;*.bas")   ' มี SaveBox และ FolderBox ด้วย
```

แบบชื่อไฟล์ใช้ได้เฉพาะ `*` ตามด้วยท้ายชื่อ เช่น `*.txt` ข้อความใน `MsgBox` ที่สูงเกินหน้าต่างเลื่อนดูได้

หน้าต่างย่อยของเราเอง ใส่วิดเจ็ตอะไรก็ได้:

```basic
DO WHILE DialogOpen("ตั้งค่า", 360, 220)
    who$ = TextBox("ชื่อ", who$)
    IF PrimaryButton("ตกลง") THEN DialogClose
LOOP
```

เปลี่ยนคำที่ formkit แสดงเองได้ด้วย `FormWord "Cancel", "ยกเลิก"`

`FormYears "BE"` ให้ `DateBox` และ `CalendarBox` แสดงปี พ.ศ. และเริ่มสัปดาห์วันจันทร์
(ถ้าอยากเริ่มวันอาทิตย์ใช้ `FormYears "BE", "Sun"`) ส่วนค่าที่ได้ยังเป็น `"2026-12-31"` เหมือนเดิม

## จัดวาง

ปกติวิดเจ็ตเรียงลงมาเอง

```basic
RowOf 3                    ' สามตัวถัดไปอยู่แถวเดียวกัน
RowWidths "120 * 80"       ' กำหนดความกว้างเอง * คือที่เหลือ
SameLine                   ' อยู่ข้างตัวก่อน (ช่องกรอกกินเต็มแถว ให้กำหนด NextWidth ก่อน)
PanelBox "รายละเอียด", 200   ' กล่องในคอลัมน์หรือแถว จนถึง PanelEnd
PanelAt "รายละเอียด", 16, 60, 300, 400   ' กล่องตรงจุดที่กำหนด
ScrollBox 200              ' ส่วนที่เลื่อนได้ จนถึง ScrollEnd
ColumnAt 340, 60, 200      ' คอลัมน์ไม่มีกล่อง
GridFit 220                ' formkit_more: กี่คอลัมน์ก็ได้เท่าที่พอดี จนถึง GridEnd
FlowRow                    ' formkit_more: เรียงข้างกันเท่าที่พอดี จนถึง FlowEnd
NextAt 10, 10, 120         ' วางตรงจุดนี้
```

คำสั่งที่มีผลกับตัวถัดไปตัวเดียว: `NextWidth`, `NextHeight`, `NextDisabled`, `NextHint`, `NextTip`,
`NextPassword`, `NextReadOnly`, `NextMaxLen`, `NextAlign`, `NextColor`, `NextStyle`, `NextIcon`,
`NextMask`, `NextList`, `NextEnter`, `NextId`

วิดเจ็ตชนิดเดียวกันที่ชื่อซ้ำกันและมาๆ หายๆ ต้องมีชื่อเฉพาะตัว เช่น `NextId "row" + STR$(i)`
วิดเจ็ตที่ข้อความบนชื่อช่องเปลี่ยนระหว่างใช้งานก็เช่นกัน เพราะ formkit จำวิดเจ็ตจากชื่อช่อง

## แอนิเมชัน

ปุ่ม สวิตช์ แท็บ รายการ หน้าต่างย่อย ข้อความ และกราฟ ขยับเองโดยไม่ต้องสั่ง

```basic
NextAt GlideTo("menu", x), 60, 200      ' เลื่อนไปเองเมื่อ x เปลี่ยน
NextEnter "left"                       ' ตัวถัดไปเลื่อนเข้ามาจากซ้าย
FormFade                               ' เฟรมถัดไปค่อยๆ ปรากฏ
ProgressBar -1                         ' กำลังทำงาน ไม่รู้ว่านานเท่าไร
FormAnimate 2                          ' เร็วขึ้นสองเท่า ถ้าเป็น 0 คือปิดทั้งหมด
```

การ์ดจอเป็นตัววาดหน้าต่าง เหมือนชุดเครื่องมือ GUI ของภาษาอื่น ต้องใช้ QBNex ที่ใหม่กว่า 2.3.1
ถ้าเป็นรุ่นเก่ากว่าหรือเครื่องไม่มีการ์ดจอ CPU จะวาดภาพเดียวกันแทน

## หน้าต่าง

`Form title$, width, height` · `FormResizable` · `FormWidth` · `FormHeight` ·
`FormClose` · `FormKey("F5")` · `FormTextSize 20` · `FormFont "file.ttf"`

ถ้าจะถามก่อนปิด:

```basic
IF FormClosing AND unsaved THEN
    IF AskBox("Notes", "ปิดโดยไม่บันทึกหรือไม่", "ปิด|ยกเลิก") <> 1 THEN FormKeepOpen
END IF
```

## แต่งเองได้อิสระ

**ทั้งโปรแกรม**

```basic
FormTheme "dark", _RGB32(0, 121, 107)     ' ไม่ใส่สีหลักก็ได้
FormStyle "*", "round:8"                  ' ทุกวิดเจ็ต
FormStyle "Button", "fill:#FF8800 text:white border:none round:17 hover.fill:#FFA940"
FormDensity "compact"                     ' หรือ "normal", "roomy"
```

ธีมมี `light` `dark` `paper` `forest` `ocean` `rose` `night` `coal` และ `contrast`
`FormSaveTheme` กับ `FormLoadTheme` เก็บหน้าตาทั้งหมดไว้ในไฟล์ แต่งและบันทึกได้จากตัวแต่งธีมใน `examples/catalog.bas`

**เป็นกลุ่ม**

```basic
FormClass "danger", "fill:bad text:white border:none shadow:4 off.opacity:40"
NextClass "danger"
IF Button("ลบ") THEN ...
```

**ตัวเดียว**

```basic
NextStyle "text:#C62828 border:#C62828"
IF Button("ลบ") THEN ...
```

ใช้ได้: `fill` พื้น, `text` ตัวหนังสือ, `border` ขอบ, `accent` สีเด่น, `muted` ชื่อช่อง, `good` สวิตช์,
`round` ความมนของมุม, `font` (`normal` `bold` `small` `title`), `size` ขนาดตัวหนังสือ, `width`, `height`,
`padding` ระยะด้านใน, `margin` ระยะรอบนอก, `shadow` เงา, `opacity` ความทึบ, `icon` ไอคอน
และ[อื่นๆ](docs/reference.md#styles) ใส่ `hover.` `press.` `focus.` `on.` `off.` ไว้ข้างหน้าเพื่อใช้เฉพาะตอนนั้น
สีเขียนเป็น `#RRGGBB`, `#RGB`, `white`, `black`, `none` หรือชื่อสีของธีม: `back` `face` `ink`
`muted` `line` `accent` `good` `warn` `bad`

**สร้างวิดเจ็ตของตัวเอง** `CustomBox` จองที่และดูแลเมาส์กับคีย์บอร์ดให้ ส่วนหน้าตาวาดเองด้วย `FormBox`,
`FormLine`, `FormText` หรือคำสั่งวาดของ BASIC ส่วน `NextBare` ให้วิดเจ็ตตัวอื่นทำงานเหมือนเดิมแต่เราวาดหน้าตาเอง

```basic
FUNCTION InkButton% (id$, ink~&)
    InkButton% = CustomBox(id$, 40, 40)
    IF IsHovered THEN edge~& = FormColor("ink") ELSE edge~& = FormColor("line")
    FormBox WidgetX, WidgetY, WidgetWidth, WidgetHeight, ink~&, 8, edge~&
END FUNCTION
```

<p align="center"><img src="docs/images/custom.png" width="760" alt="การแต่งและวิดเจ็ตที่สร้างเอง"></p>

## ภาษาไทย

ข้อความเป็น UTF-8 สระและวรรณยุกต์อยู่ถูกที่ เคอร์เซอร์ไม่หยุดกลางตัวอักษร และตัดบรรทัดภาษาไทยได้
ตารางที่เรียงชื่อไทยเรียงตามพจนานุกรม และ `ThaiText` ใน `formkit_extra` ตัดบรรทัดระหว่างคำ ไม่ตัดกลางคำ
ตัวอักษรญี่ปุ่นและจีนใช้อีกฟอนต์ในเครื่อง หรือฟอนต์ที่บอกด้วย `FormSpareFont`
บน Linux ต้องมีฟอนต์ไทย เช่น `fonts-noto-core` หรือ `fonts-thai-tlwg`

คำอธิบายของทุกคำสั่งอยู่ใน [docs/reference.md](docs/reference.md) และตัวอย่างอยู่ใน `examples/`

## โครงสร้างของ repository

| ที่อยู่ | |
|---|---|
| `bas/formkit.bas` | ตัวโมดูล ทุกคำสั่งมีคำอธิบายอยู่ในไฟล์ |
| `bas/formkit_more.bas` | โมดูลเสริม: วิดเจ็ตและการจัดวางเพิ่มเติม รวม `formkit_widgets`, `formkit_texts` และ `formkit_data` |
| `bas/formkit_extra.bas` | โมดูลเสริม: รวม `formkit_codes` (QR บาร์โค้ด พร้อมเพย์), `formkit_thai` (การตัดคำไทย) และ `formkit_frames` (dataframe) |
| `bas/formkit_icons.bas` | โมดูลเสริม: ไอคอนของ [Alovira](https://github.com/thirawat27/Alovira) สร้างด้วย `tools/icons.py` |
| `docs/` | คู่มือคำสั่ง ตารางเทียบกับ Visual Basic และภาพ |
| `examples/` | `hello`, `calculator`, `notepad`, `shop`, `dashboard`, `gallery` (วิดเจ็ตพื้นฐาน) และ `catalog` (วิดเจ็ตที่เหลือ) |
| `tests/cases/` | โปรแกรมที่มีสคริปต์เมาส์กับคีย์บอร์ด และผลที่ต้องพิมพ์ออกมา |

รันชุดทดสอบด้วยตัวรัน conformance ของ QBNex หลัง `qbit install siamtext codemark dataframe qbtest`:
`cargo run -p qbnex-conformance -- --cases <formkit>/tests/cases`

## สัญญาอนุญาต

[MIT](LICENSE): ใช้ แก้ไข และขายสิ่งที่ทำจากมันได้ ขอแค่เก็บประกาศลิขสิทธิ์และข้อความใบอนุญาตไว้กับสำเนาของ formkit
