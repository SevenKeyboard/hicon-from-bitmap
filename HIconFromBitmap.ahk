#Requires AutoHotkey v1.1.21+
;==============================================================
; HIconFromBitmap — Creates an HICON from a GDI+ pBitmap with automatic disposal (__Delete + OnExit fallback)
;
; GitHub: https://github.com/SevenKeyboard/hicon-from-bitmap
; Author: SevenKeyboard Ltd. (2026)
; License: The Unlicense
;==============================================================
class VersionManager_HIconFromBitmap
{
    static _ := VersionManager_HIconFromBitmap._init()
    _init()    {
        global
        HICONFROMBITMAP_VERSION := "1.0.0"
    }
}
class HIconFromBitmap
{
    __new(pBitmap)    {
        static Ok := 0
        this._hIcon := 0
        if (pBitmap && dllCall("Gdiplus.dll\GdipCreateHICONFromBitmap", "Ptr",pBitmap, "Ptr*",hIcon := 0, "Int") == Ok)
            this._hIcon := hIcon
        if (this._hIcon)
            this.base.OnExitDisposer.register(this._hIcon)
    }
    __delete()    {
        if (this._hIcon)    {
            this.base.OnExitDisposer.unregister(this._hIcon)
            dllCall("User32.dll\DestroyIcon", "Ptr",this._hIcon, "Int")
            this._hIcon := 0
        }
    }
    HIcon    {
        get  {
            return this._hIcon
        }
    }
    class OnExitDisposer
    {
        static _handles := object()
        register(hIcon)    { ;  static
            static init := false
            if (!init)    {
                init := true
                onExit(objBindMethod(this, "_exiting"))
            }
            if (hIcon := format("{:d}", hIcon))
                this._handles[hIcon] := true
        }
        unregister(hIcon)    { ;  static
            if (this._handles.hasKey(hIcon := format("{:d}", hIcon)))
                this._handles.delete(hIcon)
        }
        _exiting(exitReason, exitCode)    { ;  static
            handles := this._handles.clone()
            this._handles := object()
            for hIcon in handles
                dllCall("User32.dll\DestroyIcon", "Ptr",hIcon, "Int")
        }
    }
}