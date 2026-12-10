# From Visual Basic

What you drag from the toolbox in Visual Basic is one line in formkit. There is no
designer and there are no events: the loop says what is in the window, and a widget
gives back its value.

```vb
' Visual Basic                              ' formkit
Private Sub Button1_Click(...)              IF Button("Save") THEN
    Save(TextBox1.Text)                         Save name$
End Sub                                     END IF
```

## The toolbox

| Visual Basic | formkit |
|---|---|
| Button | `Button`, `PrimaryButton`, with `NextIcon` for an image |
| TextBox | `TextBox`; `TextArea` for MultiLine; `NextPassword`, `NextReadOnly`, `NextMaxLen` |
| MaskedTextBox | `NextMask "(###) ###-####"` before a `TextBox` |
| AutoComplete, ComboBox DropDown | `NextList "a\|b\|c"` before a `TextBox` |
| ComboBox DropDownList | `ComboBox` |
| NumericUpDown | `NumberBox` |
| CheckBox, RadioButton | `CheckBox`, `SwitchBox`, `RadioButton` |
| Label, LinkLabel | `Label`, `Heading`, `SmallText`, `Paragraph`, `LinkText` |
| ListBox, CheckedListBox | `ListBox`, `CheckListBox` |
| TreeView | `TreeBox` |
| ListView (details) | `TableBox` |
| DataGridView | `GridBox` |
| DateTimePicker, MonthCalendar | `DateBox`, `CalendarBox` |
| ColorDialog | `ColorBox` |
| TrackBar, ProgressBar | `SliderBar`, `ProgressBar` (Marquee: `ProgressBar -1`) |
| PictureBox | `PictureBox`; an animated one is `SpriteBox` |
| Chart | `ChartBox` |
| GroupBox, Panel | `PanelBox`, `PanelAt`, `ScrollBox` |
| TabControl | `TabBar` and a `SELECT CASE` |
| SplitContainer | `SplitBar` |
| FlowLayoutPanel, TableLayoutPanel | `ColumnAt`, `RowOf`, `RowWidths` |
| MenuStrip, ContextMenuStrip | `MenuBar`, `PopupMenu` |
| ToolStrip, StatusStrip | `ToolBar`, `StatusBar` |
| ToolTip | `NextTip` |
| Timer | `FormTimer` |
| OpenFileDialog, SaveFileDialog, FolderBrowserDialog | `OpenBox`, `SaveBox`, `FolderBox` |
| MessageBox.Show, InputBox | `MsgBox`, `AskBox`, `InputBox` |
| Form2.ShowDialog | `DO WHILE DialogOpen(...)` ... `LOOP` |
| UserControl | a `FUNCTION` with `CustomBox` |

## Properties and events

| Visual Basic | formkit |
|---|---|
| `Enabled = False` | `NextDisabled` |
| `Visible = False` | an `IF` around the widget |
| `Anchor`, `Dock` | use `FormWidth`, `FormHeight` and `SpaceBelow` for the sizes |
| `BackColor`, `ForeColor`, `Font` | `NextStyle`, `FormStyle` |
| `TabIndex` | the order of the lines |
| `Text` of a form, `FormBorderStyle.Sizable` | `Form title$, w, h`, `FormResizable` |
| `Click` | `IF Button(...) THEN` |
| `TextChanged`, `SelectedIndexChanged` | `IF IsChanged THEN` after the widget |
| `DoubleClick` of a list, Enter | `IF IsEntered THEN` |
| `MouseHover` | `IF IsHovered THEN` |
| `KeyDown` of a form (KeyPreview) | `IF FormKey("F5") THEN` |
| `FormClosing` with `e.Cancel = True` | `IF FormClosing THEN ... FormKeepOpen` |
| `Paint` | `FormBox`, `FormLine`, `FormCircle`, `FormText` after the widget |

## Already in QBNex

Files dropped on the window (`_ACCEPTFILEDROP`, `_DROPPEDFILE$`), the printer (`LPRINT`,
`_PRINTIMAGE`), the clipboard (`_CLIPBOARD$`) and sounds need no widget.

Not there: text with several fonts in one box (RichTextBox), an icon beside the clock
(NotifyIcon), and windows inside a window that can be moved around (MDI).
