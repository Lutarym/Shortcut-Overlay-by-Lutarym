using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Automation;

namespace ShortcutOverlay
{
    /// Was über das aktive Programm bekannt ist.
    public sealed class AppSnapshot
    {
        public IntPtr Hwnd;
        public string ProcessName = "";
        public string DisplayName = "";
        public List<ShortcutGroup> MenuGroups = new List<ShortcutGroup>();  // klassische Win32-Menüs
        public List<Shortcut> Controls = new List<Shortcut>();              // per UI Automation
        public List<Shortcut> AltGr = new List<Shortcut>();
        public bool ControlsDone;
        public DateTime Time = DateTime.UtcNow;
    }

    public static class AppReader
    {
        static readonly HashSet<string> SkipUia = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "chrome", "msedge", "firefox", "brave", "opera", "vivaldi", "arc", "librewolf", "waterfox",
            "explorer", "code", "cursor", "searchhost", "startmenuexperiencehost", "shellexperiencehost",
        };

        static readonly Dictionary<IntPtr, AppSnapshot> Cache = new Dictionary<IntPtr, AppSnapshot>();
        static readonly HashSet<IntPtr> Running = new HashSet<IntPtr>();

        /// Liefert sofort, was bekannt ist (Menüs, Prozess), und startet bei Bedarf den langsamen UIA-Scan im Hintergrund.
        public static AppSnapshot Get(IntPtr hwnd, bool readControls, Action<AppSnapshot> onUpdated)
        {
            AppSnapshot snap;
            lock (Cache)
            {
                if (Cache.TryGetValue(hwnd, out snap) && (DateTime.UtcNow - snap.Time).TotalSeconds < 8)
                    return snap;
            }
            snap = new AppSnapshot { Hwnd = hwnd };
            try { FillProcess(snap); } catch { }
            try { ReadWin32Menu(hwnd, snap); } catch { }
            try { snap.AltGr = ReadAltGr(hwnd); } catch { }
            if (!readControls || SkipUia.Contains(snap.ProcessName)) snap.ControlsDone = true;
            lock (Cache)
            {
                if (Cache.TryGetValue(hwnd, out var old) && old.ControlsDone && old.ProcessName == snap.ProcessName && !snap.ControlsDone)
                {
                    snap.Controls = old.Controls; // alte Ergebnisse weiterverwenden, bis der neue Scan fertig ist
                }
                Cache[hwnd] = snap;
                if (Cache.Count > 40)
                    foreach (var k in Cache.Keys.ToList()) if (!Native.IsWindow(k)) Cache.Remove(k);
            }
            if (!snap.ControlsDone)
            {
                lock (Running) { if (Running.Contains(hwnd)) return snap; Running.Add(hwnd); }
                var t = new Thread(() =>
                {
                    List<Shortcut> list = null;
                    try { list = ReadUia(hwnd); } catch { }
                    finally { lock (Running) Running.Remove(hwnd); }
                    if (list != null && list.Count > 0) snap.Controls = list;
                    snap.ControlsDone = true;
                    onUpdated?.Invoke(snap);
                }) { IsBackground = true };
                t.SetApartmentState(ApartmentState.MTA);
                t.Start();
            }
            return snap;
        }

        static void FillProcess(AppSnapshot s)
        {
            var hwnd = s.Hwnd;
            Native.GetWindowThreadProcessId(hwnd, out uint pid);
            // UWP-Apps laufen in ApplicationFrameHost; der echte Prozess gehört zum CoreWindow-Kind
            if (Native.ClassOf(hwnd) == "ApplicationFrameWindow")
            {
                uint child = 0;
                Native.EnumChildWindows(hwnd, (h, _) =>
                {
                    Native.GetWindowThreadProcessId(h, out uint p);
                    if (p != pid) { child = p; return false; }
                    return true;
                }, IntPtr.Zero);
                if (child != 0) pid = child;
            }
            var path = Native.ProcessPath(pid);
            s.ProcessName = path != null ? Path.GetFileNameWithoutExtension(path) : "";
            string name = null;
            try
            {
                if (path != null)
                {
                    var fvi = FileVersionInfo.GetVersionInfo(path);
                    name = fvi.FileDescription;
                    if (string.IsNullOrWhiteSpace(name) || name.Length > 40) name = fvi.ProductName;
                }
            }
            catch { }
            if (string.Equals(s.ProcessName, "explorer", StringComparison.OrdinalIgnoreCase)) name = Lang.T("Datei-Explorer");
            var builtin = BuiltInLists.ForProcess(s.ProcessName);
            if (builtin != null && (string.IsNullOrWhiteSpace(name) || name.Length > 40)) name = builtin.Value.name;
            if (string.IsNullOrWhiteSpace(name)) name = Native.TitleOf(hwnd);
            if (string.IsNullOrWhiteSpace(name)) name = s.ProcessName;
            s.DisplayName = name.Trim();
        }

