using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows;
using System.Windows.Interop;
using System.Windows.Threading;
using WF = System.Windows.Forms;

namespace ShortcutOverlay
{
    public static class Program
    {
        [STAThread]
        public static void Main(string[] args)
        {
            using var mutex = new Mutex(true, "Local\\ShortcutOverlay_SingleInstance", out bool isNew);
            var showEvent = new EventWaitHandle(false, EventResetMode.AutoReset, "Local\\ShortcutOverlay_ShowPreview");
            if (!isNew)
            {
                showEvent.Set(); // laufende Instanz zeigt eine Vorschau
                return;
            }
            WF.Application.EnableVisualStyles();
            var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
            var ctl = new Controller(showEvent);
            app.Startup += (s, e) => ctl.Start(args.Contains("--first-run"));
            app.Exit += (s, e) => ctl.Stop();
            app.Run();
            GC.KeepAlive(mutex);
        }
    }

    public sealed class Controller
    {
        const uint MaskTag = 0x5C0E11A7;  // dwExtraInfo eigener Eingaben
        readonly Settings settings = Settings.Load();
        readonly OverlayWindow overlay = new OverlayWindow();
        readonly DispatcherTimer timer = new DispatcherTimer();
        readonly DispatcherTimer previewTimer = new DispatcherTimer { Interval = TimeSpan.FromSeconds(6) };
        readonly HashSet<uint> held = new HashSet<uint>();
        readonly EventWaitHandle showEvent;
        Native.LowLevelProc kbProc, mouseProc;
        IntPtr kbHook, mouseHook;
        Mods cur;
        bool tainted, shownThisHold, previewing;
        Mods shownMods;
        IntPtr shownFor;
        AppSnapshot shownSnap;
        Tray tray;

        public Controller(EventWaitHandle ev) { showEvent = ev; }

        public Settings Settings => settings;

        public void Start(bool firstRun)
        {
            timer.Tick += (s, e) => { timer.Stop(); OnTimer(); };
            previewTimer.Tick += (s, e) => { previewTimer.Stop(); if (previewing) { previewing = false; overlay.HideOverlay(); } };
            overlay.DragFinished += () => tray?.Refresh();
            // Fenster-Handle früh erzeugen, damit das erste Einblenden schnell geht
            new WindowInteropHelper(overlay).EnsureHandle();

            kbProc = KeyboardProc; mouseProc = MouseProc;
            var mod = Native.GetModuleHandle(null);
            kbHook = Native.SetWindowsHookEx(Native.WH_KEYBOARD_LL, kbProc, mod, 0);
            mouseHook = Native.SetWindowsHookEx(Native.WH_MOUSE_LL, mouseProc, mod, 0);

            tray = new Tray(this);
            if (firstRun || !System.IO.File.Exists(System.IO.Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "ShortcutOverlay", "settings.json")))
            {
                settings.Save();
                tray.Balloon("Shortcut Overlay läuft", "Halte Strg, Alt oder Win kurz gedrückt. Einstellungen findest du über das Symbol im Infobereich der Taskleiste (ggf. unter ^).");
            }

            var t = new Thread(() =>
            {
                while (true)
                {
                    showEvent.WaitOne();
                    Application.Current?.Dispatcher.BeginInvoke(new Action(() =>
                    {
                        Preview();
                        tray.Balloon("Shortcut Overlay läuft bereits", "Das Symbol findest du im Infobereich der Taskleiste.");
                    }));
                }
            }) { IsBackground = true };
            t.Start();
        }

        public void Stop()
        {
            if (kbHook != IntPtr.Zero) Native.UnhookWindowsHookEx(kbHook);
            if (mouseHook != IntPtr.Zero) Native.UnhookWindowsHookEx(mouseHook);
            tray?.Dispose();
        }

        public void Quit() => Application.Current.Shutdown();

        // ---------- Tastatur ----------

