using System;
using System.Collections.Generic;
using System.Linq;

namespace ShortcutOverlay
{
    [Flags]
    public enum Mods { None = 0, Ctrl = 1, Alt = 2, Shift = 4, Win = 8 }

    public sealed class Shortcut
    {
        public Mods Mods;
        public string Key;      // Anzeige-Name der Taste, z. B. "C", "F4", "←"
        public string Title;
        public bool Enabled = true;
        public Shortcut(Mods m, string key, string title, bool enabled = true) { Mods = m; Key = key; Title = title; Enabled = enabled; }
    }

    public sealed class ShortcutGroup
    {
        public string Name;
        public List<Shortcut> Items = new List<Shortcut>();
        public ShortcutGroup(string name) { Name = name; }
    }

    public static class Keys
    {
        public static string ModsLabel(Mods m)
        {
            var parts = new List<string>();
            if (m.HasFlag(Mods.Win)) parts.Add("Win");
            if (m.HasFlag(Mods.Ctrl)) parts.Add(Lang.T("Strg"));
            if (m.HasFlag(Mods.Alt)) parts.Add("Alt");
            if (m.HasFlag(Mods.Shift)) parts.Add(Lang.T("Umschalt"));
            return string.Join(" + ", parts);
        }

        public static IEnumerable<string> ModChips(Mods m)
        {
            if (m.HasFlag(Mods.Win)) yield return "⊞ Win";
            if (m.HasFlag(Mods.Ctrl)) yield return Lang.T("Strg");
            if (m.HasFlag(Mods.Alt)) yield return "Alt";
            if (m.HasFlag(Mods.Shift)) yield return Lang.T("⇧ Umschalt");
        }

        static readonly Dictionary<string, string> KeyNames = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            ["del"] = "Entf", ["delete"] = "Entf", ["entf"] = "Entf", ["entfernen"] = "Entf",
            ["ins"] = "Einfg", ["insert"] = "Einfg", ["einfg"] = "Einfg", ["einfügen"] = "Einfg",
            ["home"] = "Pos1", ["pos1"] = "Pos1", ["end"] = "Ende", ["ende"] = "Ende",
            ["pgup"] = "Bild ↑", ["pageup"] = "Bild ↑", ["page up"] = "Bild ↑", ["bild auf"] = "Bild ↑", ["bildauf"] = "Bild ↑",
            ["pgdn"] = "Bild ↓", ["pagedown"] = "Bild ↓", ["page down"] = "Bild ↓", ["bild ab"] = "Bild ↓", ["bildab"] = "Bild ↓",
            ["left"] = "←", ["nach-links"] = "←", ["links"] = "←", ["pfeil links"] = "←", ["leftarrow"] = "←",
            ["right"] = "→", ["nach-rechts"] = "→", ["rechts"] = "→", ["pfeil rechts"] = "→", ["rightarrow"] = "→",
            ["up"] = "↑", ["nach-oben"] = "↑", ["oben"] = "↑", ["pfeil oben"] = "↑", ["uparrow"] = "↑",
            ["down"] = "↓", ["nach-unten"] = "↓", ["unten"] = "↓", ["pfeil unten"] = "↓", ["downarrow"] = "↓",
            ["enter"] = "↵ Eingabe", ["return"] = "↵ Eingabe", ["eingabe"] = "↵ Eingabe", ["eingabetaste"] = "↵ Eingabe",
            ["space"] = "Leertaste", ["spacebar"] = "Leertaste", ["leertaste"] = "Leertaste", ["leer"] = "Leertaste",
            ["tab"] = "Tab ⇥", ["tabulator"] = "Tab ⇥",
            ["esc"] = "Esc", ["escape"] = "Esc",
            ["backspace"] = "⌫", ["back"] = "⌫", ["rücktaste"] = "⌫", ["rück"] = "⌫",
            ["prtsc"] = "Druck", ["printscreen"] = "Druck", ["print screen"] = "Druck", ["druck"] = "Druck",
            ["pause"] = "Pause", ["break"] = "Pause",
            // Französisch
            ["suppr"] = "Entf", ["inser"] = "Einfg", ["origine"] = "Pos1", ["début"] = "Pos1", ["fin"] = "Ende",
            ["pg. préc"] = "Bild ↑", ["pg.préc"] = "Bild ↑", ["page précédente"] = "Bild ↑",
            ["pg. suiv"] = "Bild ↓", ["pg.suiv"] = "Bild ↓", ["page suivante"] = "Bild ↓",
            ["gauche"] = "←", ["droite"] = "→", ["haut"] = "↑", ["bas"] = "↓",
            ["entrée"] = "↵ Eingabe", ["espace"] = "Leertaste", ["échap"] = "Esc", ["retour arrière"] = "⌫", ["impr. écran"] = "Druck",
            ["plus"] = "+", ["add"] = "+", ["num +"] = "+", ["minus"] = "-", ["subtract"] = "-", ["num -"] = "-",
            ["comma"] = ",", ["komma"] = ",", ["period"] = ".", ["punkt"] = ".",
        };