        static string Clean(string s)
        {
            if (s == null) return "";
            s = s.Replace("&&", "\u0001").Replace("&", "").Replace("\u0001", "&");
            s = s.Replace("...", "…").Trim();
            return s;
        }

        static void ReadWin32Menu(IntPtr hwnd, AppSnapshot snap)
        {
            var menu = Native.GetMenu(hwnd);
            if (menu == IntPtr.Zero) return;
            int n = Native.GetMenuItemCount(menu);
            if (n <= 0 || n > 60) return;
            for (int i = 0; i < n; i++)
            {
                var title = MenuText(menu, i);
                var sub = Native.GetSubMenu(menu, i);
                if (sub == IntPtr.Zero) continue;
                var g = new ShortcutGroup(string.IsNullOrEmpty(title) ? Lang.T("Menü") : title);
                Walk(sub, g, 0);
                if (g.Items.Count > 0) snap.MenuGroups.Add(g);
            }
        }

        static string MenuText(IntPtr menu, int pos)
        {
            var sb = new StringBuilder(512);
            Native.GetMenuString(menu, (uint)pos, sb, 512, Native.MF_BYPOSITION);
            return Clean(sb.ToString().Split('\t')[0]);
        }

        static void Walk(IntPtr menu, ShortcutGroup g, int depth)
        {
            if (depth > 4) return;
            int n = Native.GetMenuItemCount(menu);
            if (n <= 0 || n > 300) return;
            for (int i = 0; i < n; i++)
            {
                var sub = Native.GetSubMenu(menu, i);
                if (sub != IntPtr.Zero) { Walk(sub, g, depth + 1); continue; }
                var sb = new StringBuilder(512);
                if (Native.GetMenuString(menu, (uint)i, sb, 512, Native.MF_BYPOSITION) <= 0) continue;
                var parts = sb.ToString().Split('\t');
                if (parts.Length < 2) continue;
                if (!Keys.TryParse(parts[1], out var mods, out var key)) continue;
                uint state = Native.GetMenuState(menu, (uint)i, Native.MF_BYPOSITION);
                bool enabled = (state & (Native.MF_GRAYED | Native.MF_DISABLED)) == 0;
                g.Items.Add(new Shortcut(mods, key, Clean(parts[0]), enabled));
            }
        }

        static readonly Regex InName = new Regex(@"\s*[\(\[]\s*((?:Strg|Ctrl|Alt|Umschalt|Shift|Maj|Win)\s*\+[^\)\]]{1,30})[\)\]]", RegexOptions.IgnoreCase);

