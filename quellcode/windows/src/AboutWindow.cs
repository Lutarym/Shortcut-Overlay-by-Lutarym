using System;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace ShortcutOverlay
{
    public sealed class AboutWindow : Window
    {
        public static readonly string Version = typeof(AboutWindow).Assembly.GetName().Version?.ToString(3) ?? "1.0.0";
        public const string Author = "Lutarym";
        public const string RepoUrl = "https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym.git";
        public const string RepoWeb = "https://github.com/Lutarym/Shortcut-Overlay-by-Lutarym";

        public const string License = @"Shortcut Overlay
Copyright (c) 2026 Lutarym

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, version 3.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with this program. If not, see <https://www.gnu.org/licenses/>.";

        static AboutWindow open;

        public static void ShowSingle()
        {
            if (open != null) { open.Activate(); return; }
            open = new AboutWindow();
            open.Closed += (s, e) => open = null;
            open.Show();
            open.Activate();
        }

        public AboutWindow()
        {
            Title = Lang.T("Über Shortcut Overlay");
            Width = 520; SizeToContent = SizeToContent.Height;
            ResizeMode = ResizeMode.NoResize;
            WindowStartupLocation = WindowStartupLocation.CenterScreen;
            Background = new SolidColorBrush(Color.FromRgb(0xFA, 0xFA, 0xFC));
            FontFamily = new FontFamily("Segoe UI Variable Text, Segoe UI");
            FontSize = 13;
            try
            {
                var s = typeof(AboutWindow).Assembly.GetManifestResourceStream("app.ico");
                if (s != null) Icon = BitmapFrame.Create(s);
            }
            catch { }

            var sp = new StackPanel { Margin = new Thickness(24, 20, 24, 20) };

            var head = new StackPanel { Orientation = Orientation.Horizontal, Margin = new Thickness(0, 0, 0, 12) };
            if (Icon != null) head.Children.Add(new Image { Source = Icon, Width = 48, Height = 48, Margin = new Thickness(0, 0, 14, 0) });
            var ht = new StackPanel { VerticalAlignment = VerticalAlignment.Center };
            ht.Children.Add(new TextBlock { Text = "Shortcut Overlay", FontSize = 22, FontWeight = FontWeights.SemiBold });
            ht.Children.Add(new TextBlock { Text = Lang.T("Version {0} für Windows 10/11 · von {1}", Version, Author), Foreground = Brushes.DimGray });
            head.Children.Add(ht);
            sp.Children.Add(head);

            sp.Children.Add(Para("Hältst du Strg, Alt oder Win kurz gedrückt, zeigt Shortcut Overlay die Tastenkürzel genau dieser Kombination: aus den Menüs der aktiven App (soweit Windows sie preisgibt), aus eingebauten Listen für bekannte Programme und systemweite Windows-Kürzel. Umschalt zählt als Teil der Kombination."));

            sp.Children.Add(Heading("Herkunft & Open Source"));
            var p = Para(Lang.T("Shortcut Overlay ist ein Open-Source-Projekt von {0}, veröffentlicht unter der GPL-3.0. Es gibt auch eine Version für macOS. Quellcode, Fehlermeldungen und neue Versionen: ", Author));
            var link = new Hyperlink(new Run(RepoUrl)) { NavigateUri = new Uri(RepoWeb) };
            link.RequestNavigate += (s, e) => Open(RepoWeb);
            p.Inlines.Add(link);
            sp.Children.Add(p);

            sp.Children.Add(Heading("Haftungsausschluss"));
            sp.Children.Add(Para("Die Software wird ohne jede Gewähr bereitgestellt. Für die Richtigkeit und Vollständigkeit der angezeigten Tastenkürzel wird keine Garantie übernommen: Kürzel können je nach Windows-Version, Sprache, Tastaturlayout und App-Version abweichen oder vom Nutzer geändert worden sein. Die Nutzung erfolgt auf eigene Verantwortung."));

            sp.Children.Add(Heading("Datenschutz"));
            sp.Children.Add(Para(Lang.T("Die App liest Tastendrücke nur, um zu erkennen, wann Strg, Alt oder Win gehalten werden. Es wird nichts gespeichert, aufgezeichnet oder ins Internet gesendet. Einstellungen liegen in {0}.", "%APPDATA%\\ShortcutOverlay\\settings.json")));

            sp.Children.Add(Heading("Lizenz"));
            sp.Children.Add(new TextBox
            {
                Text = License, IsReadOnly = true, TextWrapping = TextWrapping.Wrap, Height = 130,
                VerticalScrollBarVisibility = ScrollBarVisibility.Auto, FontSize = 11.5, Margin = new Thickness(0, 2, 0, 0),
                Background = Brushes.White, BorderBrush = new SolidColorBrush(Color.FromRgb(0xD9, 0xDA, 0xE0)),
            });

            var buttons = new StackPanel { Orientation = Orientation.Horizontal, HorizontalAlignment = HorizontalAlignment.Right, Margin = new Thickness(0, 16, 0, 0) };
            var gh = new Button { Content = Lang.T("GitHub öffnen"), Padding = new Thickness(14, 4, 14, 4), Margin = new Thickness(0, 0, 8, 0) };
            gh.Click += (s, e) => Open(RepoWeb);
            var ok = new Button { Content = Lang.T("Schließen"), Padding = new Thickness(14, 4, 14, 4), IsDefault = true, IsCancel = true };
            ok.Click += (s, e) => Close();
            buttons.Children.Add(gh); buttons.Children.Add(ok);
            sp.Children.Add(buttons);

            Content = sp;
        }

        static TextBlock Heading(string t) => new TextBlock { Text = Lang.T(t), FontWeight = FontWeights.SemiBold, FontSize = 14, Margin = new Thickness(0, 12, 0, 4) };
        static TextBlock Para(string t) => new TextBlock(new Run(Lang.T(t))) { TextWrapping = TextWrapping.Wrap, LineHeight = 19 };

        public static void Open(string url)
        {
            try { Process.Start(new ProcessStartInfo(url) { UseShellExecute = true }); } catch { }
        }
    }
}
