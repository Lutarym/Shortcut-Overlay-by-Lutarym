using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Media.Effects;
using WF = System.Windows.Forms;

namespace ShortcutOverlay
{
    public sealed class OverlayWindow : Window
    {
        IntPtr hwnd;
        bool dragMode;
        Placement placement;
        Settings settings;
        IntPtr refWindow;
        public event Action DragFinished;
        public bool IsDragMode => dragMode;

        public OverlayWindow()
        {
            WindowStyle = WindowStyle.None;
            AllowsTransparency = true;
            Background = Brushes.Transparent;
            Topmost = true;
            ShowInTaskbar = false;
            ShowActivated = false;
            ResizeMode = ResizeMode.NoResize;
            SizeToContent = SizeToContent.WidthAndHeight;
            Focusable = false;
            Left = -32000; Top = -32000;
            Title = "Shortcut Overlay";
            SourceInitialized += (s, e) =>
            {
                hwnd = new WindowInteropHelper(this).Handle;
                SetClickThrough(true);
            };
            SizeChanged += (s, e) => { if (!dragMode && IsVisible) Reposition(); };
            MouseLeftButtonDown += (s, e) =>
            {
                if (!dragMode) return;
                if (e.ClickCount == 2) { FinishDrag(); return; }
                try { DragMove(); } catch { }
            };
            KeyDown += (s, e) => { if (dragMode && (e.Key == Key.Escape || e.Key == Key.Enter)) FinishDrag(); };
        }

        void SetClickThrough(bool on)
        {
            if (hwnd == IntPtr.Zero) return;
            int ex = Native.GetWindowLong(hwnd, Native.GWL_EXSTYLE);
            ex |= Native.WS_EX_TOOLWINDOW;
            if (on) ex |= Native.WS_EX_TRANSPARENT | Native.WS_EX_NOACTIVATE;
            else ex &= ~(Native.WS_EX_TRANSPARENT | Native.WS_EX_NOACTIVATE);
            Native.SetWindowLong(hwnd, Native.GWL_EXSTYLE, ex);
        }

        // ---------- Anzeige ----------

        public void ShowFor(Mods mods, List<ShortcutGroup> groups, string appName, Settings s, IntPtr foreground)
        {
            settings = s; placement = s.Placement; refWindow = foreground;
            bool wasVisible = IsVisible;
            Content = Build(mods, groups, appName, Theme.For(s.Design), null);
            if (!wasVisible)
            {
                Opacity = 0;
                Show();
                UpdateLayout();
                Reposition();
                BeginAnimation(OpacityProperty, new DoubleAnimation(0, 1, TimeSpan.FromMilliseconds(110)));
            }
            else
            {
                UpdateLayout();
                Reposition();
            }
            Native.SetWindowPos(hwnd, Native.HWND_TOPMOST, 0, 0, 0, 0, Native.SWP_NOMOVE | Native.SWP_NOSIZE | Native.SWP_NOACTIVATE);
        }

        public void HideOverlay()
        {
            if (dragMode || !IsVisible) return;
            BeginAnimation(OpacityProperty, null);
            Hide();
        }

        public void StartDrag(Settings s)
        {
            settings = s; dragMode = true;
            var sample = new List<ShortcutGroup>
            {
                new ShortcutGroup(Lang.T("Beispiel")) { Items = BuiltInLists.TextList.Where(x => x.Mods == Mods.Ctrl).Take(8).ToList() }
            };
            Content = Build(Mods.Ctrl, sample, Lang.T("Eigene Position"), Theme.For(s.Design),
                Lang.T("Fenster an die gewünschte Stelle ziehen.\nDoppelklick, Eingabe oder Esc speichert die Position."));
            Opacity = 1;
            BeginAnimation(OpacityProperty, null);
            if (!IsVisible) { Show(); UpdateLayout(); placement = s.Placement == Placement.Custom ? Placement.Custom : Placement.Center; refWindow = IntPtr.Zero; Reposition(); }
            SetClickThrough(false);
            Focusable = true;
            Cursor = Cursors.SizeAll;
            Activate();
            Focus();
        }

        void FinishDrag()
        {
            if (!dragMode) return;
            Native.GetWindowRect(hwnd, out var r);
            var screen = WF.Screen.FromHandle(hwnd);
            var wa = screen.WorkingArea;
            settings.CustomX = Math.Clamp(((r.Left + r.Right) / 2.0 - wa.Left) / wa.Width, 0, 1);
            settings.CustomY = Math.Clamp(((r.Top + r.Bottom) / 2.0 - wa.Top) / wa.Height, 0, 1);
            settings.CustomScreen = screen.DeviceName;
            settings.Placement = Placement.Custom;
            settings.Save();
            dragMode = false;
            Cursor = null;
            Focusable = false;
            SetClickThrough(true);
            Hide();
            DragFinished?.Invoke();
        }

        // ---------- Position ----------

