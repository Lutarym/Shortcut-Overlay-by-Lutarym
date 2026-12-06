using System.Windows;
using System.Windows.Media;

namespace ShortcutOverlay
{
    public sealed class Theme
    {
        public Brush Background, BorderBrush, Foreground, Secondary, ChipBackground, ChipForeground, ChipBorder, GroupHeader, Divider;
        public FontFamily Font, KeyFont;
        public double FontSize = 13, Corner = 14, Padding = 18, RowGap = 3, ColumnGap = 28, TitleMaxWidth = 290, KeyMinWidth = 30;
        public bool Shadow = true;
        public string Name;

        static SolidColorBrush B(uint argb)
        {
            var b = new SolidColorBrush(Color.FromArgb((byte)(argb >> 24), (byte)(argb >> 16), (byte)(argb >> 8), (byte)argb));
            b.Freeze(); return b;
        }

        static readonly FontFamily Ui = new FontFamily("Segoe UI Variable Text, Segoe UI");
        static readonly FontFamily Mono = new FontFamily("Cascadia Mono, Consolas, Courier New");

        public static readonly (Design design, string label)[] All =
        {
            (Design.Glass, "Glas"), (Design.Dark, "Dunkel"), (Design.Light, "Hell"),
            (Design.Compact, "Kompakt"), (Design.Colorful, "Farbig"), (Design.Terminal, "Terminal"),
        };

        public static Theme For(Design d)
        {
            switch (d)
            {
                case Design.Dark:
                    return new Theme
                    {
                        Name = "Dunkel", Background = B(0xF51E1F22), BorderBrush = B(0xFF3A3B40), Foreground = B(0xFFF2F2F5),
                        Secondary = B(0xFF9A9BA3), ChipBackground = B(0xFF34353B), ChipForeground = B(0xFFFFFFFF), ChipBorder = B(0xFF4A4B52),
                        GroupHeader = B(0xFF8AB4FF), Divider = B(0xFF35363B), Font = Ui, KeyFont = Ui,
                    };
                case Design.Light:
                    return new Theme
                    {
                        Name = "Hell", Background = B(0xFAFBFBFD), BorderBrush = B(0xFFD9DAE0), Foreground = B(0xFF1C1C1F),
                        Secondary = B(0xFF6B6C75), ChipBackground = B(0xFFFFFFFF), ChipForeground = B(0xFF1C1C1F), ChipBorder = B(0xFFC9CAD2),
                        GroupHeader = B(0xFF0A64D6), Divider = B(0xFFE4E5EA), Font = Ui, KeyFont = Ui,
                    };
                case Design.Compact:
                    return new Theme
                    {
                        Name = "Kompakt", Background = B(0xF2202124), BorderBrush = B(0xFF3A3B40), Foreground = B(0xFFEDEDF0),
                        Secondary = B(0xFF9A9BA3), ChipBackground = B(0xFF3A3B41), ChipForeground = B(0xFFFFFFFF), ChipBorder = B(0x00000000),
                        GroupHeader = B(0xFFB8B9C2), Divider = B(0xFF35363B), Font = Ui, KeyFont = Ui,
                        FontSize = 11, Corner = 8, Padding = 10, RowGap = 1, ColumnGap = 16, TitleMaxWidth = 220, KeyMinWidth = 22,
                    };
                case Design.Colorful:
                    {
                        var g = new LinearGradientBrush(Color.FromArgb(0xF5, 0x6A, 0x4C, 0xE6), Color.FromArgb(0xF5, 0x1F, 0x9B, 0xF0), new Point(0, 0), new Point(1, 1));
                        g.Freeze();
                        return new Theme
                        {
                            Name = "Farbig", Background = g, BorderBrush = B(0x55FFFFFF), Foreground = B(0xFFFFFFFF),
                            Secondary = B(0xD9FFFFFF), ChipBackground = B(0x33FFFFFF), ChipForeground = B(0xFFFFFFFF), ChipBorder = B(0x55FFFFFF),
                            GroupHeader = B(0xFFFFE27A), Divider = B(0x40FFFFFF), Font = Ui, KeyFont = Ui, Corner = 18,
                        };
                    }
                case Design.Terminal:
                    return new Theme
                    {
                        Name = "Terminal", Background = B(0xF5070A07), BorderBrush = B(0xFF2BD45A), Foreground = B(0xFF3BFF6E),
                        Secondary = B(0xFF1F9A45), ChipBackground = B(0x00000000), ChipForeground = B(0xFF3BFF6E), ChipBorder = B(0xFF2BD45A),
                        GroupHeader = B(0xFFB6FFC9), Divider = B(0xFF155C2A), Font = Mono, KeyFont = Mono, Corner = 3, FontSize = 12.5, Shadow = false,
                    };
                default: // Glas
                    return new Theme
                    {
                        Name = "Glas", Background = MakeGlass(), BorderBrush = B(0x40FFFFFF), Foreground = B(0xFFFFFFFF),
                        Secondary = B(0xC0FFFFFF), ChipBackground = B(0x30FFFFFF), ChipForeground = B(0xFFFFFFFF), ChipBorder = B(0x40FFFFFF),
                        GroupHeader = B(0xE6FFFFFF), Divider = B(0x30FFFFFF), Font = Ui, KeyFont = Ui, Corner = 16,
                    };
            }
        }

        static Brush MakeGlass()
        {
            var g = new LinearGradientBrush(Color.FromArgb(0xB8, 0x3A, 0x3D, 0x48), Color.FromArgb(0xC8, 0x1C, 0x1E, 0x26), new Point(0, 0), new Point(0, 1));
            g.Freeze();
            return g;
        }
    }
}
