using System.Collections.Generic;
using System.Linq;

namespace ShortcutOverlay
{
    public static class Collector
    {
        public static List<ShortcutGroup> Build(Mods mods, AppSnapshot app, Settings s)
        {
            var groups = new List<ShortcutGroup>();
            var seen = new HashSet<string>();

            void Add(string name, IEnumerable<Shortcut> items, bool dedup = true)
            {
                var g = new ShortcutGroup(name);
                foreach (var it in items)
                {
                    if (it.Mods != mods) continue;
                    if (dedup && !seen.Add(Keys.DedupKey(it.Mods, it.Key))) continue;
                    g.Items.Add(it);
                }
                if (g.Items.Count > 0) groups.Add(g);
            }

            if (app != null)
            {
                foreach (var mg in app.MenuGroups) Add(mg.Name, mg.Items);
                Add(app.DisplayName.Length > 0 ? app.DisplayName : Lang.T("Aktive App"), app.Controls);
                var builtin = BuiltInLists.ForProcess(app.ProcessName);
                if (builtin != null) Add(builtin.Value.name, builtin.Value.list);
            }
            if (s.ShowTextEditing) Add(Lang.T("Allgemein & Text"), BuiltInLists.TextList);
            if (s.ShowSystem) Add("Windows", BuiltInLists.SystemList);
            if (s.ShowAltGr && app != null && (mods & ~Mods.Shift) == (Mods.Ctrl | Mods.Alt))
                Add(Lang.T("Sonderzeichen (auch mit AltGr)"), app.AltGr, dedup: false);

            // Gleichnamige Gruppen zusammenlegen (z. B. App-Name aus UIA und eingebauter Liste)
            var merged = new List<ShortcutGroup>();
            foreach (var g in groups)
            {
                var ex = merged.FirstOrDefault(m => m.Name == g.Name);
                if (ex != null) ex.Items.AddRange(g.Items); else merged.Add(g);
            }
            return merged;
        }
    }
}
