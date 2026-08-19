; ================================================================
; PHIM DIEU KHIEN:
;   F9  = Bat/Tat macro (toggle chay/dung)
;   F10 = Dung khan cap ngay lap tuc
; ================================================================

#SingleInstance Force
#Persistent
CoordMode, Mouse, Screen
CoordMode, Pixel, Screen
SendMode Input

; ================= CONFIG - CHINH LAI CHO DUNG =================

; Toa do tam cac o dap an
AnswerX1 := 476,  AnswerY1 := 414   ; dapan_A
AnswerX2 := 1376, AnswerY2 := 405   ; dapan_B
AnswerX3 := 516,  AnswerY3 := 522   ; dapan_C
AnswerX4 := 1428, AnswerY4 := 522   ; dapan_D
AnswerCount := 4

; Nut Kiem tra / Cau tiep theo
CheckBtnX := 1858, CheckBtnY := 981

; Nut Back
BackX := 42, BackY := 156

; Nut luon duoc bam ngay sau Back
AfterBackX := 278, AfterBackY := 144
AfterBackColor := "9EA3AD"

; Nut Open Question
OpenQuestionX := 445, OpenQuestionY := 967

; Mau RGB cua dap an dung, khong co tien to 0x
CorrectColor := "F0FDF4"
ColorTolerance := 8

; Thoi gian cho (ms) - tang nhe de trang web xu ly on dinh hon
WaitAfterClick := 500
WaitAfterCheck := 800
WaitBeforeNextLoop := 400

; Gioi han an toan
MaxLoops := 500

; Dap an thu dau tien: 1=A, 2=B, 3=C, 4=D
InitialAnswer := 1

; Cau hinh tim mau xanh
ColorScanTimeout := 3000
ColorScanInterval := 100

; ================================================================

Running := false
LoopCount := 0

F9::
    Running := !Running

    if (Running) {
        LoopCount := 0
        ToolTip, Macro DANG CHAY (F10 de dung khan cap)
        SetTimer, RemoveTip, -1000
        SetTimer, MainLoop, -100
    } else {
        SetTimer, MainLoop, Off
        ToolTip, Macro DA DUNG
        SetTimer, RemoveTip, -1000
    }
return

F10::
    Running := false
    SetTimer, MainLoop, Off
    ToolTip, DA DUNG KHAN CAP
    SetTimer, RemoveTip, -1000
return

RemoveTip:
    ToolTip
return

MainLoop:
    ; Khong cho hai vong chay chong len nhau.
    SetTimer, MainLoop, Off

    if (!Running)
        return

    LoopCount++

    if (LoopCount > MaxLoops) {
        Running := false
        ToolTip, Da dat gioi han %MaxLoops% vong - tu dung de an toan
        SetTimer, RemoveTip, -2000
        return
    }

    ; Buoc 1: chon dap an thu dau tien.
    ChosenIndex := InitialAnswer
    ClickAnswer(ChosenIndex)
    if (!WaitStep(WaitAfterClick))
        return

    ; Buoc 2: bam Check.
    Click, %CheckBtnX%, %CheckBtnY%
    if (!WaitStep(WaitAfterCheck))
        return

    ; Buoc 3: tim va luu vi tri dap an mau xanh.
    CorrectIndex := WaitForCorrectAnswer(ColorScanTimeout, ColorScanInterval)

    if (!Running)
        return

    if (CorrectIndex = 0) {
        Running := false
        ToolTip, Khong tim thay dap an mau xanh - macro da dung
        SetTimer, RemoveTip, -2500
        return
    }

    ; Buoc 4: Back.
    Click, %BackX%, %BackY%
    if (!WaitStep(WaitAfterClick))
        return

    ; Luon bam nut phu sau Back.
    Click, %AfterBackX%, %AfterBackY%
    if (!WaitStep(WaitAfterClick))
        return

    ; Buoc 5: Open Question.
    Click, %OpenQuestionX%, %OpenQuestionY%
    if (!WaitStep(WaitAfterClick))
        return

    ; Buoc 6: chon dap an da luu.
    ClickAnswer(CorrectIndex)
    if (!WaitStep(WaitAfterClick))
        return

    ; Buoc 7: bam Check hai lan.
    Click, %CheckBtnX%, %CheckBtnY%
    if (!WaitStep(WaitAfterCheck))
        return

    Click, %CheckBtnX%, %CheckBtnY%
    if (!WaitStep(WaitAfterClick))
        return

    ; Buoc 8: Open Question.
    Click, %OpenQuestionX%, %OpenQuestionY%
    if (!WaitStep(WaitAfterClick))
        return

    ; Buoc 9: quay lai buoc 1.
    if (Running)
        SetTimer, MainLoop, % -WaitBeforeNextLoop
return

ClickAnswer(idx) {
    global AnswerX1, AnswerY1, AnswerX2, AnswerY2
    global AnswerX3, AnswerY3, AnswerX4, AnswerY4

    if (idx = 1)
        Click, %AnswerX1%, %AnswerY1%
    else if (idx = 2)
        Click, %AnswerX2%, %AnswerY2%
    else if (idx = 3)
        Click, %AnswerX3%, %AnswerY3%
    else if (idx = 4)
        Click, %AnswerX4%, %AnswerY4%
}

FindCorrectAnswer() {
    global AnswerX1, AnswerY1, AnswerX2, AnswerY2
    global AnswerX3, AnswerY3, AnswerX4, AnswerY4
    global CorrectColor, ColorTolerance, AnswerCount

    Loop, %AnswerCount%
    {
        idx := A_Index

        if (idx = 1)
            x := AnswerX1, y := AnswerY1
        else if (idx = 2)
            x := AnswerX2, y := AnswerY2
        else if (idx = 3)
            x := AnswerX3, y := AnswerY3
        else if (idx = 4)
            x := AnswerX4, y := AnswerY4

        PixelGetColor, colorFound, %x%, %y%, RGB
        colorFound := SubStr(colorFound, 3)

        if (ColorsMatch(colorFound, CorrectColor, ColorTolerance))
            return idx
    }

    return 0
}

WaitForCorrectAnswer(timeoutMs, intervalMs) {
    global Running
    startTime := A_TickCount

    while (Running && (A_TickCount - startTime) < timeoutMs) {
        index := FindCorrectAnswer()

        if (index != 0)
            return index

        Sleep, %intervalMs%
    }

    return 0
}

WaitStep(milliseconds) {
    global Running
    Sleep, %milliseconds%
    return Running
}

ColorsMatch(c1, c2, tolerance) {
    r1 := "0x" . SubStr(c1, 1, 2)
    g1 := "0x" . SubStr(c1, 3, 2)
    b1 := "0x" . SubStr(c1, 5, 2)

    r2 := "0x" . SubStr(c2, 1, 2)
    g2 := "0x" . SubStr(c2, 3, 2)
    b2 := "0x" . SubStr(c2, 5, 2)

    r1 += 0
    g1 += 0
    b1 += 0
    r2 += 0
    g2 += 0
    b2 += 0

    return (Abs(r1 - r2) <= tolerance
        && Abs(g1 - g2) <= tolerance
        && Abs(b1 - b2) <= tolerance)
}