        void Reposition()
        {
            if (hwnd == IntPtr.Zero) return;
            Native.GetWindowRect(hwnd, out var r);
            int w = r.Right - r.Left, h = r.Bottom - r.Top;
            Native.GetCursorPos(out var cur);
            WF.Screen screen;
            if (placement == Placement.Mouse) screen = WF.Screen.FromPoint(new System.Drawing.Point(cur.X, cur.Y));
            else if (placement == Placement.Custom)
                screen = WF.Screen.AllScreens.FirstOrDefault(x => x.DeviceName == settings?.CustomScreen) ?? WF.Screen.PrimaryScreen;
            else if (refWindow != IntPtr.Zero) screen = WF.Screen.FromHandle(refWindow);
            else screen = WF.Screen.FromPoint(new System.Drawing.Point(cur.X, cur.Y));
            var wa = screen.WorkingArea;
            int m = 24, x, y;
            int cx = wa.Left + (wa.Width - w) / 2, cy = wa.Top + (wa.Height - h) / 2;
            int left = wa.Left + m, right = wa.Right - w - m, top = wa.Top + m, bottom = wa.Bottom - h - m;
            switch (placement)
            {
                case Placement.Top: x = cx; y = top; break;
                case Placement.Bottom: x = cx; y = bottom; break;
                case Placement.Left: x = left; y = cy; break;
                case Placement.Right: x = right; y = cy; break;
                case Placement.TopLeft: x = left; y = top; break;
                case Placement.TopRight: x = right; y = top; break;
                case Placement.BottomLeft: x = left; y = bottom; break;
                case Placement.BottomRight: x = right; y = bottom; break;
                case Placement.Mouse:
                    x = cur.X + 18; y = cur.Y + 22;
                    if (x + w > wa.Right) x = cur.X - w - 12;
                    if (y + h > wa.Bottom) y = cur.Y - h - 12;
                    break;
                case Placement.Custom:
                    x = (int)(wa.Left + settings.CustomX * wa.Width - w / 2.0);
                    y = (int)(wa.Top + settings.CustomY * wa.Height - h / 2.0);
                    break;
                default: x = cx; y = cy; break;
            }
            x = Math.Max(wa.Left, Math.Min(x, wa.Right - w));
            y = Math.Max(wa.Top, Math.Min(y, wa.Bottom - h));
            Native.SetWindowPos(hwnd, IntPtr.Zero, x, y, 0, 0, Native.SWP_NOSIZE | Native.SWP_NOZORDER | Native.SWP_NOACTIVATE);
        }

        // ---------- Inhalt ----------

        FrameworkElement Build(Mods mods, List<ShortcutGroup> groups, string appName, Theme t, string hint)
        {
            var root = new StackPanel();

            // Kopfzeile: gehaltene Tasten + App-Name
            var head = new DockPanel { LastChildFill = true, Margin = new Thickness(0, 0, 0, t.Padding * 0.55) };
            var chips = new StackPanel { Orientation = Orientation.Horizontal };
            bool first = true;
            foreach (var c in Keys.ModChips(mods))
            {
                if (!first) chips.Children.Add(new TextBlock { Text = "+", Foreground = t.Secondary, FontFamily = t.Font, FontSize = t.FontSize, VerticalAlignment = VerticalAlignment.Center, Margin = new Thickness(5, 0, 5, 0) });
                chips.Children.Add(Chip(c, t, t.FontSize + 1, true));
                first = false;
            }
            DockPanel.SetDock(chips, Dock.Left);
            head.Children.Add(chips);
            head.Children.Add(new TextBlock
            {
                Text = appName ?? "", Foreground = t.Secondary, FontFamily = t.Font, FontSize = t.FontSize,
                VerticalAlignment = VerticalAlignment.Center, HorizontalAlignment = HorizontalAlignment.Right,
                Margin = new Thickness(24, 0, 0, 0), TextTrimming = TextTrimming.CharacterEllipsis, MaxWidth = 320,
            });
            root.Children.Add(head);
            root.Children.Add(new Border { Height = 1, Background = t.Divider, Margin = new Thickness(0, 0, 0, t.Padding * 0.6) });

            if (hint != null)
                root.Children.Add(new TextBlock { Text = hint, Foreground = t.GroupHeader, FontFamily = t.Font, FontSize = t.FontSize, Margin = new Thickness(0, 0, 0, t.Padding * 0.6), TextWrapping = TextWrapping.Wrap, MaxWidth = 380 });

            if (groups.Count == 0)
            {
                root.Children.Add(new TextBlock { Text = Lang.T("Für diese Kombination sind keine Kürzel bekannt."), Foreground = t.Secondary, FontFamily = t.Font, FontSize = t.FontSize, Margin = new Thickness(0, 2, 0, 2) });
            }
            else
            {
                root.Children.Add(Columns(groups, t));
            }

            var border = new Border
            {
                Background = t.Background, BorderBrush = t.BorderBrush, BorderThickness = new Thickness(1),
                CornerRadius = new CornerRadius(t.Corner), Padding = new Thickness(t.Padding, t.Padding * 0.8, t.Padding, t.Padding * 0.8),
                Child = root, Margin = new Thickness(t.Shadow ? 18 : 4),
                SnapsToDevicePixels = true,
            };
            if (t.Shadow) border.Effect = new DropShadowEffect { BlurRadius = 24, ShadowDepth = 4, Opacity = 0.35, Color = Colors.Black };
            TextOptions.SetTextFormattingMode(border, TextFormattingMode.Display);
            return border;
        }

