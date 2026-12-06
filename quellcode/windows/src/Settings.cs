using System;
using System.IO;
using System.Text.Json;
using Microsoft.Win32;

namespace ShortcutOverlay
{
    public enum Placement { Center, Top, Bottom, Left, Right, TopLeft, TopRight, BottomLeft, BottomRight, Mouse, Custom }
    public enum Design { Glass, Dark, Light, Compact, Colorful, Terminal }

    public sealed class Settings
    {
        public double Delay { get; set; } = 0.6;
        public Placement Placement { get; set; } = Placement.Center;
        public double CustomX { get; set; } = 0.5;   // Mittelpunkt relativ zum Arbeitsbereich (0..1)
        public double CustomY { get; set; } = 0.5;
        public string CustomScreen { get; set; } = "";
        public Design Design { get; set; } = Design.Glass;
        public bool TriggerCtrl { get; set; } = true;
        public bool TriggerAlt { get; set; } = true;
        public bool TriggerWin { get; set; } = true;
        public bool ShowSystem { get; set; } = true;
        public bool ShowTextEditing { get; set; } = true;
        public bool ShowAltGr { get; set; } = true;
        public bool ReadAppControls { get; set; } = true;

        static string Dir => Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "ShortcutOverlay");
        static string FilePath => Path.Combine(Dir, "settings.json");

        public static Settings Load()
        {
            try
            {
                if (File.Exists(FilePath))
                    return JsonSerializer.Deserialize<Settings>(File.ReadAllText(FilePath)) ?? new Settings();
            }
            catch { }
            return new Settings();
        }

        public void Save()
        {
            try
            {
                Directory.CreateDirectory(Dir);
                File.WriteAllText(FilePath, JsonSerializer.Serialize(this, new JsonSerializerOptions { WriteIndented = true }));
            }
            catch { }
        }

        public Mods TriggerMask =>
            (TriggerCtrl ? Mods.Ctrl : 0) | (TriggerAlt ? Mods.Alt : 0) | (TriggerWin ? Mods.Win : 0);

        const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
        const string RunName = "ShortcutOverlay";

        public static bool Autostart
        {
            get
            {
                using var k = Registry.CurrentUser.OpenSubKey(RunKey);
                return k?.GetValue(RunName) != null;
            }
            set
            {
                using var k = Registry.CurrentUser.CreateSubKey(RunKey);
                if (value) k.SetValue(RunName, "\"" + Environment.ProcessPath + "\"");
                else k.DeleteValue(RunName, false);
            }
        }
    }
}