        static List<Shortcut> ReadUia(IntPtr hwnd)
        {
            var result = new List<Shortcut>();
            var seen = new HashSet<string>();
            var root = AutomationElement.FromHandle(hwnd);
            if (root == null) return result;
            var cr = new CacheRequest { TreeScope = TreeScope.Element, AutomationElementMode = AutomationElementMode.None };
            cr.Add(AutomationElement.NameProperty);
            cr.Add(AutomationElement.AcceleratorKeyProperty);
            cr.Add(AutomationElement.HelpTextProperty);
            cr.Add(AutomationElement.IsEnabledProperty);
            AutomationElementCollection all;
            using (cr.Activate())
            {
                all = root.FindAll(TreeScope.Descendants, Condition.TrueCondition);
            }
            int count = 0;
            foreach (AutomationElement e in all)
            {
                if (++count > 6000) break;
                string name, acc, help; bool enabled;
                try
                {
                    name = e.Cached.Name ?? "";
                    acc = e.Cached.AcceleratorKey ?? "";
                    help = e.Cached.HelpText ?? "";
                    enabled = e.Cached.IsEnabled;
                }
                catch { continue; }
                string title = name; string combo = null;
                if (!string.IsNullOrWhiteSpace(acc)) combo = acc;
                else
                {
                    var m = InName.Match(name);
                    if (m.Success) { combo = m.Groups[1].Value; title = InName.Replace(name, ""); }
                    else
                    {
                        m = InName.Match(help);
                        if (m.Success) combo = m.Groups[1].Value;
                    }
                }
                if (combo == null) continue;
                title = Clean(title.Split('\t')[0]);
                if (title.Length == 0 || title.Length > 60) continue;
                if (!Keys.TryParse(combo, out var mods, out var key)) continue;
                var dk = Keys.DedupKey(mods, key);
                if (!seen.Add(dk)) continue;
                result.Add(new Shortcut(mods, key, title, enabled));
            }
            return result;
        }

        static readonly uint[] AltGrKeys = Enumerable.Range(0x30, 10).Concat(Enumerable.Range(0x41, 26))
            .Concat(new[] { 0xBA, 0xBB, 0xBC, 0xBD, 0xBE, 0xBF, 0xC0, 0xDB, 0xDC, 0xDD, 0xDE, 0xDF, 0xE2 }).Select(x => (uint)x).ToArray();

        static List<Shortcut> ReadAltGr(IntPtr hwnd)
        {
            var list = new List<Shortcut>();
            uint tid = Native.GetWindowThreadProcessId(hwnd, out _);
            var hkl = Native.GetKeyboardLayout(tid);
            foreach (var shift in new[] { false, true })
            {
                foreach (var vk in AltGrKeys)
                {
                    var baseChar = Translate(vk, hkl, false, false);
                    var ch = Translate(vk, hkl, true, shift);
                    if (string.IsNullOrEmpty(ch) || string.IsNullOrEmpty(baseChar)) continue;
                    if (ch == Translate(vk, hkl, false, shift)) continue; // nichts Besonderes
                    var mods = Mods.Ctrl | Mods.Alt | (shift ? Mods.Shift : 0);
                    list.Add(new Shortcut(mods, baseChar.ToUpperInvariant(), ch + "   " + Lang.T(CharName(ch))));
                }
            }
            return list;
        }

        static string Translate(uint vk, IntPtr hkl, bool altgr, bool shift)
        {
            var state = new byte[256];
            if (shift) { state[0x10] = 0x80; state[0xA0] = 0x80; }
            if (altgr) { state[0x11] = 0x80; state[0x12] = 0x80; state[0xA2] = 0x80; state[0xA5] = 0x80; }
            uint scan = Native.MapVirtualKeyEx(vk, 0, hkl);
            var sb = new StringBuilder(8);
            int r = Native.ToUnicodeEx(vk, scan, state, sb, 8, 4, hkl);
            if (r < 0)
            {
                // Tote Taste (z. B. ^ oder ´): Zeichen trotzdem anzeigen
                return sb.Length > 0 ? sb.ToString(0, 1) : null;
            }
            if (r == 0) return null;
            var s = sb.ToString(0, Math.Min(r, sb.Length));
            if (s.Length == 0 || char.IsControl(s[0])) return null;
            return s;
        }

        static string CharName(string ch)
        {
            switch (ch)
            {
                case "@": return "At-Zeichen";
                case "€": return "Euro";
                case "{": return "geschweifte Klammer auf";
                case "}": return "geschweifte Klammer zu";
                case "[": return "eckige Klammer auf";
                case "]": return "eckige Klammer zu";
                case "\\": return "Backslash";
                case "|": return "senkrechter Strich";
                case "~": return "Tilde";
                case "µ": return "Mikro";
                case "²": return "hoch 2";
                case "³": return "hoch 3";
                default: return "";
            }
        }
    }
}
