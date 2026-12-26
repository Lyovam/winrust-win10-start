// Win10Start — opens the native Windows 10 Start menu from WinRust's bar.
// How it works: sends Ctrl+Esc to the shell. The native Start menu opens
// only when Windows Explorer (explorer.exe) is the shell.
using System;
using System.Runtime.InteropServices;

static class Program
{
    [DllImport("user32.dll")]
    static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);

    [STAThread]
    static void Main()
    {
        keybd_event(0x11, 0, 0, UIntPtr.Zero); // Ctrl down
        keybd_event(0x1B, 0, 0, UIntPtr.Zero); // Esc down
        keybd_event(0x1B, 0, 2, UIntPtr.Zero); // Esc up
        keybd_event(0x11, 0, 2, UIntPtr.Zero); // Ctrl up
    }
}
