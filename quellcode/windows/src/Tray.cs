using System;
using System.Drawing;
using System.Linq;
using WF = System.Windows.Forms;

namespace ShortcutOverlay
{
    public sealed class Tray : IDisposable
    {
        readonly Controller ctl;
        readonly WF.NotifyIcon icon;
        Settings S => ctl.Settings;

        public Tray(Controller c)
        {
            ctl = c;
            Icon ico;
            try
            {
                using var s = typeof(Tray).Assembly.GetManifestResourceStream("app.ico");
                ico = new Icon(s, WF.SystemInformation.SmallIconSize);
            }
            catch { ico = SystemIcons.Application; }
            icon = new WF.NotifyIcon { Icon = ico, Text = "Shortcut Overlay", Visible = true };
            icon.DoubleClick += (s, e) => ctl.Preview();
            Refresh();
        }

        public void Balloon(string title, string text)
        {
            try { icon.ShowBalloonTip(6000, Lang.T(title), Lang.T(text), WF.ToolTipIcon.Info); } catch { }
        }

        public void Refresh()
        {
            var old = icon.ContextMenuStrip;
            var m = new WF.ContextMenuStrip();
            m.Items.Add(new WF.ToolStripMenuItem("Shortcut Overlay " + AboutWindow.Version) { Enabled = false });
            m.Items.Add(new WF.ToolStripSeparator());

            // Verzögerung
            var delay = new WF.ToolStripMenuItem(Lang.T("Verzögerung"));
            foreach (var v in new[] { 0.0, 0.3, 0.6, 1.0, 1.5 })
                delay.DropDownItems.Add(Check(v == 0 ? "Sofort" : v.ToString("0.0", System.Globalization.CultureInfo.CurrentUICulture) + " s", Math.Abs(S.Delay - v) < 0.01, () => { S.Delay = v; ctl.SettingsChanged(false); }));
            m.Items.Add(delay);

            // Position
            var pos = new WF.ToolStripMenuItem(Lang.T("Position"));
            foreach (var (p, label) in new[]
            {
                (Placement.Center, "Mitte"), (Placement.Top, "Oben"), (Placement.Bottom, "Unten"), (Placement.Left, "Links"), (Placement.Right, "Rechts"),
                (Placement.TopLeft, "Oben links"), (Placement.TopRight, "Oben rechts"), (Placement.BottomLeft, "Unten links"), (Placement.BottomRight, "Unten rechts"),
                (Placement.Mouse, "Am Mauszeiger"),
            })
            {
                if (p == Placement.TopLeft || p == Placement.Mouse) pos.DropDownItems.Add(new WF.ToolStripSeparator());
                pos.DropDownItems.Add(Check(label, S.Placement == p, () => { S.Placement = p; ctl.SettingsChanged(p != Placement.Mouse); }));
            }
            pos.DropDownItems.Add(new WF.ToolStripSeparator());
            pos.DropDownItems.Add(Check("Eigene Position", S.Placement == Placement.Custom, () => { S.Placement = Placement.Custom; ctl.SettingsChanged(true); }));
            pos.DropDownItems.Add(Item("Eigene Position festlegen (ziehen) …", () => ctl.StartPositionDrag()));
            m.Items.Add(pos);

            // Design
            var design = new WF.ToolStripMenuItem(Lang.T("Design"));
            foreach (var (d, label) in Theme.All)
                design.DropDownItems.Add(Check(label, S.Design == d, () => { S.Design = d; ctl.SettingsChanged(true); }));
            m.Items.Add(design);

            // Auslöser
            var trig = new WF.ToolStripMenuItem(Lang.T("Auslösen mit"));
            trig.DropDownItems.Add(Check("Strg", S.TriggerCtrl, () => { S.TriggerCtrl = !S.TriggerCtrl; ctl.SettingsChanged(false); }));
            trig.DropDownItems.Add(Check("Alt", S.TriggerAlt, () => { S.TriggerAlt = !S.TriggerAlt; ctl.SettingsChanged(false); }));
            trig.DropDownItems.Add(Check("Win", S.TriggerWin, () => { S.TriggerWin = !S.TriggerWin; ctl.SettingsChanged(false); }));
            m.Items.Add(trig);

            // Inhalte
            var content = new WF.ToolStripMenuItem(Lang.T("Anzeigen"));
            content.DropDownItems.Add(Check("Kürzel der aktiven App lesen", S.ReadAppControls, () => { S.ReadAppControls = !S.ReadAppControls; ctl.SettingsChanged(false); }));
            content.DropDownItems.Add(Check("Systemweite Windows-Kürzel", S.ShowSystem, () => { S.ShowSystem = !S.ShowSystem; ctl.SettingsChanged(false); }));
            content.DropDownItems.Add(Check("Allgemeine Text-Kürzel", S.ShowTextEditing, () => { S.ShowTextEditing = !S.ShowTextEditing; ctl.SettingsChanged(false); }));
            content.DropDownItems.Add(Check("Sonderzeichen bei Strg+Alt (AltGr)", S.ShowAltGr, () => { S.ShowAltGr = !S.ShowAltGr; ctl.SettingsChanged(false); }));
            m.Items.Add(content);

            m.Items.Add(new WF.ToolStripSeparator());
            bool auto = false;
            try { auto = Settings.Autostart; } catch { }
            m.Items.Add(Check("Mit Windows starten", auto, () => { try { Settings.Autostart = !auto; } catch { } }));
            m.Items.Add(Item("Vorschau anzeigen", () => ctl.Preview()));
            m.Items.Add(new WF.ToolStripSeparator());
            m.Items.Add(Item("Über Shortcut Overlay …", () => AboutWindow.ShowSingle()));
            m.Items.Add(Item("Projekt auf GitHub", () => AboutWindow.Open(AboutWindow.RepoWeb)));
            m.Items.Add(Item("Beenden", () => ctl.Quit()));

            icon.ContextMenuStrip = m;
            old?.Dispose();
        }

        WF.ToolStripMenuItem Item(string text, Action a)
        {
            var i = new WF.ToolStripMenuItem(Lang.T(text));
            i.Click += (s, e) => a();
            return i;
        }

        WF.ToolStripMenuItem Check(string text, bool on, Action a)
        {
            var i = new WF.ToolStripMenuItem(Lang.T(text)) { Checked = on };
            i.Click += (s, e) => { a(); System.Windows.Application.Current.Dispatcher.BeginInvoke(new Action(Refresh)); };
            return i;
        }

        public void Dispose()
        {
            icon.Visible = false;
            icon.Dispose();
        }
    }
}
