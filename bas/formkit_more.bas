'===============================================================================
' formkit_more ('$IMPORT:'formkit_more')
'===============================================================================
' More widgets for formkit, for programs that want them: a program that imports
' only formkit does not get their names, nor the time to compile them.
'
'   '$IMPORT:'formkit'
'   '$IMPORT:'formkit_more'
'   Form "Shop", 640, 480
'   DO WHILE FormOpen
'       size = SegmentBar("S|M|L", size)
'       stay$ = DateRangeBox("Stay", stay$)
'   LOOP
'   SYSTEM
'
' It is three modules together. A program that needs only one of them compiles faster
' when it imports that one:
'
'   formkit_widgets    buttons, fields, pickers, containers, notices and layout
'   formkit_texts      MarkdownBox CodeView ImageView CarouselBox
'   formkit_data       DataBox TreeTable CheckTreeBox PropertyBox TransferBox OrderBox
'                      KanbanBox MonthBox, and formkit_widgets with them
'===============================================================================

'$IMPORT:'formkit_widgets'
'$IMPORT:'formkit_texts'
'$IMPORT:'formkit_data'