        static Mods ModOf(uint vk)
        {
            switch (vk)
            {
                case 0x11: case 0xA2: case 0xA3: return Mods.Ctrl;
                case 0x12: case 0xA4: case 0xA5: return Mods.Alt;
                case 0x10: case 0xA0: case 0xA1: return Mods.Shift;
                case 0x5B: case 0x5C: return Mods.Win;
                default: return Mods.None;
            }
        }

        Mods ComputeMods()
        {
            Mods m = Mods.None;
            foreach (var vk in held) m |= ModOf(vk);
            return m;
        }

        [DllImport("user32.dll")] static extern short GetAsyncKeyState(int vk);

        // Gegen "hängende" Tasten (z. B. Win+L sperrt, das Loslassen kommt nie an)
        void VerifyHeld(uint except)
        {
            foreach (var vk in held.ToList())
                if (vk != except && (GetAsyncKeyState((int)vk) & 0x8000) == 0) held.Remove(vk);
        }

        IntPtr KeyboardProc(int nCode, IntPtr wParam, IntPtr lParam)
        {
            if (nCode >= 0)
            {
                var k = Marshal.PtrToStructure<Native.KBDLLHOOKSTRUCT>(lParam);
                if (k.dwExtraInfo == (UIntPtr)MaskTag) return Native.CallNextHookEx(kbHook, nCode, wParam, lParam);
                int msg = wParam.ToInt32();
                bool down = msg == Native.WM_KEYDOWN || msg == Native.WM_SYSKEYDOWN;
                try
                {
                    if (HandleKey(k, down)) return (IntPtr)1;
                }
                catch { }
            }
            return Native.CallNextHookEx(kbHook, nCode, wParam, lParam);
        }

        /// true = Taste schlucken
        bool HandleKey(Native.KBDLLHOOKSTRUCT k, bool down)
        {
            if (overlay.IsDragMode) return false;
            var m = ModOf(k.vkCode);
            if (m == Mods.None)
            {
                if (down)
                {
                    if (cur != Mods.None) tainted = true;
                    Cancel();
                }
                return false;
            }

            if (down)
            {
                VerifyHeld(k.vkCode);
                if (held.Contains(k.vkCode)) return false; // Tastenwiederholung
                held.Add(k.vkCode);
            }
            else held.Remove(k.vkCode);

            var before = cur;
            cur = ComputeMods();
            bool swallow = false;

            if (!down && shownThisHold && (m == Mods.Win || m == Mods.Alt) && !tainted)
            {
                // Loslassen von Win/Alt nach dem Overlay würde sonst Startmenü bzw. Menüleiste öffnen
                swallow = true;
                var vk = (ushort)k.vkCode; var scan = (ushort)k.scanCode; bool ext = (k.flags & 1) != 0;
                Application.Current.Dispatcher.BeginInvoke(new Action(() => SendMasked(vk, scan, ext)));
            }

            if (cur == Mods.None)
            {
                tainted = false; shownThisHold = false;
                Cancel();
                return swallow;
            }
            if (tainted) return swallow;
            if ((cur & settings.TriggerMask) == 0) { Cancel(); return swallow; }
            if (cur == before) return swallow;

            if (overlay.IsVisible && !previewing)
            {
                var mods = cur;
                Application.Current.Dispatcher.BeginInvoke(new Action(() => ShowNow(mods)));
            }
            else
            {
                previewing = false;
                timer.Stop();
                timer.Interval = TimeSpan.FromSeconds(Math.Max(0.05, settings.Delay));
                timer.Start();
                if (before == Mods.None) Application.Current.Dispatcher.BeginInvoke(new Action(Prefetch), DispatcherPriority.Background);
            }
            return swallow;
        }

        void SendMasked(ushort vk, ushort scan, bool ext)
        {
            var inputs = new Native.INPUT[3];
            inputs[0] = Key(0xE8, 0, false, false);
            inputs[1] = Key(0xE8, 0, true, false);
            inputs[2] = Key(vk, scan, true, ext);
            Native.SendInput(3, inputs, Marshal.SizeOf<Native.INPUT>());
        }

