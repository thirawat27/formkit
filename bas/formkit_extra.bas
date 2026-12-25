'===============================================================================
' formkit_extra ('$IMPORT:'formkit_extra')
'===============================================================================
' Widgets of formkit that stand on other packages. A program that does not
' import this module does not pay for them. It is three modules together; one that
' needs only one of them compiles much faster when it imports that one:
'
'   formkit_codes    QrBox BarcodeBox PromptPayBox           (codemark, siamtext)
'   formkit_thai     ThaiText: Thai lines that end between words        (siamtext)
'   formkit_frames   FrameHeads FrameCells FrameSeries FrameChart:
'                    tables and charts of a dataframe                  (dataframe)
'===============================================================================

'$IMPORT:'formkit_codes'
'$IMPORT:'formkit_thai'
'$IMPORT:'formkit_frames'