        public static string NormalizeKey(string k)
        {
            k = k.Trim();
            if (k.Length == 0) return k;
            if (KeyNames.TryGetValue(k, out var n)) return Lang.T(n);
            if (k.Length == 1) return k.ToUpperInvariant();
            if (k.Length <= 3 && (k[0] == 'F' || k[0] == 'f') && int.TryParse(k.Substring(1), out _)) return "F" + k.Substring(1);
            return Lang.T(char.ToUpper(k[0]) + k.Substring(1));
        }

        static Mods? ModToken(string t)
        {
            switch (t.Trim().ToLowerInvariant())
            {
                case "strg": case "ctrl": case "control": case "steuerung": return Mods.Ctrl;
                case "alt": case "altgr": return Mods.Alt;
                case "umschalt": case "umsch": case "shift": case "maj": case "majuscule": case "hochstelltaste": case "⇧": return Mods.Shift;
                case "win": case "windows": case "windows-logo-taste": case "⊞": case "cmd": return Mods.Win;
                default: return null;
            }
        }

        /// Parst "Strg+Umschalt+S", "Ctrl+Plus", "Strg++", "Alt+F4" usw.
        public static bool TryParse(string s, out Mods mods, out string key)
        {
            mods = Mods.None; key = null;
            if (string.IsNullOrWhiteSpace(s)) return false;
            s = s.Trim();
            // nur den ersten Eintrag nehmen, falls mehrere ("Strg+C, Strg+Einfg")
            int comma = s.IndexOf(", ", StringComparison.Ordinal);
            if (comma > 0) s = s.Substring(0, comma);
            var tokens = new List<string>();
            var cur = "";
            for (int i = 0; i < s.Length; i++)
            {
                char c = s[i];
                if (c == '+' && cur.Length > 0) { tokens.Add(cur); cur = ""; }
                else cur += c;
            }
            if (cur.Length > 0) tokens.Add(cur);
            if (tokens.Count < 2) return false;
            for (int i = 0; i < tokens.Count - 1; i++)
            {
                var m = ModToken(tokens[i]);
                if (m == null) return false;
                mods |= m.Value;
            }
            var last = tokens[tokens.Count - 1].Trim();
            if (last.Length == 0 || ModToken(last) != null) return false;
            if (last.Length > 14) return false;
            key = NormalizeKey(last);
            return mods != Mods.None;
        }

        /// Kompakte Listen: "Mods|Taste|Beschreibung", Mods als "Strg+Umschalt" usw.
        public static List<Shortcut> ParseTable(string table)
        {
            var list = new List<Shortcut>();
            foreach (var raw in table.Split('\n'))
            {
                var line = raw.Trim();
                if (line.Length == 0 || line.StartsWith("#")) continue;
                var p = line.Split('|');
                if (p.Length < 3) continue;
                if (p.Length > 3 && !p[3].Contains(Lang.Code)) continue; // gilt nur in anderen Sprachen
                Mods m = Mods.None;
                foreach (var t in p[0].Split('+'))
                {
                    var mm = ModToken(t); if (mm != null) m |= mm.Value;
                }
                list.Add(new Shortcut(m, NormalizeKey(p[1]), Lang.T(p[2].Trim())));
            }
            return list;
        }

        public static string DedupKey(Mods m, string key) => ((int)m) + "|" + key.ToUpperInvariant();
    }
}