        FrameworkElement Columns(List<ShortcutGroup> groups, Theme t)
        {
            double rowH = t.FontSize * 1.75 + t.RowGap * 2;
            var wa = SystemParameters.WorkArea;
            int maxRows = Math.Max(8, (int)((wa.Height * 0.78 - 90) / rowH));
            const int maxCols = 4;

            // Zeilen aufbauen: (Gruppenkopf | Eintrag)
            var lines = new List<(ShortcutGroup g, Shortcut s)>();
            foreach (var g in groups)
            {
                lines.Add((g, null));
                foreach (var s in g.Items) lines.Add((g, s));
            }

            var cols = new List<List<(ShortcutGroup g, Shortcut s)>> { new List<(ShortcutGroup, Shortcut)>() };
            int hidden = 0;
            foreach (var l in lines)
            {
                var col = cols[cols.Count - 1];
                bool full = col.Count >= maxRows || (l.s == null && col.Count >= maxRows - 2);
                if (full)
                {
                    if (cols.Count >= maxCols) { if (l.s != null) hidden++; continue; }
                    col = new List<(ShortcutGroup, Shortcut)>();
                    cols.Add(col);
                    if (l.s != null) col.Add((l.g, null)); // Gruppenkopf in neuer Spalte wiederholen
                }
                col.Add(l);
            }

            var panel = new StackPanel { Orientation = Orientation.Horizontal };
            for (int ci = 0; ci < cols.Count; ci++)
            {
                var sp = new StackPanel { Margin = new Thickness(ci == 0 ? 0 : t.ColumnGap, 0, 0, 0) };
                bool firstLine = true;
                foreach (var (g, s) in cols[ci])
                {
                    if (s == null)
                    {
                        sp.Children.Add(new TextBlock
                        {
                            Text = g.Name.ToUpperInvariant(), Foreground = t.GroupHeader, FontFamily = t.Font,
                            FontSize = Math.Max(9, t.FontSize - 2), FontWeight = FontWeights.SemiBold,
                            Margin = new Thickness(0, firstLine ? 0 : t.FontSize * 0.8, 0, t.RowGap + 2),
                            TextTrimming = TextTrimming.CharacterEllipsis, MaxWidth = t.TitleMaxWidth + 60,
                        });
                    }
                    else sp.Children.Add(Row(s, t));
                    firstLine = false;
                }
                panel.Children.Add(sp);
            }
            if (hidden > 0)
            {
                var outer = new StackPanel();
                outer.Children.Add(panel);
                outer.Children.Add(new TextBlock { Text = Lang.T("… und {0} weitere", hidden), Foreground = t.Secondary, FontFamily = t.Font, FontSize = t.FontSize - 1, Margin = new Thickness(0, 6, 0, 0) });
                return outer;
            }
            return panel;
        }

        FrameworkElement Row(Shortcut s, Theme t)
        {
            var row = new StackPanel { Orientation = Orientation.Horizontal, Margin = new Thickness(0, t.RowGap, 0, t.RowGap) };
            var chip = Chip(s.Key, t, t.FontSize, false);
            chip.MinWidth = t.KeyMinWidth;
            row.Children.Add(chip);
            row.Children.Add(new TextBlock
            {
                Text = s.Title, Foreground = t.Foreground, FontFamily = t.Font, FontSize = t.FontSize,
                VerticalAlignment = VerticalAlignment.Center, Margin = new Thickness(t.FontSize * 0.75, 0, 0, 0),
                TextTrimming = TextTrimming.CharacterEllipsis, MaxWidth = t.TitleMaxWidth,
            });
            if (!s.Enabled) row.Opacity = 0.45;
            return row;
        }

        static Border Chip(string text, Theme t, double size, bool bold)
        {
            return new Border
            {
                Background = t.ChipBackground, BorderBrush = t.ChipBorder, BorderThickness = new Thickness(1),
                CornerRadius = new CornerRadius(Math.Min(6, t.Corner / 2)), Padding = new Thickness(size * 0.5, size * 0.12, size * 0.5, size * 0.15),
                Child = new TextBlock
                {
                    Text = text, Foreground = t.ChipForeground, FontFamily = t.KeyFont, FontSize = size,
                    FontWeight = bold ? FontWeights.SemiBold : FontWeights.Medium, HorizontalAlignment = HorizontalAlignment.Center,
                },
                VerticalAlignment = VerticalAlignment.Center,
            };
        }
    }
}
