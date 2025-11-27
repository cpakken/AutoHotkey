#Requires AutoHotkey v2.0
; Global variables
LastMinimizedWindow := ""
PreviouslyActiveWindow := ""
; Initialize Previous Window
try {
    PreviouslyActiveWindow := WinGetID("A")
}
; Register Shell Hook to track window state changes
; This allows us to detect when a window is minimized by ANY means (mouse, Win+Down, etc.)
DllCall("RegisterShellHookWindow", "Ptr", A_ScriptHwnd)
MsgNum := DllCall("RegisterWindowMessage", "Str", "SHELLHOOK")
OnMessage(MsgNum, ShellMessage)
ShellMessage(wParam, lParam, msg, hwnd) {
    global LastMinimizedWindow, PreviouslyActiveWindow

    ; HSHELL_WINDOWACTIVATED (4) or HSHELL_RUDEAPPACTIVATED (32772)
    if (wParam == 4 || wParam == 32772) {
        ; lParam is the handle of the new active window

        ; Check if the PREVIOUS window is now minimized
        if (PreviouslyActiveWindow != "" && WinExist(PreviouslyActiveWindow)) {
            try {
                min_max := WinGetMinMax(PreviouslyActiveWindow)
                if (min_max == -1) { ; -1 is Minimized
                    LastMinimizedWindow := PreviouslyActiveWindow
                }
            }
        }

        PreviouslyActiveWindow := lParam
    }
}
; CapsLock ↔ Esc
CapsLock::Esc
Esc::CapsLock

; These work without any extra directive
<!c:: Send "{Blind}!{Right}"
<!z:: Send "{Blind}!{Left}"

<#e:: {
    Send "#^{Right}" ; Win + E  → next desktop
    Sleep 50
    Send "!{Tab}"    ; Refocus
}

<#q:: {
    Send "#^{Left}" ; Win + Q  → previous desktop
    Sleep 50
    Send "!{Tab}"   ; Refocus
}

; Window Snapping / Movement
#a:: Send "{Blind}{Left}"    ; Win + A → Win + Left
#d:: Send "{Blind}{Right}"   ; Win + D → Win + Right
#s:: Send "{Blind}{Down}"    ; Win + S → Win + Down
#w:: Send "{Blind}{Up}"      ; Win + W → Win + Up
; Minimize / Restore
#+s:: WinMinimize "A"        ; Win + Shift + S → Minimize Active Window
#+w:: {
    global LastMinimizedWindow
    if (WinExist("A")) {
        active_id := WinGetID("A")
        min_max := WinGetMinMax(active_id)

        ; If window is Normal (0), Maximize it
        if (min_max == 0) {
            WinMaximize(active_id)
            return
        }
    }

    ; If window is already Maximized (1) or we fell through, try to restore last minimized
    if (LastMinimizedWindow != "" && WinExist(LastMinimizedWindow)) {
        WinRestore(LastMinimizedWindow)
        WinActivate(LastMinimizedWindow)
        LastMinimizedWindow := "" ; Clear after restore
    }
}
#z:: Send "#+{Left}"
#c:: Send "#+{Right}"

#+e:: Send "#e"              ; Win+Shift+E → Win+E (Explorer)
#x:: Send "#a"    ; Win + X → Win + Left (Same as Win + A)

^+w:: WinClose "A" ; Ctrl + Shift + W → Close Active Window

; Prevent Alt alone from activating menus, but keep chords working
~LAlt:: Send "{Blind}{vkE8}"