        static Native.INPUT Key(ushort vk, ushort scan, bool up, bool ext)
        {
            return new Native.INPUT
            {
                type = Native.INPUT_KEYBOARD,
                U = new Native.InputUnion
                {
                    ki = new Native.KEYBDINPUT
                    {
                        wVk = vk, wScan = scan,
                        dwFlags = (up ? Native.KEYEVENTF_KEYUP : 0) | (ext ? Native.KEYEVENTF_EXTENDEDKEY : 0),
                        dwExtraInfo = (UIntPtr)MaskTag,
                    }
                }
            };
        }

        IntPtr MouseProc(int nCode, IntPtr wParam, IntPtr lParam)
        {
            if (nCode >= 0)
            {
                int msg = wParam.ToInt32();
                if (msg == Native.WM_LBUTTONDOWN || msg == Native.WM_RBUTTONDOWN || msg == Native.WM_MBUTTONDOWN ||
                    msg == Native.WM_XBUTTONDOWN || msg == Native.WM_MOUSEWHEEL || msg == Native.WM_MOUSEHWHEEL)
                {
                    if (!overlay.IsDragMode)
                    {
                        if (cur != Mods.None) tainted = true;
                        if (cur != Mods.None || overlay.IsVisible) Cancel();
                    }
                }
            }
            return Native.CallNextHookEx(mouseHook, nCode, wParam, lParam);
        }

        void Cancel()
        {
            timer.Stop();
            if (overlay.IsVisible)
            {
                previewing = false;
                Application.Current.Dispatcher.BeginInvoke(new Action(() => overlay.HideOverlay()));
            }
        }

        // ---------- Anzeige ----------

        IntPtr ForegroundApp()
        {
            var fg = Native.GetForegroundWindow();
            var own = new WindowInteropHelper(overlay).Handle;
            return fg == own ? IntPtr.Zero : fg;
        }

        void Prefetch()
        {
            var fg = ForegroundApp();
            if (fg != IntPtr.Zero) AppReader.Get(fg, settings.ReadAppControls, OnSnapshotUpdated);
        }

        void OnTimer()
        {
            VerifyHeld(0);
            cur = ComputeMods();
            if (tainted || (cur & settings.TriggerMask) == 0) return;
            ShowNow(cur);
        }

        void ShowNow(Mods mods)
        {
            if (cur != mods || tainted) return;
            var fg = ForegroundApp();
            AppSnapshot snap = null;
            if (fg != IntPtr.Zero)
            {
                try { snap = AppReader.Get(fg, settings.ReadAppControls, OnSnapshotUpdated); } catch { }
            }
            var groups = Collector.Build(mods, snap, settings);
            shownMods = mods; shownFor = fg; shownSnap = snap;
            overlay.ShowFor(mods, groups, snap?.DisplayName, settings, fg);
            shownThisHold = true;
        }

        void OnSnapshotUpdated(AppSnapshot snap)
        {
            Application.Current?.Dispatcher.BeginInvoke(new Action(() =>
            {
                if (overlay.IsVisible && !previewing && !overlay.IsDragMode && shownFor == snap.Hwnd && cur == shownMods)
                    overlay.ShowFor(shownMods, Collector.Build(shownMods, snap, settings), snap.DisplayName, settings, shownFor);
            }));
        }

        public void Preview(Mods mods = Mods.Ctrl)
        {
            if (overlay.IsDragMode) return;
            previewing = true;
            overlay.ShowFor(mods, Collector.Build(mods, null, settings), Lang.T("Vorschau · {0}", Lang.T(Theme.For(settings.Design).Name)), settings, IntPtr.Zero);
            previewTimer.Stop(); previewTimer.Start();
        }

        public void StartPositionDrag()
        {
            previewing = false;
            overlay.HideOverlay();
            overlay.StartDrag(settings);
        }

        public void SettingsChanged(bool preview)
        {
            settings.Save();
            if (preview) Preview();
        }
    }
}
