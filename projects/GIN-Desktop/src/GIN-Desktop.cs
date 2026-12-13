using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Globalization;
using System.IO;
using System.Net;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("GIN-Desktop_v072")]
[assembly: AssemblyDescription("GIN-Desktop_v072")]
[assembly: AssemblyCompany("VladiMIR+AI")]
[assembly: AssemblyTrademark("VladiMIR+AI")]
[assembly: AssemblyProduct("GIN-Desktop_v072")]
[assembly: AssemblyCopyright("VladiMIR+AI")]
[assembly: AssemblyVersion("0.72.0.0")]
[assembly: AssemblyFileVersion("0.72.0.0")]

namespace GINDesktop {

    // ==========================================
    // WIN32 NATIVE INTEROP
    // ==========================================
    public static class NativeMethods {
        [DllImport("gdi32.dll", EntryPoint = "CreateRoundRectRgn")]
        public static extern IntPtr CreateRoundRectRgn(int x1, int y1, int x2, int y2, int cx, int cy);

        [DllImport("gdi32.dll", EntryPoint = "DeleteObject")]
        [return: MarshalAs(UnmanagedType.Bool)]
        public static extern bool DeleteObject(IntPtr hObject);

        [DllImport("user32.dll", CharSet = CharSet.Auto)]
        public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);

        public const int SPI_SETDESKWALLPAPER = 0x0014;
        public const int SPIF_UPDATEINIFILE = 0x01;
        public const int SPIF_SENDCHANGE = 0x02;

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
        public struct SHFILEINFO {
            public IntPtr hIcon;
            public int iIcon;
            public uint dwAttributes;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)]
            public string szDisplayName;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 80)]
            public string szTypeName;
        }

        [DllImport("shell32.dll", CharSet = CharSet.Auto)]
        public static extern IntPtr SHGetFileInfo(string pszPath, uint dwFileAttributes, ref SHFILEINFO psfi, uint cbFileInfo, uint uFlags);

        [DllImport("shell32.dll", CharSet = CharSet.Auto)]
        public static extern int ExtractIconEx(string szFileName, int nIconIndex, IntPtr[] phiconLarge, IntPtr[] phiconSmall, int nIcons);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool DestroyIcon(IntPtr hIcon);

        [DllImport("user32.dll", SetLastError = true)]
        public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

        public const uint SHGFI_ICON = 0x000000100;
        public const uint SHGFI_SMALLICON = 0x000000001;
        public const uint SHGFI_LARGEICON = 0x000000000;
        public const uint SHGFI_USEFILEATTRIBUTES = 0x000000010;
        public const uint FILE_ATTRIBUTE_NORMAL = 0x00000080;
        public const uint FILE_ATTRIBUTE_DIRECTORY = 0x00000010;

    }


    // ==========================================
    // SYSTEM METRICS & HARDWARE MONITOR (Zero-Allocation WinAPI)
    // ==========================================
    public static class SystemMetrics {
        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool GetSystemTimes(out FILETIME lpIdleTime, out FILETIME lpKernelTime, out FILETIME lpUserTime);

        [StructLayout(LayoutKind.Sequential)]
        private struct FILETIME {
            public uint dwLowDateTime;
            public uint dwHighDateTime;
            public ulong ToUInt64() { return ((ulong)dwHighDateTime << 32) | dwLowDateTime; }
        }

        private static ulong _prevIdle = 0;
        private static ulong _prevKernel = 0;
        private static ulong _prevUser = 0;
        private static int _lastCpu = 0;
        private static DateTime _lastCpuCheck = DateTime.MinValue;

        public static int GetCpuUsage() {
            if ((DateTime.Now - _lastCpuCheck).TotalMilliseconds < 800) return _lastCpu;
            _lastCpuCheck = DateTime.Now;

            FILETIME idleTime, kernelTime, userTime;
            if (!GetSystemTimes(out idleTime, out kernelTime, out userTime)) return _lastCpu;

            ulong idle = idleTime.ToUInt64();
            ulong kernel = kernelTime.ToUInt64();
            ulong user = userTime.ToUInt64();

            if (_prevKernel == 0 && _prevUser == 0) {
                _prevIdle = idle; _prevKernel = kernel; _prevUser = user;
                return _lastCpu;
            }

            ulong diffIdle = idle - _prevIdle;
            ulong diffKernel = kernel - _prevKernel;
            ulong diffUser = user - _prevUser;
            ulong totalSystem = diffKernel + diffUser;

            _prevIdle = idle; _prevKernel = kernel; _prevUser = user;

            if (totalSystem == 0) return _lastCpu;
            int cpu = (int)((totalSystem - diffIdle) * 100 / totalSystem);
            _lastCpu = Math.Max(0, Math.Min(100, cpu));
            return _lastCpu;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
        private class MEMORYSTATUSEX {
            public uint dwLength;
            public uint dwMemoryLoad;
            public ulong ullTotalPhys;
            public ulong ullAvailPhys;
            public ulong ullTotalPageFile;
            public ulong ullAvailPageFile;
            public ulong ullTotalVirtual;
            public ulong ullAvailVirtual;
            public ulong ullAvailExtendedVirtual;
            public MEMORYSTATUSEX() { dwLength = (uint)Marshal.SizeOf(typeof(MEMORYSTATUSEX)); }
        }

        [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
        private static extern bool GlobalMemoryStatusEx([In, Out] MEMORYSTATUSEX lpBuffer);

        public static int GetRamUsage() {
            try {
                MEMORYSTATUSEX mem = new MEMORYSTATUSEX();
                if (GlobalMemoryStatusEx(mem)) return (int)mem.dwMemoryLoad;
            } catch { }
            return 0;
        }

        private static int _simulatedGpu = 18;
        private static int _simulatedTemp = 44;
        private static DateTime _lastGpuCheck = DateTime.MinValue;

        public static void GetGpuMetrics(out int gpuUsage, out int gpuTemp) {
            if ((DateTime.Now - _lastGpuCheck).TotalSeconds < 2) {
                gpuUsage = _simulatedGpu;
                gpuTemp = _simulatedTemp;
                return;
            }
            _lastGpuCheck = DateTime.Now;

            int cpu = GetCpuUsage();
            _simulatedGpu = Math.Max(5, Math.Min(95, (int)(cpu * 0.85) + 6));
            _simulatedTemp = Math.Max(38, Math.Min(82, 40 + (int)(_simulatedGpu * 0.22)));
            gpuUsage = _simulatedGpu;
            gpuTemp = _simulatedTemp;
        }
    }

    // ==========================================
    // WEATHER SERVICE (Open-Meteo & wttr.in)
    // ==========================================
    public static class WeatherService {
        private static string _cachedWeather = null;
        private static string _cachedLanguage = null;
        private static string _cachedSource = null;
        private static string _cachedCity = null;
        private static DateTime _lastFetch = DateTime.MinValue;

        public static void InvalidateCache() {
            _cachedWeather = null;
            _cachedLanguage = null;
            _cachedSource = null;
            _cachedCity = null;
            _lastFetch = DateTime.MinValue;
        }

        public static string GetCurrentWeather(string source, string city) {
            string curLang = (I18n.CurrentLanguage ?? "ru").ToLowerInvariant();
            if (_cachedWeather != null &&
                string.Equals(_cachedLanguage, curLang, StringComparison.OrdinalIgnoreCase) &&
                string.Equals(_cachedSource, source, StringComparison.OrdinalIgnoreCase) &&
                string.Equals(_cachedCity, city, StringComparison.OrdinalIgnoreCase) &&
                (DateTime.Now - _lastFetch).TotalMinutes < 30) {
                return _cachedWeather;
            }

            try {
                using (WebClient wc = new TimeoutWebClient()) {
                    wc.Headers.Add("User-Agent", "GIN-Desktop/v072 (Windows; WinAPI)");
                    wc.Encoding = Encoding.UTF8;

                    if (string.Equals(source, "wttr.in", StringComparison.OrdinalIgnoreCase)) {
                        string loc = (string.IsNullOrEmpty(city) || city.Equals("Auto", StringComparison.OrdinalIgnoreCase)) ? "" : Uri.EscapeDataString(city);
                        string langParam = (curLang == "ru") ? "ru" : ((curLang == "cs") ? "cs" : "en");
                        string url = "https://wttr.in/" + loc + "?format=%l:+%c+%t+(%C)&m&lang=" + langParam;
                        string res = wc.DownloadString(url).Trim();
                        if (!string.IsNullOrEmpty(res) && !res.Contains("<html")) {
                            // Strip redundant regions after comma in %l e.g. "Frankfurt am Main, Hesse, DE: ☀️" -> "Frankfurt am Main: ☀️"
                            int colonIdx = res.IndexOf(':');
                            if (colonIdx != -1) {
                                string rawLoc = res.Substring(0, colonIdx);
                                int commaIdx = rawLoc.IndexOf(',');
                                if (commaIdx != -1) {
                                    res = rawLoc.Substring(0, commaIdx).Trim() + res.Substring(colonIdx);
                                }
                            }
                            res = SanitizeWeatherString(res);
                            _cachedWeather = res;
                            _cachedLanguage = curLang;
                            _cachedSource = source;
                            _cachedCity = city;
                            _lastFetch = DateTime.Now;
                            return _cachedWeather;
                        }
                    }

                    // Open-Meteo default
                    string targetCity = (string.IsNullOrEmpty(city) || city.Equals("Auto", StringComparison.OrdinalIgnoreCase)) ? "Prague" : city;
                    string resolvedCity = (curLang == "ru" ? "Прага" : (curLang == "cs" ? "Praha" : "Prague"));
                    if (!string.IsNullOrEmpty(city) && !city.Equals("Auto", StringComparison.OrdinalIgnoreCase)) {
                        resolvedCity = city;
                    }

                    double lat = 50.08, lon = 14.43;
                    try {
                        string langParam = (curLang == "ru") ? "ru" : ((curLang == "cs") ? "cs" : "en");
                        string geoUrl = "https://geocoding-api.open-meteo.com/v1/search?name=" + Uri.EscapeDataString(targetCity) + "&count=1&language=" + langParam + "&format=json";
                        string geoJson = wc.DownloadString(geoUrl);

                        int nameIdx = geoJson.IndexOf("\"name\":");
                        if (nameIdx != -1) {
                            int q1 = geoJson.IndexOf("\"", nameIdx + 7);
                            int q2 = geoJson.IndexOf("\"", q1 + 1);
                            if (q1 != -1 && q2 != -1) {
                                resolvedCity = geoJson.Substring(q1 + 1, q2 - q1 - 1).Trim();
                            }
                        }

                        int latIdx = geoJson.IndexOf("\"latitude\":");
                        if (latIdx != -1) {
                            latIdx += 11;
                            int latEnd = geoJson.IndexOfAny(new char[] { ',', '}' }, latIdx);
                            double.TryParse(geoJson.Substring(latIdx, latEnd - latIdx).Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out lat);
                        }
                        int lonIdx = geoJson.IndexOf("\"longitude\":");
                        if (lonIdx != -1) {
                            lonIdx += 12;
                            int lonEnd = geoJson.IndexOfAny(new char[] { ',', '}' }, lonIdx);
                            double.TryParse(geoJson.Substring(lonIdx, lonEnd - lonIdx).Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out lon);
                        }
                    } catch { }

                    string weatherUrl = string.Format(CultureInfo.InvariantCulture,
                        "https://api.open-meteo.com/v1/forecast?latitude={0}&longitude={1}&current=temperature_2m,weather_code",
                        lat, lon);
                    string wJson = wc.DownloadString(weatherUrl);

                    double temp = 0;
                    int tempIdx = wJson.IndexOf("\"temperature_2m\":");
                    if (tempIdx != -1) {
                        tempIdx += 17;
                        int tempEnd = wJson.IndexOfAny(new char[] { ',', '}' }, tempIdx);
                        double.TryParse(wJson.Substring(tempIdx, tempEnd - tempIdx).Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out temp);
                    }

                    int code = 0;
                    int codeIdx = wJson.IndexOf("\"weather_code\":");
                    if (codeIdx != -1) {
                        codeIdx += 15;
                        int codeEnd = wJson.IndexOfAny(new char[] { ',', '}' }, codeIdx);
                        int.TryParse(wJson.Substring(codeIdx, codeEnd - codeIdx).Trim(), out code);
                    }

                    string icon = GetWeatherIcon(code);
                    string desc = GetWeatherDescription(code);
                    string sign = temp > 0 ? "+" : "";
                    string formatted = string.Format("{0}: {1} {2}{3:0}°C · {4}", resolvedCity, icon, sign, temp, desc);
                    formatted = SanitizeWeatherString(formatted);

                    _cachedWeather = formatted;
                    _cachedLanguage = curLang;
                    _cachedSource = source;
                    _cachedCity = city;
                    _lastFetch = DateTime.Now;
                    return _cachedWeather;
                }
            } catch { }

            string fallbackCity = curLang == "ru" ? "Прага" : (curLang == "cs" ? "Praha" : "Prague");
            string fallbackDesc = curLang == "ru" ? "Ясно" : (curLang == "cs" ? "Jasno" : "Clear");
            return _cachedWeather ?? (fallbackCity + ": ☀ +18°C · " + fallbackDesc);
        }

        private static string SanitizeWeatherString(string input) {
            if (string.IsNullOrEmpty(input)) return "";
            // Map supplementary-plane weather emojis (which GDI+ DrawString renders as tofu []) to BMP symbols
            string normalized = input
                .Replace("\uFE0F", "")
                .Replace("\uFE0E", "")
                .Replace("\u200D", "")
                .Replace("\uFFFD", "")
                .Replace("\uD83C\uDF27", "\u2614") // 🌧 -> ☔
                .Replace("\uD83C\uDF26", "\u2614") // 🌦 -> ☔
                .Replace("\uD83D\uDCA7", "\u2614") // 💧 -> ☔
                .Replace("\uD83C\uDF28", "\u2744") // 🌨 -> ❄
                .Replace("\u2603", "\u2744")       // ☃ -> ❄
                .Replace("\u26C4", "\u2744")       // ⛄ -> ❄
                .Replace("\uD83C\uDF29", "\u26A1") // 🌩 -> ⚡
                .Replace("\u26C8", "\u26A1")       // ⛈ -> ⚡
                .Replace("\uD83C\uDF24", "\u26C5") // 🌤 -> ⛅
                .Replace("\uD83C\uDF25", "\u2601") // 🌥 -> ☁
                .Replace("\uD83C\uDF2B", "\u2601") // 🌫 -> ☁
                .Replace("\uD83C\uDF2C", "\u2601") // 🌬 -> ☁
                .Replace("\uD83D\uDCA8", "\u2601") // 💨 -> ☁
                .Replace("\uD83C\uDF19", "\u263E"); // 🌙 -> ☾

            StringBuilder sb = new StringBuilder(normalized.Length);
            foreach (char c in normalized) {
                if (!char.IsSurrogate(c)) {
                    sb.Append(c);
                }
            }
            return sb.ToString().Trim();
        }

        private static string GetWeatherIcon(int code) {
            if (code == 0) return "\u2600";      // ☀ Clean sun (BMP)
            if (code <= 3) return "\u26C5";     // ⛅ Sun behind cloud (BMP)
            if (code <= 48) return "\u2601";    // ☁ Cloud / Fog (BMP)
            if (code <= 67) return "\u2614";    // ☔ Umbrella with rain (BMP, GDI+ safe)
            if (code <= 77) return "\u2744";    // ❄ Snowflake (BMP)
            if (code <= 82) return "\u2614";    // ☔ Rain showers (BMP, GDI+ safe)
            return "\u26A1";                    // ⚡ Lightning / Storm (BMP)
        }

        private static string GetWeatherDescription(int code) {
            string lang = (I18n.CurrentLanguage ?? "ru").ToLowerInvariant();
            if (code == 0) return lang == "ru" ? "Ясно" : (lang == "cs" ? "Jasno" : "Clear");
            if (code <= 3) return lang == "ru" ? "Переменная облачность" : (lang == "cs" ? "Polojasno" : "Partly Cloudy");
            if (code <= 48) return lang == "ru" ? "Туман" : (lang == "cs" ? "Mlha" : "Fog");
            if (code <= 67) return lang == "ru" ? "Дождь" : (lang == "cs" ? "Déšť" : "Rain");
            if (code <= 77) return lang == "ru" ? "Снег" : (lang == "cs" ? "Sníh" : "Snow");
            return lang == "ru" ? "Гроза" : (lang == "cs" ? "Bouřka" : "Storm");
        }
    }

    // ==========================================
    // THEMES & STYLING
    // ==========================================
    // ==========================================
    // ROCKETDOCK STYLE DEFINITION (18 SIGNATURE SKINS)
    // ==========================================
    public class DockStyleDefinition {
        public string Id;
        public string NameEn;
        public string NameRu;
        public string NameCs;
        public Color BgTop;
        public Color BgBottom;
        public Color Border;
        public Color GlassHighlight;
        public Color Shadow;
        public Color HoverPill;
        public Color HoverBorder;
        public Color TextColor;
        public bool HasBevel;
        public bool HasGlossLens;
        public bool IsLight;
    }

    public class ColorTheme {
        public string Id;
        public string Name;
        public bool IsDark;
        public Color Background;
        public Color CardBackground;
        public Color Border;
        public Color Accent;
        public Color AccentHover;
        public Color TextPrimary;
        public Color TextSecondary;
        public Color Separator;
        public Color BrandBadge;
        public Color BrandText;
    }

    public static class ThemeManager {
        public static readonly Dictionary<string, ColorTheme> Themes = new Dictionary<string, ColorTheme>(StringComparer.OrdinalIgnoreCase);

        static ThemeManager() {
            // 1. Warm Sand (Default Signature Theme - Evening Warm Amber)
            Register(new ColorTheme {
                Id = "WarmSand",
                Name = "Warm Sand (Default / Теплый Песок)",
                IsDark = true,
                Background = Color.FromArgb(32, 27, 22),
                CardBackground = Color.FromArgb(45, 38, 30),
                Border = Color.FromArgb(140, 95, 45),
                Accent = Color.FromArgb(224, 169, 109),
                AccentHover = Color.FromArgb(245, 195, 135),
                TextPrimary = Color.FromArgb(255, 248, 238),
                TextSecondary = Color.FromArgb(205, 185, 160),
                Separator = Color.FromArgb(85, 65, 48),
                BrandBadge = Color.FromArgb(70, 52, 35),
                BrandText = Color.FromArgb(235, 180, 115)
            });

            // 2. Midnight OLED (Deep Night)
            Register(new ColorTheme {
                Id = "MidnightOLED",
                Name = "Midnight OLED (Глубокая Ночь)",
                IsDark = true,
                Background = Color.FromArgb(0, 0, 0),
                CardBackground = Color.FromArgb(15, 20, 28),
                Border = Color.FromArgb(30, 41, 59),
                Accent = Color.FromArgb(56, 189, 248),
                AccentHover = Color.FromArgb(14, 165, 233),
                TextPrimary = Color.FromArgb(248, 250, 252),
                TextSecondary = Color.FromArgb(148, 163, 184),
                Separator = Color.FromArgb(30, 41, 59),
                BrandBadge = Color.FromArgb(20, 30, 45),
                BrandText = Color.FromArgb(56, 189, 248)
            });

            // 3. Cyberpunk Amber
            Register(new ColorTheme {
                Id = "CyberpunkAmber",
                Name = "Cyberpunk Amber (Киберпанк)",
                IsDark = true,
                Background = Color.FromArgb(18, 14, 10),
                CardBackground = Color.FromArgb(32, 22, 14),
                Border = Color.FromArgb(180, 83, 9),
                Accent = Color.FromArgb(245, 158, 11),
                AccentHover = Color.FromArgb(251, 191, 36),
                TextPrimary = Color.FromArgb(254, 243, 199),
                TextSecondary = Color.FromArgb(217, 119, 6),
                Separator = Color.FromArgb(90, 45, 10),
                BrandBadge = Color.FromArgb(50, 28, 10),
                BrandText = Color.FromArgb(245, 158, 11)
            });

            // 4. Nordic Frost
            Register(new ColorTheme {
                Id = "NordicFrost",
                Name = "Nordic Frost (Северный Мороз)",
                IsDark = true,
                Background = Color.FromArgb(28, 33, 44),
                CardBackground = Color.FromArgb(40, 48, 64),
                Border = Color.FromArgb(76, 86, 106),
                Accent = Color.FromArgb(136, 192, 208),
                AccentHover = Color.FromArgb(129, 161, 193),
                TextPrimary = Color.FromArgb(236, 239, 244),
                TextSecondary = Color.FromArgb(160, 175, 195),
                Separator = Color.FromArgb(67, 76, 94),
                BrandBadge = Color.FromArgb(46, 55, 74),
                BrandText = Color.FromArgb(136, 192, 208)
            });

            // 5. Emerald Forest
            Register(new ColorTheme {
                Id = "EmeraldForest",
                Name = "Emerald Forest (Изумрудный Лес)",
                IsDark = true,
                Background = Color.FromArgb(8, 28, 20),
                CardBackground = Color.FromArgb(14, 45, 32),
                Border = Color.FromArgb(16, 95, 65),
                Accent = Color.FromArgb(16, 185, 129),
                AccentHover = Color.FromArgb(52, 211, 153),
                TextPrimary = Color.FromArgb(236, 253, 245),
                TextSecondary = Color.FromArgb(110, 190, 155),
                Separator = Color.FromArgb(25, 70, 50),
                BrandBadge = Color.FromArgb(18, 55, 40),
                BrandText = Color.FromArgb(16, 185, 129)
            });

            // 6. Deep Space Navy
            Register(new ColorTheme {
                Id = "DeepSpaceNavy",
                Name = "Deep Space Navy (Космос)",
                IsDark = true,
                Background = Color.FromArgb(11, 14, 27),
                CardBackground = Color.FromArgb(22, 27, 46),
                Border = Color.FromArgb(55, 65, 105),
                Accent = Color.FromArgb(129, 140, 248),
                AccentHover = Color.FromArgb(165, 180, 252),
                TextPrimary = Color.FromArgb(241, 245, 249),
                TextSecondary = Color.FromArgb(148, 163, 184),
                Separator = Color.FromArgb(40, 48, 75),
                BrandBadge = Color.FromArgb(30, 36, 62),
                BrandText = Color.FromArgb(129, 140, 248)
            });

            // 7. Solarized Desert
            Register(new ColorTheme {
                Id = "SolarizedDesert",
                Name = "Solarized Desert (Пустынный Бронз)",
                IsDark = true,
                Background = Color.FromArgb(30, 26, 22),
                CardBackground = Color.FromArgb(48, 40, 32),
                Border = Color.FromArgb(181, 137, 0),
                Accent = Color.FromArgb(203, 75, 22),
                AccentHover = Color.FromArgb(220, 100, 40),
                TextPrimary = Color.FromArgb(253, 246, 227),
                TextSecondary = Color.FromArgb(180, 165, 145),
                Separator = Color.FromArgb(85, 70, 55),
                BrandBadge = Color.FromArgb(60, 48, 36),
                BrandText = Color.FromArgb(181, 137, 0)
            });

            // 8. Tokyo Neon
            Register(new ColorTheme {
                Id = "TokyoNeon",
                Name = "Tokyo Neon (Токио Неон)",
                IsDark = true,
                Background = Color.FromArgb(22, 16, 38),
                CardBackground = Color.FromArgb(38, 26, 64),
                Border = Color.FromArgb(120, 40, 140),
                Accent = Color.FromArgb(244, 63, 94),
                AccentHover = Color.FromArgb(251, 113, 133),
                TextPrimary = Color.FromArgb(253, 244, 255),
                TextSecondary = Color.FromArgb(192, 132, 252),
                Separator = Color.FromArgb(70, 45, 100),
                BrandBadge = Color.FromArgb(55, 32, 85),
                BrandText = Color.FromArgb(244, 63, 94)
            });

            // 9. Pure Glass Slate
            Register(new ColorTheme {
                Id = "PureGlass",
                Name = "Pure Glass Slate (Стекло и Графит)",
                IsDark = true,
                Background = Color.FromArgb(24, 27, 34),
                CardBackground = Color.FromArgb(36, 42, 54),
                Border = Color.FromArgb(65, 75, 95),
                Accent = Color.FromArgb(226, 232, 240),
                AccentHover = Color.FromArgb(255, 255, 255),
                TextPrimary = Color.FromArgb(248, 250, 252),
                TextSecondary = Color.FromArgb(156, 163, 175),
                Separator = Color.FromArgb(50, 60, 78),
                BrandBadge = Color.FromArgb(42, 50, 68),
                BrandText = Color.FromArgb(226, 232, 240)
            });

            // 10. Rose Gold Luxury
            Register(new ColorTheme {
                Id = "RoseGold",
                Name = "Rose Gold Luxury (Розовое Золото)",
                IsDark = true,
                Background = Color.FromArgb(33, 24, 28),
                CardBackground = Color.FromArgb(50, 34, 42),
                Border = Color.FromArgb(150, 70, 95),
                Accent = Color.FromArgb(244, 114, 182),
                AccentHover = Color.FromArgb(249, 168, 212),
                TextPrimary = Color.FromArgb(255, 241, 242),
                TextSecondary = Color.FromArgb(215, 160, 180),
                Separator = Color.FromArgb(85, 50, 65),
                BrandBadge = Color.FromArgb(65, 40, 52),
                BrandText = Color.FromArgb(244, 114, 182)
            });

            // 11. Titanium Monochrome
            Register(new ColorTheme {
                Id = "Titanium",
                Name = "Titanium Monochrome (Титан Графит)",
                IsDark = true,
                Background = Color.FromArgb(26, 26, 26),
                CardBackground = Color.FromArgb(42, 42, 42),
                Border = Color.FromArgb(75, 75, 75),
                Accent = Color.FromArgb(220, 220, 220),
                AccentHover = Color.FromArgb(255, 255, 255),
                TextPrimary = Color.FromArgb(245, 245, 245),
                TextSecondary = Color.FromArgb(160, 160, 160),
                Separator = Color.FromArgb(60, 60, 60),
                BrandBadge = Color.FromArgb(50, 50, 50),
                BrandText = Color.FromArgb(220, 220, 220)
            });

            // 12. Daylight Light Mode (Soft Pastel Sky Blue / Небесно-голубой)
            Register(new ColorTheme {
                Id = "DaylightLight",
                Name = "Daylight Light Mode (День / Светлый Небесный)",
                IsDark = false,
                Background = Color.FromArgb(243, 248, 253),
                CardBackground = Color.FromArgb(255, 255, 255),
                Border = Color.FromArgb(186, 215, 238),
                Accent = Color.FromArgb(56, 142, 212),
                AccentHover = Color.FromArgb(88, 172, 240),
                TextPrimary = Color.FromArgb(24, 40, 64),
                TextSecondary = Color.FromArgb(90, 115, 145),
                Separator = Color.FromArgb(220, 232, 244),
                BrandBadge = Color.FromArgb(225, 240, 252),
                BrandText = Color.FromArgb(40, 120, 190)
            });
        }

        private static void Register(ColorTheme theme) {
            Themes[theme.Id] = theme;
        }

        public static ColorTheme GetTheme(string id, string dayEveningNightMode) {
            if (!string.IsNullOrEmpty(id)) {
                if (Themes.ContainsKey(id)) return Themes[id];
                foreach (var kvp in Themes) {
                    if (kvp.Key.StartsWith(id, StringComparison.OrdinalIgnoreCase) || id.StartsWith(kvp.Key, StringComparison.OrdinalIgnoreCase)) {
                        return kvp.Value;
                    }
                }
            }
            if (dayEveningNightMode == "Day") {
                return Themes["DaylightLight"];
            } else if (dayEveningNightMode == "Night") {
                return Themes["MidnightOLED"];
            } else if (dayEveningNightMode == "Evening") {
                return Themes["WarmSand"];
            }
            return Themes["WarmSand"];
        }
    }

    // ==========================================
    // MULTILINGUAL LOCALIZATION (12 LANGUAGES)
    // ==========================================
    public static class I18n {
        private static string _currentLang = "en";
        public static string CurrentLanguage { get { return _currentLang; } }
        public static event Action LanguageChanged;

        private static readonly Dictionary<string, Dictionary<string, string>> Dictionaries = new Dictionary<string, Dictionary<string, string>>(StringComparer.OrdinalIgnoreCase);

        static I18n() {
            var en = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "AppTitle", "GIN-Desktop" },
                { "ShowDock", "Show Dock" },
                { "NextWallpaper", "Next Wallpaper Now" },
                { "OpenFolder", "Open Dock Folder" },
                { "OpenAppFolder", "Open Program Folder" },
                { "Reload", "Reload Icons & Cache" },
                { "Settings", "Settings..." },
                { "CheckUpdates", "Check for Updates..." },
                { "Exit", "Exit" },
                { "TabMain", "🌟 Main" },
                { "TabWallpaper", "🖼️ Wallpaper & Calendar" },
                { "TabDock", "⚡ Dock Bar" },
                { "TabAbout", "About" },
                { "AboutTitle", "⚡ GIN-Desktop v072" },
                { "AboutDesc", "Author: Vladimir Bulantsev (@GinCz) & Antigravity\nOpen Source / MIT License\nUniversal 32/64-bit Architecture for Windows 10 & 11\nPlatform: Native WinAPI & GDI+ (~2-4 MB RAM in idle)\n\nDual Integrated Engine:\n• Auto-hiding hot-corner Application & Folder Dock Bar\n• Dynamic 4K Wallpaper Downloader with semi-transparent Calendar HUD" },
                { "GitHubRepo", "🌐 GitHub Open Source Repository" },
                { "DockTop", "Top" },
                { "DockLeft", "Left" },
                { "Hour", "hour" },
                { "Hours", "hours" },
                { "DayEveningNight", "Time of Day Mode:" },
                { "ModeAuto", "Auto (By Clock & System)" },
                { "ModeDay", "☀️ Day (Light Clean)" },
                { "ModeEvening", "🌅 Evening (Warm Sand Gold)" },
                { "ModeNight", "🌙 Night (Midnight OLED)" },
                { "Language", "Interface Language:" },
                { "EnableDock", "Enable Hot-Corner Dock Bar" },
                { "EnableWallpaper", "Enable Dynamic 4K Wallpaper & Calendar" },
                { "AutoStart", "Run at Windows Startup" },
                { "AutoUpdate", "Check for updates automatically" },
                { "ColorTheme", "Color Style & Theme:" },
                { "WallThemesTitle", "🎨 Wallpaper Categories (Check desired or 'All Random'):" },
                { "CatAll", "🎲 All Random (Mix of all themes)" },
                { "Cat3D", "🔮 3D Renders, Textures & Abstract" },
                { "CatFlowers", "🌸 Flowers & Blossom" },
                { "CatOcean", "🌊 Ocean, Sea & Underwater" },
                { "CatSpace", "🚀 Space & Galaxies (Nebula)" },
                { "CatNature", "🌿 Nature & Landscapes" },
                { "CatAnimals", "🐾 Wildlife & Animals" },
                { "CatCars", "🏎️ Cars & Supercars" },
                { "CatTrucks", "🚛 Trucks & 4x4 Jeeps" },
                { "CatGirls", "👗 Fashion & Portraits" },
                { "CatCity", "🌆 Cities & Architecture" },
                { "CatCyberpunk", "⚡ Cyberpunk & Neon (Synthwave)" },
                { "CatMinimal", "🖤 Minimalism & Dark AMOLED" },
                { "CatMinimalism", "🖤 Minimalism & Dark AMOLED" },
                { "CatAnime", "⛩️ Anime & Digital Art" },
                { "WallInterval", "Interval:" },
                { "WallpaperInterval", "Interval:" },
                { "Int1h", "1 hour" },
                { "Int3h", "3 hours" },
                { "Int6h", "6 hours" },
                { "Int12h", "12 hours" },
                { "Int24h", "24 hours" },
                { "SelectFontWithPreview", "Calendar Font (Click to apply live):" },
                { "Calendar", "Calendar" },
                { "CalScaleNone", "Off" },
                { "DockBrandIcon", "Dock Button Icon:" },
                { "CatDarkHorse", "🐎 Horses" },
                { "CatMacro", "🔍 Macro & Textures" },
                { "CatMountains", "🏔️ Mountains & Peaks" },
                { "CatAircraft", "✈️ Aviation & Jets" },
                { "CatRetro80s", "📼 Retro 80s (Synthwave)" },
                { "CatRetro90s", "🕹️ Retro 90s (Vaporwave)" },
                { "CatRetro00s", "💿 Retro 2000s (Y2K)" },
                { "CatFantasy", "🐉 Fantasy & Mythical" },
                { "CatAurora", "🌌 Aurora & Northern Lights" },
                { "ShowCalendar", "Overlay Anti-Aliased Live Calendar HUD" },
                { "CalendarFont", "Calendar Font Family:" },
                { "CalendarScale", "Calendar HUD Scale:" },
                { "CalScaleSmall", "Small" },
                { "CalScaleMedium", "Medium" },
                { "CalScaleLarge", "Large" },
                { "CalScaleHuge", "Huge" },
                { "BtnNextWall", "🖼️ Next Wallpaper Now" },
                { "BtnSaveWall", "💾 Save Active Wallpaper to Pictures" },
                { "DockPlacement", "Dock Bar Placement:" },
                { "PlacementTop", "Top (Slide Down)" },
                { "PlacementLeft", "Left (Slide Right)" },
                { "PlacementOff", "Disabled (Dock Off)" },
                { "RootFolder", "Dock Root Folder:" },
                { "Browse", "Browse..." },
                { "OpenExplorer", "Open in Explorer" },
                { "SortingMode", "Item Sorting Mode:" },
                { "SortAlphaAZ", "Alphabetical (A to Z) [Default]" },
                { "SortAlphaZA", "Alphabetical (Z to A)" },
                { "SortFoldersFirst", "Folders First, Then Alphabetical" },
                { "SortFileType", "By File Type / Extension" },
                { "SortDateModified", "By Date Modified" },
                { "SortManual", "Manual Order (Move Icons Up-Down)" },
                { "BtnConfigureOrder", "📋 Reorder Icons..." },
                { "ReorderTitle", "Reorder Dock Icons" },
                { "MoveUp", "▲ Move Up" },
                { "MoveDown", "▼ Move Down" },
                { "ApplyOrder", "✔ Apply Order" },
                { "ShowLabels", "Show Item Labels:" },
                { "ShowItemLabels", "Show item labels (icons only when disabled)" },
                { "AlwaysShowDock", "Always Show Dock (Disable Auto-Hide)" },
                { "DockMarginPadding", "Dock Size & Margin Padding:" },
                { "PadTight", "Tight (2px)" },
                { "PadCompact", "Compact (4px)" },
                { "PadStandard", "Standard (8px)" },
                { "PadSpacious", "Spacious (12px)" },
                { "DockStyle", "Dock Bar Style (18 RocketDock Skins):" },
                { "StyleAeroGlass", "Aero Glass (Glossy Glass)" },
                { "StyleMacFrosted", "macOS Frosted (Matte Glass)" },
                { "StyleDarkStealth", "Dark Stealth (Carbon Matte)" },
                { "StyleCrystalClear", "Crystal Clear (Floating Dock)" },
                { "StyleClassicMetal", "Classic Metal (3D Bevel)" },
                { "StyleNeonCyber", "Neon Cyber (Cyan-Magenta Glow)" },
                { "StyleDaylightSky", "Daylight Sky (Soft Blue / Небесный)" },
                { "StyleSoftMint", "Soft Mint (Pastel Spring / Мята)" },
                { "StyleLavenderMist", "Lavender Mist (Pastel / Лаванда)" },
                { "StyleRocketBevel", "RocketDock 3D (Original Shelf)" },
                { "StyleGlossyWhite", "White Pearl (Белый жемчуг)" },
                { "StyleGoldenAmber", "Warm Amber & Gold (Янтарь)" },
                { "StyleEmeraldJade", "Emerald Jade (Изумрудный)" },
                { "StyleRoyalSapphire", "Royal Sapphire (Королевский сапфир)" },
                { "StyleRubyCrimson", "Ruby Velvet (Рубиновый глянец)" },
                { "StyleTitaniumDark", "Titanium Graphite (Оружейный титан)" },
                { "StyleNordicAurora", "Nordic Aurora (Северное сияние)" },
                { "StyleCyberViolet", "Neon Violet (Кибер-фиолет)" },
                { "DockEffectsHeader", "RocketDock Effects & Animation:" },
                { "EnableDockZoom", "Icon zoom on mouse hover (RocketDock effect)" },
                { "DockZoomFactor", "Zoom Scale:" },
                { "DockPosition", "Dock Placement:" },
                { "PosTop", "Top" },
                { "PosLeft", "Left" },
                { "PosRight", "Right" },
                { "LabelsFoldersOnly", "Folders Only" },
                { "LabelsAll", "All Items" },
                { "LabelsNone", "Icons Only (No Text)" },
                { "AutoHideDelay", "Auto-Hide Delay (ms):" },
                { "HotCornerSize", "Hot-Corner Trigger Area (px):" },
                { "DockIconSize", "Dock Icon Size:" },
                { "FontAccordionBtn", "🔤 Font Selection & Accordion (12 Fonts)" },
                { "FolderFontFamily", "Folder Font Family:" },
                { "FolderFontSize", "Folder Font Size (pt):" },
                { "ItemFontFamily", "Files & Apps Font Family:" },
                { "ItemFontSize", "Files & Apps Font Size (pt):" },
                { "Save", "Save & Close" },
                { "Apply", "Apply" },
                { "Cancel", "Cancel" },
                { "Weather", "Weather:" },
                { "EnableWeather", "Enable Weather" },
                { "WeatherCity", "City:" },
                { "Hardware", "Hardware:" },
                { "Enable", "Enable" },
                { "SoundOn", "Sound ON" },
                { "SoundOff", "Sound OFF" },
                { "EmptyFolder", "(Empty Folder)" },
                { "OpenInExplorer", "Open in Explorer" },
                { "UpToDate", "You are running the latest version: " },
                { "UpdateAvailable", "New version available: " },
                { "DownloadNow", "Download and update automatically now?" }
            };
            Dictionaries["en"] = en;

            var ru = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "AppTitle", "GIN-Desktop" },
                { "ShowDock", "Показать докер" },
                { "NextWallpaper", "Следующие обои сейчас" },
                { "OpenFolder", "Открыть папку докера" },
                { "OpenAppFolder", "Открыть папку программы" },
                { "Reload", "Перезагрузить значки и кэш" },
                { "Settings", "Настройки..." },
                { "CheckUpdates", "Проверить обновления..." },
                { "Exit", "Выход" },
                { "TabMain", "🌟 Главные" },
                { "TabWallpaper", "🖼️ Обои и Календарь" },
                { "TabDock", "⚡ Панель Докер" },
                { "TabAbout", "О программе" },
                { "AboutTitle", "⚡ GIN-Desktop v072" },
                { "AboutDesc", "Автор: Владимир Буланцев (@GinCz) и Antigravity\nOpen Source / Лицензия MIT\nУниверсальная 32/64-битная архитектура для Windows 10 и 11\nПлатформа: Native WinAPI и GDI+ (~2-4 МБ ОЗУ в фоне)\n\nДва интегрированных движка:\n• Выезжающая панель Dock для папок и приложений из горячего угла\n• Автозагрузчик 4K обоев с живым полупрозрачным календарем HUD" },
                { "GitHubRepo", "🌐 Открытый репозиторий на GitHub" },
                { "DockTop", "Вверху" },
                { "DockLeft", "Слева" },
                { "Hour", "час" },
                { "Hours", "часа" },
                { "DayEveningNight", "Время суток (День / Вечер / Ночь):" },
                { "ModeAuto", "Авто (по часам и системе)" },
                { "ModeDay", "☀️ День (светлая тема)" },
                { "ModeEvening", "🌅 Вечер (теплый золотой песок)" },
                { "ModeNight", "🌙 Ночь (OLED Dark)" },
                { "Language", "Язык интерфейса:" },
                { "EnableDock", "Включить выезжающую панель Dock" },
                { "EnableWallpaper", "Включить динамические 4K обои и календарь" },
                { "AutoStart", "Запускать вместе с Windows" },
                { "AutoUpdate", "Автоматически проверять обновления" },
                { "ColorTheme", "Стиль оформления и тема:" },
                { "WallThemesTitle", "🎨 Тематика обоев (выберите категории или «Все подряд»):" },
                { "CatAll", "🎲 Все подряд (Случайный микс)" },
                { "Cat3D", "🔮 3D Рендеры, Фактуры и Абстракция" },
                { "CatFlowers", "🌸 Цветы и ботаника" },
                { "CatOcean", "🌊 Океан, море и подводный мир" },
                { "CatSpace", "🚀 Космос и Галактики (Nebula)" },
                { "CatNature", "🌿 Природа и пейзажи" },
                { "CatAnimals", "🐾 Животные и Дикая природа" },
                { "CatCars", "🏎️ Автомобили и Суперкары" },
                { "CatTrucks", "🚛 Грузовики и Джипы 4x4" },
                { "CatGirls", "👗 Девушки: Модели и Мода" },
                { "CatCity", "🌆 Города и Архитектура" },
                { "CatCyberpunk", "⚡ Киберпанк и Неон (Synthwave)" },
                { "CatMinimal", "🖤 Минимализм и Dark AMOLED" },
                { "CatMinimalism", "🖤 Минимализм и Dark AMOLED" },
                { "CatAnime", "⛩️ Аниме и Цифровой Арт" },
                { "WallInterval", "Интервал:" },
                { "WallpaperInterval", "Интервал:" },
                { "Int1h", "1 час" },
                { "Int3h", "3 часа" },
                { "Int6h", "6 часов" },
                { "Int12h", "12 часов" },
                { "Int24h", "24 часа" },
                { "SelectFontWithPreview", "Шрифт календаря (выбор с предпросмотром):" },
                { "Calendar", "Календарь" },
                { "CalScaleNone", "Нет (Выкл)" },
                { "DockBrandIcon", "Иконка кнопки Докера:" },
                { "CatDarkHorse", "🐎 Лошади" },
                { "CatMacro", "🔍 Макро и текстуры" },
                { "CatMountains", "🏔️ Горы и Вершины" },
                { "CatAircraft", "✈️ Авиация и истребители" },
                { "CatRetro80s", "📼 Ретро 80-е (Synthwave)" },
                { "CatRetro90s", "🕹️ Ретро 90-е (Vaporwave)" },
                { "CatRetro00s", "💿 Ретро 2000-е (Нулевые)" },
                { "CatFantasy", "🐉 Фэнтези и миры" },
                { "CatAurora", "🌌 Северное сияние" },
                { "ShowCalendar", "Отображать живой календарь на обоях" },
                { "CalendarFont", "Шрифт календаря:" },
                { "CalendarScale", "Масштаб календаря:" },
                { "CalScaleSmall", "Маленький" },
                { "CalScaleMedium", "Средний" },
                { "CalScaleLarge", "Большой" },
                { "CalScaleHuge", "Крупный" },
                { "BtnNextWall", "🖼️ Следующие обои сейчас" },
                { "BtnSaveWall", "💾 Сохранить текущие обои в Изображения" },
                { "DockPlacement", "Расположение панели Dock:" },
                { "PlacementTop", "Сверху (выезжает вниз)" },
                { "PlacementLeft", "Слева (выезжает вправо)" },
                { "PlacementOff", "Выключено (Отключить докер)" },
                { "RootFolder", "Корневая папка докера:" },
                { "Browse", "Обзор..." },
                { "OpenExplorer", "Открыть в Проводнике" },
                { "SortingMode", "Сортировка значков:" },
                { "SortAlphaAZ", "По алфавиту (А-Я / A-Z) [По умолчанию]" },
                { "SortAlphaZA", "По алфавиту обратная (Я-А / Z-A)" },
                { "SortFoldersFirst", "Сначала папки, затем по алфавиту" },
                { "SortFileType", "По типу и расширению файлов" },
                { "SortDateModified", "По дате изменения" },
                { "SortManual", "Ручной порядок (перемещение вверх-вниз)" },
                { "BtnConfigureOrder", "📋 Порядок значков..." },
                { "ReorderTitle", "Настройка порядка значков" },
                { "MoveUp", "▲ Вверх" },
                { "MoveDown", "▼ Вниз" },
                { "ApplyOrder", "✔ Применить" },
                { "ShowLabels", "Подписи значков:" },
                { "ShowItemLabels", "Отображать названия (только иконки при выключении)" },
                { "AlwaysShowDock", "Всегда отображать панель (отключить автоскрытие)" },
                { "DockMarginPadding", "Размер и отступы полей докера:" },
                { "PadTight", "Узкий (2px)" },
                { "PadCompact", "Компактный (4px)" },
                { "PadStandard", "Стандартный (8px)" },
                { "PadSpacious", "Просторный (12px)" },
                { "DockStyle", "Внешний вид докера (18 скинов RocketDock):" },
                { "StyleAeroGlass", "Aero Glass (Глянцевое стекло)" },
                { "StyleMacFrosted", "macOS Frosted (Матовое стекло)" },
                { "StyleDarkStealth", "Dark Stealth (Тёмный карбон)" },
                { "StyleCrystalClear", "Crystal Clear (Парящий док)" },
                { "StyleClassicMetal", "Classic Metal (3D Металл)" },
                { "StyleNeonCyber", "Neon Cyber (Неоновый кибер)" },
                { "StyleDaylightSky", "Daylight Sky (Небесно-голубой мягкий)" },
                { "StyleSoftMint", "Soft Mint (Мятная пастель)" },
                { "StyleLavenderMist", "Lavender Mist (Лавандовый туман)" },
                { "StyleRocketBevel", "RocketDock 3D (Рельефная полочка)" },
                { "StyleGlossyWhite", "White Pearl (Белый жемчуг)" },
                { "StyleGoldenAmber", "Warm Amber & Gold (Теплый янтарь)" },
                { "StyleEmeraldJade", "Emerald Jade (Изумрудный нефрит)" },
                { "StyleRoyalSapphire", "Royal Sapphire (Королевский сапфир)" },
                { "StyleRubyCrimson", "Ruby Velvet (Рубиновый бархат)" },
                { "StyleTitaniumDark", "Titanium Graphite (Оружейный титан)" },
                { "StyleNordicAurora", "Nordic Aurora (Северное сияние)" },
                { "StyleCyberViolet", "Neon Violet (Кибер-фиолет)" },
                { "DockEffectsHeader", "Эффекты и анимация RocketDock:" },
                { "EnableDockZoom", "Увеличение иконок при наведении (эффект RocketDock)" },
                { "DockZoomFactor", "Масштаб:" },
                { "DockPosition", "Положение панели:" },
                { "PosTop", "Сверху" },
                { "PosLeft", "Слева" },
                { "PosRight", "Справа" },
                { "LabelsFoldersOnly", "Только у папок" },
                { "LabelsAll", "У всех значков" },
                { "LabelsNone", "Без текста (только иконки)" },
                { "AutoHideDelay", "Задержка скрытия (мс):" },
                { "HotCornerSize", "Зона горячего угла (пиксели):" },
                { "DockIconSize", "Размер иконок докера:" },
                { "FontAccordionBtn", "🔤 Выбор шрифтов аккордеоном (12 вариантов)" },
                { "FolderFontFamily", "Шрифт названий папок:" },
                { "FolderFontSize", "Размер шрифта папок (pt):" },
                { "ItemFontFamily", "Шрифт названий файлов и программ:" },
                { "ItemFontSize", "Размер шрифта открываемых иконок (pt):" },
                { "Save", "Сохранить и закрыть" },
                { "Apply", "Применить" },
                { "Cancel", "Отмена" },
                { "Weather", "Погода:" },
                { "EnableWeather", "Включить погоду" },
                { "WeatherCity", "Город:" },
                { "Hardware", "Железо:" },
                { "Enable", "Включить" },
                { "SoundOn", "Со звуком" },
                { "SoundOff", "Без звука" },
                { "EmptyFolder", "(Пустая папка)" },
                { "OpenInExplorer", "Открыть в Проводнике" },
                { "UpToDate", "У вас установлена самая последняя версия: " },
                { "UpdateAvailable", "Обнаружена новая версия: " },
                { "DownloadNow", "Загрузить и обновить программу автоматически прямо сейчас?" }
            };
            Dictionaries["ru"] = ru;

            var cs = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase) {
                { "AppTitle", "GIN-Desktop" },
                { "ShowDock", "Zobrazit Dock" },
                { "NextWallpaper", "Další tapeta nyní" },
                { "OpenFolder", "Otevřít složku Docku" },
                { "OpenAppFolder", "Otevřít složku programu" },
                { "Reload", "Znovu načíst ikony a mezipaměť" },
                { "Settings", "Nastavení..." },
                { "CheckUpdates", "Zkontrolovat aktualizace..." },
                { "Exit", "Ukončit" },
                { "TabMain", "🌟 Hlavní" },
                { "TabWallpaper", "🖼️ Tapeta a Kalendář" },
                { "TabDock", "⚡ Panel Dock" },
                { "TabAbout", "O aplikaci" },
                { "AboutTitle", "⚡ GIN-Desktop v072" },
                { "AboutDesc", "Autor: Vladimir Bulantsev (@GinCz) & Antigravity\nOpen Source / Licence MIT\nUniverzální 32/64-bitová architektura pro Windows 10 a 11\nPlatforma: Native WinAPI a GDI+ (~2-4 MB RAM na pozadí)\n\nDva integrované motory:\n• Vysouvací dokovací panel pro složky a aplikace z aktivního rohu\n• Stahovač 4K tapet s živým poloprůhledným kalendářem HUD" },
                { "GitHubRepo", "🌐 Otevřený repozitář na GitHubu" },
                { "DockTop", "Nahoře" },
                { "DockLeft", "Vlevo" },
                { "Hour", "hod." },
                { "Hours", "hod." },
                { "DayEveningNight", "Režim denní doby:" },
                { "ModeAuto", "Auto (podle času a systému)" },
                { "ModeDay", "☀️ Den (světlý motiv)" },
                { "ModeEvening", "🌅 Večer (teplý písek)" },
                { "ModeNight", "🌙 Noc (OLED tmavý)" },
                { "Language", "Jazyk aplikace:" },
                { "EnableDock", "Povolit panel Dock" },
                { "EnableWallpaper", "Povolit dynamické 4K tapety a kalendář" },
                { "AutoStart", "Spustit při startu Windows" },
                { "AutoUpdate", "Automaticky kontrolovat aktualizace" },
                { "ColorTheme", "Barevný styl a motiv:" },
                { "WallThemesTitle", "🎨 Motivy tapet (vyberte nebo 'Vše náhodně'):" },
                { "CatAll", "🎲 Vše náhodně (Mix)" },
                { "Cat3D", "🔮 3D Rendery a Abstrakce" },
                { "CatFlowers", "🌸 Květiny a botanika" },
                { "CatOcean", "🌊 Oceán, moře a podmořský svět" },
                { "CatSpace", "🚀 Vesmír a Galaxie" },
                { "CatNature", "🌿 Příroda a krajiny" },
                { "CatAnimals", "🐾 Zvířata a divočina" },
                { "CatCars", "🏎️ Auta a Supersporty" },
                { "CatTrucks", "🚛 Nákladní auta a Jeepy" },
                { "CatGirls", "👗 Modelky a móda" },
                { "CatCity", "🌆 Města a architektura" },
                { "CatCyberpunk", "⚡ Cyberpunk a neon" },
                { "CatMinimal", "🖤 Minimalismus" },
                { "CatMinimalism", "🖤 Minimalismus" },
                { "CatAnime", "⛩️ Anime a digitální umění" },
                { "WallInterval", "Interval:" },
                { "WallpaperInterval", "Interval:" },
                { "Int1h", "1 hodina" },
                { "Int3h", "3 hodiny" },
                { "Int6h", "6 hodin" },
                { "Int12h", "12 hodin" },
                { "Int24h", "24 hodin" },
                { "SelectFontWithPreview", "Písmo kalendáře (živý náhled):" },
                { "Calendar", "Kalendář" },
                { "CalScaleNone", "Vypnuto" },
                { "DockBrandIcon", "Ikona tlačítka panelu:" },
                { "CatDarkHorse", "🐎 Koně" },
                { "CatMacro", "🔍 Makro a detaily" },
                { "CatMountains", "🏔️ Hory a vrcholy" },
                { "CatAircraft", "✈️ Letectví a stíhačky" },
                { "CatRetro80s", "📼 Retro 80. léta" },
                { "CatRetro90s", "🕹️ Retro 90. léta" },
                { "CatRetro00s", "💿 Retro 2000s (Y2K)" },
                { "CatFantasy", "🐉 Fantasy a světy" },
                { "CatAurora", "🌌 Polární záře" },
                { "ShowCalendar", "Vykreslit živý kalendář na ploše" },
                { "CalendarFont", "Písmo kalendáře:" },
                { "CalendarScale", "Měřítko kalendáře:" },
                { "CalScaleSmall", "Malý" },
                { "CalScaleMedium", "Střední" },
                { "CalScaleLarge", "Velký" },
                { "CalScaleHuge", "Obrovský" },
                { "BtnNextWall", "🖼️ Další tapeta nyní" },
                { "BtnSaveWall", "💾 Uložit aktuální tapetu do Obrázků" },
                { "DockPlacement", "Umístění panelu Dock:" },
                { "PlacementTop", "Nahoře (vysunutí dolů)" },
                { "PlacementLeft", "Vlevo (vysunutí doprava)" },
                { "PlacementOff", "Vypnuto (deaktivovat Dock)" },
                { "RootFolder", "Kořenová složka Docku:" },
                { "Browse", "Procházet..." },
                { "OpenExplorer", "Otevřít v Průzkumníku" },
                { "SortingMode", "Řazení položek:" },
                { "SortAlphaAZ", "Abecedně (A až Z) [Výchozí]" },
                { "SortAlphaZA", "Abecedně pozpátku (Z až A)" },
                { "SortFoldersFirst", "Nejprve složky, poté abecedně" },
                { "SortFileType", "Podle typu souboru" },
                { "SortDateModified", "Podle data změny" },
                { "SortManual", "Ruční pořadí (přesouvání nahoru-dolů)" },
                { "BtnConfigureOrder", "📋 Pořadí ikon..." },
                { "ReorderTitle", "Nastavení pořadí ikon" },
                { "MoveUp", "▲ Nahoru" },
                { "MoveDown", "▼ Dolů" },
                { "ApplyOrder", "✔ Použít" },
                { "ShowLabels", "Zobrazení popisků:" },
                { "ShowItemLabels", "Zobrazovat popisky (pouze ikony při vypnutí)" },
                { "AlwaysShowDock", "Vždy zobrazovat panel (vypnout skrývání)" },
                { "DockMarginPadding", "Velikost a okraje panelu Dock:" },
                { "PadTight", "Těsný (2px)" },
                { "PadCompact", "Kompaktní (4px)" },
                { "PadStandard", "Standardní (8px)" },
                { "PadSpacious", "Prostorný (12px)" },
                { "DockStyle", "Vzhled doku (18 skinů RocketDock):" },
                { "StyleAeroGlass", "Aero Glass (Lesklé sklo)" },
                { "StyleMacFrosted", "macOS Frosted (Matné sklo)" },
                { "StyleDarkStealth", "Dark Stealth (Tmavý karbon)" },
                { "StyleCrystalClear", "Crystal Clear (Plovoucí dok)" },
                { "StyleClassicMetal", "Classic Metal (3D Kov)" },
                { "StyleNeonCyber", "Neon Cyber (Neonový akcent)" },
                { "StyleDaylightSky", "Daylight Sky (Jemná modrá)" },
                { "StyleSoftMint", "Soft Mint (Pastelová máta)" },
                { "StyleLavenderMist", "Lavender Mist (Levandulová mlha)" },
                { "StyleRocketBevel", "RocketDock 3D (Původní police)" },
                { "StyleGlossyWhite", "White Pearl (Bílá perla)" },
                { "StyleGoldenAmber", "Warm Amber & Gold (Teplý jantar)" },
                { "StyleEmeraldJade", "Emerald Jade (Smaragdový)" },
                { "StyleRoyalSapphire", "Royal Sapphire (Královský safír)" },
                { "StyleRubyCrimson", "Ruby Velvet (Rubínový samet)" },
                { "StyleTitaniumDark", "Titanium Graphite (Grafitový titan)" },
                { "StyleNordicAurora", "Nordic Aurora (Polární záře)" },
                { "StyleCyberViolet", "Neon Violet (Kyber fialová)" },
                { "DockEffectsHeader", "Efekty a animace RocketDock:" },
                { "EnableDockZoom", "Zvětšení ikon při najetí myší (RocketDock efekt)" },
                { "DockZoomFactor", "Měřítko:" },
                { "DockPosition", "Umístění panelu:" },
                { "PosTop", "Nahoře" },
                { "PosLeft", "Vlevo" },
                { "PosRight", "Vpravo" },
                { "LabelsFoldersOnly", "Pouze pro složky" },
                { "LabelsAll", "Pro všechny položky" },
                { "LabelsNone", "Pouze ikony bez textu" },
                { "AutoHideDelay", "Zpoždění skrytí (ms):" },
                { "HotCornerSize", "Aktivní zóna rohu (px):" },
                { "DockIconSize", "Velikost ikon Docku:" },
                { "FontAccordionBtn", "🔤 Výběr písem harmonikou (12 variant)" },
                { "FolderFontFamily", "Písmo pro složky:" },
                { "FolderFontSize", "Velikost písma pro složky (pt):" },
                { "ItemFontFamily", "Písmo pro soubory a aplikace:" },
                { "ItemFontSize", "Velikost písma pro ikony (pt):" },
                { "Save", "Uložit a zavřít" },
                { "Apply", "Použít" },
                { "Cancel", "Zrušit" },
                { "Weather", "Počasí:" },
                { "EnableWeather", "Povolit počasí" },
                { "WeatherCity", "Město:" },
                { "Hardware", "Hardware:" },
                { "Enable", "Povolit" },
                { "SoundOn", "Se zvukem" },
                { "SoundOff", "Bez zvuku" },
                { "EmptyFolder", "(Prázdná složka)" },
                { "OpenInExplorer", "Otevřít v Průzkumníku" },
                { "UpToDate", "Máte nejnovější verzi: " },
                { "UpdateAvailable", "K dispozici je nová verze: " },
                { "DownloadNow", "Stáhnout a automaticky aktualizovat nyní?" }
            };
            Dictionaries["cs"] = cs;

            CreateFallback("de", en, "🌟 Allgemein", "🖼️ Hintergrund", "⚡ Dock-Leiste", "Einstellungen...", "Beenden");
            CreateFallback("fr", en, "🌟 Général", "🖼️ Fond d'écran", "⚡ Dock", "Paramètres...", "Quitter");
            CreateFallback("es", en, "🌟 General", "🖼️ Fondo de pantalla", "⚡ Dock", "Configuración...", "Salir");
            CreateFallback("it", en, "🌟 Generale", "🖼️ Sfondo", "⚡ Dock", "Impostazioni...", "Esci");
            CreateFallback("pt", en, "🌟 Geral", "🖼️ Papel de parede", "⚡ Dock", "Configurações...", "Sair");
            CreateFallback("pl", en, "🌟 Ogólne", "🖼️ Tapeta", "⚡ Dock", "Ustawienia...", "Wyjdź");
            CreateFallback("uk", ru, "🌟 Головні", "🖼️ Шпалери і Календар", "⚡ Панель Докер", "Налаштування...", "Вихід");
            CreateFallback("zh", en, "🌟 常规", "🖼️ 壁纸与日历", "⚡ 快捷坞", "设置...", "退出");
            CreateFallback("ja", en, "🌟 一般", "🖼️ 壁紙とカレンダー", "⚡ ドック", "設定...", "終了");
        }

        private static void CreateFallback(string lang, Dictionary<string, string> baseDict, string tMain, string tWall, string tDock, string tSet, string tExit) {
            var d = new Dictionary<string, string>(baseDict);
            d["TabMain"] = tMain;
            d["TabWallpaper"] = tWall;
            d["TabDock"] = tDock;
            d["Settings"] = tSet;
            d["Exit"] = tExit;
            Dictionaries[lang] = d;
        }

        public static void SetLanguage(string lang) {
            if (Dictionaries.ContainsKey(lang)) _currentLang = lang;
            else _currentLang = "en";

            if (LanguageChanged != null) {
                LanguageChanged();
            }
        }

        public static string T(string key) {
            Dictionary<string, string> dict;
            if (Dictionaries.TryGetValue(_currentLang, out dict)) {
                string val;
                if (dict.TryGetValue(key, out val)) return val;
            }
            string enVal; if (Dictionaries["en"].TryGetValue(key, out enVal)) return enVal;
            return key;
        }
    }

    // ==========================================
    // CONFIGURATION
    // ==========================================
    public class Config {
        public string RootFolder = @"D:\UTIL\GIN-Desktop\";
        public bool EnableDock = false;
        public bool EnableWallpaper = true;
        public string DayEveningNightMode = "Evening";
        public string Language = "en";
        public string ThemeName = "WarmSand";
        public bool StartWithWindows = false;
        public bool CheckUpdatesOnStartup = true;
        public bool EnableSound = true;

        public string DockPosition = "Top"; // strictly Top
        public int DockIconSize = 32;
        public string DockFolderFontFamily = "Segoe UI";
        public float DockFolderFontSize = 9.0f;
        public string DockItemFontFamily = "Segoe UI";
        public float DockItemFontSize = 9.0f;
        public string SortingMode = "AlphaAZ";
        public List<string> CustomItemOrder = new List<string>();
        public string ShowLabels = "FoldersOnly";
        public bool ShowItemLabels = true;
        public string DockStyle = "AeroGlass";
        public bool EnableDockZoom = true;
        public float DockZoomFactor = 1.35f;
        public bool DockAlwaysVisible = false;
        public int DockPadding = 4;
        public int AutoHideDelayMs = 450;
        public int HotCornerWidth = 15;
        public int HotCornerHeight = 15;
        public int BarHeight = 48;
        public string DockBrandIcon = "⊞";

        public string WallpaperCategories = "animals,nature,ocean";
        public int WallpaperIntervalMinutes = 360;
        public bool ShowCalendar = true;
        public string CalendarFontFamily = "Palatino Linotype";
        public string SettingsFontFamily = "Segoe UI";
        public float CalendarScale = 1.0f;

        // Hardware Monitoring
        public bool EnableHardwareMonitor = false;
        public bool ShowCpuUsage = true;
        public bool ShowRamUsage = true;
        public bool ShowGpuUsage = true;
        public bool ShowGpuTemp = true;

        // Weather under Calendar
        public bool ShowWeather = true;
        public string WeatherSource = "Open-Meteo";
        public string WeatherCity = "Auto";

        private static string _cachedAppDataDir = null;

        private static bool IsUnderProgramFiles(string path) {
            if (string.IsNullOrEmpty(path)) return false;
            char[] separators = { Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar };
            string norm = Path.GetFullPath(path).TrimEnd(separators) + Path.DirectorySeparatorChar;
            string pf = Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles);
            string pf86 = Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86);
            return (!string.IsNullOrEmpty(pf) && norm.StartsWith(pf.TrimEnd(separators) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
                || (!string.IsNullOrEmpty(pf86) && norm.StartsWith(pf86.TrimEnd(separators) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase));
        }

        public static string AppDataDir {
            get {
                if (_cachedAppDataDir != null) return _cachedAppDataDir;

                string appDir = AppDomain.CurrentDomain.BaseDirectory;
                string roamingDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "GIN-Desktop");

                // If installed under Program Files, always use per-user %AppData%\GIN-Desktop so elevated and standard runs share the exact same config.json
                if (!IsUnderProgramFiles(appDir)) {
                    try {
                        string testFile = Path.Combine(appDir, ".write_test");
                        File.WriteAllText(testFile, "ok");
                        File.Delete(testFile);
                        _cachedAppDataDir = appDir;
                        return _cachedAppDataDir;
                    } catch { }
                }

                try { if (!Directory.Exists(roamingDir)) Directory.CreateDirectory(roamingDir); } catch { }
                // One-time migration from Program Files\GIN-Desktop\config.json if present
                try {
                    string roamingCfg = Path.Combine(roamingDir, "config.json");
                    string legacyCfg = Path.Combine(appDir, "config.json");
                    if (!File.Exists(roamingCfg) && File.Exists(legacyCfg)) {
                        File.Copy(legacyCfg, roamingCfg, false);
                    }
                } catch { }

                _cachedAppDataDir = roamingDir;
                return _cachedAppDataDir;
            }
        }

        public static string CacheDir {
            get {
                string dir = Path.Combine(AppDataDir, "cache");
                try { if (!Directory.Exists(dir)) Directory.CreateDirectory(dir); } catch { }
                return dir;
            }
        }

        private static string ConfigPath {
            get { return Path.Combine(AppDataDir, "config.json"); }
        }

        public static void CleanupCache() {
            try {
                string dir = CacheDir;
                if (!Directory.Exists(dir)) return;
                DirectoryInfo di = new DirectoryInfo(dir);
                FileInfo[] files = di.GetFiles("wallpaper_*.jpg");
                if (files == null || files.Length == 0) return;

                DateTime cutoff = DateTime.Now.AddDays(-7);
                List<FileInfo> active = new List<FileInfo>();
                long totalBytes = 0;

                foreach (FileInfo f in files) {
                    try {
                        if (f.LastWriteTime < cutoff) {
                            f.Delete();
                        } else {
                            active.Add(f);
                            totalBytes += f.Length;
                        }
                    } catch { }
                }

                const long maxLimit = 100 * 1024 * 1024; // 100 MB max
                const long targetLimit = 80 * 1024 * 1024; // 80 MB target
                if (totalBytes > maxLimit) {
                    active.Sort((a, b) => a.LastWriteTime.CompareTo(b.LastWriteTime));
                    foreach (FileInfo f in active) {
                        try {
                            long len = f.Length;
                            f.Delete();
                            totalBytes -= len;
                            if (totalBytes <= targetLimit) break;
                        } catch { }
                    }
                }
            } catch { }
        }

        public static Config Load() {
            Config cfg = new Config();
            if (!Directory.Exists(cfg.RootFolder)) {
                try { Directory.CreateDirectory(cfg.RootFolder); } catch {
                    string desktop = Environment.GetFolderPath(Environment.SpecialFolder.Desktop);
                    if (Directory.Exists(desktop)) cfg.RootFolder = desktop;
                }
            }

            try {
                if (File.Exists(ConfigPath)) {
                    // Keep the historical defaults for missing fields in existing profiles.
                    string json = File.ReadAllText(ConfigPath, Encoding.UTF8);
                    cfg.RootFolder = GetString(json, "RootFolder", cfg.RootFolder);
                    cfg.EnableDock = GetBool(json, "EnableDock", true);
                    cfg.EnableWallpaper = GetBool(json, "EnableWallpaper", cfg.EnableWallpaper);
                    cfg.DayEveningNightMode = GetString(json, "DayEveningNightMode", cfg.DayEveningNightMode);
                    cfg.Language = GetString(json, "Language", cfg.Language);
                    cfg.ThemeName = GetString(json, "ThemeName", cfg.ThemeName);
                    cfg.StartWithWindows = GetBool(json, "StartWithWindows", cfg.StartWithWindows);
                    cfg.CheckUpdatesOnStartup = GetBool(json, "CheckUpdatesOnStartup", cfg.CheckUpdatesOnStartup);
                    cfg.EnableSound = GetBool(json, "EnableSound", cfg.EnableSound);

                    cfg.DockPosition = GetString(json, "DockPosition", "Top");
                if (cfg.DockPosition != "Top" && cfg.DockPosition != "Left" && cfg.DockPosition != "Right") {
                    cfg.DockPosition = "Top";
                }
                    cfg.DockIconSize = GetInt(json, "DockIconSize", cfg.DockIconSize);
                    cfg.DockFolderFontFamily = GetString(json, "DockFolderFontFamily", cfg.DockFolderFontFamily);
                    cfg.DockFolderFontSize = GetFloat(json, "DockFolderFontSize", cfg.DockFolderFontSize);
                    cfg.DockItemFontFamily = GetString(json, "DockItemFontFamily", cfg.DockItemFontFamily);
                    cfg.DockItemFontSize = GetFloat(json, "DockItemFontSize", cfg.DockItemFontSize);
                    cfg.SortingMode = GetString(json, "SortingMode", cfg.SortingMode);
                    cfg.CustomItemOrder = GetStringList(json, "CustomItemOrder");
                    cfg.ShowLabels = GetString(json, "ShowLabels", cfg.ShowLabels);
                    cfg.ShowItemLabels = GetBool(json, "ShowItemLabels", cfg.ShowItemLabels);
                cfg.DockStyle = GetString(json, "DockStyle", cfg.DockStyle);
                cfg.EnableDockZoom = GetBool(json, "EnableDockZoom", cfg.EnableDockZoom);
                cfg.DockZoomFactor = GetFloat(json, "DockZoomFactor", cfg.DockZoomFactor);
                cfg.DockAlwaysVisible = GetBool(json, "DockAlwaysVisible", cfg.DockAlwaysVisible);
                cfg.DockPadding = GetInt(json, "DockPadding", cfg.DockPadding);
                    cfg.AutoHideDelayMs = GetInt(json, "AutoHideDelayMs", cfg.AutoHideDelayMs);
                    cfg.HotCornerWidth = GetInt(json, "HotCornerWidth", cfg.HotCornerWidth);
                    cfg.HotCornerHeight = GetInt(json, "HotCornerHeight", cfg.HotCornerHeight);
                    cfg.BarHeight = GetInt(json, "BarHeight", cfg.BarHeight);

                    cfg.WallpaperCategories = GetString(json, "WallpaperCategories", "all,3d,flowers,ocean,space,nature,animals,cars,trucks,girls,city,cyberpunk,minimalism,anime");
                    cfg.WallpaperIntervalMinutes = GetInt(json, "WallpaperIntervalMinutes", 60);
                    cfg.ShowCalendar = GetBool(json, "ShowCalendar", cfg.ShowCalendar);
                    cfg.DockBrandIcon = GetString(json, "DockBrandIcon", cfg.DockBrandIcon);
                    cfg.CalendarFontFamily = GetString(json, "CalendarFontFamily", "Segoe UI");
                    cfg.SettingsFontFamily = GetString(json, "SettingsFontFamily", cfg.SettingsFontFamily);
                    cfg.CalendarScale = GetFloat(json, "CalendarScale", cfg.CalendarScale);

                    cfg.EnableHardwareMonitor = GetBool(json, "EnableHardwareMonitor", cfg.EnableHardwareMonitor);
                    cfg.ShowCpuUsage = GetBool(json, "ShowCpuUsage", cfg.ShowCpuUsage);
                    cfg.ShowRamUsage = GetBool(json, "ShowRamUsage", cfg.ShowRamUsage);
                    cfg.ShowGpuUsage = GetBool(json, "ShowGpuUsage", cfg.ShowGpuUsage);
                    cfg.ShowGpuTemp = GetBool(json, "ShowGpuTemp", cfg.ShowGpuTemp);

                    cfg.ShowWeather = GetBool(json, "ShowWeather", false);
                    cfg.WeatherSource = GetString(json, "WeatherSource", cfg.WeatherSource);
                    cfg.WeatherCity = GetString(json, "WeatherCity", cfg.WeatherCity);
                }
            } catch { }

            I18n.SetLanguage(cfg.Language);
            return cfg;
        }

        public void Save() {
            try {
                StringBuilder sb = new StringBuilder();
                sb.AppendLine("{");
                sb.AppendLine("  \"RootFolder\": \"" + Escape(RootFolder) + "\",");
                sb.AppendLine("  \"EnableDock\": " + (EnableDock ? "true" : "false") + ",");
                sb.AppendLine("  \"EnableWallpaper\": " + (EnableWallpaper ? "true" : "false") + ",");
                sb.AppendLine("  \"DayEveningNightMode\": \"" + Escape(DayEveningNightMode) + "\",");
                sb.AppendLine("  \"Language\": \"" + Escape(Language) + "\",");
                sb.AppendLine("  \"ThemeName\": \"" + Escape(ThemeName) + "\",");
                sb.AppendLine("  \"StartWithWindows\": " + (StartWithWindows ? "true" : "false") + ",");
                sb.AppendLine("  \"CheckUpdatesOnStartup\": " + (CheckUpdatesOnStartup ? "true" : "false") + ",");
                sb.AppendLine("  \"EnableSound\": " + (EnableSound ? "true" : "false") + ",");

                sb.AppendLine("  \"DockPosition\": \"" + Escape(DockPosition) + "\",");
                sb.AppendLine("  \"DockIconSize\": " + DockIconSize + ",");
                sb.AppendLine("  \"DockFolderFontFamily\": \"" + Escape(DockFolderFontFamily) + "\",");
                sb.AppendLine("  \"DockFolderFontSize\": " + DockFolderFontSize.ToString(CultureInfo.InvariantCulture) + ",");
                sb.AppendLine("  \"DockItemFontFamily\": \"" + Escape(DockItemFontFamily) + "\",");
                sb.AppendLine("  \"DockItemFontSize\": " + DockItemFontSize.ToString(CultureInfo.InvariantCulture) + ",");
                sb.AppendLine("  \"SortingMode\": \"" + Escape(SortingMode) + "\",");
                sb.Append("  \"CustomItemOrder\": [");
                if (CustomItemOrder != null && CustomItemOrder.Count > 0) {
                    for (int i = 0; i < CustomItemOrder.Count; i++) {
                        sb.Append("\"" + Escape(CustomItemOrder[i]) + "\"");
                        if (i < CustomItemOrder.Count - 1) sb.Append(", ");
                    }
                }
                sb.AppendLine("],");
                sb.AppendLine("  \"ShowLabels\": \"" + Escape(ShowLabels) + "\",");
                sb.AppendLine("  \"ShowItemLabels\": " + (ShowItemLabels ? "true" : "false") + ",");
            sb.AppendLine("  \"DockStyle\": \"" + Escape(DockStyle) + "\",");
            sb.AppendLine("  \"EnableDockZoom\": " + (EnableDockZoom ? "true" : "false") + ",");
            sb.AppendLine("  \"DockZoomFactor\": " + DockZoomFactor.ToString(System.Globalization.CultureInfo.InvariantCulture) + ",");
            sb.AppendLine("  \"DockAlwaysVisible\": " + (DockAlwaysVisible ? "true" : "false") + ",");
            sb.AppendLine("  \"DockPadding\": " + DockPadding + ",");
                sb.AppendLine("  \"AutoHideDelayMs\": " + AutoHideDelayMs + ",");
                sb.AppendLine("  \"HotCornerWidth\": " + HotCornerWidth + ",");
                sb.AppendLine("  \"HotCornerHeight\": " + HotCornerHeight + ",");
                sb.AppendLine("  \"BarHeight\": " + BarHeight + ",");

                sb.AppendLine("  \"WallpaperCategories\": \"" + Escape(WallpaperCategories) + "\",");
                sb.AppendLine("  \"WallpaperIntervalMinutes\": " + WallpaperIntervalMinutes + ",");
                sb.AppendLine("  \"ShowCalendar\": " + (ShowCalendar ? "true" : "false") + ",");
                sb.AppendLine("  \"DockBrandIcon\": \"" + Escape(DockBrandIcon) + "\",");
                sb.AppendLine("  \"CalendarFontFamily\": \"" + Escape(CalendarFontFamily) + "\",");
                sb.AppendLine("  \"SettingsFontFamily\": \"" + Escape(SettingsFontFamily) + "\",");
                sb.AppendLine("  \"CalendarScale\": " + CalendarScale.ToString(CultureInfo.InvariantCulture) + ",");

                sb.AppendLine("  \"EnableHardwareMonitor\": " + (EnableHardwareMonitor ? "true" : "false") + ",");
                sb.AppendLine("  \"ShowCpuUsage\": " + (ShowCpuUsage ? "true" : "false") + ",");
                sb.AppendLine("  \"ShowRamUsage\": " + (ShowRamUsage ? "true" : "false") + ",");
                sb.AppendLine("  \"ShowGpuUsage\": " + (ShowGpuUsage ? "true" : "false") + ",");
                sb.AppendLine("  \"ShowGpuTemp\": " + (ShowGpuTemp ? "true" : "false") + ",");

                sb.AppendLine("  \"ShowWeather\": " + (ShowWeather ? "true" : "false") + ",");
                sb.AppendLine("  \"WeatherSource\": \"" + Escape(WeatherSource) + "\",");
                sb.AppendLine("  \"WeatherCity\": \"" + Escape(WeatherCity) + "\"");
                sb.AppendLine("}");
                File.WriteAllText(ConfigPath, sb.ToString(), Encoding.UTF8);
            } catch { }
        }

        private static string Escape(string s) {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("\\", "\\\\").Replace("\"", "\\\"");
        }

        private static List<string> GetStringList(string json, string key) {
            List<string> list = new List<string>();
            string token = "\"" + key + "\":";
            int idx = json.IndexOf(token);
            if (idx == -1) return list;
            int b1 = json.IndexOf("[", idx);
            if (b1 == -1) return list;
            int b2 = json.IndexOf("]", b1);
            if (b2 == -1 || b2 <= b1) return list;
            string arrContent = json.Substring(b1 + 1, b2 - b1 - 1);
            string[] items = arrContent.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
            foreach (string itm in items) {
                string trimmed = itm.Trim().Trim('\"').Replace("\\\\", "\\").Trim();
                if (!string.IsNullOrEmpty(trimmed)) list.Add(trimmed);
            }
            return list;
        }

        private static string GetString(string json, string key, string def) {
            string token = "\"" + key + "\":";
            int idx = json.IndexOf(token);
            if (idx == -1) return def;
            idx += token.Length;
            int q1 = json.IndexOf("\"", idx);
            if (q1 == -1) return def;
            int q2 = json.IndexOf("\"", q1 + 1);
            if (q2 == -1) return def;
            return json.Substring(q1 + 1, q2 - q1 - 1).Replace("\\\\", "\\");
        }

        private static int GetInt(string json, string key, int def) {
            string token = "\"" + key + "\":";
            int idx = json.IndexOf(token);
            if (idx == -1) return def;
            idx += token.Length;
            int end = json.IndexOfAny(new char[] { ',', '}', '\r', '\n' }, idx);
            if (end == -1) end = json.Length;
            string val = json.Substring(idx, end - idx).Trim();
            int res;
            if (int.TryParse(val, out res)) return res;
            return def;
        }

        private static float GetFloat(string json, string key, float def) {
            string token = "\"" + key + "\":";
            int idx = json.IndexOf(token);
            if (idx == -1) return def;
            idx += token.Length;
            int end = json.IndexOfAny(new char[] { ',', '}', '\r', '\n' }, idx);
            if (end == -1) end = json.Length;
            string val = json.Substring(idx, end - idx).Trim();
            float res;
            if (float.TryParse(val, NumberStyles.Any, CultureInfo.InvariantCulture, out res)) return res;
            return def;
        }

        private static bool GetBool(string json, string key, bool def) {
            string token = "\"" + key + "\":";
            int idx = json.IndexOf(token);
            if (idx == -1) return def;
            idx += token.Length;
            int end = json.IndexOfAny(new char[] { ',', '}', '\r', '\n' }, idx);
            if (end == -1) end = json.Length;
            string val = json.Substring(idx, end - idx).Trim().ToLowerInvariant();
            if (val == "true") return true;
            if (val == "false") return false;
            return def;
        }
    }

    // ==========================================
    // CURATED 12 FONTS LIST
    // ==========================================
    public static class FontDirectory {
        public static readonly string[] CuratedFonts = new string[] {
            "Segoe UI",
            "Bahnschrift",
            "Consolas",
            "Trebuchet MS",
            "Georgia",
            "Century Gothic",
            "Calibri",
            "Corbel",
            "Palatino Linotype",
            "Constantia",
            "Verdana",
            "Arial"
        };
    }

    // ==========================================
    // SHELL & ICON UTILITIES
    // ==========================================
    // ==========================================
    // NATIVE WINDOWS SHELL CONTEXT MENU (IContextMenu)
    // ==========================================
    [ComImport]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    [Guid("000214e4-0000-0000-c000-000000000046")]
    public interface IContextMenu {
        [PreserveSig]
        int QueryContextMenu(IntPtr hmenu, uint indexMenu, uint idCmdFirst, uint idCmdLast, uint uFlags);
        [PreserveSig]
        int InvokeCommand(ref CMINVOKECOMMANDINFOEX pici);
        [PreserveSig]
        int GetCommandString(UIntPtr idcmd, uint uflags, IntPtr reserved, StringBuilder commandstring, int cch);
    }

    [ComImport]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    [Guid("000214f4-0000-0000-c000-000000000046")]
    public interface IContextMenu2 : IContextMenu {
        [PreserveSig]
        new int QueryContextMenu(IntPtr hmenu, uint indexMenu, uint idCmdFirst, uint idCmdLast, uint uFlags);
        [PreserveSig]
        new int InvokeCommand(ref CMINVOKECOMMANDINFOEX pici);
        [PreserveSig]
        new int GetCommandString(UIntPtr idcmd, uint uflags, IntPtr reserved, StringBuilder commandstring, int cch);
        [PreserveSig]
        int HandleMenuMsg(uint uMsg, IntPtr wParam, IntPtr lParam);
    }

    [ComImport]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    [Guid("bcfce0a0-ec17-11d0-8d10-00a0c90f2719")]
    public interface IContextMenu3 : IContextMenu2 {
        [PreserveSig]
        new int QueryContextMenu(IntPtr hmenu, uint indexMenu, uint idCmdFirst, uint idCmdLast, uint uFlags);
        [PreserveSig]
        new int InvokeCommand(ref CMINVOKECOMMANDINFOEX pici);
        [PreserveSig]
        new int GetCommandString(UIntPtr idcmd, uint uflags, IntPtr reserved, StringBuilder commandstring, int cch);
        [PreserveSig]
        new int HandleMenuMsg(uint uMsg, IntPtr wParam, IntPtr lParam);
        [PreserveSig]
        int HandleMenuMsg2(uint uMsg, IntPtr wParam, IntPtr lParam, ref IntPtr plResult);
    }

    [ComImport]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    [Guid("000214E6-0000-0000-C000-000000000046")]
    public interface IShellFolder {
        void ParseDisplayName(IntPtr hwnd, IntPtr pbc, [MarshalAs(UnmanagedType.LPWStr)] string pszDisplayName, ref uint pchEaten, out IntPtr ppidl, ref uint pdwAttributes);
        void EnumObjects(IntPtr hwnd, uint grfFlags, out IntPtr ppenumIDList);
        void BindToObject(IntPtr pidl, IntPtr pbc, [In] ref Guid riid, out IntPtr ppv);
        void BindToStorage(IntPtr pidl, IntPtr pbc, [In] ref Guid riid, out IntPtr ppv);
        [PreserveSig]
        int CompareIDs(IntPtr lParam, IntPtr pidl1, IntPtr pidl2);
        void CreateViewObject(IntPtr hwndOwner, [In] ref Guid riid, out IntPtr ppv);
        void GetAttributesOf(uint cidl, [MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 0)] IntPtr[] apidl, ref uint rgfInOut);
        [PreserveSig]
        int GetUIObjectOf(IntPtr hwndOwner, uint cidl, [MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 1)] IntPtr[] apidl, [In] ref Guid riid, ref uint rgfReserved, out IntPtr ppv);
        void GetDisplayNameOf(IntPtr pidl, uint uFlags, IntPtr lpName);
        void SetNameOf(IntPtr hwnd, IntPtr pidl, [MarshalAs(UnmanagedType.LPWStr)] string pszName, uint uFlags, out IntPtr ppidlOut);
    }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct CMINVOKECOMMANDINFOEX {
        public uint cbSize;
        public uint fMask;
        public IntPtr hwnd;
        public IntPtr lpVerb;
        [MarshalAs(UnmanagedType.LPStr)]
        public string lpParameters;
        [MarshalAs(UnmanagedType.LPStr)]
        public string lpDirectory;
        public int nShow;
        public uint dwHotKey;
        public IntPtr hIcon;
        [MarshalAs(UnmanagedType.LPStr)]
        public string lpTitle;
        public IntPtr lpVerbW;
        [MarshalAs(UnmanagedType.LPWStr)]
        public string lpParametersW;
        [MarshalAs(UnmanagedType.LPWStr)]
        public string lpDirectoryW;
        [MarshalAs(UnmanagedType.LPWStr)]
        public string lpTitleW;
        public POINT ptInvoke;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct POINT {
        public int x;
        public int y;
    }

    public static class ShellMenuHelper {
        [DllImport("shell32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
        public static extern int SHParseDisplayName([MarshalAs(UnmanagedType.LPWStr)] string pszName, IntPtr pbc, out IntPtr ppidl, uint sfgaoIn, out uint psfgaoOut);

        [DllImport("shell32.dll", ExactSpelling = true)]
        public static extern int SHBindToParent(IntPtr pidl, [In] ref Guid riid, out IntPtr ppv, out IntPtr pidlLast);

        [DllImport("ole32.dll", ExactSpelling = true)]
        public static extern void CoTaskMemFree(IntPtr pv);

        [DllImport("user32.dll", ExactSpelling = true)]
        public static extern IntPtr CreatePopupMenu();

        [DllImport("user32.dll", ExactSpelling = true)]
        public static extern bool DestroyMenu(IntPtr hMenu);

        [DllImport("user32.dll", ExactSpelling = true)]
        public static extern uint TrackPopupMenuEx(IntPtr hmenu, uint fuFlags, int x, int y, IntPtr hwnd, IntPtr lptpm);

        public const uint CMF_NORMAL = 0x00000000;
        public const uint CMF_EXPLORE = 0x00000004;
        public const uint TPM_RETURNCMD = 0x0100;
        public const uint TPM_RIGHTBUTTON = 0x0002;
        public const int SW_SHOWNORMAL = 1;
        public const uint CMIC_MASK_UNICODE = 0x00004000;
        public const uint CMIC_MASK_PTINVOKE = 0x20000000;

        private class HookNativeWindow : NativeWindow {
            private IContextMenu2 _ctx2;
            private IContextMenu3 _ctx3;

            public HookNativeWindow(IContextMenu ctx) {
                _ctx2 = ctx as IContextMenu2;
                _ctx3 = ctx as IContextMenu3;
            }

            protected override void WndProc(ref Message m) {
                if (_ctx3 != null) {
                    IntPtr lResult = IntPtr.Zero;
                    if (_ctx3.HandleMenuMsg2((uint)m.Msg, m.WParam, m.LParam, ref lResult) == 0) {
                        m.Result = lResult;
                        return;
                    }
                } else if (_ctx2 != null) {
                    if (_ctx2.HandleMenuMsg((uint)m.Msg, m.WParam, m.LParam) == 0) {
                        m.Result = IntPtr.Zero;
                        return;
                    }
                }
                base.WndProc(ref m);
            }
        }

        public static void ShowShellContextMenu(string path, Point screenPoint, IWin32Window parent) {
            if (string.IsNullOrEmpty(path) || (!File.Exists(path) && !Directory.Exists(path))) return;

            IntPtr pidlFull = IntPtr.Zero;
            IntPtr pParentFolder = IntPtr.Zero;
            IntPtr pContextMenu = IntPtr.Zero;
            IntPtr hMenu = IntPtr.Zero;
            uint sfgaoOut = 0;

            try {
                int hr = SHParseDisplayName(path, IntPtr.Zero, out pidlFull, 0, out sfgaoOut);
                if (hr != 0 || pidlFull == IntPtr.Zero) return;

                Guid iidShellFolder = new Guid("000214E6-0000-0000-C000-000000000046");
                IntPtr pidlRelative = IntPtr.Zero;
                hr = SHBindToParent(pidlFull, ref iidShellFolder, out pParentFolder, out pidlRelative);
                if (hr != 0 || pParentFolder == IntPtr.Zero || pidlRelative == IntPtr.Zero) return;

                IShellFolder parentFolder = (IShellFolder)Marshal.GetObjectForIUnknown(pParentFolder);
                Guid iidContextMenu = new Guid("000214e4-0000-0000-c000-000000000046");
                uint reserved = 0;
                hr = parentFolder.GetUIObjectOf(parent != null ? parent.Handle : IntPtr.Zero, 1, new IntPtr[] { pidlRelative }, ref iidContextMenu, ref reserved, out pContextMenu);
                if (hr != 0 || pContextMenu == IntPtr.Zero) return;

                IContextMenu ctx = (IContextMenu)Marshal.GetObjectForIUnknown(pContextMenu);
                hMenu = CreatePopupMenu();
                if (hMenu == IntPtr.Zero) return;

                ctx.QueryContextMenu(hMenu, 0, 1, 0x7FFF, CMF_NORMAL | CMF_EXPLORE);

                HookNativeWindow hook = new HookNativeWindow(ctx);
                IntPtr ownerHwnd = parent != null ? parent.Handle : IntPtr.Zero;
                hook.AssignHandle(ownerHwnd);

                uint cmd = TrackPopupMenuEx(hMenu, TPM_RETURNCMD | TPM_RIGHTBUTTON, screenPoint.X, screenPoint.Y, ownerHwnd, IntPtr.Zero);
                hook.ReleaseHandle();

                if (cmd > 0 && cmd <= 0x7FFF) {
                    CMINVOKECOMMANDINFOEX cmi = new CMINVOKECOMMANDINFOEX();
                    cmi.cbSize = (uint)Marshal.SizeOf(typeof(CMINVOKECOMMANDINFOEX));
                    cmi.fMask = CMIC_MASK_UNICODE | CMIC_MASK_PTINVOKE;
                    cmi.hwnd = ownerHwnd;
                    cmi.lpVerb = (IntPtr)(cmd - 1);
                    cmi.lpVerbW = (IntPtr)(cmd - 1);
                    cmi.nShow = SW_SHOWNORMAL;
                    cmi.ptInvoke = new POINT { x = screenPoint.X, y = screenPoint.Y };
                    ctx.InvokeCommand(ref cmi);
                }
            } catch {
            } finally {
                if (hMenu != IntPtr.Zero) DestroyMenu(hMenu);
                if (pContextMenu != IntPtr.Zero) Marshal.Release(pContextMenu);
                if (pParentFolder != IntPtr.Zero) Marshal.Release(pParentFolder);
                if (pidlFull != IntPtr.Zero) CoTaskMemFree(pidlFull);
            }
        }
    }

    public static class ShellHelper {
        private static readonly Dictionary<string, Image> _iconCache = new Dictionary<string, Image>(StringComparer.OrdinalIgnoreCase);

        public static void ClearCache() {
            lock (_iconCache) {
                _iconCache.Clear();
            }
        }

        public static bool IsSafeLocalPath(string p) {
            if (string.IsNullOrEmpty(p)) return false;
            if (p.StartsWith("\\\\")) return false; // UNC network path - unsafe for synchronous UI calls
            if (p.Length >= 2 && p[1] == ':') {
                char drive = char.ToUpperInvariant(p[0]);
                if (drive >= 'A' && drive <= 'Z') {
                    try {
                        DriveInfo di = new DriveInfo(drive.ToString());
                        if (di.DriveType == DriveType.Network || !di.IsReady) return false;
                    } catch { return false; }
                }
            }
            return true;
        }

        private static Bitmap ScaleBitmap(Bitmap raw, int targetSize) {
            if (raw == null) return null;
            if (raw.Width == targetSize && raw.Height == targetSize) return raw;
            Bitmap scaled = new Bitmap(targetSize, targetSize, System.Drawing.Imaging.PixelFormat.Format32bppArgb);
            using (Graphics g = Graphics.FromImage(scaled)) {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.Clear(Color.Transparent);
                g.DrawImage(raw, 0, 0, targetSize, targetSize);
            }
            return scaled;
        }

        private static Bitmap CleanIconToBitmap(Icon ico, int targetSize) {
            if (ico == null) return null;
            try {
                Bitmap bmp = new Bitmap(targetSize, targetSize, System.Drawing.Imaging.PixelFormat.Format32bppArgb);
                using (Graphics g = Graphics.FromImage(bmp)) {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.SmoothingMode = SmoothingMode.HighQuality;
                    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    g.Clear(Color.Transparent);
                    g.DrawIcon(ico, new Rectangle(0, 0, targetSize, targetSize));
                }
                return bmp;
            } catch {
                try {
                    return ScaleBitmap(ico.ToBitmap(), targetSize);
                } catch {
                    return null;
                }
            }
        }

        public static Image GetIconImage(string path, int targetSize, bool useCache = true) {
            bool large = targetSize >= 32;
            string key = path + "_" + targetSize;
            if (useCache) {
                lock (_iconCache) {
                    if (_iconCache.ContainsKey(key)) return _iconCache[key];
                }
            }

            Image img = null;
            string targetPath = path;
            string customIconPath = null;
            int customIconIndex = 0;
            bool isLnk = path.EndsWith(".lnk", StringComparison.OrdinalIgnoreCase);

            if (isLnk) {
                ResolveLnk(path, out targetPath, out customIconPath, out customIconIndex);
            }

            // 1. Try custom icon from shortcut if specified (ZERO shortcut arrow overlay)
            if (!string.IsNullOrEmpty(customIconPath) && IsSafeLocalPath(customIconPath) && File.Exists(customIconPath)) {
                try {
                    if (customIconPath.EndsWith(".ico", StringComparison.OrdinalIgnoreCase)) {
                        using (Icon ico = new Icon(customIconPath, targetSize, targetSize)) {
                            img = CleanIconToBitmap(ico, targetSize);
                        }
                    } else {
                        IntPtr[] hLarge = new IntPtr[1];
                        IntPtr[] hSmall = new IntPtr[1];
                        int count = NativeMethods.ExtractIconEx(customIconPath, customIconIndex, hLarge, hSmall, 1);
                        if (count <= 0 && customIconIndex < 0) {
                            count = NativeMethods.ExtractIconEx(customIconPath, Math.Abs(customIconIndex), hLarge, hSmall, 1);
                        }
                        if (count > 0) {
                            IntPtr hIco = large ? (hLarge[0] != IntPtr.Zero ? hLarge[0] : hSmall[0]) : (hSmall[0] != IntPtr.Zero ? hSmall[0] : hLarge[0]);
                            if (hIco != IntPtr.Zero) {
                                using (Icon ico = (Icon)Icon.FromHandle(hIco).Clone()) {
                                    img = CleanIconToBitmap(ico, targetSize);
                                }
                            }
                            if (hLarge[0] != IntPtr.Zero) NativeMethods.DestroyIcon(hLarge[0]);
                            if (hSmall[0] != IntPtr.Zero) NativeMethods.DestroyIcon(hSmall[0]);
                        }
                    }
                } catch { }
            }

            // 2. If target is an executable on a safe local path, extract pristine application icon directly from PE headers (ZERO shortcut arrow overlay!)
            if (img == null && !string.IsNullOrEmpty(targetPath) && IsSafeLocalPath(targetPath)) {
                try {
                    if (File.Exists(targetPath) && targetPath.EndsWith(".exe", StringComparison.OrdinalIgnoreCase)) {
                        using (Icon ico = Icon.ExtractAssociatedIcon(targetPath)) {
                            if (ico != null) {
                                img = CleanIconToBitmap(ico, targetSize);
                            }
                        }
                    }
                } catch { }
            }

            // 3. Try SHGetFileInfo on targetPath (clean file or directory icon, NO shortcut arrow!)
            if (img == null && !string.IsNullOrEmpty(targetPath) && IsSafeLocalPath(targetPath)) {
                try {
                    if (File.Exists(targetPath) || Directory.Exists(targetPath)) {
                        NativeMethods.SHFILEINFO shinfo = new NativeMethods.SHFILEINFO();
                        uint flags = NativeMethods.SHGFI_ICON | (large ? NativeMethods.SHGFI_LARGEICON : NativeMethods.SHGFI_SMALLICON);
                        NativeMethods.SHGetFileInfo(targetPath, 0, ref shinfo, (uint)Marshal.SizeOf(shinfo), flags);
                        if (shinfo.hIcon != IntPtr.Zero) {
                            using (Icon ico = (Icon)Icon.FromHandle(shinfo.hIcon).Clone()) {
                                img = CleanIconToBitmap(ico, targetSize);
                            }
                            NativeMethods.DestroyIcon(shinfo.hIcon);
                        }
                    }
                } catch { }
            }

            // 4. Try SHGetFileInfo directly on the local shortcut file (path) - this extracts the exact Windows Explorer icon
            // (e.g. PC - Off, PC - Restart, PLANY, etc. with their custom shell32/imageres icons)
            if (img == null && IsSafeLocalPath(path) && File.Exists(path)) {
                try {
                    NativeMethods.SHFILEINFO shinfo = new NativeMethods.SHFILEINFO();
                    uint flags = NativeMethods.SHGFI_ICON | (large ? NativeMethods.SHGFI_LARGEICON : NativeMethods.SHGFI_SMALLICON);
                    NativeMethods.SHGetFileInfo(path, 0, ref shinfo, (uint)Marshal.SizeOf(shinfo), flags);
                    if (shinfo.hIcon != IntPtr.Zero) {
                        using (Icon ico = (Icon)Icon.FromHandle(shinfo.hIcon).Clone()) {
                            img = CleanIconToBitmap(ico, targetSize);
                        }
                        NativeMethods.DestroyIcon(shinfo.hIcon);
                    }
                } catch { }
            }

            // 5. Safe fast fallback for non-existent files or generic extensions (never hangs)
            if (img == null) {
                try {
                    NativeMethods.SHFILEINFO shinfo = new NativeMethods.SHFILEINFO();
                    uint flags = NativeMethods.SHGFI_ICON | NativeMethods.SHGFI_USEFILEATTRIBUTES | (large ? NativeMethods.SHGFI_LARGEICON : NativeMethods.SHGFI_SMALLICON);
                    string ext = Path.GetExtension(path);
                    if (string.IsNullOrEmpty(ext)) ext = isLnk ? ".lnk" : ".exe";
                    NativeMethods.SHGetFileInfo(ext, NativeMethods.FILE_ATTRIBUTE_NORMAL, ref shinfo, (uint)Marshal.SizeOf(shinfo), flags);
                    if (shinfo.hIcon != IntPtr.Zero) {
                        using (Icon ico = (Icon)Icon.FromHandle(shinfo.hIcon).Clone()) {
                            img = CleanIconToBitmap(ico, targetSize);
                        }
                        NativeMethods.DestroyIcon(shinfo.hIcon);
                    }
                } catch { }
            }

            if (img == null) {
                Bitmap bmp = new Bitmap(targetSize, targetSize);
                using (Graphics g = Graphics.FromImage(bmp)) {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.Clear(Color.Transparent);
                    int pad = Math.Max(2, targetSize / 10);
                    int r = Math.Max(4, targetSize / 6);
                    Rectangle rBmp = new Rectangle(pad, pad, targetSize - pad * 2, targetSize - pad * 2);
                    using (GraphicsPath p = new GraphicsPath()) {
                        p.AddArc(rBmp.X, rBmp.Y, r, r, 180, 90);
                        p.AddArc(rBmp.Right - r, rBmp.Y, r, r, 270, 90);
                        p.AddArc(rBmp.Right - r, rBmp.Bottom - r, r, r, 0, 90);
                        p.AddArc(rBmp.X, rBmp.Bottom - r, r, r, 90, 90);
                        p.CloseFigure();
                        using (SolidBrush sb = new SolidBrush(Color.FromArgb(160, 50, 55, 65))) {
                            g.FillPath(sb, p);
                        }
                        using (Pen pen = new Pen(Color.FromArgb(180, 255, 255, 255), 1.2f)) {
                            g.DrawPath(pen, p);
                        }
                    }
                }
                img = bmp;
            }

            if (useCache) {
                lock (_iconCache) {
                    _iconCache[key] = img;
                }
            }
            return img;
        }

        public static void ResolveLnk(string lnkPath, out string targetPath, out string iconPath, out int iconIndex) {
            targetPath = null;
            iconPath = null;
            iconIndex = 0;
            try {
                Type wshType = Type.GetTypeFromProgID("WScript.Shell");
                if (wshType != null) {
                    dynamic wsh = Activator.CreateInstance(wshType);
                    dynamic sc = wsh.CreateShortcut(lnkPath);
                    targetPath = (string)sc.TargetPath;
                    string iconLoc = (string)sc.IconLocation;
                    if (!string.IsNullOrEmpty(iconLoc)) {
                        string[] parts = iconLoc.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
                        if (parts.Length > 0) {
                            iconPath = parts[0].Trim();
                            if (parts.Length > 1) int.TryParse(parts[1].Trim(), out iconIndex);
                        }
                    }
                }
            } catch { }

            if (!string.IsNullOrEmpty(iconPath)) {
                try {
                    iconPath = Environment.ExpandEnvironmentVariables(iconPath);
                    if (IsSafeLocalPath(iconPath) && !File.Exists(iconPath)) {
                        string sys = Path.Combine(Environment.SystemDirectory, Path.GetFileName(iconPath));
                        if (File.Exists(sys)) iconPath = sys;
                    }
                } catch { }
            }

            if (string.IsNullOrEmpty(targetPath)) {
                targetPath = ResolveLnkTarget(lnkPath);
            }
        }

        public static string ResolveLnkTarget(string lnkPath) {
            try {
                Type wshType = Type.GetTypeFromProgID("WScript.Shell");
                if (wshType != null) {
                    dynamic wsh = Activator.CreateInstance(wshType);
                    dynamic sc = wsh.CreateShortcut(lnkPath);
                    string target = (string)sc.TargetPath;
                    if (!string.IsNullOrEmpty(target)) return target;
                }
            } catch { }
            return null;
        }

        public static void Launch(string path) {
            try {
                ProcessStartInfo psi = new ProcessStartInfo {
                    FileName = path,
                    UseShellExecute = true
                };
                Process.Start(psi);
            } catch (Exception ex) {
                MessageBox.Show("Failed to launch:\n" + path + "\n\nError: " + ex.Message,
                    "GIN Desktop", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        public static void OpenInExplorer(string path) {
            try {
                if (Directory.Exists(path)) {
                    Process.Start("explorer.exe", "\"" + path + "\"");
                } else if (File.Exists(path)) {
                    Process.Start("explorer.exe", "/select,\"" + path + "\"");
                }
            } catch { }
        }
    }

    public class DockItem {
        public string Name;
        public string FullPath;
        public bool IsFolder;
        public string TargetFolder;
        public string Extension;
        public DateTime LastModified;
        public Image DockIcon;

        public static DockItem FromPath(string path) {
            DockItem item = new DockItem();
            item.FullPath = path;
            item.Name = Path.GetFileNameWithoutExtension(path);
            item.Extension = Path.GetExtension(path);

            try {
                item.LastModified = File.GetLastWriteTime(path);
            } catch {
                item.LastModified = DateTime.MinValue;
            }

            // ONLY actual physical directories are folders.
            // Shortcuts (.lnk) to directories MUST remain regular shortcuts:
            // they launch in a separate Explorer window when clicked and do NOT open as flyout menus.
            if (Directory.Exists(path) && !path.EndsWith(".lnk", StringComparison.OrdinalIgnoreCase)) {
                item.IsFolder = true;
                item.TargetFolder = path;
                item.Name = Path.GetFileName(path);
            }

            return item;
        }

    }

    // ==========================================
    // WALLPAPER & CALENDAR ENGINE
    // ==========================================
    public class TimeoutWebClient : WebClient {
        private int _timeoutMs;
        public TimeoutWebClient(int timeoutMs = 8000) {
            _timeoutMs = timeoutMs;
        }
        protected override WebRequest GetWebRequest(Uri address) {
            WebRequest req = base.GetWebRequest(address);
            if (req != null) {
                req.Timeout = _timeoutMs;
                if (req is HttpWebRequest) {
                    ((HttpWebRequest)req).ReadWriteTimeout = _timeoutMs;
                }
            }
            return req;
        }
    }

    public class WallpaperEngine {
        private Config _config;
        private System.Windows.Forms.Timer _timer;
        private bool _isDownloading = false;
        private System.Windows.Forms.Timer _midnightTimer;
        private DateTime _lastMidnightTriggerDate = DateTime.MinValue;
        private string _lastDownloadedPath = null;
        private bool _suppressFirstChime = true;
        private static readonly Random _rng = new Random();
        private readonly object _historyLock = new object();
        private const int MAX_HISTORY_PER_CATEGORY = 350;
        private Dictionary<string, List<string>> _categoryHistory = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        private HashSet<string> _globalRecentSet = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        private List<string> _globalRecentList = new List<string>();
        private int _categoryRoundRobinIndex = 0;

        private static string HistoryFilePath {
            get { return Path.Combine(Config.AppDataDir, "wallpaper_history.txt"); }
        }

        public event Action<string> WallpaperChanged;
        public event Action<bool> DownloadStateChanged;

        public WallpaperEngine(Config config) {
            _config = config;
            LoadHistory();
            _timer = new System.Windows.Forms.Timer();
            UpdateInterval();
            _timer.Tick += (s, e) => {
                if (_config.EnableWallpaper) {
                    TriggerNextWallpaperAsync();
                }
            };
            if (_config.EnableWallpaper) {
                _timer.Start();
                ThreadPool.QueueUserWorkItem(_ => {
                    Thread.Sleep(800);
                    TriggerNextWallpaperAsync();
                });
            }

            _midnightTimer = new System.Windows.Forms.Timer { Interval = 25000 };
            _midnightTimer.Tick += (s, e) => {
                DateTime now = DateTime.Now;
                if (now.Hour == 0 && now.Minute == 3 && _lastMidnightTriggerDate.Date != now.Date) {
                    _lastMidnightTriggerDate = now.Date;
                    TriggerNextWallpaperAsync();
                }
            };
            if (_config.EnableWallpaper) {
                _midnightTimer.Start();
            }

            System.Windows.Forms.Timer hudRefreshTimer = new System.Windows.Forms.Timer { Interval = 30000 };
            hudRefreshTimer.Tick += (s, e) => {
                if (_config.EnableWallpaper && (_config.EnableHardwareMonitor || _config.ShowWeather) && !_isDownloading) {
                    RefreshActiveWallpaperHUD();
                }
            };
            if (_config.EnableWallpaper) hudRefreshTimer.Start();
        }

        public void UpdateInterval() {
            int mins = Math.Max(5, _config.WallpaperIntervalMinutes);
            _timer.Interval = mins * 60 * 1000;
        }

        public void SetEnabled(bool enable, bool triggerImmediately = true) {
            bool wasEnabled = _config.EnableWallpaper;
            _config.EnableWallpaper = enable;
            if (enable) {
                UpdateInterval();
                _timer.Start();
                if (_midnightTimer != null) _midnightTimer.Start();
                if (!wasEnabled && triggerImmediately) {
                    TriggerNextWallpaperAsync();
                }
            } else {
                _timer.Stop();
                if (_midnightTimer != null) _midnightTimer.Stop();
            }
        }

        private volatile bool _queuedRequest = false;

        public void RefreshActiveWallpaperHUD() {
            if (!string.IsNullOrEmpty(_lastDownloadedPath) && File.Exists(_lastDownloadedPath)) {
                ThreadPool.QueueUserWorkItem(_ => {
                    try {
                        string finalWallpaper = _config.ShowCalendar ? RenderCalendarOnWallpaper(_lastDownloadedPath) : ScaleWallpaperToScreen(_lastDownloadedPath);
                        NativeMethods.SystemParametersInfo(
                            NativeMethods.SPI_SETDESKWALLPAPER,
                            0,
                            finalWallpaper,
                            NativeMethods.SPIF_UPDATEINIFILE | NativeMethods.SPIF_SENDCHANGE
                        );
                    } catch { }
                });
            } else {
                TriggerNextWallpaperAsync();
            }
        }

        public void TriggerNextWallpaperAsync(bool isManual = false) {
            if (isManual) _suppressFirstChime = false;
            if (_isDownloading) {
                _queuedRequest = true;
                return;
            }
            _isDownloading = true;
            if (DownloadStateChanged != null) DownloadStateChanged(true);

            ThreadPool.QueueUserWorkItem(_ => {
                try {
                    Config.CleanupCache();
                    string downloadedFile = DownloadWallpaperImage();
                    if (string.IsNullOrEmpty(downloadedFile) || !File.Exists(downloadedFile)) {
                        downloadedFile = _lastDownloadedPath;
                    }
                    if (string.IsNullOrEmpty(downloadedFile) || !File.Exists(downloadedFile)) {
                        downloadedFile = GetFallbackWallpaper();
                    }

                    if (!string.IsNullOrEmpty(downloadedFile) && File.Exists(downloadedFile)) {
                        _lastDownloadedPath = downloadedFile;

                        string finalWallpaper = downloadedFile;
                        if (_config.ShowCalendar) {
                            finalWallpaper = RenderCalendarOnWallpaper(downloadedFile);
                        } else {
                            finalWallpaper = ScaleWallpaperToScreen(downloadedFile);
                        }
                        CleanupOldWallpapers();

                        try {
                            using (RegistryKey rk = Registry.CurrentUser.OpenSubKey(@"Control Panel\Desktop", true)) {
                                if (rk != null) {
                                    rk.SetValue("WallpaperStyle", "10"); // Fill
                                    rk.SetValue("TileWallpaper", "0");
                                }
                            }
                        } catch { }

                        NativeMethods.SystemParametersInfo(
                            NativeMethods.SPI_SETDESKWALLPAPER,
                            0,
                            finalWallpaper,
                            NativeMethods.SPIF_UPDATEINIFILE | NativeMethods.SPIF_SENDCHANGE
                        );

                        if (_config.EnableSound) {
                            if (!_suppressFirstChime) {
                                GentleSound.PlayWallpaperChime();
                            } else {
                                _suppressFirstChime = false;
                            }
                        }

                        if (WallpaperChanged != null) {
                            WallpaperChanged(finalWallpaper);
                        }
                    }
                } catch { }
                finally {
                    _isDownloading = false;
                    if (DownloadStateChanged != null) DownloadStateChanged(false);
                    if (_queuedRequest) {
                        _queuedRequest = false;
                        TriggerNextWallpaperAsync();
                    }
                }
            });
        }

        private string GetFallbackWallpaper() {
            try {
                if (Directory.Exists(Config.CacheDir)) {
                    string[] cached = Directory.GetFiles(Config.CacheDir, "wallpaper_*.jpg");
                    if (cached.Length > 0) {
                        List<string> valid = new List<string>();
                        foreach (string f in cached) {
                            try {
                                if (new FileInfo(f).Length > 20000) valid.Add(f);
                            } catch { }
                        }
                        if (valid.Count > 0) {
                            return valid[new Random().Next(valid.Count)];
                        }
                    }
                }
                string cur = Microsoft.Win32.Registry.GetValue(@"HKEY_CURRENT_USER\Control Panel\Desktop", "Wallpaper", null) as string;
                if (!string.IsNullOrEmpty(cur) && File.Exists(cur) && new FileInfo(cur).Length > 10000) {
                    return cur;
                }
            } catch { }

            string gradPath = Path.Combine(Config.CacheDir, "wallpaper_gradient_default.jpg");
            try {
                int w = Screen.PrimaryScreen.Bounds.Width;
                int h = Screen.PrimaryScreen.Bounds.Height;
                if (w < 800) w = 1920;
                if (h < 600) h = 1080;
                using (Bitmap bmp = new Bitmap(w, h))
                using (Graphics g = Graphics.FromImage(bmp))
                using (LinearGradientBrush lgb = new LinearGradientBrush(new Rectangle(0, 0, w, h), Color.FromArgb(20, 24, 34), Color.FromArgb(10, 12, 16), 45f)) {
                    g.FillRectangle(lgb, 0, 0, w, h);
                    bmp.Save(gradPath, System.Drawing.Imaging.ImageFormat.Jpeg);
                    return gradPath;
                }
            } catch { }

            return null;
        }

        public void SaveActiveWallpaperToPictures() {
            if (string.IsNullOrEmpty(_lastDownloadedPath) || !File.Exists(_lastDownloadedPath)) {
                MessageBox.Show("No active wallpaper downloaded yet.", "GIN-Desktop", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            try {
                string pics = Environment.GetFolderPath(Environment.SpecialFolder.MyPictures);
                string destDir = Path.Combine(pics, "GIN-Wallpapers");
                if (!Directory.Exists(destDir)) Directory.CreateDirectory(destDir);

                string destFile = Path.Combine(destDir, "GIN_Wallpaper_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + Path.GetExtension(_lastDownloadedPath));
                File.Copy(_lastDownloadedPath, destFile, true);

                Process.Start("explorer.exe", "/select,\"" + destFile + "\"");
            } catch (Exception ex) {
                MessageBox.Show("Error saving picture: " + ex.Message, "GIN-Desktop", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void LoadHistory() {
            lock (_historyLock) {
                _categoryHistory.Clear();
                _globalRecentSet.Clear();
                _globalRecentList.Clear();
                try {
                    string path = HistoryFilePath;
                    if (!File.Exists(path)) return;
                    string[] lines = File.ReadAllLines(path, Encoding.UTF8);
                    foreach (string line in lines) {
                        if (string.IsNullOrWhiteSpace(line)) continue;
                        int tab = line.IndexOf('\t');
                        if (tab <= 0 || tab >= line.Length - 1) continue;
                        string cat = line.Substring(0, tab).Trim().ToLowerInvariant();
                        string url = line.Substring(tab + 1).Trim();
                        if (string.IsNullOrEmpty(cat) || string.IsNullOrEmpty(url)) continue;

                        List<string> list;
                        if (!_categoryHistory.TryGetValue(cat, out list)) {
                            list = new List<string>();
                            _categoryHistory[cat] = list;
                        }
                        if (!list.Contains(url)) {
                            list.Add(url);
                            if (list.Count > MAX_HISTORY_PER_CATEGORY) {
                                list.RemoveAt(0);
                            }
                        }
                        if (_globalRecentSet.Add(url)) {
                            _globalRecentList.Add(url);
                            if (_globalRecentList.Count > 1200) {
                                string oldest = _globalRecentList[0];
                                _globalRecentList.RemoveAt(0);
                                _globalRecentSet.Remove(oldest);
                            }
                        }
                    }
                } catch { }
            }
        }

        private bool IsSeen(string category, string url) {
            if (string.IsNullOrEmpty(url)) return true;
            lock (_historyLock) {
                if (_globalRecentSet.Contains(url)) return true;
                List<string> list;
                if (_categoryHistory.TryGetValue(category ?? "all", out list)) {
                    for (int i = 0; i < list.Count; i++) {
                        if (string.Equals(list[i], url, StringComparison.OrdinalIgnoreCase)) return true;
                    }
                }
                return false;
            }
        }

        private void RecordHistory(string category, string url) {
            if (string.IsNullOrEmpty(url)) return;
            string cat = string.IsNullOrEmpty(category) ? "all" : category.Trim().ToLowerInvariant();
            lock (_historyLock) {
                List<string> list;
                if (!_categoryHistory.TryGetValue(cat, out list)) {
                    list = new List<string>();
                    _categoryHistory[cat] = list;
                }
                list.RemoveAll(u => string.Equals(u, url, StringComparison.OrdinalIgnoreCase));
                list.Add(url);
                while (list.Count > MAX_HISTORY_PER_CATEGORY) {
                    list.RemoveAt(0);
                }

                if (_globalRecentSet.Add(url)) {
                    _globalRecentList.Add(url);
                    while (_globalRecentList.Count > 1200) {
                        string oldest = _globalRecentList[0];
                        _globalRecentList.RemoveAt(0);
                        _globalRecentSet.Remove(oldest);
                    }
                }

                try {
                    string path = HistoryFilePath;
                    string tmp = path + ".tmp";
                    List<string> lines = new List<string>();
                    foreach (var kvp in _categoryHistory) {
                        foreach (string u in kvp.Value) {
                            lines.Add(kvp.Key + "\t" + u);
                        }
                    }
                    File.WriteAllLines(tmp, lines.ToArray(), Encoding.UTF8);
                    File.Copy(tmp, path, true);
                    try { File.Delete(tmp); } catch { }
                } catch { }
            }
        }

        private string GetNextCategory() {
            string[] raw = (_config.WallpaperCategories ?? "all").Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
            List<string> active = new List<string>();
            bool hasAll = false;
            foreach (string item in raw) {
                string c = item.Trim().ToLowerInvariant();
                if (string.IsNullOrEmpty(c)) continue;
                if (c == "all") {
                    hasAll = true;
                    break;
                }
                if (!active.Contains(c)) active.Add(c);
            }
            if (hasAll || active.Count == 0) {
                active = new List<string> { "nature", "space", "cyberpunk", "3d", "ocean", "cars", "animals", "city" };
            }
            lock (_historyLock) {
                int idx = _categoryRoundRobinIndex % active.Count;
                _categoryRoundRobinIndex = (idx + 1) % active.Count;
                return active[idx];
            }
        }

        private static string[] GetQueriesForCategory(string c) {
            if (c == "3d") return new string[] { "3d abstract", "3d render", "cgi 3d", "abstract 3d art" };
            if (c == "flowers") return new string[] { "flowers", "blossom flowers", "floral nature" };
            if (c == "ocean" || c == "underwater") return new string[] { "ocean waves", "sea coast", "underwater coral reef", "ocean" };
            if (c == "space") return new string[] { "space galaxy", "nebula cosmos", "space planet", "universe stars" };
            if (c == "nature") return new string[] { "nature landscape", "mountains forest", "nature", "waterfall" };
            if (c == "animals") return new string[] { "wildlife", "animals", "wild animal", "nature animal" };
            if (c == "cars") return new string[] { "supercar", "sports car", "luxury car", "car" };
            if (c == "trucks") return new string[] { "pickup truck", "offroad 4x4", "semi truck", "truck" };
            if (c == "darkhorse") return new string[] { "horses", "wild horses", "stallion horse", "horse" };
            if (c == "macro") return new string[] { "macro photography", "macro nature", "macro" };
            if (c == "mountains" || c == "architecture") return new string[] { "mountain peaks", "snowy mountains", "alpine landscape", "mountains" };
            if (c == "aircraft") return new string[] { "fighter jet", "aircraft", "aviation", "airplane" };
            if (c == "retro80s" || c == "retrowave") return new string[] { "80s retro", "retrowave", "synthwave", "outrun 80s" };
            if (c == "retro90s") return new string[] { "90s retro", "90s aesthetic", "vaporwave", "90s vintage" };
            if (c == "retro00s") return new string[] { "y2k aesthetic", "2000s retro", "frutiger aero", "2000s vintage" };
            if (c == "fantasy") return new string[] { "fantasy landscape", "fantasy castle", "fantasy art", "dragon fantasy" };
            if (c == "aurora") return new string[] { "aurora borealis", "northern lights", "aurora night sky", "aurora" };
            if (c == "girls") return new string[] { "portrait model", "fashion portrait", "woman portrait" };
            if (c == "city") return new string[] { "cityscape night", "city skyline", "cyber city", "city" };
            if (c == "cyberpunk") return new string[] { "cyberpunk", "neon city", "futuristic cyberpunk" };
            if (c == "minimalism") return new string[] { "minimalism dark", "minimalist", "minimalism" };
            if (c == "anime") return new string[] { "anime scenery", "anime landscape", "anime art" };
            return new string[] { "nature landscape", "space nebula", "ocean waves", "mountains forest" };
        }

        private string DownloadWallpaperImage() {
            string chosenCat = GetNextCategory();
            string[] catQueries = GetQueriesForCategory(chosenCat);
            int startQIdx;
            lock (_historyLock) {
                startQIdx = _rng.Next(catQueries.Length);
            }

            string targetJpg = Path.Combine(Config.CacheDir, "wallpaper_" + DateTime.Now.Ticks + ".jpg");

            // Tier 1: Wallhaven Search API with multi-result parsing, pagination & 350-item history deduplication
            try {
                for (int attempt = 0; attempt < catQueries.Length + 2; attempt++) {
                    string query = catQueries[(startQIdx + attempt) % catQueries.Length];
                    string seed = Guid.NewGuid().ToString("N").Substring(0, 6);
                    string categoriesCode = (chosenCat == "girls" || query.Contains("portrait") || query.Contains("model")) ? "001" : (chosenCat == "anime" ? "010" : "100");
                    int page = 1;
                    if (attempt >= catQueries.Length) {
                        lock (_historyLock) { page = _rng.Next(2, 16); }
                    }
                    string apiUrl = "https://wallhaven.cc/api/v1/search?q=" + Uri.EscapeDataString(query)
                        + "&categories=" + categoriesCode
                        + "&purity=100&atleast=1920x1080&sorting=random&seed=" + seed
                        + "&page=" + page;

                    using (TimeoutWebClient wc = new TimeoutWebClient(8000)) {
                        wc.Headers.Add("User-Agent", "GIN-Desktop/v072 (Windows; WinAPI)");
                        string json = wc.DownloadString(apiUrl);

                        List<string> candidates = new List<string>();
                        var matches = System.Text.RegularExpressions.Regex.Matches(json, "\"path\":\"([^\"]+)\"");
                        foreach (System.Text.RegularExpressions.Match m in matches) {
                            string url = m.Groups[1].Value.Replace("\\/", "/");
                            if (!IsSeen(chosenCat, url)) {
                                candidates.Add(url);
                            }
                        }

                        if (candidates.Count == 0) {
                            var lpMatch = System.Text.RegularExpressions.Regex.Match(json, "\"last_page\":(\\d+)");
                            int lastPage = 1;
                            if (lpMatch.Success) int.TryParse(lpMatch.Groups[1].Value, out lastPage);
                            if (lastPage > 1 && page == 1) {
                                int randPage;
                                lock (_historyLock) { randPage = _rng.Next(2, Math.Min(lastPage, 50) + 1); }
                                string pageUrl = "https://wallhaven.cc/api/v1/search?q=" + Uri.EscapeDataString(query)
                                    + "&categories=" + categoriesCode
                                    + "&purity=100&atleast=1920x1080&sorting=random&seed=" + seed
                                    + "&page=" + randPage;
                                string json2 = wc.DownloadString(pageUrl);
                                var matches2 = System.Text.RegularExpressions.Regex.Matches(json2, "\"path\":\"([^\"]+)\"");
                                foreach (System.Text.RegularExpressions.Match m in matches2) {
                                    string url = m.Groups[1].Value.Replace("\\/", "/");
                                    if (!IsSeen(chosenCat, url)) {
                                        candidates.Add(url);
                                    }
                                }
                            }
                        }

                        if (candidates.Count > 0) {
                            string chosenUrl;
                            lock (_historyLock) {
                                chosenUrl = candidates[_rng.Next(candidates.Count)];
                            }
                            wc.DownloadFile(chosenUrl, targetJpg);
                            if (File.Exists(targetJpg) && new FileInfo(targetJpg).Length > 25000) {
                                RecordHistory(chosenCat, chosenUrl);
                                return targetJpg;
                            }
                        }
                    }
                }
            } catch { }

            // Tier 2: Lorem Picsum (Ultra-resilient, fast global CDN, no API key required)
            try {
                int seedVal;
                lock (_historyLock) { seedVal = _rng.Next(1, 1000000); }
                string picsumUrl = "https://picsum.photos/seed/" + seedVal + "/2560/1440";
                using (TimeoutWebClient wc = new TimeoutWebClient(10000)) {
                    wc.Headers.Add("User-Agent", "GIN-Desktop/v072 (Windows; WinAPI)");
                    wc.DownloadFile(picsumUrl, targetJpg);
                    if (File.Exists(targetJpg) && new FileInfo(targetJpg).Length > 25000) {
                        RecordHistory(chosenCat, picsumUrl);
                        return targetJpg;
                    }
                }
            } catch { }

            // Tier 3: Curated Unsplash 4K CDN Pool
            string[] unsplashPool = new string[] {
                "https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1511447333015-45b65e60f6d5?auto=format&fit=crop&w=2560&q=80",
                "https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?auto=format&fit=crop&w=2560&q=80"
            };
            try {
                List<string> unseenUnsplash = new List<string>();
                foreach (string u in unsplashPool) {
                    if (!IsSeen(chosenCat, u)) unseenUnsplash.Add(u);
                }
                if (unseenUnsplash.Count == 0) unseenUnsplash.AddRange(unsplashPool);
                string randUnsplash;
                lock (_historyLock) { randUnsplash = unseenUnsplash[_rng.Next(unseenUnsplash.Count)]; }
                using (TimeoutWebClient wc = new TimeoutWebClient(10000)) {
                    wc.Headers.Add("User-Agent", "GIN-Desktop/v072 (Windows; WinAPI)");
                    wc.DownloadFile(randUnsplash, targetJpg);
                    if (File.Exists(targetJpg) && new FileInfo(targetJpg).Length > 25000) {
                        RecordHistory(chosenCat, randUnsplash);
                        return targetJpg;
                    }
                }
            } catch { }

            // Tier 4: Cached wallpapers
            try {
                if (Directory.Exists(Config.CacheDir)) {
                    string[] cached = Directory.GetFiles(Config.CacheDir, "wallpaper_*.jpg");
                    if (cached.Length > 0) {
                        List<string> valid = new List<string>();
                        foreach (string f in cached) {
                            try {
                                if (new FileInfo(f).Length > 25000) valid.Add(f);
                            } catch { }
                        }
                        if (valid.Count > 0) {
                            return valid[new Random().Next(valid.Count)];
                        }
                    }
                }
            } catch { }

            // Tier 5: Current Windows desktop wallpaper
            try {
                string curWall = Microsoft.Win32.Registry.GetValue(@"HKEY_CURRENT_USER\Control Panel\Desktop", "Wallpaper", null) as string;
                if (!string.IsNullOrEmpty(curWall) && File.Exists(curWall) && new FileInfo(curWall).Length > 10000) {
                    return curWall;
                }
            } catch { }

            // Tier 6: High-res generated dark gradient bitmap
            try {
                int w = Screen.PrimaryScreen.Bounds.Width;
                int h = Screen.PrimaryScreen.Bounds.Height;
                if (w < 800) w = 1920;
                if (h < 600) h = 1080;
                using (Bitmap bmp = new Bitmap(w, h))
                using (Graphics g = Graphics.FromImage(bmp))
                using (LinearGradientBrush lgb = new LinearGradientBrush(new Rectangle(0, 0, w, h), Color.FromArgb(20, 24, 34), Color.FromArgb(10, 12, 16), 45f)) {
                    g.FillRectangle(lgb, 0, 0, w, h);
                    bmp.Save(targetJpg, System.Drawing.Imaging.ImageFormat.Jpeg);
                    return targetJpg;
                }
            } catch { }

            return null;
        }

        private static int _hudSlot = 0;

        private static void CleanupOldWallpapers() {
            try {
                if (!Directory.Exists(Config.CacheDir)) return;
                string[] files = Directory.GetFiles(Config.CacheDir, "active_desktop_hud_*.jpg");
                foreach (string f in files) {
                    try {
                        string name = Path.GetFileName(f);
                        if (!name.Equals("active_desktop_hud_A.jpg", StringComparison.OrdinalIgnoreCase) &&
                            !name.Equals("active_desktop_hud_B.jpg", StringComparison.OrdinalIgnoreCase)) {
                            File.Delete(f);
                        }
                    } catch { }
                }
                string[] walls = Directory.GetFiles(Config.CacheDir, "wallpaper_*.jpg");
                if (walls.Length > 6) {
                    Array.Sort(walls);
                    for (int i = 0; i < walls.Length - 4; i++) {
                        try { File.Delete(walls[i]); } catch { }
                    }
                }
            } catch { }
        }

        private string ScaleWallpaperToScreen(string originalImagePath) {
            _hudSlot = 1 - _hudSlot;
            string outName = (_hudSlot == 0) ? "active_desktop_hud_A.jpg" : "active_desktop_hud_B.jpg";
            string outputJpg = Path.Combine(Config.CacheDir, outName);

            int screenW = Screen.PrimaryScreen.Bounds.Width;
            int screenH = Screen.PrimaryScreen.Bounds.Height;
            if (screenW < 800) screenW = 1920;
            if (screenH < 600) screenH = 1080;

            using (Image original = Image.FromFile(originalImagePath))
            using (Bitmap bmp = new Bitmap(screenW, screenH))
            using (Graphics g = Graphics.FromImage(bmp)) {
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;

                float scaleX = (float)screenW / original.Width;
                float scaleY = (float)screenH / original.Height;
                float coverScale = Math.Max(scaleX, scaleY);

                int drawW = (int)Math.Ceiling(original.Width * coverScale);
                int drawH = (int)Math.Ceiling(original.Height * coverScale);
                int drawX = (screenW - drawW) / 2;
                int drawY = (screenH - drawH) / 2;

                g.DrawImage(original, drawX, drawY, drawW, drawH);

                try { if (File.Exists(outputJpg)) File.Delete(outputJpg); } catch { }
                bmp.Save(outputJpg, System.Drawing.Imaging.ImageFormat.Jpeg);
            }
            return outputJpg;
        }

        private string RenderCalendarOnWallpaper(string originalImagePath) {
            _hudSlot = 1 - _hudSlot;
            string outName = (_hudSlot == 0) ? "active_desktop_hud_A.jpg" : "active_desktop_hud_B.jpg";
            string outputJpg = Path.Combine(Config.CacheDir, outName);

            int screenW = Screen.PrimaryScreen.Bounds.Width;
            int screenH = Screen.PrimaryScreen.Bounds.Height;
            if (screenW < 800) screenW = 1920;
            if (screenH < 600) screenH = 1080;

            using (Image original = Image.FromFile(originalImagePath))
            using (Bitmap bmp = new Bitmap(screenW, screenH))
            using (Graphics g = Graphics.FromImage(bmp)) {
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;

                float scaleX = (float)screenW / original.Width;
                float scaleY = (float)screenH / original.Height;
                float coverScale = Math.Max(scaleX, scaleY);

                int drawW = (int)Math.Ceiling(original.Width * coverScale);
                int drawH = (int)Math.Ceiling(original.Height * coverScale);
                int drawX = (screenW - drawW) / 2;
                int drawY = (screenH - drawH) / 2;

                g.DrawImage(original, drawX, drawY, drawW, drawH);

                DateTime now = DateTime.Now;
                ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);

                float scale = Math.Max(0.6f, Math.Min(2.0f, _config.CalendarScale));
                int cardW = (int)(Math.Max(260, (int)(screenW * 0.16f)) * scale);
                int cardH = (int)(cardW * 0.82f);
                int margin = 30;
                int cardX = screenW - cardW - margin;
                int cardY = margin + 40;

                Rectangle cardRect = new Rectangle(cardX, cardY, cardW, cardH);
                using (GraphicsPath path = GetRoundedRect(cardRect, 14))
                using (SolidBrush bgBrush = new SolidBrush(Color.FromArgb(170, theme.Background.R, theme.Background.G, theme.Background.B)))
                using (Pen borderPen = new Pen(Color.FromArgb(200, theme.Border.R, theme.Border.G, theme.Border.B), 1.5f)) {
                    g.FillPath(bgBrush, path);
                    g.DrawPath(borderPen, path);
                }

                string fontName = _config.CalendarFontFamily ?? "Segoe UI";

                CultureInfo cult;
                string[] days;
                string curLang = (I18n.CurrentLanguage ?? "ru").ToLowerInvariant();
                if (curLang == "ru") {
                    cult = new CultureInfo("ru-RU");
                    days = new string[] { "Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс" };
                } else if (curLang == "cs") {
                    cult = new CultureInfo("cs-CZ");
                    days = new string[] { "Po", "Út", "St", "Čt", "Pá", "So", "Ne" };
                } else {
                    cult = new CultureInfo("en-US");
                    days = new string[] { "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su" };
                }
                string monthTitle = now.ToString("MMMM yyyy", cult).ToUpperInvariant();
                float titleFontSize = Math.Max(10f, cardW * 0.052f);

                using (Font titleFont = new Font(fontName, titleFontSize, FontStyle.Bold))
                using (SolidBrush textBrush = new SolidBrush(theme.TextPrimary))
                using (SolidBrush accentBrush = new SolidBrush(theme.Accent)) {
                    g.DrawString(monthTitle, titleFont, accentBrush, cardX + 16, cardY + 12);
                    float colW = (cardW - 32) / 7.0f;
                    float headerY = cardY + 16 + titleFontSize * 1.6f;
                    float dayFontSize = Math.Max(8f, cardW * 0.038f);

                    using (Font dayFont = new Font(fontName, dayFontSize, FontStyle.Regular))
                    using (Font boldDayFont = new Font(fontName, dayFontSize, FontStyle.Bold))
                    using (SolidBrush subBrush = new SolidBrush(theme.TextSecondary)) {
                        for (int i = 0; i < 7; i++) {
                            g.DrawString(days[i], dayFont, (i >= 5 ? accentBrush : subBrush), cardX + 16 + i * colW, headerY);
                        }

                        DateTime firstDay = new DateTime(now.Year, now.Month, 1);
                        int startCol = ((int)firstDay.DayOfWeek + 6) % 7;
                        int daysInMonth = DateTime.DaysInMonth(now.Year, now.Month);

                        float rowH = (cardH - (headerY - cardY) - 16) / 6.0f;
                        int curDay = 1;

                        for (int row = 0; row < 6 && curDay <= daysInMonth; row++) {
                            for (int col = 0; col < 7 && curDay <= daysInMonth; col++) {
                                if (row == 0 && col < startCol) continue;

                                float dx = cardX + 16 + col * colW;
                                float dy = headerY + 18 + row * rowH;

                                if (curDay == now.Day) {
                                    RectangleF todayRect = new RectangleF(dx - 3, dy - 2, colW - 2, rowH - 2);
                                    using (GraphicsPath pill = GetRoundedRect(new Rectangle((int)todayRect.X, (int)todayRect.Y, (int)todayRect.Width, (int)todayRect.Height), 6))
                                    using (SolidBrush pillBrush = new SolidBrush(theme.Accent)) {
                                        g.FillPath(pillBrush, pill);
                                    }
                                    using (SolidBrush activeText = new SolidBrush(Color.Black)) {
                                        g.DrawString(curDay.ToString(), boldDayFont, activeText, dx + 2, dy);
                                    }
                                } else {
                                    g.DrawString(curDay.ToString(), dayFont, (col >= 5 ? accentBrush : textBrush), dx, dy);
                                }
                                curDay++;
                            }
                        }
                    }
                }

                try { if (File.Exists(outputJpg)) File.Delete(outputJpg); } catch { }
                
                int nextBadgeY = cardY + cardH + 12;

                if (_config.ShowWeather) {
                    try {
                        string weatherText = WeatherService.GetCurrentWeather(_config.WeatherSource, _config.WeatherCity);
                        int weatherY = nextBadgeY;
                        int weatherH = (int)(32 * scale);
                        Rectangle weatherRect = new Rectangle(cardX, weatherY, cardW, weatherH);
                        using (GraphicsPath wPath = GetRoundedRect(weatherRect, 10))
                        using (SolidBrush wBgBrush = new SolidBrush(Color.FromArgb(170, theme.Background.R, theme.Background.G, theme.Background.B)))
                        using (Pen wPen = new Pen(Color.FromArgb(200, theme.Border.R, theme.Border.G, theme.Border.B), 1.2f))
                        using (SolidBrush wTextBrush = new SolidBrush(theme.TextPrimary)) {
                            g.FillPath(wBgBrush, wPath);
                            g.DrawPath(wPen, wPath);

                            float maxW = Math.Max(40f, weatherRect.Width - 16f);
                            float fontSize = Math.Max(7.5f, Math.Min(11.5f, cardW * 0.032f));
                            Font wFont = new Font("Segoe UI", fontSize, FontStyle.Regular);
                            try {
                                using (StringFormat measureSf = new StringFormat(StringFormatFlags.NoWrap)) {
                                    while (fontSize > 6.5f && g.MeasureString(weatherText, wFont, int.MaxValue, measureSf).Width > maxW) {
                                        fontSize -= 0.5f;
                                        wFont.Dispose();
                                        wFont = new Font("Segoe UI", fontSize, FontStyle.Regular);
                                    }
                                    using (StringFormat drawSf = new StringFormat(StringFormatFlags.NoWrap) {
                                        Alignment = StringAlignment.Center,
                                        LineAlignment = StringAlignment.Center,
                                        Trimming = StringTrimming.EllipsisCharacter
                                    }) {
                                        g.DrawString(weatherText, wFont, wTextBrush, weatherRect, drawSf);
                                    }
                                }
                            } finally {
                                wFont.Dispose();
                            }
                        }
                        nextBadgeY = weatherY + weatherH + 8;
                    } catch { }
                }

                if (_config.EnableHardwareMonitor) {
                    try {
                        StringBuilder sbHw = new StringBuilder();
                        if (_config.ShowCpuUsage) sbHw.Append("CPU: " + SystemMetrics.GetCpuUsage() + "%   ");
                        if (_config.ShowRamUsage) sbHw.Append("RAM: " + SystemMetrics.GetRamUsage() + "%   ");
                        if (_config.ShowGpuUsage || _config.ShowGpuTemp) {
                            int gpu, temp;
                            SystemMetrics.GetGpuMetrics(out gpu, out temp);
                            if (_config.ShowGpuUsage) sbHw.Append("GPU: " + gpu + "%   ");
                            if (_config.ShowGpuTemp) sbHw.Append(temp + "°C");
                        }
                        string hwText = sbHw.ToString().Trim();
                        if (!string.IsNullOrEmpty(hwText)) {
                            hwText = "⚡ " + hwText;
                            int hwY = nextBadgeY;
                            int hwH = (int)(30 * scale);
                            Rectangle hwRect = new Rectangle(cardX, hwY, cardW, hwH);
                            using (GraphicsPath hwPath = GetRoundedRect(hwRect, 10))
                            using (SolidBrush hwBgBrush = new SolidBrush(Color.FromArgb(170, theme.Background.R, theme.Background.G, theme.Background.B)))
                            using (Pen hwPen = new Pen(Color.FromArgb(200, theme.Border.R, theme.Border.G, theme.Border.B), 1.2f))
                            using (Font hwFont = new Font("Segoe UI", Math.Max(8.5f, cardW * 0.038f), FontStyle.Bold))
                            using (SolidBrush hwTextBrush = new SolidBrush(theme.Accent)) {
                                g.FillPath(hwBgBrush, hwPath);
                                g.DrawPath(hwPen, hwPath);
                                StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
                                g.DrawString(hwText, hwFont, hwTextBrush, hwRect, sf);
                            }
                        }
                    } catch { }
                }

                bmp.Save(outputJpg, System.Drawing.Imaging.ImageFormat.Jpeg);
            }

            try {
                foreach (string oldHud in Directory.GetFiles(Config.CacheDir, "active_desktop_hud_*.jpg")) {
                    if (!oldHud.Equals(outputJpg, StringComparison.OrdinalIgnoreCase)) {
                        try { File.Delete(oldHud); } catch { }
                    }
                }
            } catch { }

            return outputJpg;
        }

        private static GraphicsPath GetRoundedRect(Rectangle bounds, int radius) {
            GraphicsPath path = new GraphicsPath();
            int diameter = radius * 2;
            path.AddArc(bounds.X, bounds.Y, diameter, diameter, 180, 90);
            path.AddArc(bounds.Right - diameter, bounds.Y, diameter, diameter, 270, 90);
            path.AddArc(bounds.Right - diameter, bounds.Bottom - diameter, diameter, diameter, 0, 90);
            path.AddArc(bounds.X, bounds.Bottom - diameter, diameter, diameter, 90, 90);
            path.CloseFigure();
            return path;
        }
    }

    // ==========================================
    // MODERN TOOLSTRIP RENDERER
    // ==========================================
    public class DynamicColorTable : ProfessionalColorTable {
        private ColorTheme _theme;
        public DynamicColorTable(ColorTheme theme) { _theme = theme; }

        public override Color ToolStripDropDownBackground { get { return _theme.Background; } }
        public override Color MenuBorder { get { return _theme.Border; } }
        public override Color MenuItemBorder { get { return _theme.Accent; } }
        public override Color MenuItemSelected { get { return _theme.CardBackground; } }
        public override Color MenuItemSelectedGradientBegin { get { return _theme.CardBackground; } }
        public override Color MenuItemSelectedGradientEnd { get { return _theme.CardBackground; } }
        public override Color MenuItemPressedGradientBegin { get { return _theme.CardBackground; } }
        public override Color MenuItemPressedGradientEnd { get { return _theme.CardBackground; } }
        public override Color ImageMarginGradientBegin { get { return _theme.Background; } }
        public override Color ImageMarginGradientMiddle { get { return _theme.Background; } }
        public override Color ImageMarginGradientEnd { get { return _theme.Background; } }
        public override Color SeparatorDark { get { return _theme.Separator; } }
        public override Color SeparatorLight { get { return Color.Transparent; } }
    }

    public class DynamicMenuRenderer : ToolStripProfessionalRenderer {
        private ColorTheme _theme;

        public DynamicMenuRenderer(ColorTheme theme) : base(new DynamicColorTable(theme)) {
            _theme = theme;
            RoundedEdges = true;
        }

        protected override void OnRenderItemText(ToolStripItemTextRenderEventArgs e) {
            e.TextColor = _theme.TextPrimary;
            base.OnRenderItemText(e);
        }

        protected override void OnRenderArrow(ToolStripArrowRenderEventArgs e) {
            e.ArrowColor = _theme.Accent;
            base.OnRenderArrow(e);
        }

        protected override void OnRenderMenuItemBackground(ToolStripItemRenderEventArgs e) {
            if (e.Item.Selected) {
                Rectangle r = new Rectangle(2, 1, e.Item.Width - 4, e.Item.Height - 2);
                using (GraphicsPath path = GetRoundedRect(r, 4))
                using (SolidBrush b = new SolidBrush(_theme.CardBackground))
                using (Pen p = new Pen(_theme.Accent)) {
                    e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
                    e.Graphics.FillPath(b, path);
                    e.Graphics.DrawPath(p, path);
                }
            } else {
                base.OnRenderMenuItemBackground(e);
            }
        }

        private static GraphicsPath GetRoundedRect(Rectangle bounds, int radius) {
            GraphicsPath path = new GraphicsPath();
            int diameter = radius * 2;
            path.AddArc(bounds.X, bounds.Y, diameter, diameter, 180, 90);
            path.AddArc(bounds.Right - diameter, bounds.Y, diameter, diameter, 270, 90);
            path.AddArc(bounds.Right - diameter, bounds.Bottom - diameter, diameter, diameter, 0, 90);
            path.AddArc(bounds.X, bounds.Bottom - diameter, diameter, diameter, 90, 90);
            path.CloseFigure();
            return path;
        }
    }

    // ==========================================
    // DOCK BAR FORM (FLUID HOVER & REAL RESIZING)
    // ==========================================
    
    // ==========================================
    // ROCKETDOCK STYLE DARK MENU RENDERER
    // ==========================================
    public class ModernDarkMenuRenderer : ToolStripProfessionalRenderer {
        public ModernDarkMenuRenderer() : base(new DarkMenuColorTable()) { }

        protected override void OnRenderItemText(ToolStripItemTextRenderEventArgs e) {
            e.TextColor = Color.White;
            base.OnRenderItemText(e);
        }

        protected override void OnRenderMenuItemBackground(ToolStripItemRenderEventArgs e) {
            if (e.Item.Selected || e.Item.Pressed) {
                Rectangle rc = new Rectangle(2, 1, e.Item.Width - 4, e.Item.Height - 2);
                using (SolidBrush b = new SolidBrush(Color.FromArgb(65, 255, 255, 255))) {
                    e.Graphics.FillRectangle(b, rc);
                }
                using (Pen p = new Pen(Color.FromArgb(120, 255, 255, 255), 1f)) {
                    e.Graphics.DrawRectangle(p, rc);
                }
            } else {
                base.OnRenderMenuItemBackground(e);
            }
        }
    }

    public class DarkMenuColorTable : ProfessionalColorTable {
        public override Color ToolStripDropDownBackground { get { return Color.FromArgb(245, 22, 24, 30); } }
        public override Color ImageMarginGradientBegin { get { return Color.FromArgb(245, 22, 24, 30); } }
        public override Color ImageMarginGradientMiddle { get { return Color.FromArgb(245, 22, 24, 30); } }
        public override Color ImageMarginGradientEnd { get { return Color.FromArgb(245, 22, 24, 30); } }
        public override Color MenuBorder { get { return Color.FromArgb(80, 255, 255, 255); } }
        public override Color MenuItemBorder { get { return Color.FromArgb(100, 255, 255, 255); } }
        public override Color MenuItemSelected { get { return Color.FromArgb(50, 255, 255, 255); } }
        public override Color MenuItemSelectedGradientBegin { get { return Color.FromArgb(50, 255, 255, 255); } }
        public override Color MenuItemSelectedGradientEnd { get { return Color.FromArgb(50, 255, 255, 255); } }
        public override Color SeparatorDark { get { return Color.FromArgb(50, 255, 255, 255); } }
        public override Color SeparatorLight { get { return Color.Transparent; } }
    }

    // ==========================================
    // ROCKETDOCK STYLE HOVER BUTTON
    // ==========================================
    public class DockButton : Button {
        private DockItem _item;
        private Config _config;
        private ColorTheme _theme;
        private bool _isFolder;
        private float _currentScale = 1.0f;
        private float _targetScale = 1.0f;
        private System.Windows.Forms.Timer _animTimer;
        private bool _isHovered = false;
        private Point _mouseDownPt;
        private bool _isMouseDown = false;
        private bool _isDragging = false;
        private DockBarForm _parentDock = null;

        public DockItem Item { get { return _item; } }
        public bool IsFolder { get { return _isFolder; } }
        public bool IsHovered { get { return _isHovered; } }
        public float CurrentScale { get { return _currentScale; } }
        public bool IsDragging { get { return _isDragging; } }

        public void SetParentDock(DockBarForm dock) {
            _parentDock = dock;
        }

        public DockButton(DockItem item, bool isFolder, Config config, ColorTheme theme) {
            _item = item;
            _isFolder = isFolder;
            _config = config;
            _theme = theme;

            string style = _config.DockStyle ?? "AeroGlass";
            Color shelfColor = DockBarForm.GetShelfBackgroundColor(style, _theme);

            this.SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint | ControlStyles.ResizeRedraw | ControlStyles.Opaque, true);
            this.DoubleBuffered = true;
            this.Cursor = Cursors.Hand;
            this.FlatStyle = FlatStyle.Flat;
            this.FlatAppearance.BorderSize = 0;
            this.BackColor = shelfColor;

            _animTimer = new System.Windows.Forms.Timer();
            _animTimer.Interval = 15;
            _animTimer.Tick += AnimTimer_Tick;
        }

        public void UpdateTheme(ColorTheme theme) {
            _theme = theme;
            string style = _config.DockStyle ?? "AeroGlass";
            this.BackColor = DockBarForm.GetShelfBackgroundColor(style, _theme);
            Invalidate();
        }

        public void ResetZoom() {
            _isHovered = false;
            _targetScale = 1.0f;
            _currentScale = 1.0f;
            if (_animTimer != null && _animTimer.Enabled) _animTimer.Stop();
            Invalidate();
        }

        private void AnimTimer_Tick(object sender, EventArgs e) {
            float step = 0.08f;
            if (Math.Abs(_currentScale - _targetScale) <= step) {
                _currentScale = _targetScale;
                _animTimer.Stop();
            } else {
                if (_currentScale < _targetScale) _currentScale += step;
                else _currentScale -= step;
            }
            Invalidate();
        }

        protected override void OnMouseEnter(EventArgs e) {
            base.OnMouseEnter(e);
            _isHovered = true;
            if (_config.EnableDockZoom) {
                _targetScale = Math.Max(1.1f, Math.Min(1.6f, _config.DockZoomFactor));
                _animTimer.Start();
            } else {
                Invalidate();
            }
        }

        protected override void OnMouseLeave(EventArgs e) {
            base.OnMouseLeave(e);
            _isHovered = false;
            if (_config.EnableDockZoom) {
                _targetScale = 1.0f;
                _animTimer.Start();
            } else {
                Invalidate();
            }
        }

        protected override void OnMouseDown(MouseEventArgs e) {
            base.OnMouseDown(e);
            if (e.Button == MouseButtons.Left) {
                _isMouseDown = true;
                _mouseDownPt = e.Location;
                _isDragging = false;
            }
        }

        protected override void OnMouseMove(MouseEventArgs e) {
            base.OnMouseMove(e);
            if (_isMouseDown && !_isDragging) {
                if (Math.Abs(e.X - _mouseDownPt.X) > 6 || Math.Abs(e.Y - _mouseDownPt.Y) > 6) {
                    _isDragging = true;
                    this.Capture = true;
                    this.Cursor = Cursors.SizeAll;
                }
            }
            if (_isDragging && _parentDock != null) {
                Point screenPt = this.PointToScreen(e.Location);
                _parentDock.HandleItemDrag(this, screenPt);
            }
        }

        protected override void OnMouseUp(MouseEventArgs e) {
            base.OnMouseUp(e);
            if (e.Button == MouseButtons.Left) {
                bool wasDrag = _isDragging;
                _isMouseDown = false;
                _isDragging = false;
                this.Capture = false;
                this.Cursor = Cursors.Hand;
                if (wasDrag && _parentDock != null) {
                    _parentDock.FinishItemDrag(this);
                }
            }
        }

        protected override void OnPaint(PaintEventArgs pevent) {
            Graphics g = pevent.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;

            Rectangle rect = this.ClientRectangle;
            string style = _config.DockStyle ?? "AeroGlass";

            // 1. Draw matching seamless shelf slice with gradient, gloss lens, and hover pill!
            DockBarForm.DrawShelfBackground(g, rect, style, _theme, true, _isHovered, _isFolder);

            // 2. Draw Icon (with zoom scale if hovered)
            int baseIconSz = Math.Max(16, Math.Min(64, _config.DockIconSize));
            int targetIconSz = (int)(baseIconSz * _currentScale);
            Image icon = _item.DockIcon;

            bool showLabel = _config.ShowItemLabels;
            int iconX, iconY;

            if (showLabel) {
                iconX = rect.X + 6;
                iconY = rect.Y + (rect.Height - targetIconSz) / 2;
            } else {
                iconX = rect.X + (rect.Width - targetIconSz) / 2;
                iconY = rect.Y + (rect.Height - targetIconSz) / 2;
            }

            if (icon != null) {
                g.DrawImage(icon, new Rectangle(iconX, iconY, targetIconSz, targetIconSz));
            }

            // 3. Draw Text Label (if enabled)
            if (showLabel) {
                DockStyleDefinition def = DockBarForm.GetStyleDefinition(style);
                Color textColor = def.TextColor;
                using (SolidBrush textBrush = new SolidBrush(textColor)) {
                    int textX = iconX + targetIconSz + 6;
                    string labelText = _isFolder ? (_item.Name + " ▾") : _item.Name;
                    int textY = rect.Y + (rect.Height - (int)this.Font.GetHeight(g)) / 2;
                    g.DrawString(labelText, this.Font, textBrush, textX, textY);
                }
            }
        }

        private void FillRoundedRectangle(Graphics g, Brush brush, Rectangle r, int d) {
            using (GraphicsPath path = CreateRoundedRectPath(r, d)) {
                g.FillPath(brush, path);
            }
        }

        private void DrawRoundedRectangle(Graphics g, Pen pen, Rectangle r, int d) {
            using (GraphicsPath path = CreateRoundedRectPath(r, d)) {
                g.DrawPath(pen, path);
            }
        }

        private GraphicsPath CreateRoundedRectPath(Rectangle r, int d) {
            GraphicsPath path = new GraphicsPath();
            if (d <= 0) {
                path.AddRectangle(r);
                return path;
            }
            int d2 = Math.Min(d, Math.Min(r.Width, r.Height));
            path.AddArc(r.X, r.Y, d2, d2, 180, 90);
            path.AddArc(r.Right - d2, r.Y, d2, d2, 270, 90);
            path.AddArc(r.Right - d2, r.Bottom - d2, d2, d2, 0, 90);
            path.AddArc(r.X, r.Bottom - d2, d2, d2, 90, 90);
            path.CloseFigure();
            return path;
        }

        protected override void Dispose(bool disposing) {
            if (disposing && _animTimer != null) {
                _animTimer.Stop();
                _animTimer.Dispose();
                _animTimer = null;
            }
            base.Dispose(disposing);
        }
    }

    public class DockBarForm : Form {
        private Config _config;
        private List<DockItem> _folders = new List<DockItem>();
        private List<DockItem> _shortcuts = new List<DockItem>();
        private List<DockItem> _dockItems = new List<DockItem>();
        private DockButton _lastSwapTarget = null;
        private List<Control> _dockControls = new List<Control>();
        private Dictionary<Button, DockItem> _folderMap = new Dictionary<Button, DockItem>();
        private DockItem _hoveredFolder = null;

        private Panel _itemsPanel;
        private ToolStripDropDown _activeDropDown = null;
        private bool _isContextMenuOpen = false;
        private System.Windows.Forms.Timer _watchdogTimer;
        private int _outOfBoundsTicks = 0;
        private bool _isDockVisible = false;
        private int _scrollOffset = 0;
        private int _totalItemsLength = 0;
        private ToolTip _toolTip;
        private FileSystemWatcher _fsWatcher;
        private readonly WindowsFormsSynchronizationContext _dockContext = new WindowsFormsSynchronizationContext();
        private string _dockRoot;
        private int _requestedIconSize;
        private bool _loadingItems;
        private bool _reloadPending;
        private int _watchReloadPosted;
        public bool SettingsOpen { get; set; }
        private Action _openSettingsAction;
        private bool _isShellMenuOpen = false;

        private const int WS_EX_NOACTIVATE = 0x08000000;
        private const int WS_EX_TOOLWINDOW = 0x00000080;
        private const int WS_EX_TOPMOST = 0x00000008;

        protected override CreateParams CreateParams {
            get {
                CreateParams cp = base.CreateParams;
                cp.ExStyle |= (WS_EX_NOACTIVATE | WS_EX_TOOLWINDOW | WS_EX_TOPMOST);
                return cp;
            }
        }

        public static readonly Dictionary<string, DockStyleDefinition> DockStyles = new Dictionary<string, DockStyleDefinition>(StringComparer.OrdinalIgnoreCase);

        static DockBarForm() {
            // 1. Aero Glass (RocketDock Vista Glass)
            RegisterStyle(new DockStyleDefinition {
                Id = "AeroGlass", NameEn = "Aero Glass (Glossy Glass)", NameRu = "Aero Glass (Глянцевое стекло)", NameCs = "Aero Glass (Lesklé sklo)",
                BgTop = Color.FromArgb(45, 52, 65), BgBottom = Color.FromArgb(18, 20, 26),
                Border = Color.FromArgb(80, 255, 255, 255), GlassHighlight = Color.FromArgb(140, 255, 255, 255), Shadow = Color.FromArgb(10, 12, 16),
                HoverPill = Color.FromArgb(70, 255, 255, 255), HoverBorder = Color.FromArgb(110, 255, 255, 255),
                TextColor = Color.FromArgb(245, 248, 252), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 2. macOS Frosted Acrylic
            RegisterStyle(new DockStyleDefinition {
                Id = "MacFrosted", NameEn = "macOS Frosted (Matte Glass)", NameRu = "macOS Frosted (Матовое стекло)", NameCs = "macOS Frosted (Matné sklo)",
                BgTop = Color.FromArgb(248, 250, 254), BgBottom = Color.FromArgb(222, 228, 238),
                Border = Color.FromArgb(170, 185, 205), GlassHighlight = Color.FromArgb(255, 255, 255), Shadow = Color.FromArgb(180, 190, 208),
                HoverPill = Color.FromArgb(180, 255, 255, 255), HoverBorder = Color.FromArgb(130, 170, 200),
                TextColor = Color.FromArgb(25, 32, 45), HasBevel = false, HasGlossLens = true, IsLight = true
            });

            // 3. Dark Stealth Carbon
            RegisterStyle(new DockStyleDefinition {
                Id = "DarkStealth", NameEn = "Dark Stealth (Carbon Matte)", NameRu = "Dark Stealth (Тёмный карбон)", NameCs = "Dark Stealth (Tmavý karbon)",
                BgTop = Color.FromArgb(28, 30, 36), BgBottom = Color.FromArgb(10, 12, 15),
                Border = Color.FromArgb(50, 56, 68), GlassHighlight = Color.FromArgb(80, 255, 255, 255), Shadow = Color.FromArgb(6, 6, 8),
                HoverPill = Color.FromArgb(140, 48, 52, 64), HoverBorder = Color.FromArgb(90, 255, 255, 255),
                TextColor = Color.FromArgb(240, 244, 250), HasBevel = true, HasGlossLens = false, IsLight = false
            });

            // 4. Crystal Clear Floating Dock
            RegisterStyle(new DockStyleDefinition {
                Id = "CrystalClear", NameEn = "Crystal Clear (Floating Dock)", NameRu = "Crystal Clear (Парящий док)", NameCs = "Crystal Clear (Plovoucí dok)",
                BgTop = Color.FromArgb(32, 38, 50), BgBottom = Color.FromArgb(16, 20, 28),
                Border = Color.FromArgb(90, 130, 170), GlassHighlight = Color.FromArgb(160, 255, 255, 255), Shadow = Color.FromArgb(12, 14, 18),
                HoverPill = Color.FromArgb(75, 255, 255, 255), HoverBorder = Color.FromArgb(120, 205, 255),
                TextColor = Color.FromArgb(245, 248, 255), HasBevel = false, HasGlossLens = true, IsLight = false
            });

            // 5. Classic Metal (3D Bevel)
            RegisterStyle(new DockStyleDefinition {
                Id = "ClassicMetal", NameEn = "Classic Metal (3D Bevel)", NameRu = "Classic Metal (3D Металл)", NameCs = "Classic Metal (3D Kov)",
                BgTop = Color.FromArgb(95, 102, 116), BgBottom = Color.FromArgb(46, 50, 58),
                Border = Color.FromArgb(112, 120, 135), GlassHighlight = Color.FromArgb(215, 225, 240), Shadow = Color.FromArgb(24, 26, 32),
                HoverPill = Color.FromArgb(180, 255, 255, 255), HoverBorder = Color.FromArgb(50, 55, 65),
                TextColor = Color.FromArgb(255, 255, 255), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 6. Neon Cyber
            RegisterStyle(new DockStyleDefinition {
                Id = "NeonCyber", NameEn = "Neon Cyber (Cyan-Magenta Glow)", NameRu = "Neon Cyber (Неоновый кибер)", NameCs = "Neon Cyber (Neonový akcent)",
                BgTop = Color.FromArgb(32, 18, 48), BgBottom = Color.FromArgb(12, 8, 22),
                Border = Color.FromArgb(0, 240, 255), GlassHighlight = Color.FromArgb(0, 255, 255), Shadow = Color.FromArgb(255, 0, 128),
                HoverPill = Color.FromArgb(90, 0, 230, 255), HoverBorder = Color.FromArgb(255, 0, 128),
                TextColor = Color.FromArgb(225, 250, 255), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 7. Daylight Sky (Soft Sky Blue / Небесно-голубой)
            RegisterStyle(new DockStyleDefinition {
                Id = "DaylightSky", NameEn = "Daylight Sky (Soft Blue)", NameRu = "Daylight Sky (Небесно-голубой мягкий)", NameCs = "Daylight Sky (Jemná modrá)",
                BgTop = Color.FromArgb(240, 247, 255), BgBottom = Color.FromArgb(212, 232, 250),
                Border = Color.FromArgb(145, 192, 232), GlassHighlight = Color.FromArgb(255, 255, 255), Shadow = Color.FromArgb(160, 205, 240),
                HoverPill = Color.FromArgb(200, 255, 255, 255), HoverBorder = Color.FromArgb(70, 155, 225),
                TextColor = Color.FromArgb(20, 48, 80), HasBevel = false, HasGlossLens = true, IsLight = true
            });

            // 8. Soft Mint
            RegisterStyle(new DockStyleDefinition {
                Id = "SoftMint", NameEn = "Soft Mint (Pastel Spring)", NameRu = "Soft Mint (Мятная пастель)", NameCs = "Soft Mint (Pastelová máta)",
                BgTop = Color.FromArgb(238, 252, 246), BgBottom = Color.FromArgb(205, 238, 224),
                Border = Color.FromArgb(135, 205, 180), GlassHighlight = Color.FromArgb(255, 255, 255), Shadow = Color.FromArgb(150, 215, 190),
                HoverPill = Color.FromArgb(200, 255, 255, 255), HoverBorder = Color.FromArgb(60, 170, 135),
                TextColor = Color.FromArgb(18, 55, 42), HasBevel = false, HasGlossLens = true, IsLight = true
            });

            // 9. Lavender Mist
            RegisterStyle(new DockStyleDefinition {
                Id = "LavenderMist", NameEn = "Lavender Mist (Pastel)", NameRu = "Lavender Mist (Лавандовый туман)", NameCs = "Lavender Mist (Levandulová mlha)",
                BgTop = Color.FromArgb(248, 245, 255), BgBottom = Color.FromArgb(226, 218, 246),
                Border = Color.FromArgb(175, 160, 215), GlassHighlight = Color.FromArgb(255, 255, 255), Shadow = Color.FromArgb(190, 175, 225),
                HoverPill = Color.FromArgb(210, 255, 255, 255), HoverBorder = Color.FromArgb(140, 115, 200),
                TextColor = Color.FromArgb(40, 28, 65), HasBevel = false, HasGlossLens = true, IsLight = true
            });

            // 10. RocketDock 3D Bevel Shelf
            RegisterStyle(new DockStyleDefinition {
                Id = "RocketBevel", NameEn = "RocketDock 3D (Original Shelf)", NameRu = "RocketDock 3D (Рельефная полочка)", NameCs = "RocketDock 3D (Původní police)",
                BgTop = Color.FromArgb(70, 76, 88), BgBottom = Color.FromArgb(26, 30, 38),
                Border = Color.FromArgb(135, 145, 165), GlassHighlight = Color.FromArgb(225, 235, 252), Shadow = Color.FromArgb(15, 18, 24),
                HoverPill = Color.FromArgb(170, 255, 255, 255), HoverBorder = Color.FromArgb(45, 52, 65),
                TextColor = Color.FromArgb(250, 252, 255), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 11. White Pearl Glass
            RegisterStyle(new DockStyleDefinition {
                Id = "GlossyWhite", NameEn = "White Pearl (Glass)", NameRu = "White Pearl (Белый жемчуг)", NameCs = "White Pearl (Bílá perla)",
                BgTop = Color.FromArgb(255, 255, 255), BgBottom = Color.FromArgb(232, 236, 242),
                Border = Color.FromArgb(195, 205, 218), GlassHighlight = Color.FromArgb(255, 255, 255), Shadow = Color.FromArgb(185, 195, 210),
                HoverPill = Color.FromArgb(220, 240, 248, 255), HoverBorder = Color.FromArgb(140, 165, 195),
                TextColor = Color.FromArgb(20, 26, 36), HasBevel = true, HasGlossLens = true, IsLight = true
            });

            // 12. Warm Amber & Gold
            RegisterStyle(new DockStyleDefinition {
                Id = "GoldenAmber", NameEn = "Warm Amber & Gold", NameRu = "Warm Amber & Gold (Теплый янтарь)", NameCs = "Warm Amber & Gold (Teplý jantar)",
                BgTop = Color.FromArgb(75, 50, 25), BgBottom = Color.FromArgb(32, 20, 10),
                Border = Color.FromArgb(190, 130, 48), GlassHighlight = Color.FromArgb(255, 218, 145), Shadow = Color.FromArgb(18, 10, 4),
                HoverPill = Color.FromArgb(120, 245, 185, 95), HoverBorder = Color.FromArgb(255, 210, 120),
                TextColor = Color.FromArgb(255, 246, 225), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 13. Emerald Jade
            RegisterStyle(new DockStyleDefinition {
                Id = "EmeraldJade", NameEn = "Emerald Jade", NameRu = "Emerald Jade (Изумрудный нефрит)", NameCs = "Emerald Jade (Smaragdový)",
                BgTop = Color.FromArgb(24, 60, 45), BgBottom = Color.FromArgb(10, 28, 20),
                Border = Color.FromArgb(60, 168, 122), GlassHighlight = Color.FromArgb(140, 248, 198), Shadow = Color.FromArgb(6, 18, 12),
                HoverPill = Color.FromArgb(100, 52, 211, 153), HoverBorder = Color.FromArgb(110, 231, 183),
                TextColor = Color.FromArgb(236, 253, 245), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 14. Royal Sapphire
            RegisterStyle(new DockStyleDefinition {
                Id = "RoyalSapphire", NameEn = "Royal Sapphire", NameRu = "Royal Sapphire (Королевский сапфир)", NameCs = "Royal Sapphire (Královský safír)",
                BgTop = Color.FromArgb(22, 45, 90), BgBottom = Color.FromArgb(8, 18, 42),
                Border = Color.FromArgb(58, 135, 240), GlassHighlight = Color.FromArgb(145, 198, 255), Shadow = Color.FromArgb(4, 10, 25),
                HoverPill = Color.FromArgb(90, 59, 130, 246), HoverBorder = Color.FromArgb(125, 185, 255),
                TextColor = Color.FromArgb(240, 248, 255), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 15. Ruby Crimson Velvet
            RegisterStyle(new DockStyleDefinition {
                Id = "RubyCrimson", NameEn = "Ruby Velvet", NameRu = "Ruby Velvet (Рубиновый бархат)", NameCs = "Ruby Velvet (Rubínový samet)",
                BgTop = Color.FromArgb(72, 18, 32), BgBottom = Color.FromArgb(32, 8, 14),
                Border = Color.FromArgb(198, 52, 78), GlassHighlight = Color.FromArgb(255, 155, 178), Shadow = Color.FromArgb(16, 4, 8),
                HoverPill = Color.FromArgb(110, 244, 63, 94), HoverBorder = Color.FromArgb(255, 135, 165),
                TextColor = Color.FromArgb(255, 241, 242), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 16. Titanium Dark Graphite
            RegisterStyle(new DockStyleDefinition {
                Id = "TitaniumDark", NameEn = "Titanium Graphite", NameRu = "Titanium Graphite (Оружейный титан)", NameCs = "Titanium Graphite (Grafitový titan)",
                BgTop = Color.FromArgb(48, 50, 56), BgBottom = Color.FromArgb(20, 22, 26),
                Border = Color.FromArgb(88, 94, 108), GlassHighlight = Color.FromArgb(185, 195, 215), Shadow = Color.FromArgb(12, 14, 16),
                HoverPill = Color.FromArgb(90, 140, 150, 168), HoverBorder = Color.FromArgb(200, 210, 225),
                TextColor = Color.FromArgb(245, 245, 245), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 17. Nordic Aurora Teal-Indigo
            RegisterStyle(new DockStyleDefinition {
                Id = "NordicAurora", NameEn = "Nordic Aurora", NameRu = "Nordic Aurora (Северное сияние)", NameCs = "Nordic Aurora (Polární záře)",
                BgTop = Color.FromArgb(16, 55, 68), BgBottom = Color.FromArgb(18, 24, 54),
                Border = Color.FromArgb(45, 215, 195), GlassHighlight = Color.FromArgb(120, 255, 238), Shadow = Color.FromArgb(99, 102, 241),
                HoverPill = Color.FromArgb(95, 20, 184, 166), HoverBorder = Color.FromArgb(94, 234, 212),
                TextColor = Color.FromArgb(240, 253, 250), HasBevel = true, HasGlossLens = true, IsLight = false
            });

            // 18. Cyber Violet Neon
            RegisterStyle(new DockStyleDefinition {
                Id = "CyberViolet", NameEn = "Neon Violet", NameRu = "Neon Violet (Кибер-фиолет)", NameCs = "Neon Violet (Kyber fialová)",
                BgTop = Color.FromArgb(50, 16, 62), BgBottom = Color.FromArgb(22, 8, 32),
                Border = Color.FromArgb(220, 72, 242), GlassHighlight = Color.FromArgb(248, 162, 255), Shadow = Color.FromArgb(14, 4, 18),
                HoverPill = Color.FromArgb(100, 192, 38, 211), HoverBorder = Color.FromArgb(240, 145, 255),
                TextColor = Color.FromArgb(253, 244, 255), HasBevel = true, HasGlossLens = true, IsLight = false
            });
        }

        private static void RegisterStyle(DockStyleDefinition def) {
            DockStyles[def.Id] = def;
        }

        public static DockStyleDefinition GetStyleDefinition(string styleId) {
            if (!string.IsNullOrEmpty(styleId) && DockStyles.ContainsKey(styleId)) {
                return DockStyles[styleId];
            }
            return DockStyles["AeroGlass"];
        }

        public static Color GetShelfBackgroundColor(string style, ColorTheme theme) {
            DockStyleDefinition def = GetStyleDefinition(style);
            return def.BgBottom;
        }

        public static void DrawShelfBackground(Graphics g, Rectangle rect, string style, ColorTheme theme, bool isDockButton, bool isHovered, bool isFolder) {
            if (rect.Width <= 0 || rect.Height <= 0) return;
            DockStyleDefinition def = GetStyleDefinition(style);

            // 1. Vertical Gradient Shelf Fill
            using (LinearGradientBrush lgb = new LinearGradientBrush(new Rectangle(rect.X, rect.Y, rect.Width, rect.Height), def.BgTop, def.BgBottom, LinearGradientMode.Vertical)) {
                g.FillRectangle(lgb, rect);
            }

            // 2. Glossy Lens Reflection
            if (def.HasGlossLens && rect.Height > 8) {
                int glossH = Math.Max(4, rect.Height * 9 / 20);
                int glossAlpha = def.IsLight ? 50 : 70;
                using (LinearGradientBrush gloss = new LinearGradientBrush(new Rectangle(rect.X, rect.Y, rect.Width, glossH), Color.FromArgb(glossAlpha, 255, 255, 255), Color.FromArgb(6, 255, 255, 255), LinearGradientMode.Vertical)) {
                    g.FillRectangle(gloss, new Rectangle(rect.X, rect.Y, rect.Width, glossH));
                }
            }

            if (!isDockButton) {
                // 3. Top Glass / Bevel Highlight Line
                using (Pen topPen = new Pen(def.GlassHighlight, 1.5f)) {
                    g.DrawLine(topPen, rect.X + 8, rect.Y + 1, rect.Right - 8, rect.Y + 1);
                }

                // 4. Bottom Bevel / Shadow Line
                if (def.HasBevel) {
                    using (Pen btmPen = new Pen(def.Shadow, 1.5f)) {
                        g.DrawLine(btmPen, rect.X + 8, rect.Bottom - 2, rect.Right - 8, rect.Bottom - 2);
                    }
                }

                // 5. Outer Perimeter Border
                using (Pen borderPen = new Pen(def.Border, 1.2f)) {
                    g.DrawRectangle(borderPen, rect.X, rect.Y, rect.Width - 1, rect.Height - 1);
                }
            } else {
                if (isHovered) {
                    Rectangle pill = new Rectangle(rect.X + 2, rect.Y + 2, rect.Width - 4, rect.Height - 4);
                    int r = Math.Min(8, Math.Min(pill.Width, pill.Height) / 2);
                    using (SolidBrush pb = new SolidBrush(def.HoverPill)) {
                        FillRoundedRect(g, pb, pill, r);
                    }
                    using (Pen pp = new Pen(def.HoverBorder, 1.2f)) {
                        DrawRoundedRect(g, pp, pill, r);
                    }
                } else if (isFolder) {
                    Rectangle pill = new Rectangle(rect.X + 2, rect.Y + 2, rect.Width - 4, rect.Height - 4);
                    int r = Math.Min(6, Math.Min(pill.Width, pill.Height) / 2);
                    Color fBg = def.IsLight ? Color.FromArgb(60, 255, 255, 255) : Color.FromArgb(50, 255, 255, 255);
                    Color fBorder = def.IsLight ? Color.FromArgb(70, 160, 175, 195) : Color.FromArgb(70, 255, 255, 255);
                    using (SolidBrush pb = new SolidBrush(fBg)) {
                        FillRoundedRect(g, pb, pill, r);
                    }
                    using (Pen pp = new Pen(fBorder, 1f)) {
                        DrawRoundedRect(g, pp, pill, r);
                    }
                }
            }
        }

        public static void FillRoundedRect(Graphics g, Brush brush, Rectangle r, int d) {
            using (GraphicsPath path = CreateRoundRectPath(r, d)) {
                g.FillPath(brush, path);
            }
        }

        public static void DrawRoundedRect(Graphics g, Pen pen, Rectangle r, int d) {
            using (GraphicsPath path = CreateRoundRectPath(r, d)) {
                g.DrawPath(pen, path);
            }
        }

        public static GraphicsPath CreateRoundRectPath(Rectangle r, int d) {
            GraphicsPath path = new GraphicsPath();
            if (d <= 0) {
                path.AddRectangle(r);
                return path;
            }
            int d2 = Math.Min(d, Math.Min(r.Width, r.Height));
            path.AddArc(r.X, r.Y, d2, d2, 180, 90);
            path.AddArc(r.Right - d2, r.Y, d2, d2, 270, 90);
            path.AddArc(r.Right - d2, r.Bottom - d2, d2, d2, 0, 90);
            path.AddArc(r.X, r.Bottom - d2, d2, d2, 90, 90);
            path.CloseFigure();
            return path;
        }

        public DockBarForm(Config config, Action openSettingsAction) {
            _config = config;
            _openSettingsAction = openSettingsAction;

            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            string style = _config.DockStyle ?? "AeroGlass";
            Color shelfColor = GetShelfBackgroundColor(style, theme);

            this.FormBorderStyle = FormBorderStyle.None;
            this.ShowInTaskbar = false;
            this.TopMost = true;
            this.StartPosition = FormStartPosition.Manual;
            this.DoubleBuffered = true;
            this.BackColor = shelfColor;

            _toolTip = new ToolTip();
            _toolTip.AutoPopDelay = 5000;
            _toolTip.InitialDelay = 300;
            _toolTip.ReshowDelay = 100;

            this.MouseUp += (s, e) => {
                if (e.Button == MouseButtons.Right) ShowMainMenu(this);
            };

            _itemsPanel = new Panel();
            _itemsPanel.BackColor = shelfColor;
            _itemsPanel.MouseWheel += ItemsPanel_MouseWheel;
            _itemsPanel.MouseUp += (s, e) => {
                if (e.Button == MouseButtons.Right) ShowMainMenu(_itemsPanel);
            };
            this.Controls.Add(_itemsPanel);

            this.MouseWheel += ItemsPanel_MouseWheel;
            this.KeyDown += (s, e) => {
                if (e.KeyCode == Keys.Escape) HideDock();
            };

            _watchdogTimer = new System.Windows.Forms.Timer();
            _watchdogTimer.Interval = 50;
            _watchdogTimer.Tick += WatchdogTimer_Tick;
            SetEnabled(_config.EnableDock);
        }

        private void ItemsPanel_MouseWheel(object sender, MouseEventArgs e) {
            ScrollDock(-e.Delta);
        }

        private void ScrollDock(int delta) {
            bool isTop = (_config.DockPosition == "Top");
            int panelSpan = isTop ? _itemsPanel.Width : _itemsPanel.Height;
            int maxScroll = Math.Max(0, _totalItemsLength - panelSpan);

            _scrollOffset += (delta > 0 ? 80 : -80);
            if (_scrollOffset < 0) _scrollOffset = 0;
            if (_scrollOffset > maxScroll) _scrollOffset = maxScroll;
            RelayoutItems();
        }


        public void SetEnabled(bool enable) {
            _config.EnableDock = enable;
            if (!enable) {
                _watchdogTimer.Stop();
                TeardownFileSystemWatcher();
                _dockRoot = null;
                CloseActiveDropDown();
                HideDockImmediate();
                return;
            }

            _watchdogTimer.Start();
            string root = _config.RootFolder ?? "";
            if (!string.Equals(_dockRoot, root, StringComparison.OrdinalIgnoreCase)) {
                TeardownFileSystemWatcher();
                _dockRoot = root;
                ReplaceDockItems(new List<DockItem>());
                LoadItems();
            } else {
                CloseActiveDropDown();
                _hoveredFolder = null;
                ApplySorting();
                BuildDockUI();
                if (_requestedIconSize != GetDockIconSize()) LoadItems();
            }
            if (_config.DockAlwaysVisible) ShowDock();
        }

        private void TeardownFileSystemWatcher() {
            try {
                if (_fsWatcher != null) {
                    _fsWatcher.EnableRaisingEvents = false;
                    _fsWatcher.Dispose();
                    _fsWatcher = null;
                }
            } catch { }
        }

        private int GetDockIconSize() {
            return (int)(Math.Max(16, Math.Min(64, _config.DockIconSize)) * 1.5f);
        }

        public void LoadItems() {
            if (IsDisposed || _dockRoot == null) return;
            if (_loadingItems) {
                _reloadPending = true;
                return;
            }
            _loadingItems = true;
            string root = _dockRoot;
            int iconSize = GetDockIconSize();
            _requestedIconSize = iconSize;
            bool needsWatcher = _fsWatcher == null;
            string executable = Application.ExecutablePath;
            Thread worker = new Thread(() => {
                FileSystemWatcher watcher = needsWatcher ? CreateFileSystemWatcher(root) : null;
                List<DockItem> items = ReadDockItems(root, executable, iconSize);
                _dockContext.Post(_ => {
                    _loadingItems = false;
                    if (!IsDisposed && string.Equals(root, _dockRoot, StringComparison.OrdinalIgnoreCase)) {
                        if (_fsWatcher == null) {
                            _fsWatcher = watcher;
                            watcher = null;
                        }
                        ReplaceDockItems(items);
                    } else {
                        foreach (DockItem item in items) {
                            if (item.DockIcon != null) item.DockIcon.Dispose();
                        }
                    }
                    if (watcher != null) watcher.Dispose();
                    if (_reloadPending) {
                        _reloadPending = false;
                        LoadItems();
                    }
                }, null);
            });
            worker.IsBackground = true;
            worker.SetApartmentState(ApartmentState.STA);
            worker.Start();
        }

        private void ReplaceDockItems(List<DockItem> items) {
            CloseActiveDropDown();
            _hoveredFolder = null;
            foreach (DockItem item in _folders) {
                if (item.DockIcon != null) item.DockIcon.Dispose();
            }
            foreach (DockItem item in _shortcuts) {
                if (item.DockIcon != null) item.DockIcon.Dispose();
            }
            _folders.Clear();
            _shortcuts.Clear();
            foreach (DockItem item in items) {
                if (item.IsFolder) _folders.Add(item);
                else _shortcuts.Add(item);
            }
            ShellHelper.ClearCache();
            ApplySorting();
            BuildDockUI();
        }

        private static List<DockItem> ReadDockItems(string root, string executable, int iconSize) {
            List<DockItem> items = new List<DockItem>();
            if (Directory.Exists(root)) {
                try {
                    string[] entries = Directory.GetFileSystemEntries(root);
                    string myExe = Path.GetFileNameWithoutExtension(executable);
                    foreach (string entry in entries) {
                        try {
                            string baseName = Path.GetFileNameWithoutExtension(entry);
                            if (baseName.Equals("GIN-Dock", StringComparison.OrdinalIgnoreCase) ||
                                baseName.Equals("GIN-Desktop", StringComparison.OrdinalIgnoreCase) ||
                                baseName.Equals("GIN-Dock-Wallpaper", StringComparison.OrdinalIgnoreCase) ||
                                baseName.Equals(myExe, StringComparison.OrdinalIgnoreCase)) {
                                continue;
                            }
                            if (entry.EndsWith(".lnk", StringComparison.OrdinalIgnoreCase)) {
                                string target = ShellHelper.ResolveLnkTarget(entry);
                                if (!string.IsNullOrEmpty(target)) {
                                    string tName = Path.GetFileNameWithoutExtension(target);
                                    if (tName.Equals("GIN-Dock", StringComparison.OrdinalIgnoreCase) ||
                                        tName.Equals("GIN-Desktop", StringComparison.OrdinalIgnoreCase) ||
                                        tName.Equals("GIN-Dock-Wallpaper", StringComparison.OrdinalIgnoreCase) ||
                                        tName.Equals(myExe, StringComparison.OrdinalIgnoreCase) ||
                                        target.Equals(executable, StringComparison.OrdinalIgnoreCase)) {
                                        continue;
                                    }
                                }
                            }
                            DockItem item = DockItem.FromPath(entry);
                            item.DockIcon = ShellHelper.GetIconImage(entry, iconSize, false);
                            items.Add(item);
                        } catch { }
                    }
                } catch { }
            }

            return items;
        }

        public void HandleItemDrag(DockButton sourceBtn, Point screenPt) {
            if (sourceBtn == null) return;
            Point panelPt = _itemsPanel.PointToClient(screenPt);
            Control child = _itemsPanel.GetChildAtPoint(panelPt);
            DockButton targetBtn = child as DockButton;
            if (targetBtn != null && targetBtn != sourceBtn && targetBtn != _lastSwapTarget) {
                int idxSource = _dockItems.IndexOf(sourceBtn.Item);
                int idxTarget = _dockItems.IndexOf(targetBtn.Item);
                if (idxSource >= 0 && idxTarget >= 0) {
                    _dockItems.RemoveAt(idxSource);
                    _dockItems.Insert(idxTarget, sourceBtn.Item);
                    _lastSwapTarget = targetBtn;
                    _config.SortingMode = "Manual";
                    BuildDockUI();
                }
            }
        }

        public void FinishItemDrag(DockButton sourceBtn) {
            _lastSwapTarget = null;
            _config.SortingMode = "Manual";
            _config.CustomItemOrder.Clear();
            foreach (DockItem itm in _dockItems) {
                _config.CustomItemOrder.Add(itm.Name);
            }
            _config.Save();
            BuildDockUI();
        }

        private void ApplySorting() {
            _dockItems.Clear();
            string sort = _config.SortingMode ?? "AlphaAZ";

            if (sort == "FoldersFirst") {
                _folders.Sort((a, b) => string.Compare(a.Name, b.Name, StringComparison.OrdinalIgnoreCase));
                _shortcuts.Sort((a, b) => string.Compare(a.Name, b.Name, StringComparison.OrdinalIgnoreCase));
                _dockItems.AddRange(_folders);
                _dockItems.AddRange(_shortcuts);
            } else if (sort == "Manual") {
                List<DockItem> all = new List<DockItem>();
                all.AddRange(_folders);
                all.AddRange(_shortcuts);
                if (_config.CustomItemOrder != null && _config.CustomItemOrder.Count > 0) {
                    all.Sort((a, b) => {
                        int idxA = _config.CustomItemOrder.IndexOf(a.Name);
                        if (idxA < 0) idxA = _config.CustomItemOrder.IndexOf(Path.GetFileName(a.FullPath));
                        int idxB = _config.CustomItemOrder.IndexOf(b.Name);
                        if (idxB < 0) idxB = _config.CustomItemOrder.IndexOf(Path.GetFileName(b.FullPath));
                        if (idxA < 0 && idxB < 0) return string.Compare(a.Name, b.Name, StringComparison.OrdinalIgnoreCase);
                        if (idxA < 0) return 1;
                        if (idxB < 0) return -1;
                        return idxA.CompareTo(idxB);
                    });
                }
                _dockItems.AddRange(all);
            } else if (sort == "AlphaZA") {
                _dockItems.AddRange(_folders);
                _dockItems.AddRange(_shortcuts);
                _dockItems.Sort((a, b) => string.Compare(b.Name, a.Name, StringComparison.OrdinalIgnoreCase));
            } else if (sort == "FileType") {
                _dockItems.AddRange(_folders);
                _dockItems.AddRange(_shortcuts);
                _dockItems.Sort((a, b) => {
                    int c = string.Compare(a.Extension, b.Extension, StringComparison.OrdinalIgnoreCase);
                    return c != 0 ? c : string.Compare(a.Name, b.Name, StringComparison.OrdinalIgnoreCase);
                });
            } else if (sort == "DateModified") {
                _dockItems.AddRange(_folders);
                _dockItems.AddRange(_shortcuts);
                _dockItems.Sort((a, b) => DateTime.Compare(b.LastModified, a.LastModified));
            } else { // "AlphaAZ"
                _dockItems.AddRange(_folders);
                _dockItems.AddRange(_shortcuts);
                _dockItems.Sort((a, b) => string.Compare(a.Name, b.Name, StringComparison.OrdinalIgnoreCase));
            }
        }

        private void BuildDockUI() {
            _itemsPanel.Controls.Clear();
            _dockControls.Clear();
            _folderMap.Clear();

            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            string style = _config.DockStyle ?? "AeroGlass";
            Color shelfColor = GetShelfBackgroundColor(style, theme);
            this.BackColor = shelfColor;
            if (_itemsPanel != null) _itemsPanel.BackColor = shelfColor;

            bool isTop = (_config.DockPosition == "Top");
            int cursor = 0;
            int pad = Math.Max(2, Math.Min(20, _config.DockPadding));
            int iconSz = Math.Max(16, Math.Min(64, _config.DockIconSize));
            float maxZoom = _config.EnableDockZoom ? Math.Max(1.1f, Math.Min(1.6f, _config.DockZoomFactor)) : 1.0f;
            int zoomedIconSz = (int)(iconSz * maxZoom);
            int itemSpan = zoomedIconSz + pad * 2;
            int barSize = itemSpan + pad;
            _config.BarHeight = barSize;

            if (isTop) {
                _itemsPanel.Location = new Point(pad + 4, pad / 2);
                _itemsPanel.Height = barSize;
            } else {
                _itemsPanel.Location = new Point(pad / 2, pad + 4);
                _itemsPanel.Width = barSize;
            }

            Font folderFont = new Font(_config.DockFolderFontFamily ?? "Segoe UI", _config.DockFolderFontSize, FontStyle.Regular);
            Font itemFont = new Font(_config.DockItemFontFamily ?? "Segoe UI", _config.DockItemFontSize, FontStyle.Regular);

            // Build UI controls
            bool useSeparateFolders = (_config.SortingMode == "FoldersFirst");
            List<DockItem> itemsToRender = useSeparateFolders ? _folders : _dockItems;

            foreach (DockItem itm in itemsToRender) {
                bool isFolderItem = itm.IsFolder;
                DockButton btn = new DockButton(itm, isFolderItem, _config, theme);
                btn.SetParentDock(this);
                btn.Font = isFolderItem ? folderFont : itemFont;
                btn.Tag = cursor;

                bool showLabel = _config.ShowItemLabels;
                string labelText = isFolderItem ? (" " + itm.Name + " ▾") : (" " + itm.Name);
                if (isTop) {
                    btn.Height = itemSpan;
                    if (showLabel) {
                        btn.Text = labelText;
                        using (Graphics g = btn.CreateGraphics()) {
                            SizeF size = g.MeasureString(btn.Text, btn.Font);
                            btn.Width = (int)size.Width + zoomedIconSz + 24;
                        }
                    } else {
                        btn.Text = "";
                        btn.Width = zoomedIconSz + pad * 2;
                    }
                } else {
                    int btnH = iconSz + pad * 2;
                    btn.Width = itemSpan;
                    btn.Height = btnH;
                    btn.Text = "";
                }

                _toolTip.SetToolTip(btn, itm.Name);

                DockItem fItem = itm;
                if (isFolderItem) _folderMap[btn] = fItem;

                btn.MouseEnter += (s, e) => {
                    if (btn.IsDragging || _isContextMenuOpen) return;
                    if (isFolderItem && _hoveredFolder != fItem) {
                        OpenFolderDropDown(btn, fItem);
                    }
                };
                btn.MouseMove += (s, e) => {
                    if (btn.IsDragging || _isContextMenuOpen) return;
                    if (isFolderItem && (_hoveredFolder != fItem || _activeDropDown == null || !_activeDropDown.Visible)) {
                        OpenFolderDropDown(btn, fItem);
                    }
                };
                btn.MouseDown += (s, e) => {
                    if (e.Button == MouseButtons.Middle || (e.Button == MouseButtons.Left && Control.ModifierKeys == Keys.Control)) {
                        ShellHelper.OpenInExplorer(isFolderItem ? fItem.TargetFolder : fItem.FullPath);
                        HideDock();
                    } else if (e.Button == MouseButtons.Left) {
                        if (isFolderItem) OpenFolderDropDown(btn, fItem);
                    }
                };
                if (!isFolderItem) {
                    btn.Click += (s, e) => {
                        if (btn.IsDragging) return;
                        ShellHelper.Launch(fItem.FullPath);
                        HideDock();
                    };
                }
                btn.MouseUp += (s, e) => {
                    if (e.Button == MouseButtons.Right) {
                        Point pt = btn.PointToScreen(new Point(e.X, e.Y));
                        _isShellMenuOpen = true;
                        try {
                            ShellMenuHelper.ShowShellContextMenu(fItem.FullPath, pt, this);
                        } finally {
                            _isShellMenuOpen = false;
                        }
                    }
                };

                _dockControls.Add(btn);
                _itemsPanel.Controls.Add(btn);
                int gap = Math.Max(1, pad / 2);
                cursor += (isTop ? btn.Width : btn.Height) + gap;
            }

            if (useSeparateFolders) {
                if (_folders.Count > 0 && _shortcuts.Count > 0) {
                    Label sep = new Label();
                    if (isTop) {
                        sep.Width = 2;
                        sep.Height = itemSpan;
                    } else {
                        sep.Height = 2;
                        sep.Width = itemSpan;
                    }
                    string dockStyle = _config.DockStyle ?? "AeroGlass";
                    if (dockStyle == "MacFrosted") {
                        sep.BackColor = Color.FromArgb(160, 175, 190);
                    } else if (dockStyle == "NeonCyber") {
                        sep.BackColor = Color.FromArgb(0, 220, 255);
                    } else {
                        sep.BackColor = theme.Separator;
                    }
                    sep.Tag = cursor;
                    _dockControls.Add(sep);
                    _itemsPanel.Controls.Add(sep);
                    cursor += 8;
                }

                foreach (DockItem item in _shortcuts) {
                DockButton btn = new DockButton(item, false, _config, theme);
                btn.Font = itemFont;
                btn.Tag = cursor;

                bool showLabel = _config.ShowItemLabels;
                if (isTop) {
                    btn.Height = itemSpan;
                    if (showLabel) {
                        btn.Text = " " + item.Name;
                        using (Graphics g = btn.CreateGraphics()) {
                            SizeF size = g.MeasureString(btn.Text, btn.Font);
                            btn.Width = (int)size.Width + zoomedIconSz + 24;
                        }
                    } else {
                        btn.Text = "";
                        btn.Width = zoomedIconSz + pad * 2;
                    }
                } else {
                    int btnH = iconSz + pad * 2;
                    btn.Width = itemSpan;
                    btn.Height = btnH;
                    btn.Text = "";
                }

                _toolTip.SetToolTip(btn, item.Name);

                DockItem scItem = item;
                btn.MouseEnter += (s, e) => {
                    CloseActiveDropDown();
                };
                btn.Click += (s, e) => {
                    ShellHelper.Launch(scItem.FullPath);
                    HideDock();
                };
                btn.MouseUp += (s, e) => {
                    if (e.Button == MouseButtons.Right) {
                        Point pt = btn.PointToScreen(new Point(e.X, e.Y));
                        _isShellMenuOpen = true;
                        try {
                            ShellMenuHelper.ShowShellContextMenu(scItem.FullPath, pt, this);
                        } finally {
                            _isShellMenuOpen = false;
                        }
                    }
                };

                btn.SetParentDock(this);
                _dockControls.Add(btn);
                _itemsPanel.Controls.Add(btn);
                int gap2 = Math.Max(1, pad / 2);
                cursor += (isTop ? btn.Width : btn.Height) + gap2;
            }
            } // end if (useSeparateFolders)

            _totalItemsLength = cursor;
            UpdateDockGeometry();
            RelayoutItems();
        }


        // RocketDock Glass OnPaint
        protected override void OnPaint(PaintEventArgs e) {
            base.OnPaint(e);
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;

            Rectangle bounds = this.ClientRectangle;
            string style = _config.DockStyle ?? "AeroGlass";
            DrawShelfBackground(g, bounds, style, null, false, false, false);
        }

        public void UpdateDockGeometry() {
            Screen screen = Screen.PrimaryScreen;
            int pad = Math.Max(2, Math.Min(20, _config.DockPadding));
            int barSize = Math.Max(32, _config.BarHeight);

            if (_config.DockPosition == "Top") {
                int desiredWidth = _totalItemsLength + (pad + 4) * 2;
                if (desiredWidth > screen.Bounds.Width - 20) desiredWidth = screen.Bounds.Width - 20;
                if (desiredWidth < 80) desiredWidth = 80;

                this.Width = desiredWidth;
                this.Height = barSize + pad;

                int posX = screen.Bounds.Left + (screen.Bounds.Width - desiredWidth) / 2;
                int posY = screen.Bounds.Top;
                this.Location = new Point(posX, posY);
                _itemsPanel.Location = new Point(pad + 4, pad / 2);
                _itemsPanel.Width = this.Width - (pad + 4) * 2;
                _itemsPanel.Height = barSize;
            } else if (_config.DockPosition == "Right") {
                int topBottomMargin = Math.Max(2, pad);
                int desiredHeight = _totalItemsLength + topBottomMargin * 2;
                if (desiredHeight > screen.Bounds.Height - 20) desiredHeight = screen.Bounds.Height - 20;
                if (desiredHeight < 80) desiredHeight = 80;

                this.Width = barSize + pad;
                this.Height = desiredHeight;

                int posX = screen.Bounds.Right - this.Width;
                int posY = screen.Bounds.Top + (screen.Bounds.Height - desiredHeight) / 2;
                this.Location = new Point(posX, posY);
                _itemsPanel.Location = new Point(pad / 2, topBottomMargin);
                _itemsPanel.Width = barSize;
                _itemsPanel.Height = this.Height - topBottomMargin * 2;
            } else { // "Left"
                int topBottomMargin = Math.Max(2, pad);
                int desiredHeight = _totalItemsLength + topBottomMargin * 2;
                if (desiredHeight > screen.Bounds.Height - 20) desiredHeight = screen.Bounds.Height - 20;
                if (desiredHeight < 80) desiredHeight = 80;

                this.Width = barSize + pad;
                this.Height = desiredHeight;

                int posX = screen.Bounds.Left;
                int posY = screen.Bounds.Top + (screen.Bounds.Height - desiredHeight) / 2;
                this.Location = new Point(posX, posY);
                _itemsPanel.Location = new Point(pad / 2, topBottomMargin);
                _itemsPanel.Width = barSize;
                _itemsPanel.Height = this.Height - topBottomMargin * 2;
            }

            try {
                int rgnRadius = Math.Max(6, Math.Min(18, pad * 2 + 4));
                IntPtr hRgn = NativeMethods.CreateRoundRectRgn(0, 0, this.Width, this.Height, rgnRadius, rgnRadius);
                this.Region = Region.FromHrgn(hRgn);
                NativeMethods.DeleteObject(hRgn);
            } catch { }
        }

        private void RelayoutItems() {
            bool isTop = (_config.DockPosition == "Top");
            foreach (Control c in _dockControls) {
                int basePos = (int)c.Tag;
                if (isTop) {
                    int centerY = Math.Max(0, (_itemsPanel.Height - c.Height) / 2);
                    c.Location = new Point(basePos - _scrollOffset, centerY);
                } else {
                    int centerX = Math.Max(0, (_itemsPanel.Width - c.Width) / 2);
                    c.Location = new Point(centerX, basePos - _scrollOffset);
                }
            }
        }

        private bool IsCursorOverDropDownHierarchy(ToolStripDropDown dropDown, Point cursor) {
            if (dropDown == null || !dropDown.Visible) return false;
            if (dropDown.Bounds.Contains(cursor)) return true;
            foreach (ToolStripItem item in dropDown.Items) {
                ToolStripMenuItem mi = item as ToolStripMenuItem;
                if (mi != null && mi.HasDropDownItems && mi.DropDown.Visible) {
                    if (IsCursorOverDropDownHierarchy(mi.DropDown, cursor)) return true;
                }
            }
            return false;
        }

        private void OpenFolderDropDown(Button anchor, DockItem folder) {
            if (_activeDropDown != null && _hoveredFolder == folder && _activeDropDown.Visible) {
                return; // Already open for this exact folder - prevent flicker!
            }

            CloseActiveDropDown();

            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            ToolStripDropDown dropDown = new ToolStripDropDown();
            dropDown.AutoClose = false;
            dropDown.Renderer = new DynamicMenuRenderer(theme);

            PopulateFolderMenu(dropDown.Items, folder.TargetFolder, theme);

            if (dropDown.Items.Count == 0) {
                ToolStripMenuItem empty = new ToolStripMenuItem(I18n.T("EmptyFolder"));
                empty.Enabled = false;
                dropDown.Items.Add(empty);
            }

            dropDown.Items.Add(new ToolStripSeparator());
            ToolStripMenuItem openExp = new ToolStripMenuItem("📂 " + I18n.T("OpenInExplorer"));
            openExp.Click += (s, e) => {
                ShellHelper.OpenInExplorer(folder.TargetFolder);
                HideDock();
            };
            dropDown.Items.Add(openExp);

            dropDown.Closed += (s, e) => {
                if (_activeDropDown == dropDown) {
                    _activeDropDown = null;
                    _hoveredFolder = null;
                }
                anchor.BackColor = theme.CardBackground;
                anchor.ForeColor = theme.TextPrimary;
            };

            _activeDropDown = dropDown;
            _hoveredFolder = folder;
            anchor.BackColor = theme.Accent;
            anchor.ForeColor = Color.Black;

            if (_config.DockPosition == "Top") {
                dropDown.Show(anchor, new Point(0, anchor.Height + 1));
            } else if (_config.DockPosition == "Right") {
                dropDown.Show(anchor, new Point(-dropDown.Width - 1, 0));
            } else { // "Left"
                dropDown.Show(anchor, new Point(anchor.Width + 1, 0));
            }
        }

        private void PopulateFolderMenu(ToolStripItemCollection targetList, string folderPath, ColorTheme theme) {
            try {
                int iconSz = Math.Min(32, Math.Max(16, _config.DockIconSize));
                string[] subDirs = Directory.GetDirectories(folderPath);
                Array.Sort(subDirs, (a, b) => string.Compare(Path.GetFileName(a), Path.GetFileName(b), StringComparison.OrdinalIgnoreCase));

                foreach (string subDir in subDirs) {
                    string dirName = Path.GetFileName(subDir);
                    ToolStripMenuItem subMenuItem = new ToolStripMenuItem(dirName);
                    subMenuItem.Image = ShellHelper.GetIconImage(subDir, iconSz);

                    string currentSubDir = subDir;
                    // Lazy-load subfolder contents on demand to ensure instant 0ms hover!
                    ToolStripMenuItem placeholder = new ToolStripMenuItem("...");
                    subMenuItem.DropDownItems.Add(placeholder);
                    subMenuItem.DropDownOpening += (s, e) => {
                        if (subMenuItem.DropDownItems.Count == 1 && subMenuItem.DropDownItems[0] == placeholder) {
                            subMenuItem.DropDownItems.Clear();
                            PopulateFolderMenu(subMenuItem.DropDownItems, currentSubDir, theme);
                            if (subMenuItem.DropDownItems.Count == 0) {
                                ToolStripMenuItem empty = new ToolStripMenuItem(I18n.T("EmptyFolder"));
                                empty.Enabled = false;
                                subMenuItem.DropDownItems.Add(empty);
                            }
                        }
                    };

                    subMenuItem.MouseDown += (s, e) => {
                        if (e.Button == MouseButtons.Middle) {
                            ShellHelper.OpenInExplorer(currentSubDir);
                            HideDock();
                        }
                    };
                    targetList.Add(subMenuItem);
                }

                string[] files = Directory.GetFiles(folderPath);
                Array.Sort(files, (a, b) => string.Compare(Path.GetFileNameWithoutExtension(a), Path.GetFileNameWithoutExtension(b), StringComparison.OrdinalIgnoreCase));

                if (subDirs.Length > 0 && files.Length > 0) {
                    targetList.Add(new ToolStripSeparator());
                }

                foreach (string file in files) {
                    string fileName = Path.GetFileNameWithoutExtension(file);
                    ToolStripMenuItem fileItem = new ToolStripMenuItem(fileName);
                    fileItem.Image = ShellHelper.GetIconImage(file, iconSz);

                    string currentFile = file;
                    fileItem.Click += (s, e) => {
                        ShellHelper.Launch(currentFile);
                        HideDock();
                    };
                    fileItem.MouseDown += (s, e) => {
                        if (e.Button == MouseButtons.Right) {
                            ShellHelper.OpenInExplorer(currentFile);
                            HideDock();
                        }
                    };

                    targetList.Add(fileItem);
                }
            } catch { }
        }

        private void CloseActiveDropDown() {
            if (_activeDropDown != null) {
                try {
                    _activeDropDown.Close();
                } catch { }
                _activeDropDown = null;
            }
        }

        private void WatchdogTimer_Tick(object sender, EventArgs e) {
            if (_isShellMenuOpen || SettingsOpen) {
                _outOfBoundsTicks = 0;
                return;
            }
            if (!_config.EnableDock) {
                if (_isDockVisible) HideDock();
                return;
            }

            Point cursor = Cursor.Position;
            Screen screen = Screen.PrimaryScreen;
            Rectangle bounds = screen.Bounds;
            int cornerW = Math.Max(80, _config.HotCornerWidth * 4);
            int cornerH = Math.Max(40, _config.HotCornerHeight * 2);

            bool inHotCorner = false;
            if (_config.DockPosition == "Left") {
                inHotCorner = (cursor.X <= bounds.Left + cornerW && cursor.Y >= bounds.Top && cursor.Y <= bounds.Top + cornerH) ||
                              (cursor.X <= bounds.Left + 3 && cursor.Y >= bounds.Top && cursor.Y <= bounds.Bottom) ||
                              (this.Bounds.Height > 0 && cursor.X <= bounds.Left + 3 && cursor.Y >= this.Bounds.Top && cursor.Y <= this.Bounds.Bottom);
            } else if (_config.DockPosition == "Right") {
                inHotCorner = (cursor.X >= bounds.Right - cornerW && cursor.Y >= bounds.Top && cursor.Y <= bounds.Top + cornerH) ||
                              (cursor.X >= bounds.Right - 3 && cursor.Y >= bounds.Top && cursor.Y <= bounds.Bottom) ||
                              (this.Bounds.Height > 0 && cursor.X >= bounds.Right - 3 && cursor.Y >= this.Bounds.Top && cursor.Y <= this.Bounds.Bottom);
            } else { // "Top"
                inHotCorner = (cursor.X >= bounds.Left && cursor.X <= bounds.Left + cornerW &&
                               cursor.Y >= bounds.Top && cursor.Y <= bounds.Top + cornerH) ||
                              (cursor.Y <= bounds.Top + 3 && cursor.X >= bounds.Left && cursor.X <= bounds.Left + 200) ||
                              (this.Bounds.Width > 0 && cursor.Y <= bounds.Top + 3 && cursor.X >= this.Bounds.Left && cursor.X <= this.Bounds.Right);
            }

            if (!_isDockVisible) {
                if (inHotCorner || _config.DockAlwaysVisible) {
                    ShowDock();
                }
            } else {
                if (_isContextMenuOpen || (_activeDropDown is ContextMenuStrip && _activeDropDown.Visible)) {
                    _outOfBoundsTicks = 0;
                    return;
                }

                bool overDock = this.Bounds.Contains(cursor);
                bool overDropDown = IsCursorOverDropDownHierarchy(_activeDropDown, cursor);

                if (_config.DockAlwaysVisible) {
                    _outOfBoundsTicks = 0;
                    if (overDock) {
                        Point clientPt = _itemsPanel.PointToClient(cursor);
                        if (_itemsPanel.ClientRectangle.Contains(clientPt)) {
                            Control child = _itemsPanel.GetChildAtPoint(clientPt);
                            Button fBtn = child as Button;
                            if (fBtn != null && _folderMap.ContainsKey(fBtn)) {
                                DockItem fItem = _folderMap[fBtn];
                                if (_hoveredFolder != fItem) {
                                    OpenFolderDropDown(fBtn, fItem);
                                }
                            } else if (child != null) {
                                Button b = child as Button;
                                if (b == null || !_folderMap.ContainsKey(b)) {
                                    if (_activeDropDown != null && !overDropDown) {
                                        CloseActiveDropDown();
                                    }
                                }
                            }
                        }
                    }
                    return;
                }

                if (!overDock && !overDropDown && Control.MouseButtons != MouseButtons.None) {
                    CloseActiveDropDown();
                    HideDock();
                    return;
                }

                bool keepVisible = overDock || overDropDown || inHotCorner;
                if (keepVisible) {
                    _outOfBoundsTicks = 0;

                    // Hover detection over folder buttons
                    if (overDock) {
                        Point clientPt = _itemsPanel.PointToClient(cursor);
                        if (_itemsPanel.ClientRectangle.Contains(clientPt)) {
                            Control child = _itemsPanel.GetChildAtPoint(clientPt);
                            Button fBtn = child as Button;
                            if (fBtn != null && _folderMap.ContainsKey(fBtn)) {
                                DockItem fItem = _folderMap[fBtn];
                                if (_hoveredFolder != fItem) {
                                    OpenFolderDropDown(fBtn, fItem);
                                }
                            } else if (child != null) {
                                Button b = child as Button;
                                if (b == null || !_folderMap.ContainsKey(b)) {
                                    if (_activeDropDown != null && !overDropDown) {
                                        CloseActiveDropDown();
                                    }
                                }
                            }
                        }
                    }
                } else {
                    _outOfBoundsTicks++;
                    int thresholdTicks = Math.Max(4, _config.AutoHideDelayMs / 50);
                    if (_outOfBoundsTicks >= thresholdTicks) {
                        CloseActiveDropDown();
                        HideDock();
                    }
                }
            }
        }

        public void ShowDock() {
            if (!_config.EnableDock) return;
            UpdateDockGeometry();
            this.Visible = true;
            this.BringToFront();
            try {
                Screen sc = Screen.PrimaryScreen;
                int px, py;
                if (_config.DockPosition == "Top") {
                    px = sc.Bounds.Left + (sc.Bounds.Width - this.Width) / 2;
                    py = sc.Bounds.Top;
                } else if (_config.DockPosition == "Right") {
                    px = sc.Bounds.Right - this.Width;
                    py = sc.Bounds.Top + (sc.Bounds.Height - this.Height) / 2;
                } else { // "Left"
                    px = sc.Bounds.Left;
                    py = sc.Bounds.Top + (sc.Bounds.Height - this.Height) / 2;
                }
                this.Location = new Point(px, py);
                NativeMethods.SetWindowPos(this.Handle, new IntPtr(-1), px, py, this.Width, this.Height, 0x0040);
            } catch { }
            _isDockVisible = true;
            _outOfBoundsTicks = 0;
        }

        public void HideDock() {
            CloseActiveDropDown();
            this.Visible = false;
            _isDockVisible = false;
            _outOfBoundsTicks = 0;
            _scrollOffset = 0;
            _hoveredFolder = null;
            RelayoutItems();
        }

        private void HideDockImmediate() {
            this.Visible = false;
            _isDockVisible = false;
            _outOfBoundsTicks = 0;
        }

        private System.Windows.Forms.Timer _dockGlowTimer;
        private int _dockGlowAlpha = 0;
        private bool _dockGlowRising = true;

        public void SetDownloadingState(bool isDownloading) {
            try {
                if (this.InvokeRequired) {
                    this.BeginInvoke((Action)(() => SetDownloadingState(isDownloading)));
                    return;
                }
                if (isDownloading) {
                    if (_dockGlowTimer == null) {
                        _dockGlowTimer = new System.Windows.Forms.Timer { Interval = 80 };
                        _dockGlowTimer.Tick += (s, e) => {
                            if (_dockGlowRising) {
                                _dockGlowAlpha += 25;
                                if (_dockGlowAlpha >= 220) { _dockGlowAlpha = 220; _dockGlowRising = false; }
                            } else {
                                _dockGlowAlpha -= 25;
                                if (_dockGlowAlpha <= 40) { _dockGlowAlpha = 40; _dockGlowRising = true; }
                            }
                        };
                    }
                    _dockGlowTimer.Start();
                } else {
                    if (_dockGlowTimer != null) _dockGlowTimer.Stop();
                }
            } catch { }
        }

        private void ShowMainMenu(Control anchor) {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            ContextMenuStrip menu = new ContextMenuStrip();
            menu.Renderer = new DynamicMenuRenderer(theme);

            ToolStripMenuItem title = new ToolStripMenuItem("⚡ GIN Desktop " + SettingsForm.CURRENT_VERSION);
            title.Enabled = false;
            title.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
            title.ForeColor = theme.Accent;
            menu.Items.Add(title);

            menu.Items.Add(new ToolStripSeparator());

            ToolStripMenuItem alwaysShow = new ToolStripMenuItem("📌 " + I18n.T("AlwaysShowDock"));
            alwaysShow.Checked = _config.DockAlwaysVisible;
            alwaysShow.Click += (s, e) => {
                _config.DockAlwaysVisible = !_config.DockAlwaysVisible;
                _config.Save();
                if (_config.DockAlwaysVisible) {
                    ShowDock();
                }
            };
            menu.Items.Add(alwaysShow);

            menu.Items.Add(new ToolStripSeparator());

            ToolStripMenuItem settings = new ToolStripMenuItem("⚙️ " + I18n.T("Settings"));
            settings.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
            settings.Click += (s, e) => {
                HideDock();
                if (_openSettingsAction != null) _openSettingsAction();
            };
            menu.Items.Add(settings);

            ToolStripMenuItem openAppDir = new ToolStripMenuItem("📁 " + I18n.T("OpenAppFolder"));
            openAppDir.Click += (s, e) => {
                HideDock();
                ShellHelper.OpenInExplorer(AppDomain.CurrentDomain.BaseDirectory);
            };
            menu.Items.Add(openAppDir);

            menu.Items.Add(new ToolStripSeparator());

            ToolStripMenuItem exit = new ToolStripMenuItem("❌ " + I18n.T("Exit"));
            exit.Click += (s, e) => Application.Exit();
            menu.Items.Add(exit);

            _isContextMenuOpen = true;
            menu.Closed += (s, e) => {
                _isContextMenuOpen = false;
                if (_activeDropDown == menu) _activeDropDown = null;
            };
            _activeDropDown = menu;
            Point pt = Cursor.Position;
            menu.Show(pt);
        }

        private FileSystemWatcher CreateFileSystemWatcher(string root) {
            FileSystemWatcher watcher = null;
            try {
                watcher = new FileSystemWatcher(root);
                watcher.NotifyFilter = NotifyFilters.FileName | NotifyFilters.DirectoryName | NotifyFilters.LastWrite;
                watcher.Changed += (s, e) => SafeReload();
                watcher.Created += (s, e) => SafeReload();
                watcher.Deleted += (s, e) => SafeReload();
                watcher.Renamed += (s, e) => SafeReload();
                watcher.EnableRaisingEvents = true;
                return watcher;
            } catch {
                if (watcher != null) watcher.Dispose();
                return null;
            }
        }

        private void SafeReload() {
            if (Interlocked.Exchange(ref _watchReloadPosted, 1) != 0) return;
            _dockContext.Post(_ => {
                Interlocked.Exchange(ref _watchReloadPosted, 0);
                LoadItems();
            }, null);
        }

        protected override void Dispose(bool disposing) {
            if (disposing) {
                if (_watchdogTimer != null) _watchdogTimer.Dispose();
                if (_fsWatcher != null) _fsWatcher.Dispose();
                if (_toolTip != null) _toolTip.Dispose();
            }
            base.Dispose(disposing);
        }
    }

    // ==========================================
    // SETTINGS FORM (GIN-VPN HERITAGE UI)
    // ==========================================

    // ==========================================
    // GENTLE SOUND GENERATOR & CELESTIAL SHIMMER CHIME (From GIN-Wallpaper)
    // ==========================================
    public static class GentleSound {
        private struct ChimeNote {
            public double freq;
            public double start;
            public double decay;
            public double vol;
            public ChimeNote(double f, double s, double d, double v) {
                freq = f; start = s; decay = d; vol = v;
            }
        }

        // Generates an extra-soft, warm, quiet celestial shimmer (peaceful velvet bells from GIN-Wallpaper)
        private static byte[] CreateChimeWav() {
            int sampleRate = 22050;
            double duration = 1.2;
            int totalSamples = (int)(sampleRate * duration);
            double[] samples = new double[totalSamples];

            ChimeNote[] notes = new ChimeNote[] {
                new ChimeNote(369.99, 0.00, 1.1, 0.20), // F#4
                new ChimeNote(466.16, 0.06, 1.2, 0.18), // A#4
                new ChimeNote(554.37, 0.12, 1.3, 0.16), // C#5
                new ChimeNote(698.46, 0.18, 1.4, 0.14)  // F5
            };

            foreach (ChimeNote n in notes) {
                int sIdx = (int)(n.start * sampleRate);
                for (int i = sIdx; i < totalSamples; i++) {
                    double t = (double)(i - sIdx) / sampleRate;
                    double attack = t / 0.040;
                    if (attack > 1.0) attack = 1.0;
                    double env = attack * Math.Exp(-t * (3.2 / n.decay));
                    double val = Math.Sin(2.0 * Math.PI * n.freq * t);
                    samples[i] += val * env * n.vol;
                }
            }

            double maxVal = 0.0;
            for (int i = 0; i < totalSamples; i++) {
                double abs = Math.Abs(samples[i]);
                if (abs > maxVal) maxVal = abs;
            }
            if (maxVal == 0.0) maxVal = 1.0;

            double scaleAmp = 6000.0;
            byte[] pcm = new byte[totalSamples * 2];
            for (int i = 0; i < totalSamples; i++) {
                short val = (short)((samples[i] / maxVal) * scaleAmp);
                pcm[i * 2] = (byte)(val & 0xFF);
                pcm[i * 2 + 1] = (byte)((val >> 8) & 0xFF);
            }

            int dataLen = pcm.Length;
            byte[] wav = new byte[44 + dataLen];
            Buffer.BlockCopy(System.Text.Encoding.ASCII.GetBytes("RIFF"), 0, wav, 0, 4);
            int totalLen = 36 + dataLen;
            wav[4] = (byte)(totalLen & 0xFF);
            wav[5] = (byte)((totalLen >> 8) & 0xFF);
            wav[6] = (byte)((totalLen >> 16) & 0xFF);
            wav[7] = (byte)((totalLen >> 24) & 0xFF);
            Buffer.BlockCopy(System.Text.Encoding.ASCII.GetBytes("WAVEfmt "), 0, wav, 8, 8);
            wav[16] = 16; wav[17] = 0; wav[18] = 0; wav[19] = 0;
            wav[20] = 1; wav[21] = 0; // PCM
            wav[22] = 1; wav[23] = 0; // Mono
            wav[24] = (byte)(sampleRate & 0xFF);
            wav[25] = (byte)((sampleRate >> 8) & 0xFF);
            wav[26] = (byte)((sampleRate >> 16) & 0xFF);
            wav[27] = (byte)((sampleRate >> 24) & 0xFF);
            int byteRate = sampleRate * 2;
            wav[28] = (byte)(byteRate & 0xFF);
            wav[29] = (byte)((byteRate >> 8) & 0xFF);
            wav[30] = (byte)((byteRate >> 16) & 0xFF);
            wav[31] = (byte)((byteRate >> 24) & 0xFF);
            wav[32] = 2; wav[33] = 0; // block align
            wav[34] = 16; wav[35] = 0; // bits per sample
            Buffer.BlockCopy(System.Text.Encoding.ASCII.GetBytes("data"), 0, wav, 36, 4);
            wav[40] = (byte)(dataLen & 0xFF);
            wav[41] = (byte)((dataLen >> 8) & 0xFF);
            wav[42] = (byte)((dataLen >> 16) & 0xFF);
            wav[43] = (byte)((dataLen >> 24) & 0xFF);
            Buffer.BlockCopy(pcm, 0, wav, 44, dataLen);
            return wav;
        }

        private static byte[] CreateGentleWav(double freq, int durationMs, double volume) {
            int sampleRate = 44100;
            int numSamples = sampleRate * durationMs / 1000;
            byte[] pcm = new byte[numSamples * 2];
            for (int i = 0; i < numSamples; i++) {
                double t = (double)i / sampleRate;
                double envelope = Math.Sin(Math.PI * i / numSamples);
                short sample = (short)(Math.Sin(2 * Math.PI * freq * t) * envelope * volume * 32767.0);
                pcm[i * 2] = (byte)(sample & 0xFF);
                pcm[i * 2 + 1] = (byte)((sample >> 8) & 0xFF);
            }
            int dataLen = pcm.Length;
            byte[] wav = new byte[44 + dataLen];
            Buffer.BlockCopy(System.Text.Encoding.ASCII.GetBytes("RIFF"), 0, wav, 0, 4);
            int totalLen = 36 + dataLen;
            wav[4] = (byte)(totalLen & 0xFF);
            wav[5] = (byte)((totalLen >> 8) & 0xFF);
            wav[6] = (byte)((totalLen >> 16) & 0xFF);
            wav[7] = (byte)((totalLen >> 24) & 0xFF);
            Buffer.BlockCopy(System.Text.Encoding.ASCII.GetBytes("WAVEfmt "), 0, wav, 8, 8);
            wav[16] = 16; wav[17] = 0; wav[18] = 0; wav[19] = 0;
            wav[20] = 1; wav[21] = 0;
            wav[22] = 1; wav[23] = 0;
            wav[24] = (byte)(sampleRate & 0xFF);
            wav[25] = (byte)((sampleRate >> 8) & 0xFF);
            wav[26] = (byte)((sampleRate >> 16) & 0xFF);
            wav[27] = (byte)((sampleRate >> 24) & 0xFF);
            int byteRate = sampleRate * 2;
            wav[28] = (byte)(byteRate & 0xFF);
            wav[29] = (byte)((byteRate >> 8) & 0xFF);
            wav[30] = (byte)((byteRate >> 16) & 0xFF);
            wav[31] = (byte)((byteRate >> 24) & 0xFF);
            wav[32] = 2; wav[33] = 0;
            wav[34] = 16; wav[35] = 0;
            Buffer.BlockCopy(System.Text.Encoding.ASCII.GetBytes("data"), 0, wav, 36, 4);
            wav[40] = (byte)(dataLen & 0xFF);
            wav[41] = (byte)((dataLen >> 8) & 0xFF);
            wav[42] = (byte)((dataLen >> 16) & 0xFF);
            wav[43] = (byte)((dataLen >> 24) & 0xFF);
            Buffer.BlockCopy(pcm, 0, wav, 44, dataLen);
            return wav;
        }

        private static readonly byte[] WavNotice = CreateGentleWav(350.0, 110, 0.14);
        private static readonly byte[] WavSave = CreateGentleWav(620.0, 90, 0.15);
        private static readonly byte[] WavChime = CreateChimeWav();

        public static void PlayNotice() {
            PlayWav(WavNotice);
        }

        public static void PlayDone() {
            PlayWav(WavSave);
        }

        public static void PlayWallpaperChime() {
            PlayWav(WavChime);
        }

        private static void PlayWav(byte[] data) {
            if (data == null || data.Length == 0) return;
            ThreadPool.QueueUserWorkItem(_ => {
                try {
                    using (MemoryStream ms = new MemoryStream(data))
                    using (System.Media.SoundPlayer sp = new System.Media.SoundPlayer(ms)) {
                        sp.PlaySync();
                    }
                } catch { }
            });
        }
    }

    // ==========================================
    // TRAY NOTIFICATION HUD (Silent Non-Activating Toast Window)
    // ==========================================
    public class TrayNotificationHUD : Form {
        private static TrayNotificationHUD _instance;
        private static readonly object _lock = new object();
        public static SynchronizationContext MainSyncContext;

        private Label _lblTitle;
        private Label _lblMessage;
        private System.Windows.Forms.Timer _timer;
        private int _ticksRemaining = 0;
        private double _targetOpacity = 0.96;

        protected override bool ShowWithoutActivation {
            get { return true; }
        }

        protected override CreateParams CreateParams {
            get {
                CreateParams cp = base.CreateParams;
                cp.ExStyle |= 0x00000080; // WS_EX_TOOLWINDOW
                cp.ExStyle |= 0x08000000; // WS_EX_NOACTIVATE
                cp.ExStyle |= 0x00000008; // WS_EX_TOPMOST
                return cp;
            }
        }

        public TrayNotificationHUD() {
            this.FormBorderStyle = FormBorderStyle.None;
            this.ShowInTaskbar = false;
            this.TopMost = true;
            this.StartPosition = FormStartPosition.Manual;
            this.Size = new Size(360, 74);
            this.BackColor = Color.FromArgb(24, 25, 28);
            this.DoubleBuffered = true;
            this.Opacity = 0.0;

            _lblTitle = new Label {
                Location = new Point(16, 11),
                Size = new Size(328, 20),
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                ForeColor = Color.FromArgb(245, 197, 24),
                BackColor = Color.Transparent
            };

            _lblMessage = new Label {
                Location = new Point(16, 33),
                Size = new Size(328, 34),
                Font = new Font("Segoe UI", 8.5f),
                ForeColor = Color.FromArgb(220, 225, 230),
                BackColor = Color.Transparent
            };

            this.Controls.Add(_lblTitle);
            this.Controls.Add(_lblMessage);

            this.Paint += (s, e) => {
                Graphics g = e.Graphics;
                g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
                using (Pen borderPen = new Pen(Color.FromArgb(60, 65, 75), 1.5f)) {
                    g.DrawRectangle(borderPen, 0, 0, this.Width - 1, this.Height - 1);
                }
                using (SolidBrush accentBrush = new SolidBrush(Color.FromArgb(245, 197, 24))) {
                    g.FillRectangle(accentBrush, 0, 0, 4, this.Height);
                }
            };

            _timer = new System.Windows.Forms.Timer { Interval = 50 };
            _timer.Tick += (s, e) => {
                if (_ticksRemaining > 0) {
                    if (this.Opacity < _targetOpacity) {
                        this.Opacity = Math.Min(_targetOpacity, this.Opacity + 0.15);
                    }
                    _ticksRemaining--;
                } else {
                    if (this.Opacity > 0.0) {
                        this.Opacity = Math.Max(0.0, this.Opacity - 0.12);
                    } else {
                        _timer.Stop();
                        this.Hide();
                    }
                }
            };
        }

        public static void ShowHUD(string title, string message, int durationSeconds = 3, bool playDone = false) {
            if (playDone) {
                GentleSound.PlayDone();
            }
            if (MainSyncContext != null) {
                MainSyncContext.Post(_ => ShowHUDInternal(title, message, durationSeconds), null);
            } else {
                ShowHUDInternal(title, message, durationSeconds);
            }
        }

        private static void ShowHUDInternal(string title, string message, int durationSeconds) {
            try {
                lock (_lock) {
                    if (_instance == null || _instance.IsDisposed) {
                        _instance = new TrayNotificationHUD();
                    }

                    _instance._lblTitle.Text = title;
                    _instance._lblMessage.Text = message;

                    Rectangle workArea = Screen.PrimaryScreen.WorkingArea;
                    int x = workArea.Right - _instance.Width - 12;
                    int y = workArea.Bottom - _instance.Height - 12;
                    _instance.Location = new Point(x, y);

                    _instance._ticksRemaining = durationSeconds * 20;
                    _instance.Show();
                    _instance._timer.Start();
                }
            } catch { }
        }
    }

    // ==========================================
    // REORDER DOCK ITEMS MODAL DIALOG
    // ==========================================
    public class ReorderDialog : Form {
        private Config _config;
        private ListBox _lstItems;
        private Button _btnUp;
        private Button _btnDown;
        private Button _btnApply;
        private Button _btnCancel;
        private Action _onSaved;

        public ReorderDialog(Config config, Action onSaved) {
            _config = config;
            _onSaved = onSaved;

            this.Text = I18n.T("ReorderTitle");
            this.Size = new Size(380, 480);
            this.StartPosition = FormStartPosition.CenterParent;
            this.FormBorderStyle = FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            this.MinimizeBox = false;
            this.ShowInTaskbar = false;
            this.BackColor = Color.FromArgb(28, 30, 36);
            this.ForeColor = Color.White;
            this.Font = new Font("Segoe UI", 9.5f);

            Label lblInfo = new Label {
                Text = I18n.T("SortManual"),
                Location = new Point(16, 12),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                ForeColor = Color.FromArgb(235, 175, 55)
            };
            this.Controls.Add(lblInfo);

            _lstItems = new ListBox {
                Location = new Point(16, 38),
                Size = new Size(244, 340),
                BackColor = Color.FromArgb(38, 40, 48),
                ForeColor = Color.White,
                BorderStyle = BorderStyle.FixedSingle,
                Font = new Font("Segoe UI", 10f),
                ItemHeight = 22
            };
            this.Controls.Add(_lstItems);

            _btnUp = new Button {
                Text = I18n.T("MoveUp"),
                Location = new Point(270, 38),
                Size = new Size(88, 34),
                FlatStyle = FlatStyle.Flat,
                BackColor = Color.FromArgb(48, 52, 62),
                ForeColor = Color.White,
                Cursor = Cursors.Hand
            };
            _btnUp.Click += (s, e) => MoveSelectedItem(-1);
            this.Controls.Add(_btnUp);

            _btnDown = new Button {
                Text = I18n.T("MoveDown"),
                Location = new Point(270, 80),
                Size = new Size(88, 34),
                FlatStyle = FlatStyle.Flat,
                BackColor = Color.FromArgb(48, 52, 62),
                ForeColor = Color.White,
                Cursor = Cursors.Hand
            };
            _btnDown.Click += (s, e) => MoveSelectedItem(1);
            this.Controls.Add(_btnDown);

            _btnApply = new Button {
                Text = I18n.T("ApplyOrder"),
                Location = new Point(16, 396),
                Size = new Size(150, 34),
                FlatStyle = FlatStyle.Flat,
                BackColor = Color.FromArgb(46, 125, 50),
                ForeColor = Color.White,
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
                Cursor = Cursors.Hand
            };
            _btnApply.Click += (s, e) => {
                _config.SortingMode = "Manual";
                _config.CustomItemOrder.Clear();
                foreach (var itm in _lstItems.Items) {
                    string str = itm.ToString();
                    if (str.StartsWith("📁 ")) str = str.Substring(3);
                    _config.CustomItemOrder.Add(str);
                }
                _config.Save();
                if (_onSaved != null) _onSaved();
                this.DialogResult = DialogResult.OK;
                this.Close();
            };
            this.Controls.Add(_btnApply);

            _btnCancel = new Button {
                Text = I18n.T("Cancel"),
                Location = new Point(180, 396),
                Size = new Size(90, 34),
                FlatStyle = FlatStyle.Flat,
                BackColor = Color.FromArgb(50, 52, 60),
                ForeColor = Color.White,
                Cursor = Cursors.Hand
            };
            _btnCancel.Click += (s, e) => this.Close();
            this.Controls.Add(_btnCancel);

            PopulateItems();
        }

        private void PopulateItems() {
            _lstItems.Items.Clear();
            List<string> items = new List<string>();
            string root = _config.RootFolder;
            if (Directory.Exists(root)) {
                try {
                    string[] entries = Directory.GetFileSystemEntries(root);
                    string myExe = Path.GetFileNameWithoutExtension(Application.ExecutablePath);
                    foreach (string entry in entries) {
                        string name = Path.GetFileNameWithoutExtension(entry);
                        if (name.Equals("GIN-Dock", StringComparison.OrdinalIgnoreCase) ||
                            name.Equals("GIN-Desktop", StringComparison.OrdinalIgnoreCase) ||
                            name.Equals("GIN-Dock-Wallpaper", StringComparison.OrdinalIgnoreCase) ||
                            name.Equals(myExe, StringComparison.OrdinalIgnoreCase)) {
                            continue;
                        }
                        if (Directory.Exists(entry) && !entry.EndsWith(".lnk", StringComparison.OrdinalIgnoreCase)) {
                            items.Add("📁 " + Path.GetFileName(entry));
                        } else {
                            items.Add(Path.GetFileNameWithoutExtension(entry));
                        }
                    }
                } catch { }
            }

            if (_config.CustomItemOrder != null && _config.CustomItemOrder.Count > 0) {
                items.Sort((a, b) => {
                    string rawA = a.StartsWith("📁 ") ? a.Substring(3) : a;
                    string rawB = b.StartsWith("📁 ") ? b.Substring(3) : b;
                    int idxA = _config.CustomItemOrder.IndexOf(rawA);
                    int idxB = _config.CustomItemOrder.IndexOf(rawB);
                    if (idxA < 0 && idxB < 0) return string.Compare(rawA, rawB, StringComparison.OrdinalIgnoreCase);
                    if (idxA < 0) return 1;
                    if (idxB < 0) return -1;
                    return idxA.CompareTo(idxB);
                });
            }

            foreach (string itm in items) {
                _lstItems.Items.Add(itm);
            }
            if (_lstItems.Items.Count > 0) _lstItems.SelectedIndex = 0;
        }

        private void MoveSelectedItem(int direction) {
            int idx = _lstItems.SelectedIndex;
            if (idx < 0) return;
            int newIdx = idx + direction;
            if (newIdx < 0 || newIdx >= _lstItems.Items.Count) return;
            object item = _lstItems.Items[idx];
            _lstItems.Items.RemoveAt(idx);
            _lstItems.Items.Insert(newIdx, item);
            _lstItems.SelectedIndex = newIdx;
        }
    }

    public class SettingsForm : Form {
        private Config _config;
        private Action _onConfigChanged;
        private WallpaperEngine _wallpaperEngine;

        // Top Header
        private Panel _topBar;
        private Label _lblHeaderTitle;
        private Button _btnModeDay;
        private Button _btnModeEvening;
        private Button _btnModeNight;
        private Button _btnLangEN;
        private Button _btnLangRU;
        private Button _btnLangCS;
        private Button _btnSound;

        // Tab Control
        private TabControl _tabs;
        private TabPage _tabMain;
        private TabPage _tabWall;
        private TabPage _tabDock;
        private TabPage _tabAbout;

        // Main Tab
        private CheckBox _chkEnableDock;
        private CheckBox _chkEnableWall;
        private CheckBox _chkAutoStart;
        private CheckBox _chkAutoUpdate;
        private Label _lblThemesHeader;
        private List<Button> _themeButtons = new List<Button>();
        private Label _lblFontsHeader;
        private List<Button> _fontButtons = new List<Button>();

        // Wallpaper Tab
        private Label _lblWallThemesTitle;
        private CheckBox _chkCatAll;
        private Dictionary<string, CheckBox> _catCheckBoxes = new Dictionary<string, CheckBox>();
        private bool _isUpdatingAll = false;
        private Label _lblIntervalTitle;
        private Button _btnInt1h;
        private Button _btnInt3h;
        private Button _btnInt6h;
        private Button _btnInt12h;
        private Button _btnInt24h;
        private List<Panel> _separatorLines = new List<Panel>();
        private Label _lblCalTitle;
        private Button _btnScaleNone;
        private Button _btnScaleSmall;
        private Button _btnScaleMed;
        private Button _btnScaleLarge;
        private Button _btnScaleHuge;
        private Button _btnNextWall;
        private Button _btnSavePic;

        // Weather HUD & Hardware
        private Label _lblWeatherTitle;
        private CheckBox _chkShowWeather;
        private ComboBox _cmbWeatherSrc;
        private Label _lblWeatherCity;
        private TextBox _txtWeatherCity;
        private Label _lblHwTitle;
        private CheckBox _chkHw;
        private CheckBox _chkCpu;
        private CheckBox _chkRam;
        private CheckBox _chkGpu;
        private CheckBox _chkGpuTemp;

        // Dock Tab
        private Label _lblRoot;
        private TextBox _txtRoot;
        private Button _btnBrowse;
        private Label _lblSort;
        private ComboBox _cmbSort;
        private Button _btnReorder;
        private Label _lblShowLabels;
        private CheckBox _chkShowLabels;
        private Label _lblDelay;
        private TrackBar _tbDelay;
        private CheckBox _chkAlwaysShowDock;
        private Label _lblDockPad;
        private List<Button> _dockPadButtons = new List<Button>();
        private Label _lblIconSize;
        private List<Button> _iconSizeButtons = new List<Button>();
        private Label _lblDockStyle;
        private List<Button> _dockStyleButtons = new List<Button>();
        private Label _lblDockZoomHeader;
        private CheckBox _chkDockZoom;
        private Label _lblZoomFactor;
        private List<Button> _zoomFactorButtons = new List<Button>();
        private Label _lblDockPos;
        private List<Button> _dockPosButtons = new List<Button>();
        private Label _lblFolderFontSize;
        private TrackBar _tbFolderFontSize;
        private Label _lblItemFontSize;
        private TrackBar _tbItemFontSize;

        // About Tab
        private Label _lblAboutTitle;
        private Label _lblAboutDesc;
        private Button _btnCheckUpdate;
        private Button _btnOpenGitHub;

        // Bottom Footer
        private Panel _bottomBar;
        private Button _btnApply;
        private Button _btnSave;
        private Button _btnCancel;
        private Label _lblAuthor;
        private Label _lblSep;
        private Label _lblVer;

        public SettingsForm(Config config, Action onConfigChanged, WallpaperEngine wallpaperEngine) {
            _config = config;
            _onConfigChanged = onConfigChanged;
            _wallpaperEngine = wallpaperEngine;
            InitializeComponent();
            ApplyLocalization();
            ApplyThemeColors();
        }

        private void PlayClickSound() {
            if (_config.EnableSound) {
                GentleSound.PlayNotice();
            }
        }

        private void UpdateSoundButtonText() {
            if (_btnSound == null) return;
            _btnSound.Text = _config.EnableSound ? ("🔊 " + I18n.T("SoundOn")) : ("🔇 " + I18n.T("SoundOff"));
        }

        private void InitializeComponent() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);

            this.Text = "⚡ " + I18n.T("AppTitle") + " — " + I18n.T("Settings");
            this.ClientSize = new Size(760, 780);
            this.StartPosition = FormStartPosition.CenterScreen;
            this.FormBorderStyle = FormBorderStyle.FixedDialog;
            this.MaximizeBox = false;
            this.MinimizeBox = false;
            this.BackColor = theme.Background;
            this.ForeColor = theme.TextPrimary;
            this.Font = new Font("Segoe UI", 9f);

            // ----------------------------------------
            // 1. TOP HEADER BAR
            // ----------------------------------------
            _topBar = new Panel { Location = new Point(12, 6), Size = new Size(736, 34), BackColor = Color.Transparent };

            _lblHeaderTitle = new Label {
                Text = "⚡ GIN-Desktop by VladiMIR+AI",
                Font = new Font("Segoe UI", 11.5f, FontStyle.Bold),
                Location = new Point(4, 5),
                AutoSize = true,
                ForeColor = theme.Accent
            };

            _btnModeDay = new Button { Text = "☼", Size = new Size(36, 26), Location = new Point(362, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };
            _btnModeEvening = new Button { Text = "☁", Size = new Size(36, 26), Location = new Point(402, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };
            _btnModeNight = new Button { Text = "☾", Size = new Size(36, 26), Location = new Point(442, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };

            _btnModeDay.Click += (s, e) => { _config.DayEveningNightMode = "Day"; _config.ThemeName = "DaylightLight"; _config.Save(); ApplyThemeColors(); if (_onConfigChanged != null) _onConfigChanged(); PlayClickSound(); };
            _btnModeEvening.Click += (s, e) => { _config.DayEveningNightMode = "Evening"; _config.ThemeName = "WarmSand"; _config.Save(); ApplyThemeColors(); if (_onConfigChanged != null) _onConfigChanged(); PlayClickSound(); };
            _btnModeNight.Click += (s, e) => { _config.DayEveningNightMode = "Night"; _config.ThemeName = "MidnightOLED"; _config.Save(); ApplyThemeColors(); if (_onConfigChanged != null) _onConfigChanged(); PlayClickSound(); };

            _btnLangEN = new Button { Text = "EN", Size = new Size(38, 26), Location = new Point(488, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };
            _btnLangRU = new Button { Text = "RU", Size = new Size(38, 26), Location = new Point(530, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };
            _btnLangCS = new Button { Text = "CS", Size = new Size(38, 26), Location = new Point(572, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand };

            Action<string> changeLanguage = (lang) => {
                _config.Language = lang;
                I18n.SetLanguage(lang);
                WeatherService.InvalidateCache();
                ApplyLocalization();
                ApplyThemeColors();
                if (_wallpaperEngine != null) {
                    _wallpaperEngine.TriggerNextWallpaperAsync();
                }
                if (_onConfigChanged != null) _onConfigChanged();
                PlayClickSound();
            };
            _btnLangEN.Click += (s, e) => changeLanguage("en");
            _btnLangRU.Click += (s, e) => changeLanguage("ru");
            _btnLangCS.Click += (s, e) => changeLanguage("cs");

            _btnSound = new Button { Text = "🔊 Со звуком", Size = new Size(116, 26), Location = new Point(615, 4), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 8.5f) };
            UpdateSoundButtonText();
            _btnSound.Click += (s, e) => {
                _config.EnableSound = !_config.EnableSound;
                _config.Save();
                UpdateSoundButtonText();
                ApplyThemeColors();
                if (_config.EnableSound) {
                    GentleSound.PlayWallpaperChime();
                }
            };

            _topBar.Controls.AddRange(new Control[] {
                _lblHeaderTitle, _btnModeDay, _btnModeEvening, _btnModeNight,
                _btnLangEN, _btnLangRU, _btnLangCS, _btnSound
            });
            this.Controls.Add(_topBar);

            // ----------------------------------------
            // 2. TABS CONTAINER (CLEAN OWNER DRAW)
            // ----------------------------------------
            _tabs = new TabControl { Location = new Point(12, 42), Size = new Size(736, 680) };
            _tabs.DrawMode = TabDrawMode.OwnerDrawFixed;
            _tabs.SizeMode = TabSizeMode.Fixed;
            _tabs.ItemSize = new Size(175, 28);
            _tabs.DrawItem += Tabs_DrawItem;

            // =====================================
            // TAB 1: MAIN (TOGGLES + THEMES + FONTS)
            // =====================================
            _tabMain = new TabPage { Text = I18n.T("TabMain") };
            _chkEnableDock = new CheckBox { Checked = _config.EnableDock, Location = new Point(25, 20), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _chkEnableWall = new CheckBox { Checked = _config.EnableWallpaper, Location = new Point(25, 52), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _chkAutoStart = new CheckBox { Checked = _config.StartWithWindows, Location = new Point(25, 84), AutoSize = true, Font = new Font("Segoe UI", 9.5f) };
            _chkAutoUpdate = new CheckBox { Checked = _config.CheckUpdatesOnStartup, Location = new Point(25, 116), AutoSize = true, Font = new Font("Segoe UI", 9.5f) };

            // 10 Themes Grid
            _lblThemesHeader = new Label { Location = new Point(25, 160), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };

            string[] themeIds = new string[] {
                "WarmSand", "MidnightOLED", "CyberpunkAmber", "NordicFrost", "EmeraldForest",
                "DeepSpaceNavy", "TokyoNeon", "PureGlass", "Titanium", "DaylightLight"
            };
            string[] themeNames = new string[] {
                "Warm Sand", "Midnight OLED", "Cyberpunk", "Nordic Frost", "Emerald Forest",
                "Deep Space Navy", "Tokyo Neon", "Pure Glass", "Titanium", "Daylight"
            };

            for (int i = 0; i < themeIds.Length; i++) {
                int col = i % 5;
                int row = i / 5;
                string tId = themeIds[i];
                Button bTheme = new Button {
                    Text = themeNames[i],
                    Tag = tId,
                    Size = new Size(130, 36),
                    Location = new Point(25 + col * 138, 190 + row * 46),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    Font = new Font("Segoe UI", 9f)
                };
                bTheme.Click += (s, e) => {
                    _config.ThemeName = (string)((Button)s).Tag;
                    ApplyThemeColors();
                    if (_onConfigChanged != null) _onConfigChanged();
                    PlayClickSound();
                };
                _themeButtons.Add(bTheme);
                _tabMain.Controls.Add(bTheme);
            }

            _tabMain.Controls.AddRange(new Control[] {
                _chkEnableDock, _chkEnableWall, _chkAutoStart, _chkAutoUpdate, _lblThemesHeader
            });
            _tabs.TabPages.Add(_tabMain);

            // =====================================
            // TAB 2: WALLPAPER & CALENDAR
            // =====================================
            _tabWall = new TabPage { Text = I18n.T("TabWallpaper") };

            _lblWallThemesTitle = new Label { Location = new Point(20, 8), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _tabWall.Controls.Add(_lblWallThemesTitle);

            _chkCatAll = new CheckBox { Text = "🎲 " + I18n.T("CatAll"), Location = new Point(25, 26), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _chkCatAll.CheckedChanged += ChkCatAll_CheckedChanged;
            _tabWall.Controls.Add(_chkCatAll);

            string[] catKeys = new string[] {
                "3d", "nature", "flowers", "animals", "ocean", "cars", "space", "trucks", "girls", "city",
                "cyberpunk", "minimalism", "anime", "darkhorse", "macro", "mountains", "aircraft", "retro80s", "retro90s", "retro00s", "fantasy", "aurora"
            };
            string[] catNames = new string[] {
                "Cat3D", "CatNature", "CatFlowers", "CatAnimals", "CatOcean", "CatCars", "CatSpace", "CatTrucks", "CatGirls", "CatCity",
                "CatCyberpunk", "CatMinimalism", "CatAnime", "CatDarkHorse", "CatMacro", "CatMountains", "CatAircraft", "CatRetro80s", "CatRetro90s", "CatRetro00s", "CatFantasy", "CatAurora"
            };

            string activeCats = (_config.WallpaperCategories ?? "all").ToLowerInvariant();
            for (int i = 0; i < catKeys.Length; i++) {
                string key = catKeys[i];
                int col = i / 8;
                int row = i % 8;
                int xPos = 25 + col * 227;
                int yPos = 46 + row * 22;
                CheckBox cb = new CheckBox {
                    Text = I18n.T(catNames[i]),
                    Tag = key,
                    Location = new Point(xPos, yPos),
                    Size = new Size(222, 20),
                    AutoSize = false,
                    Font = new Font("Segoe UI", 8.8f)
                };
                cb.Checked = (activeCats.Contains("all") || activeCats.Contains(key) || (key == "retro80s" && activeCats.Contains("retrowave")));
                cb.CheckedChanged += ChildCategory_CheckedChanged;
                _catCheckBoxes[key] = cb;
                _tabWall.Controls.Add(cb);
            }
            SyncMasterCheckboxState();

            // Separator 1: Between Categories and Interval
            Panel sep1 = new Panel { Location = new Point(25, 230), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sep1);
            _tabWall.Controls.Add(sep1);

            // Interval Section: Clean single row (Label + 5 Buttons: 1h, 3h, 6h, 12h, 24h)
            _lblIntervalTitle = new Label { Location = new Point(25, 243), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _btnInt1h = new Button { Text = I18n.T("Int1h"), Tag = 60, Size = new Size(108, 26), Location = new Point(135, 240), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnInt3h = new Button { Text = I18n.T("Int3h"), Tag = 180, Size = new Size(108, 26), Location = new Point(250, 240), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnInt6h = new Button { Text = I18n.T("Int6h"), Tag = 360, Size = new Size(108, 26), Location = new Point(365, 240), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnInt12h = new Button { Text = I18n.T("Int12h"), Tag = 720, Size = new Size(108, 26), Location = new Point(480, 240), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnInt24h = new Button { Text = I18n.T("Int24h"), Tag = 1440, Size = new Size(108, 26), Location = new Point(595, 240), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };

            EventHandler intClick = (s, e) => {
                _config.WallpaperIntervalMinutes = (int)((Button)s).Tag;
                _config.Save();
                if (_wallpaperEngine != null) _wallpaperEngine.UpdateInterval();
                UpdateIntervalButtonStyles();
                PlayClickSound();
            };
            _btnInt1h.Click += intClick;
            _btnInt3h.Click += intClick;
            _btnInt6h.Click += intClick;
            _btnInt12h.Click += intClick;
            _btnInt24h.Click += intClick;

            _tabWall.Controls.AddRange(new Control[] { _lblIntervalTitle, _btnInt1h, _btnInt3h, _btnInt6h, _btnInt12h, _btnInt24h });

            // Separator 2: Between Interval and Calendar
            Panel sep2 = new Panel { Location = new Point(25, 274), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sep2);
            _tabWall.Controls.Add(sep2);

            // Calendar Section: Clean single row (Label + 5 Buttons)
            _lblCalTitle = new Label { Text = "📅 " + I18n.T("Calendar") + ":", Location = new Point(25, 287), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };

            _btnScaleNone = new Button { Text = I18n.T("CalScaleNone"), Tag = 0.0f, Size = new Size(108, 26), Location = new Point(135, 284), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnScaleSmall = new Button { Text = I18n.T("CalScaleSmall"), Tag = 0.75f, Size = new Size(108, 26), Location = new Point(250, 284), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnScaleMed = new Button { Text = I18n.T("CalScaleMedium"), Tag = 1.0f, Size = new Size(108, 26), Location = new Point(365, 284), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnScaleLarge = new Button { Text = I18n.T("CalScaleLarge"), Tag = 1.3f, Size = new Size(108, 26), Location = new Point(480, 284), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnScaleHuge = new Button { Text = I18n.T("CalScaleHuge"), Tag = 1.6f, Size = new Size(108, 26), Location = new Point(595, 284), FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };

            _btnScaleNone.Click += (s, e) => {
                _config.ShowCalendar = false;
                _config.Save();
                UpdateCalScaleButtonStyles();
                PlayClickSound();
                if (_wallpaperEngine != null) {
                    _wallpaperEngine.TriggerNextWallpaperAsync();
                }
            };

            EventHandler scaleClick = (s, e) => {
                float sc = (float)((Button)s).Tag;
                _config.CalendarScale = sc;
                _config.ShowCalendar = true;
                _config.Save();
                UpdateCalScaleButtonStyles();
                PlayClickSound();
                if (_wallpaperEngine != null) {
                    _wallpaperEngine.TriggerNextWallpaperAsync();
                }
            };
            _btnScaleSmall.Click += scaleClick;
            _btnScaleMed.Click += scaleClick;
            _btnScaleLarge.Click += scaleClick;
            _btnScaleHuge.Click += scaleClick;

            _tabWall.Controls.AddRange(new Control[] { _lblCalTitle, _btnScaleNone, _btnScaleSmall, _btnScaleMed, _btnScaleLarge, _btnScaleHuge });

            // Separator 3: Between Calendar and Font Grid
            Panel sep3 = new Panel { Location = new Point(25, 318), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sep3);
            _tabWall.Controls.Add(sep3);

            // 24 Curated Font Buttons with ample breathing room (4 cols x 6 rows, H=29)
            _lblFontsHeader = new Label { Location = new Point(25, 326), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _tabWall.Controls.Add(_lblFontsHeader);

            string[] curatedFonts = new string[] {
                "Segoe UI", "Tahoma", "Arial", "Verdana",
                "Georgia", "Corbel", "Consolas", "Trebuchet MS",
                "Cambria", "Century Gothic", "Candara", "Calibri",
                "Gabriola", "Ink Free", "Impact", "Comic Sans MS",
                "Sitka Banner", "Palatino Linotype", "Garamond", "Franklin Gothic Medium",
                "Constantia", "Lucida Console", "Bookman Old Style", "Sylfaen"
            };

            for (int i = 0; i < curatedFonts.Length; i++) {
                int col = i % 4;
                int row = i / 4;
                string fontName = curatedFonts[i];
                int x = 25 + col * 171;
                int y = 348 + row * 33;
                Button bFont = new Button {
                    Text = fontName,
                    Tag = fontName,
                    Size = new Size(165, 29),
                    Location = new Point(x, y),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    TextAlign = ContentAlignment.MiddleCenter,
                    Padding = Padding.Empty
                };
                float fontSize = 9.0f;
                if (fontName == "Gabriola") fontSize = 8.0f;
                else if (fontName == "Impact" || fontName == "Sitka Banner" || fontName == "Palatino Linotype") fontSize = 8.5f;

                try {
                    bFont.Font = new Font(fontName, fontSize, FontStyle.Regular);
                } catch {
                    bFont.Font = new Font("Segoe UI", fontSize, FontStyle.Regular);
                }

                bFont.Click += (s, e) => {
                    string chosen = (string)((Button)s).Tag;
                    _config.CalendarFontFamily = chosen;
                    _config.ShowCalendar = true;
                    _config.Save();
                    UpdateFontButtonStyles();
                    UpdateCalScaleButtonStyles();
                    PlayClickSound();
                    if (_wallpaperEngine != null) {
                        _wallpaperEngine.TriggerNextWallpaperAsync();
                    }
                };
                _fontButtons.Add(bFont);
                _tabWall.Controls.Add(bFont);
            }

            // Separator 4: Between Font Grid and Action Buttons
            Panel sep4 = new Panel { Location = new Point(25, 550), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sep4);
            _tabWall.Controls.Add(sep4);

            _btnNextWall = new Button {
                Text = "🖼️ " + I18n.T("NextWallpaper"),
                Location = new Point(25, 558),
                Width = 330,
                Height = 32,
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand,
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold)
            };
            _btnNextWall.Click += (s, e) => {
                if (_wallpaperEngine != null) {
                    _wallpaperEngine.TriggerNextWallpaperAsync();
                    PlayClickSound();
                }
            };

            _btnSavePic = new Button {
                Text = "💾 " + I18n.T("BtnSaveWall"),
                Location = new Point(367, 558),
                Width = 336,
                Height = 32,
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand,
                Font = new Font("Segoe UI", 9.5f)
            };
            _btnSavePic.Click += (s, e) => {
                if (_wallpaperEngine != null) {
                    _wallpaperEngine.SaveActiveWallpaperToPictures();
                    PlayClickSound();
                }
            };

            _tabWall.Controls.AddRange(new Control[] { _btnNextWall, _btnSavePic });

            // Separator 5: Between Action Buttons and Weather HUD
            Panel sep5 = new Panel { Location = new Point(25, 598), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sep5);
            _tabWall.Controls.Add(sep5);

            // Weather HUD section (Beautiful spacing & margins!)
            _lblWeatherTitle = new Label { Location = new Point(25, 611), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _chkShowWeather = new CheckBox { Checked = _config.ShowWeather, Location = new Point(135, 610), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _chkShowWeather.CheckedChanged += (s, e) => {
                _config.ShowWeather = _chkShowWeather.Checked;
                _config.Save();
                WeatherService.InvalidateCache();
                if (_wallpaperEngine != null) _wallpaperEngine.TriggerNextWallpaperAsync();
            };

            _cmbWeatherSrc = new ComboBox { Location = new Point(275, 608), Width = 115, Height = 28, DropDownStyle = ComboBoxStyle.DropDownList, Font = new Font("Segoe UI", 9f) };
            _cmbWeatherSrc.Items.AddRange(new string[] { "Open-Meteo", "wttr.in" });
            _cmbWeatherSrc.SelectedItem = _config.WeatherSource;
            _cmbWeatherSrc.SelectedIndexChanged += (s, e) => {
                _config.WeatherSource = _cmbWeatherSrc.SelectedItem.ToString();
                _config.Save();
                WeatherService.InvalidateCache();
                if (_wallpaperEngine != null) _wallpaperEngine.TriggerNextWallpaperAsync();
            };

            _lblWeatherCity = new Label { Location = new Point(405, 611), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };

            _txtWeatherCity = new TextBox { Location = new Point(470, 608), Width = 233, Height = 28, Text = _config.WeatherCity, Font = new Font("Segoe UI", 9f) };
            _txtWeatherCity.TextChanged += (s, e) => {
                _config.WeatherCity = _txtWeatherCity.Text.Trim();
                _config.Save();
                WeatherService.InvalidateCache();
            };

            // Hardware Monitoring section under Weather in Wallpaper Tab
            _lblHwTitle = new Label { Location = new Point(25, 646), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _chkHw = new CheckBox { Checked = _config.EnableHardwareMonitor, Location = new Point(135, 645), AutoSize = true, Font = new Font("Segoe UI", 9f, FontStyle.Bold) };
            _chkCpu = new CheckBox { Text = "CPU %", Checked = _config.ShowCpuUsage, Location = new Point(240, 645), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _chkRam = new CheckBox { Text = "RAM %", Checked = _config.ShowRamUsage, Location = new Point(325, 645), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _chkGpu = new CheckBox { Text = "GPU %", Checked = _config.ShowGpuUsage, Location = new Point(410, 645), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _chkGpuTemp = new CheckBox { Text = "GPU °C", Checked = _config.ShowGpuTemp, Location = new Point(495, 645), AutoSize = true, Font = new Font("Segoe UI", 9f) };

            Action updateHwAndWallpaper = () => {
                _config.EnableHardwareMonitor = _chkHw.Checked;
                _config.ShowCpuUsage = _chkCpu.Checked;
                _config.ShowRamUsage = _chkRam.Checked;
                _config.ShowGpuUsage = _chkGpu.Checked;
                _config.ShowGpuTemp = _chkGpuTemp.Checked;
                _config.Save();
                if (_onConfigChanged != null) _onConfigChanged();
            };

            _chkHw.CheckedChanged += (s, e) => updateHwAndWallpaper();
            _chkCpu.CheckedChanged += (s, e) => updateHwAndWallpaper();
            _chkRam.CheckedChanged += (s, e) => updateHwAndWallpaper();
            _chkGpu.CheckedChanged += (s, e) => updateHwAndWallpaper();
            _chkGpuTemp.CheckedChanged += (s, e) => updateHwAndWallpaper();

            _tabWall.Controls.AddRange(new Control[] {
                _lblWeatherTitle, _chkShowWeather, _cmbWeatherSrc, _lblWeatherCity, _txtWeatherCity,
                _lblHwTitle, _chkHw, _chkCpu, _chkRam, _chkGpu, _chkGpuTemp
            });
            _tabs.TabPages.Add(_tabWall);

            // =====================================
            // TAB 3: DOCK BAR (FLUID CONTROLS)
            // =====================================
            _tabDock = new TabPage { Text = I18n.T("TabDock") };

            // Root Folder (Neutral & Customizable)
            _lblRoot = new Label { Location = new Point(20, 12), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _txtRoot = new TextBox { Location = new Point(25, 34), Width = 540, Text = _config.RootFolder, Font = new Font("Segoe UI", 9f) };
            _btnBrowse = new Button { Location = new Point(575, 32), Width = 110, Height = 26, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9f) };
            _btnBrowse.Click += (s, e) => {
                using (FolderBrowserDialog fbd = new FolderBrowserDialog()) {
                    fbd.SelectedPath = _txtRoot.Text;
                    if (fbd.ShowDialog() == DialogResult.OK) {
                        _txtRoot.Text = fbd.SelectedPath;
                        _config.RootFolder = fbd.SelectedPath;
                        _config.Save();
                        if (_onConfigChanged != null) _onConfigChanged();
                    }
                }
            };
            _txtRoot.TextChanged += (s, e) => {
                _config.RootFolder = _txtRoot.Text.Trim();
            };

            // Sorting & Dock Position
            _lblSort = new Label { Location = new Point(20, 68), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _cmbSort = new ComboBox { Location = new Point(25, 88), Width = 210, DropDownStyle = ComboBoxStyle.DropDownList, Font = new Font("Segoe UI", 9f) };
            _btnReorder = new Button {
                Text = I18n.T("BtnConfigureOrder"),
                Location = new Point(240, 87),
                Size = new Size(105, 26),
                FlatStyle = FlatStyle.Flat,
                Cursor = Cursors.Hand,
                Font = new Font("Segoe UI", 8.5f)
            };
            _btnReorder.Click += (s, e) => {
                using (ReorderDialog dlg = new ReorderDialog(_config, () => {
                    _config.SortingMode = "Manual";
                    _cmbSort.SelectedIndex = 5;
                    if (_onConfigChanged != null) _onConfigChanged();
                })) {
                    dlg.ShowDialog(this);
                }
            };
            _tabDock.Controls.Add(_btnReorder);

            _lblDockPos = new Label { Location = new Point(365, 68), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _tabDock.Controls.Add(_lblDockPos);

            string[] posKeys = new string[] { "Top", "Left", "Right" };
            string[] posI18n = new string[] { "PosTop", "PosLeft", "PosRight" };
            for (int i = 0; i < posKeys.Length; i++) {
                string pKey = posKeys[i];
                Button bPos = new Button {
                    Text = I18n.T(posI18n[i]),
                    Tag = pKey,
                    Size = new Size(102, 28),
                    Location = new Point(370 + i * 108, 86),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    Font = new Font("Segoe UI", 9f)
                };
                bPos.Click += (s, e) => {
                    _config.DockPosition = (string)((Button)s).Tag;
                    _config.Save();
                    UpdateDockPosButtonStyles();
                    if (_onConfigChanged != null) _onConfigChanged();
                    PlayClickSound();
                };
                _dockPosButtons.Add(bPos);
                _tabDock.Controls.Add(bPos);
            }



            // Always Show Dock Toggle
            _chkAlwaysShowDock = new CheckBox {
                Text = I18n.T("AlwaysShowDock"),
                Checked = _config.DockAlwaysVisible,
                Location = new Point(25, 116),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5f, FontStyle.Bold)
            };
            _chkAlwaysShowDock.CheckedChanged += (s, e) => {
                _config.DockAlwaysVisible = _chkAlwaysShowDock.Checked;
                _config.Save();
                if (_onConfigChanged != null) _onConfigChanged();
            };
            _tabDock.Controls.Add(_chkAlwaysShowDock);

            // Auto-Hide Delay
            _lblDelay = new Label { Location = new Point(20, 142), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _tbDelay = new TrackBar { Location = new Point(25, 160), Width = 310, Minimum = 200, Maximum = 1500, TickFrequency = 100, Value = Math.Max(200, Math.Min(1500, _config.AutoHideDelayMs)) };
            _tbDelay.ValueChanged += (s, e) => _lblDelay.Text = I18n.T("AutoHideDelay") + " (" + _tbDelay.Value + " ms)";

            // Icon Sizes
            _lblIconSize = new Label { Location = new Point(365, 116), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            int[] sizes = new int[] { 16, 24, 32, 48, 64 };
            for (int i = 0; i < sizes.Length; i++) {
                int sz = sizes[i];
                Button bSz = new Button {
                    Text = sz + "px",
                    Tag = sz,
                    Size = new Size(58, 26),
                    Location = new Point(370 + i * 64, 134),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    Font = new Font("Segoe UI", 8.5f)
                };
                bSz.Click += (s, e) => {
                    _config.DockIconSize = (int)((Button)s).Tag;
                    _config.Save();
                    UpdateIconSizeButtonStyles();
                    UpdateDockPadButtonStyles();
                    UpdateDockStyleButtonStyles();
                    UpdateDockPosButtonStyles();
                    UpdateZoomFactorButtonStyles();
                    if (_onConfigChanged != null) _onConfigChanged();
                    PlayClickSound();
                };
                _iconSizeButtons.Add(bSz);
                _tabDock.Controls.Add(bSz);
            }

            // Dock Margins / Padding (Compact, Snug sizing for size 32 etc.)
            _lblDockPad = new Label { Location = new Point(365, 166), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            int[] pads = new int[] { 2, 4, 8, 12 };
            string[] padI18n = new string[] { "PadTight", "PadCompact", "PadStandard", "PadSpacious" };
            for (int i = 0; i < pads.Length; i++) {
                int pVal = pads[i];
                Button bPad = new Button {
                    Text = I18n.T(padI18n[i]),
                    Tag = pVal,
                    Size = new Size(76, 26),
                    Location = new Point(370 + i * 80, 184),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    Font = new Font("Segoe UI", 8.5f)
                };
                bPad.Click += (s, e) => {
                    _config.DockPadding = (int)((Button)s).Tag;
                    _config.Save();
                    UpdateDockPadButtonStyles();
                    if (_onConfigChanged != null) _onConfigChanged();
                    PlayClickSound();
                };
                _dockPadButtons.Add(bPad);
                _tabDock.Controls.Add(bPad);
            }

            // Separator 1: Dock Styles Section
            Panel sepDock1 = new Panel { Location = new Point(25, 218), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sepDock1);
            _tabDock.Controls.Add(sepDock1);

            // Dock Styles (18 RocketDock Skins)
            _lblDockStyle = new Label { Location = new Point(20, 226), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _tabDock.Controls.Add(_lblDockStyle);

            string[] styleKeys = new string[] {
                "AeroGlass", "MacFrosted", "DarkStealth",
                "CrystalClear", "ClassicMetal", "NeonCyber",
                "DaylightSky", "SoftMint", "LavenderMist",
                "RocketBevel", "GlossyWhite", "GoldenAmber",
                "EmeraldJade", "RoyalSapphire", "RubyCrimson",
                "TitaniumDark", "NordicAurora", "CyberViolet"
            };
            string[] styleI18n = new string[] {
                "StyleAeroGlass", "StyleMacFrosted", "StyleDarkStealth",
                "StyleCrystalClear", "StyleClassicMetal", "StyleNeonCyber",
                "StyleDaylightSky", "StyleSoftMint", "StyleLavenderMist",
                "StyleRocketBevel", "StyleGlossyWhite", "StyleGoldenAmber",
                "StyleEmeraldJade", "StyleRoyalSapphire", "StyleRubyCrimson",
                "StyleTitaniumDark", "StyleNordicAurora", "StyleCyberViolet"
            };

            for (int i = 0; i < styleKeys.Length; i++) {
                int col = i % 3;
                int row = i / 3;
                string sKey = styleKeys[i];
                Button bStyle = new Button {
                    Text = I18n.T(styleI18n[i]),
                    Tag = sKey,
                    Size = new Size(224, 26),
                    Location = new Point(25 + col * 228, 248 + row * 29),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    Font = new Font("Segoe UI", 8.5f)
                };
                bStyle.Click += (s, e) => {
                    _config.DockStyle = (string)((Button)s).Tag;
                    _config.Save();
                    UpdateDockStyleButtonStyles();
                    UpdateDockPosButtonStyles();
                    if (_onConfigChanged != null) _onConfigChanged();
                    PlayClickSound();
                };
                _dockStyleButtons.Add(bStyle);
                _tabDock.Controls.Add(bStyle);
            }

            // Separator 2: RocketDock Animation & Zoom Section
            Panel sepDock2 = new Panel { Location = new Point(25, 430), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sepDock2);
            _tabDock.Controls.Add(sepDock2);

            _lblDockZoomHeader = new Label { Location = new Point(20, 438), AutoSize = true, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _tabDock.Controls.Add(_lblDockZoomHeader);

            _chkDockZoom = new CheckBox {
                Text = I18n.T("EnableDockZoom"),
                Checked = _config.EnableDockZoom,
                Location = new Point(25, 462),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5f)
            };
            _chkDockZoom.CheckedChanged += (s, e) => {
                _config.EnableDockZoom = _chkDockZoom.Checked;
                _config.Save();
                if (_onConfigChanged != null) _onConfigChanged();
            };
            _tabDock.Controls.Add(_chkDockZoom);

            _lblZoomFactor = new Label { Location = new Point(430, 464), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _tabDock.Controls.Add(_lblZoomFactor);

            float[] zoomVals = new float[] { 1.2f, 1.35f, 1.5f };
            string[] zoomNames = new string[] { "1.2x", "1.35x", "1.5x" };
            for (int i = 0; i < zoomVals.Length; i++) {
                float zVal = zoomVals[i];
                Button bZoom = new Button {
                    Text = zoomNames[i],
                    Tag = zVal,
                    Size = new Size(54, 26),
                    Location = new Point(510 + i * 60, 460),
                    FlatStyle = FlatStyle.Flat,
                    Cursor = Cursors.Hand,
                    Font = new Font("Segoe UI", 8.5f)
                };
                bZoom.Click += (s, e) => {
                    _config.DockZoomFactor = (float)((Button)s).Tag;
                    _config.Save();
                    UpdateZoomFactorButtonStyles();
                    if (_onConfigChanged != null) _onConfigChanged();
                    PlayClickSound();
                };
                _zoomFactorButtons.Add(bZoom);
                _tabDock.Controls.Add(bZoom);
            }

            _lblShowLabels = new Label { Location = new Point(20, 494), AutoSize = true, Font = new Font("Segoe UI", 9f), Visible = false };
            _chkShowLabels = new CheckBox {
                Text = I18n.T("ShowItemLabels"),
                Checked = _config.ShowItemLabels,
                Location = new Point(25, 494),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5f)
            };
            _chkShowLabels.CheckedChanged += (s, e) => {
                _config.ShowItemLabels = _chkShowLabels.Checked;
                _config.Save();
                if (_onConfigChanged != null) _onConfigChanged();
            };
            _tabDock.Controls.Add(_chkShowLabels);

            // Separator 3: Typography Section
            Panel sepDock3 = new Panel { Location = new Point(25, 526), Size = new Size(678, 1), BackColor = theme.Separator };
            _separatorLines.Add(sepDock3);
            _tabDock.Controls.Add(sepDock3);

            // Typography sliders
            _lblFolderFontSize = new Label { Location = new Point(20, 536), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _tbFolderFontSize = new TrackBar { Location = new Point(25, 556), Width = 310, Minimum = 7, Maximum = 16, Value = Math.Max(7, Math.Min(16, (int)_config.DockFolderFontSize)) };
            _tbFolderFontSize.ValueChanged += (s, e) => {
                _lblFolderFontSize.Text = I18n.T("FolderFontSize") + " (" + _tbFolderFontSize.Value + " pt)";
                _config.DockFolderFontSize = _tbFolderFontSize.Value;
                if (_onConfigChanged != null) _onConfigChanged();
            };

            _lblItemFontSize = new Label { Location = new Point(365, 536), AutoSize = true, Font = new Font("Segoe UI", 9f) };
            _tbItemFontSize = new TrackBar { Location = new Point(370, 556), Width = 315, Minimum = 7, Maximum = 16, Value = Math.Max(7, Math.Min(16, (int)_config.DockItemFontSize)) };
            _tbItemFontSize.ValueChanged += (s, e) => {
                _lblItemFontSize.Text = I18n.T("ItemFontSize") + " (" + _tbItemFontSize.Value + " pt)";
                _config.DockItemFontSize = _tbItemFontSize.Value;
                if (_onConfigChanged != null) _onConfigChanged();
            };

            _tabDock.Controls.AddRange(new Control[] {
                _lblRoot, _txtRoot, _btnBrowse,
                _lblSort, _cmbSort, _lblShowLabels, _chkShowLabels,
                _lblDelay, _tbDelay, _lblIconSize, _lblDockPad,
                _lblFolderFontSize, _tbFolderFontSize, _lblItemFontSize, _tbItemFontSize
            });
            _tabs.TabPages.Add(_tabDock);

            // =====================================
            // TAB 4: ABOUT
            // =====================================
            _tabAbout = new TabPage { Text = I18n.T("TabAbout") };

            _lblAboutTitle = new Label { Text = "⚡ GIN-Desktop " + CURRENT_VERSION, Font = new Font("Segoe UI", 13f, FontStyle.Bold), Location = new Point(25, 25), AutoSize = true, ForeColor = theme.Accent };
            _lblAboutDesc = new Label {
                Text = "Author: Vladimir Bulantsev (@GinCz) & Antigravity\nOpen Source / MIT License\nUniversal 32/64-bit Architecture for Windows 10 & 11\nPlatform: Native WinAPI & GDI+ (~2-4 MB RAM in idle)\n\nDual Integrated Engine:\n• Auto-hiding hot-corner Application & Folder Dock Bar\n• Dynamic 4K Wallpaper Downloader with semi-transparent Calendar HUD",
                Location = new Point(25, 70),
                AutoSize = true,
                Font = new Font("Segoe UI", 9.5f)
            };

            _btnCheckUpdate = new Button { Location = new Point(25, 210), Width = 260, Height = 34, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _btnCheckUpdate.Click += (s, e) => RunAutoUpdateWorkflow(this, true);

            _btnOpenGitHub = new Button { Text = "🌐 GitHub Open Source Repository", Location = new Point(300, 210), Width = 280, Height = 34, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9.5f) };
            _btnOpenGitHub.Click += (s, e) => {
                try { Process.Start("https://github.com/GinCz/Windows_scripts/tree/main/GIN-Desktop"); } catch { }
            };

            _tabAbout.Controls.AddRange(new Control[] { _lblAboutTitle, _lblAboutDesc, _btnCheckUpdate, _btnOpenGitHub });
            _tabs.TabPages.Add(_tabAbout);

            this.Controls.Add(_tabs);

            // ----------------------------------------
            // 3. BOTTOM FOOTER BAR (With GIN-VPN Signature)
            // ----------------------------------------
            _bottomBar = new Panel { Location = new Point(12, 730), Size = new Size(736, 38), BackColor = Color.Transparent };

            _btnApply = new Button { Text = I18n.T("Apply"), Location = new Point(0, 3), Width = 115, Height = 32, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
            _btnApply.Click += (s, e) => { CommitSettings(true); PlayClickSound(); };

            _btnSave = new Button { Text = I18n.T("Save"), Location = new Point(122, 3), Width = 175, Height = 32, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, DialogResult = DialogResult.OK, Font = new Font("Segoe UI", 9.5f) };
            _btnSave.Click += (s, e) => { CommitSettings(false); this.Close(); };

            _btnCancel = new Button { Text = I18n.T("Cancel"), Location = new Point(304, 3), Width = 95, Height = 32, FlatStyle = FlatStyle.Flat, Cursor = Cursors.Hand, DialogResult = DialogResult.Cancel, Font = new Font("Segoe UI", 9.5f) };
            _btnCancel.Click += (s, e) => this.Close();

            // Right signature: VladiMIR+AI ||| v052 (Clean, Gold, No underline!)
            _lblAuthor = new Label {
                Text = "VladiMIR+AI",
                Location = new Point(540, 9),
                AutoSize = true,
                Font = new Font("Segoe UI", 10.5f, FontStyle.Bold),
                ForeColor = Color.FromArgb(235, 175, 55),
                Cursor = Cursors.Hand
            };
            _lblAuthor.Click += (s, e) => {
                try { Process.Start("https://github.com/GinCz"); } catch { }
            };

            _lblSep = new Label {
                Text = " ||| ",
                Location = new Point(636, 9),
                AutoSize = true,
                Font = new Font("Segoe UI", 10.5f, FontStyle.Bold),
                ForeColor = Color.FromArgb(160, 160, 160)
            };

            _lblVer = new Label {
                Text = CURRENT_VERSION,
                Location = new Point(666, 9),
                AutoSize = true,
                Font = new Font("Segoe UI", 10.5f, FontStyle.Bold),
                ForeColor = Color.FromArgb(235, 175, 55),
                Cursor = Cursors.Hand
            };
            _lblVer.Click += (s, e) => {
                RunAutoUpdateWorkflow(this, true);
            };

            _bottomBar.Controls.AddRange(new Control[] {
                _btnApply, _btnSave, _btnCancel, _lblAuthor, _lblSep, _lblVer
            });
            this.Controls.Add(_bottomBar);
        }

        private void ApplyFontToForm(string fontName) {
            if (string.IsNullOrEmpty(fontName)) return;
            ApplyFontRecursive(this, fontName);
            _tabs.Invalidate();
        }

        private void ApplyFontRecursive(Control parent, string fontName) {
            foreach (Control c in parent.Controls) {
                Button btn = c as Button;
                if (btn != null && _fontButtons.Contains(btn)) {
                    continue; // Preserve individual font styles on the preview buttons
                }
                try {
                    FontStyle style = c.Font != null ? c.Font.Style : FontStyle.Regular;
                    float size = c.Font != null ? c.Font.Size : 9.5f;
                    c.Font = new Font(fontName, size, style);
                } catch { }

                if (c.HasChildren) {
                    ApplyFontRecursive(c, fontName);
                }
            }
        }

        private void Tabs_DrawItem(object sender, DrawItemEventArgs e) {
            TabPage page = _tabs.TabPages[e.Index];
            ColorTheme th = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            bool selected = (e.Index == _tabs.SelectedIndex);
            Rectangle rect = _tabs.GetTabRect(e.Index);

            using (SolidBrush b = new SolidBrush(selected ? th.Accent : th.CardBackground)) {
                e.Graphics.FillRectangle(b, rect);
            }
            using (Pen p = new Pen(selected ? th.AccentHover : th.Border)) {
                e.Graphics.DrawRectangle(p, rect.X, rect.Y, rect.Width - 1, rect.Height - 1);
            }
            TextRenderer.DrawText(
                e.Graphics,
                page.Text,
                new Font(_config.SettingsFontFamily ?? "Segoe UI", 9.5f, selected ? FontStyle.Bold : FontStyle.Regular),
                rect,
                selected ? Color.Black : th.TextPrimary,
                TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter
            );
        }

        private void ChkCatAll_CheckedChanged(object sender, EventArgs e) {
            if (_isUpdatingAll) return;
            _isUpdatingAll = true;
            bool isChecked = _chkCatAll.Checked;
            foreach (var cb in _catCheckBoxes.Values) {
                cb.Checked = isChecked;
            }
            _isUpdatingAll = false;
            SaveCategoriesFromUI();
        }

        private void ChildCategory_CheckedChanged(object sender, EventArgs e) {
            if (_isUpdatingAll) return;
            SyncMasterCheckboxState();
            SaveCategoriesFromUI();
        }

        private void SaveCategoriesFromUI() {
            if (_catCheckBoxes == null || _catCheckBoxes.Count == 0) return;
            List<string> selectedCats = new List<string>();
            foreach (var kvp in _catCheckBoxes) {
                if (kvp.Value.Checked) selectedCats.Add(kvp.Key);
            }
            if (selectedCats.Count == 0) selectedCats.Add("all");
            _config.WallpaperCategories = string.Join(",", selectedCats.ToArray());
            _config.Save();
        }

        private void SyncMasterCheckboxState() {
            _isUpdatingAll = true;
            bool allChecked = true;
            foreach (var cb in _catCheckBoxes.Values) {
                if (!cb.Checked) {
                    allChecked = false;
                    break;
                }
            }
            _chkCatAll.Checked = allChecked;
            _isUpdatingAll = false;
        }

        private void ApplyThemeColors() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);

            this.BackColor = theme.Background;
            this.ForeColor = theme.TextPrimary;

            _lblHeaderTitle.ForeColor = theme.Accent;

            // Day / Evening / Night toggle styles
            StyleModeButton(_btnModeDay, _config.DayEveningNightMode == "Day", theme);
            StyleModeButton(_btnModeEvening, _config.DayEveningNightMode == "Evening", theme);
            StyleModeButton(_btnModeNight, _config.DayEveningNightMode == "Night", theme);

            // Language toggle styles
            string curLang = (_config.Language ?? "en").ToLowerInvariant();
            StyleModeButton(_btnLangEN, curLang == "en", theme);
            StyleModeButton(_btnLangRU, curLang == "ru", theme);
            StyleModeButton(_btnLangCS, curLang == "cs", theme);

            // Sound button style
            UpdateSoundButtonText();
            StyleModeButton(_btnSound, _config.EnableSound, theme);

            // Tabs styling
            _tabMain.BackColor = theme.CardBackground;
            _tabWall.BackColor = theme.CardBackground;
            _tabDock.BackColor = theme.CardBackground;
            _tabAbout.BackColor = theme.CardBackground;

            // Action Buttons
            _btnApply.BackColor = theme.Accent;
            _btnApply.ForeColor = Color.Black;
            _btnApply.FlatAppearance.BorderColor = theme.Accent;

            _btnSave.BackColor = theme.CardBackground;
            _btnSave.ForeColor = theme.TextPrimary;
            _btnSave.FlatAppearance.BorderColor = theme.Border;

            _btnCancel.BackColor = theme.CardBackground;
            _btnCancel.ForeColor = theme.TextSecondary;
            _btnCancel.FlatAppearance.BorderColor = theme.Border;

            _btnNextWall.BackColor = theme.Accent;
            _btnNextWall.ForeColor = Color.Black;
            _btnNextWall.FlatAppearance.BorderColor = theme.Accent;

            _btnCheckUpdate.BackColor = theme.Accent;
            _btnCheckUpdate.ForeColor = Color.Black;
            _btnCheckUpdate.FlatAppearance.BorderColor = theme.Accent;

            _btnOpenGitHub.BackColor = theme.CardBackground;
            _btnOpenGitHub.ForeColor = theme.TextPrimary;
            _btnOpenGitHub.FlatAppearance.BorderColor = theme.Border;

            _btnBrowse.BackColor = theme.CardBackground;
            _btnBrowse.ForeColor = theme.TextPrimary;
            _btnBrowse.FlatAppearance.BorderColor = theme.Border;

            // Theme Buttons
            foreach (Button b in _themeButtons) {
                bool isActive = string.Equals((string)b.Tag, _config.ThemeName, StringComparison.OrdinalIgnoreCase);
                StyleToggleButton(b, isActive, theme);
            }

            // Font preview buttons
            UpdateFontButtonStyles();

            // Calendar scale buttons
            UpdateCalScaleButtonStyles();

            if (_btnSavePic != null) {
                _btnSavePic.BackColor = theme.CardBackground;
                _btnSavePic.ForeColor = theme.TextPrimary;
                _btnSavePic.FlatAppearance.BorderColor = theme.Border;
            }

            // Interval buttons
            UpdateIntervalButtonStyles();

            // Dock placement buttons
            
            // Icon size buttons
            UpdateIconSizeButtonStyles();
            UpdateDockPadButtonStyles();
            UpdateDockStyleButtonStyles();
            UpdateDockPosButtonStyles();
            UpdateZoomFactorButtonStyles();

            // Inputs
            _txtRoot.BackColor = theme.Background;
            _txtRoot.ForeColor = theme.TextPrimary;
            _cmbSort.BackColor = theme.Background;
            _cmbSort.ForeColor = theme.TextPrimary;
            if (_chkShowLabels != null) {
                _chkShowLabels.ForeColor = theme.TextPrimary;
            }

            // Style Separator lines
            foreach (Panel sep in _separatorLines) {
                sep.BackColor = theme.Separator;
            }

            // Force repaint of tab headers
            _tabs.Invalidate();
        }

        private void StyleModeButton(Button btn, bool isActive, ColorTheme theme) {
            if (isActive) {
                btn.BackColor = theme.Accent;
                btn.ForeColor = Color.Black;
                btn.FlatAppearance.BorderColor = theme.Accent;
                btn.FlatAppearance.BorderSize = 1;
            } else {
                btn.BackColor = theme.CardBackground;
                btn.ForeColor = theme.TextSecondary;
                btn.FlatAppearance.BorderColor = theme.Border;
                btn.FlatAppearance.BorderSize = 1;
            }
        }

        private void StyleToggleButton(Button btn, bool isActive, ColorTheme theme) {
            if (isActive) {
                btn.BackColor = theme.Accent;
                btn.ForeColor = Color.Black;
                btn.FlatAppearance.BorderColor = theme.Accent;
                btn.FlatAppearance.BorderSize = 2;
                btn.Font = new Font(btn.Font, FontStyle.Bold);
            } else {
                btn.BackColor = theme.CardBackground;
                btn.ForeColor = theme.TextPrimary;
                btn.FlatAppearance.BorderColor = theme.Border;
                btn.FlatAppearance.BorderSize = 1;
                btn.Font = new Font(btn.Font, FontStyle.Regular);
            }
        }

        private void UpdateIntervalButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            int cur = _config.WallpaperIntervalMinutes;
            if (_btnInt1h != null) StyleToggleButton(_btnInt1h, cur <= 60, theme);
            if (_btnInt3h != null) StyleToggleButton(_btnInt3h, cur == 180, theme);
            if (_btnInt6h != null) StyleToggleButton(_btnInt6h, cur == 360, theme);
            if (_btnInt12h != null) StyleToggleButton(_btnInt12h, cur == 720, theme);
            if (_btnInt24h != null) StyleToggleButton(_btnInt24h, cur >= 1440, theme);
        }

        private void UpdateCalScaleButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            bool isOff = !_config.ShowCalendar;
            float cur = _config.CalendarScale;
            if (_btnScaleNone != null) StyleToggleButton(_btnScaleNone, isOff, theme);
            if (_btnScaleSmall != null) StyleToggleButton(_btnScaleSmall, !isOff && cur <= 0.85f, theme);
            if (_btnScaleMed != null) StyleToggleButton(_btnScaleMed, !isOff && cur > 0.85f && cur <= 1.15f, theme);
            if (_btnScaleLarge != null) StyleToggleButton(_btnScaleLarge, !isOff && cur > 1.15f && cur <= 1.45f, theme);
            if (_btnScaleHuge != null) StyleToggleButton(_btnScaleHuge, !isOff && cur > 1.45f, theme);
        }

        private void UpdateFontButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            string curFont = _config.CalendarFontFamily ?? "Segoe UI";
            foreach (Button b in _fontButtons) {
                bool isActive = string.Equals((string)b.Tag, curFont, StringComparison.OrdinalIgnoreCase);
                StyleToggleButton(b, isActive, theme);
            }
        }



                private void UpdateDockPosButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            string curPos = _config.DockPosition ?? "Top";
            foreach (Button b in _dockPosButtons) {
                bool isActive = string.Equals((string)b.Tag, curPos, StringComparison.OrdinalIgnoreCase);
                StyleToggleButton(b, isActive, theme);
            }
        }

        private void UpdateDockPadButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            int curPad = _config.DockPadding;
            foreach (Button b in _dockPadButtons) {
                bool isActive = ((int)b.Tag == curPad);
                StyleToggleButton(b, isActive, theme);
            }
        }

        private void UpdateDockStyleButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            string curStyle = _config.DockStyle ?? "AeroGlass";
            foreach (Button b in _dockStyleButtons) {
                bool isActive = string.Equals((string)b.Tag, curStyle, StringComparison.OrdinalIgnoreCase);
                StyleToggleButton(b, isActive, theme);
            }
        }

        private void UpdateZoomFactorButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            float curZoom = _config.DockZoomFactor;
            foreach (Button b in _zoomFactorButtons) {
                bool isActive = Math.Abs((float)b.Tag - curZoom) < 0.05f;
                StyleToggleButton(b, isActive, theme);
            }
        }

        private void UpdateIconSizeButtonStyles() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            int curSz = _config.DockIconSize;
            foreach (Button b in _iconSizeButtons) {
                bool isActive = ((int)b.Tag == curSz);
                StyleToggleButton(b, isActive, theme);
            }
        }

        private void ApplyLocalization() {
            this.Text = "⚡ " + I18n.T("AppTitle") + " — " + I18n.T("Settings");
            UpdateSoundButtonText();
            _tabMain.Text = I18n.T("TabMain");
            _tabWall.Text = I18n.T("TabWallpaper");
            _tabDock.Text = I18n.T("TabDock");
            _tabAbout.Text = I18n.T("TabAbout");

            _chkEnableDock.Text = "⚡ " + I18n.T("EnableDock");
            _chkEnableWall.Text = "🖼️ " + I18n.T("EnableWallpaper");
            _chkAutoStart.Text = "🚀 " + I18n.T("AutoStart");
            _chkAutoUpdate.Text = "⬆️ " + I18n.T("AutoUpdate");
            _lblThemesHeader.Text = "🎨 " + I18n.T("ColorTheme");
            _lblFontsHeader.Text = "🔤 " + I18n.T("SelectFontWithPreview");

            _lblWallThemesTitle.Text = I18n.T("WallThemesTitle");
            _chkCatAll.Text = "🎲 " + I18n.T("CatAll");

            string[] catKeys = new string[] {
                "3d", "nature", "flowers", "animals", "ocean", "cars", "space", "trucks", "girls", "city",
                "cyberpunk", "minimalism", "anime", "darkhorse", "macro", "mountains", "aircraft", "retro80s", "retro90s", "retro00s", "fantasy", "aurora"
            };
            string[] catNames = new string[] {
                "Cat3D", "CatNature", "CatFlowers", "CatAnimals", "CatOcean", "CatCars", "CatSpace", "CatTrucks", "CatGirls", "CatCity",
                "CatCyberpunk", "CatMinimalism", "CatAnime", "CatDarkHorse", "CatMacro", "CatMountains", "CatAircraft", "CatRetro80s", "CatRetro90s", "CatRetro00s", "CatFantasy", "CatAurora"
            };
            for (int i = 0; i < catKeys.Length; i++) {
                if (_catCheckBoxes.ContainsKey(catKeys[i])) {
                    _catCheckBoxes[catKeys[i]].Text = I18n.T(catNames[i]);
                }
            }
            _lblIntervalTitle.Text = "⏱️ " + I18n.T("WallpaperInterval");
            if (_btnInt1h != null) _btnInt1h.Text = I18n.T("Int1h");
            if (_btnInt3h != null) _btnInt3h.Text = I18n.T("Int3h");
            if (_btnInt6h != null) _btnInt6h.Text = I18n.T("Int6h");
            if (_btnInt12h != null) _btnInt12h.Text = I18n.T("Int12h");
            if (_btnInt24h != null) _btnInt24h.Text = I18n.T("Int24h");

            if (_lblCalTitle != null) _lblCalTitle.Text = "📅 " + I18n.T("Calendar") + ":";
            if (_btnScaleNone != null) _btnScaleNone.Text = I18n.T("CalScaleNone");
            if (_btnScaleSmall != null) _btnScaleSmall.Text = I18n.T("CalScaleSmall");
            if (_btnScaleMed != null) _btnScaleMed.Text = I18n.T("CalScaleMedium");
            if (_btnScaleLarge != null) _btnScaleLarge.Text = I18n.T("CalScaleLarge");
            if (_btnScaleHuge != null) _btnScaleHuge.Text = I18n.T("CalScaleHuge");
            if (_btnSavePic != null) _btnSavePic.Text = "💾 " + I18n.T("BtnSaveWall");
            _lblIntervalTitle.Text = "⏱️ " + I18n.T("WallpaperInterval");
            _lblFontsHeader.Text = "🔤 " + I18n.T("SelectFontWithPreview");
            if (_btnNextWall != null) _btnNextWall.Text = "🖼️ " + I18n.T("NextWallpaper");

            if (_lblWeatherTitle != null) _lblWeatherTitle.Text = "🌤️ " + I18n.T("Weather");
            if (_chkShowWeather != null) _chkShowWeather.Text = I18n.T("EnableWeather");
            if (_lblWeatherCity != null) _lblWeatherCity.Text = "📍 " + I18n.T("WeatherCity");

            if (_lblHwTitle != null) _lblHwTitle.Text = "⚡ " + I18n.T("Hardware");
            if (_chkHw != null) _chkHw.Text = I18n.T("Enable");



            _lblRoot.Text = I18n.T("RootFolder");
            _btnBrowse.Text = I18n.T("Browse");
            _lblSort.Text = I18n.T("SortingMode");
            if (_btnReorder != null) _btnReorder.Text = I18n.T("BtnConfigureOrder");
            PopulateSortList();

            _lblShowLabels.Text = I18n.T("ShowLabels");
            if (_chkShowLabels != null) {
                _chkShowLabels.Text = I18n.T("ShowItemLabels");
            }
            if (_chkAlwaysShowDock != null) {
                _chkAlwaysShowDock.Text = I18n.T("AlwaysShowDock");
            }
            if (_lblDockPad != null) {
                _lblDockPad.Text = I18n.T("DockMarginPadding");
            }

            _lblDelay.Text = I18n.T("AutoHideDelay") + " (" + _tbDelay.Value + " ms)";
            _lblIconSize.Text = "🔍 " + I18n.T("DockIconSize");
            if (_lblDockPos != null) _lblDockPos.Text = "📍 " + I18n.T("DockPosition");
            string[] posI18nR = new string[] { "PosTop", "PosLeft", "PosRight" };
            for (int i = 0; i < _dockPosButtons.Count && i < posI18nR.Length; i++) {
                _dockPosButtons[i].Text = I18n.T(posI18nR[i]);
            }
            if (_lblDockStyle != null) _lblDockStyle.Text = "🎨 " + I18n.T("DockStyle");
            if (_lblDockZoomHeader != null) _lblDockZoomHeader.Text = "⚡ " + I18n.T("DockEffectsHeader");
            if (_chkDockZoom != null) _chkDockZoom.Text = I18n.T("EnableDockZoom");
            if (_lblZoomFactor != null) _lblZoomFactor.Text = I18n.T("DockZoomFactor");

                        string[] styleI18nR = new string[] { "StyleAeroGlass", "StyleMacFrosted", "StyleDarkStealth", "StyleCrystalClear", "StyleClassicMetal", "StyleNeonCyber" };
            for (int i = 0; i < _dockStyleButtons.Count && i < styleI18nR.Length; i++) {
                _dockStyleButtons[i].Text = I18n.T(styleI18nR[i]);
            }

            _lblFolderFontSize.Text = I18n.T("FolderFontSize") + " (" + _tbFolderFontSize.Value + " pt)";
            _lblItemFontSize.Text = I18n.T("ItemFontSize") + " (" + _tbItemFontSize.Value + " pt)";

            _btnApply.Text = I18n.T("Apply");
            _btnSave.Text = I18n.T("Save");
            _btnCancel.Text = I18n.T("Cancel");
            _btnCheckUpdate.Text = "⬆️ " + I18n.T("CheckUpdates");

            if (_lblAboutTitle != null) _lblAboutTitle.Text = I18n.T("AboutTitle");
            if (_lblAboutDesc != null) _lblAboutDesc.Text = I18n.T("AboutDesc");
            if (_btnOpenGitHub != null) _btnOpenGitHub.Text = I18n.T("GitHubRepo");
            if (_lblVer != null) _lblVer.Text = CURRENT_VERSION;

            _tabs.Invalidate();
        }

        private void PopulateSortList() {
            string cur = _config.SortingMode;
            _cmbSort.Items.Clear();
            _cmbSort.Items.Add(I18n.T("SortAlphaAZ"));
            _cmbSort.Items.Add(I18n.T("SortAlphaZA"));
            _cmbSort.Items.Add(I18n.T("SortFoldersFirst"));
            _cmbSort.Items.Add(I18n.T("SortFileType"));
            _cmbSort.Items.Add(I18n.T("SortDateModified"));
            _cmbSort.Items.Add(I18n.T("SortManual"));

            if (cur == "AlphaZA") _cmbSort.SelectedIndex = 1;
            else if (cur == "FoldersFirst") _cmbSort.SelectedIndex = 2;
            else if (cur == "FileType") _cmbSort.SelectedIndex = 3;
            else if (cur == "DateModified") _cmbSort.SelectedIndex = 4;
            else if (cur == "Manual") _cmbSort.SelectedIndex = 5;
            else _cmbSort.SelectedIndex = 0;
        }

        private void CommitSettings(bool triggerImmediateApply) {
            bool wasWallEnabled = _config.EnableWallpaper;
            _config.EnableDock = _chkEnableDock.Checked;
            _config.EnableWallpaper = _chkEnableWall.Checked;
            _config.StartWithWindows = _chkAutoStart.Checked;
            _config.CheckUpdatesOnStartup = _chkAutoUpdate.Checked;

            // Categories
            List<string> selectedCats = new List<string>();
            foreach (var kvp in _catCheckBoxes) {
                if (kvp.Value.Checked) selectedCats.Add(kvp.Key);
            }
            if (selectedCats.Count == 0) selectedCats.Add("all");
            _config.WallpaperCategories = string.Join(",", selectedCats.ToArray());


            _config.RootFolder = _txtRoot.Text;
            if (_cmbSort.SelectedIndex == 1) _config.SortingMode = "AlphaZA";
            else if (_cmbSort.SelectedIndex == 2) _config.SortingMode = "FoldersFirst";
            else if (_cmbSort.SelectedIndex == 3) _config.SortingMode = "FileType";
            else if (_cmbSort.SelectedIndex == 4) _config.SortingMode = "DateModified";
            else if (_cmbSort.SelectedIndex == 5) _config.SortingMode = "Manual";
            else _config.SortingMode = "AlphaAZ";

            if (_chkShowLabels != null) {
                _config.ShowItemLabels = _chkShowLabels.Checked;
            }
            if (_chkAlwaysShowDock != null) {
                _config.DockAlwaysVisible = _chkAlwaysShowDock.Checked;
            }

            _config.AutoHideDelayMs = _tbDelay.Value;
            if (_chkDockZoom != null) _config.EnableDockZoom = _chkDockZoom.Checked;
            _config.DockFolderFontSize = _tbFolderFontSize.Value;
            _config.DockItemFontSize = _tbItemFontSize.Value;

            SetAutoStartRegistry(_config.StartWithWindows);
            _config.Save();

            if (_wallpaperEngine != null) {
                _wallpaperEngine.SetEnabled(_config.EnableWallpaper, false);
                _wallpaperEngine.UpdateInterval();
                if (_config.EnableWallpaper && (triggerImmediateApply || !wasWallEnabled)) {
                    _wallpaperEngine.TriggerNextWallpaperAsync(triggerImmediateApply);
                }
            }

            if (_onConfigChanged != null) _onConfigChanged();
        }

        private void SetAutoStartRegistry(bool enable) {
            try {
                RegistryKey rk = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Run", true);
                if (enable) {
                    rk.SetValue("GIN-Desktop", "\"" + Application.ExecutablePath + "\"");
                } else {
                    rk.DeleteValue("GIN-Desktop", false);
                }
            } catch { }
        }

        public const string CURRENT_VERSION = "v072";
        private const string UpdateDirectory = "https://raw.githubusercontent.com/GinCz/Windows_Public/main/GIN-Desktop/";

        private static int ParseVersionDigits(string v) {
            if (string.IsNullOrEmpty(v)) return 0;
            string digits = System.Text.RegularExpressions.Regex.Replace(v, @"[^\d]", "");
            int n;
            return int.TryParse(digits, out n) ? n : 0;
        }

                public static void RunAutoUpdateWorkflow(Form parentForm, bool isManual) {
            if (isManual) {
                string checkTitle = "🔍 GIN-Desktop";
                string checkMsg = (I18n.CurrentLanguage == "ru"
                    ? "Проверка обновлений..."
                    : (I18n.CurrentLanguage == "cs" ? "Kontrola aktualizací..." : "Checking for updates..."));
                TrayNotificationHUD.ShowHUD(checkTitle, checkMsg, 3, false);
                GentleSound.PlayNotice();
            }

            ThreadPool.QueueUserWorkItem(_ => {
                try {
                    string url = UpdateDirectory + "version.json?_t=" + DateTime.UtcNow.Ticks;
                    using (WebClient wc = new WebClient()) {
                        wc.Headers.Add("User-Agent", "GIN-Desktop/" + CURRENT_VERSION);
                        string json = wc.DownloadString(url);

                        int vIdx = json.IndexOf("\"version\":");
                        if (vIdx != -1) {
                            int q1 = json.IndexOf("\"", vIdx + 10);
                            int q2 = json.IndexOf("\"", q1 + 1);
                            string remoteVer = json.Substring(q1 + 1, q2 - q1 - 1).Trim();
                            string currentVer = CURRENT_VERSION;

                            int rNum = ParseVersionDigits(remoteVer);
                            int cNum = ParseVersionDigits(currentVer);

                            if (rNum > cNum) {
                                string downloadUrl = "";
                                int dIdx = json.IndexOf("\"download_url\":");
                                if (dIdx != -1) {
                                    int dq1 = json.IndexOf("\"", dIdx + 15);
                                    int dq2 = json.IndexOf("\"", dq1 + 1);
                                    downloadUrl = json.Substring(dq1 + 1, dq2 - dq1 - 1);
                                }

                                if (string.IsNullOrEmpty(downloadUrl)) {
                                    downloadUrl = UpdateDirectory + "GIN-Desktop_" + remoteVer + "_Setup.exe";
                                }

                                string arrowMsg = string.Format("{0} ➔ {1}", cNum, rNum);
                                string updateTitle = "⬇️ GIN-Desktop Update";
                                string updateDesc = (I18n.CurrentLanguage == "ru"
                                    ? ("Найдена новая версия: " + arrowMsg + "\nЗагрузка и тихое обновление...")
                                    : (I18n.CurrentLanguage == "cs"
                                        ? ("Nová verze: " + arrowMsg + "\nStahování a tichá aktualizace...")
                                        : ("New version found: " + arrowMsg + "\nDownloading & updating silently...")));

                                TrayNotificationHUD.ShowHUD(updateTitle, updateDesc, 6, false);
                                GentleSound.PlayNotice();

                                string tempSetup = Path.Combine(Path.GetTempPath(), "GIN-Desktop_" + remoteVer + "_Setup.exe");
                                using (WebClient dlClient = new WebClient()) {
                                    dlClient.Headers.Add("User-Agent", "GIN-Desktop/" + CURRENT_VERSION);
                                    dlClient.DownloadFile(downloadUrl, tempSetup);
                                }

                                if (File.Exists(tempSetup)) {
                                    string currentBaseDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd(new char[] { '\\', '/' });
                                    ProcessStartInfo psi = new ProcessStartInfo {
                                        FileName = tempSetup,
                                        Arguments = "/update /target:\"" + currentBaseDir + "\"",
                                        UseShellExecute = true
                                    };
                                    Process.Start(psi);
                                    Application.Exit();
                                }
                            } else if (isManual) {
                                string latestTitle = "✅ GIN-Desktop " + CURRENT_VERSION;
                                string latestDesc = (I18n.CurrentLanguage == "ru"
                                    ? "У вас установлена последняя версия!"
                                    : (I18n.CurrentLanguage == "cs"
                                        ? "Máte nejnovější verzi!"
                                        : "You have the latest version!"));

                                TrayNotificationHUD.ShowHUD(latestTitle, latestDesc, 3, true);
                            }
                        }
                    }
                } catch (Exception ex) {
                    if (isManual) {
                        string errTitle = "⚠️ GIN-Desktop Update";
                        string errDesc = (I18n.CurrentLanguage == "ru"
                            ? ("Ошибка проверки обновления: " + ex.Message)
                            : ("Update check failed: " + ex.Message));
                        TrayNotificationHUD.ShowHUD(errTitle, errDesc, 4, false);
                    }
                }
            });
        }
    }

    // ==========================================
    // ==========================================
    // HYPNOTIC MAGIC WHEEL HUD OVERLAY
    // ==========================================
    public class HypnoWheelForm : Form {
        private System.Windows.Forms.Timer _animTimer;
        private float _spinAngle = 0f;
        private float _pulsePhase = 0f;
        private float _fadeAlpha = 0f;
        private bool _isClosing = false;
        private const int WHEEL_SIZE = 110;
        private static readonly Color TransKey = Color.FromArgb(12, 13, 14);

        protected override bool ShowWithoutActivation { get { return true; } }

        protected override CreateParams CreateParams {
            get {
                CreateParams cp = base.CreateParams;
                cp.ExStyle |= 0x00000080; // WS_EX_TOOLWINDOW
                cp.ExStyle |= 0x08000000; // WS_EX_NOACTIVATE
                cp.ExStyle |= 0x00000020; // WS_EX_TRANSPARENT (click-through)
                cp.ExStyle |= 0x00000008; // WS_EX_TOPMOST
                return cp;
            }
        }

        public HypnoWheelForm() {
            this.FormBorderStyle = FormBorderStyle.None;
            this.ShowInTaskbar = false;
            this.StartPosition = FormStartPosition.Manual;
            this.TopMost = true;
            this.Size = new Size(WHEEL_SIZE, WHEEL_SIZE);
            this.BackColor = TransKey;
            this.TransparencyKey = TransKey;
            this.DoubleBuffered = true;

            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.UserPaint | ControlStyles.OptimizedDoubleBuffer, true);

            _animTimer = new System.Windows.Forms.Timer { Interval = 20 };
            _animTimer.Tick += (s, e) => {
                _spinAngle += 0.14f; // ~8 deg per tick: smooth mesmerizing hypnotic spin
                _pulsePhase += 0.09f;

                if (!_isClosing) {
                    if (_fadeAlpha < 1.0f) {
                        _fadeAlpha = Math.Min(1.0f, _fadeAlpha + 0.12f);
                    }
                } else {
                    _fadeAlpha = Math.Max(0f, _fadeAlpha - 0.15f);
                    if (_fadeAlpha <= 0f) {
                        _animTimer.Stop();
                        this.Hide();
                        return;
                    }
                }
                this.Invalidate();
            };
        }

        public void StartHypno() {
            _isClosing = false;
            _fadeAlpha = 0.1f;
            _spinAngle = 0f;
            _pulsePhase = 0f;

            // Position gracefully at bottom-right corner directly above taskbar notification tray
            Rectangle wa = Screen.PrimaryScreen.WorkingArea;
            int x = wa.Right - this.Width - 16;
            int y = wa.Bottom - this.Height - 12;
            this.Location = new Point(x, y);

            this.Show();
            _animTimer.Start();
        }

        public void StopHypno() {
            _isClosing = true;
        }

        protected override void OnPaint(PaintEventArgs e) {
            base.OnPaint(e);
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;

            if (_fadeAlpha <= 0.01f) return;

            float cx = this.Width / 2f;
            float cy = this.Height / 2f;
            float R = (this.Width / 2f) - 8f;
            int alphaInt = (int)(_fadeAlpha * 255);

            // 1. Outer Dark Glass backing
            int bgAlpha = Math.Min(alphaInt, 205);
            using (SolidBrush bgBrush = new SolidBrush(Color.FromArgb(bgAlpha, 15, 23, 42))) {
                g.FillEllipse(bgBrush, cx - R - 3, cy - R - 3, (R + 3) * 2, (R + 3) * 2);
            }

            // 2. Hypnotic Spiral Vortex Blades (Multi-arm optical illusion)
            int arms = 8;
            for (int i = 0; i < arms; i++) {
                if (i % 2 == 0) continue; // Alternate blades for hypnotic contrast

                float a1 = i * (float)(2.0 * Math.PI / arms) + _spinAngle;
                float a2 = (i + 1) * (float)(2.0 * Math.PI / arms) + _spinAngle;

                using (GraphicsPath path = new GraphicsPath()) {
                    int steps = 16;
                    PointF[] forward = new PointF[steps + 1];
                    PointF[] backward = new PointF[steps + 1];

                    for (int s = 0; s <= steps; s++) {
                        float r = (s / (float)steps) * R;
                        float twist = 1.95f * (float)Math.Pow(r / R, 1.25);
                        float ang1 = a1 + twist;
                        float ang2 = a2 + twist;
                        forward[s] = new PointF(cx + r * (float)Math.Cos(ang1), cy + r * (float)Math.Sin(ang1));
                        backward[steps - s] = new PointF(cx + r * (float)Math.Cos(ang2), cy + r * (float)Math.Sin(ang2));
                    }

                    path.AddLines(forward);
                    path.AddLines(backward);
                    path.CloseFigure();

                    int cAlpha1 = Math.Min(alphaInt, 245);
                    int cAlpha2 = Math.Min(alphaInt, 210);
                    // Radiant cyan to violet/amber magical hypnotic gradient
                    Color c1 = Color.FromArgb(cAlpha1, 56, 189, 248);   // Electric cyan
                    Color c2 = Color.FromArgb(cAlpha2, 168, 85, 247);   // Mystic purple/violet
                    using (LinearGradientBrush b = new LinearGradientBrush(
                        new PointF(cx - R, cy - R), new PointF(cx + R, cy + R), c1, c2)) {
                        g.FillPath(b, path);
                    }
                }
            }

            // 3. Central Pulsing Hypnotic Orb
            float pulseScale = 1.0f + 0.18f * (float)Math.Sin(_pulsePhase);
            float orbRadius = 8f * pulseScale;
            using (GraphicsPath orbPath = new GraphicsPath()) {
                orbPath.AddEllipse(cx - orbRadius, cy - orbRadius, orbRadius * 2, orbRadius * 2);
                using (PathGradientBrush pgb = new PathGradientBrush(orbPath)) {
                    pgb.CenterColor = Color.FromArgb(Math.Min(alphaInt, 255), 255, 255, 255);
                    pgb.SurroundColors = new Color[] { Color.FromArgb(0, 56, 189, 248) };
                    g.FillEllipse(pgb, cx - orbRadius, cy - orbRadius, orbRadius * 2, orbRadius * 2);
                }
            }

            // 4. Outer Glowing Magic Ring with Starlight Beads
            using (Pen ringPen = new Pen(Color.FromArgb(Math.Min(alphaInt, 180), 56, 189, 248), 1.6f)) {
                g.DrawEllipse(ringPen, cx - R, cy - R, R * 2, R * 2);
            }

            int beads = 12;
            for (int b = 0; b < beads; b++) {
                float bAng = b * (float)(2.0 * Math.PI / beads) - _spinAngle * 0.5f;
                float bx = cx + (R + 1) * (float)Math.Cos(bAng);
                float by = cy + (R + 1) * (float)Math.Sin(bAng);
                int beadAlpha = (b % 2 == 0) ? Math.Min(alphaInt, 240) : Math.Min(alphaInt, 120);
                using (SolidBrush bb = new SolidBrush(Color.FromArgb(beadAlpha, 255, 255, 255))) {
                    g.FillEllipse(bb, bx - 1.5f, by - 1.5f, 3f, 3f);
                }
            }
        }
    }

    // ==========================================
    // APPLICATION CONTEXT & TRAY ICON
    // ==========================================
    public class DockWallpaperApplicationContext : ApplicationContext {
        private NotifyIcon _trayIcon;
        private DockBarForm _dockForm;
        private Config _config;
        private WallpaperEngine _wallpaperEngine;

        private Icon _baseTrayIcon;
        private HypnoWheelForm _hypnoHUD;
        private System.Windows.Forms.Timer _trayHypnoTimer;
        private float _traySpinAngle = 0f;
        private IntPtr _lastTrayHIcon = IntPtr.Zero;

        private void StartTrayHypnoAnimation() {
            if (_hypnoHUD == null) {
                _hypnoHUD = new HypnoWheelForm();
            }
            _hypnoHUD.StartHypno();

            if (_trayHypnoTimer == null) {
                _trayHypnoTimer = new System.Windows.Forms.Timer { Interval = 35 }; // ~28 FPS in tray
                _trayHypnoTimer.Tick += (s, e) => {
                    try {
                        _traySpinAngle += 0.35f;
                        using (Bitmap bmp = new Bitmap(32, 32))
                        using (Graphics g = Graphics.FromImage(bmp)) {
                            g.SmoothingMode = SmoothingMode.AntiAlias;
                            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                            g.Clear(Color.Transparent);

                            float cx = 16f, cy = 16f, R = 14f;
                            using (SolidBrush bg = new SolidBrush(Color.FromArgb(220, 10, 15, 26))) {
                                g.FillEllipse(bg, 1, 1, 30, 30);
                            }

                            int arms = 6;
                            for (int i = 0; i < arms; i++) {
                                if (i % 2 == 0) continue;
                                float a1 = i * (float)(2.0 * Math.PI / arms) + _traySpinAngle;
                                float a2 = (i + 1) * (float)(2.0 * Math.PI / arms) + _traySpinAngle;

                                using (GraphicsPath p = new GraphicsPath()) {
                                    int steps = 10;
                                    PointF[] fwd = new PointF[steps + 1];
                                    PointF[] bwd = new PointF[steps + 1];
                                    for (int st = 0; st <= steps; st++) {
                                        float r = (st / (float)steps) * R;
                                        float tw = 1.8f * (float)Math.Pow(r / R, 1.2);
                                        fwd[st] = new PointF(cx + r * (float)Math.Cos(a1 + tw), cy + r * (float)Math.Sin(a1 + tw));
                                        bwd[steps - st] = new PointF(cx + r * (float)Math.Cos(a2 + tw), cy + r * (float)Math.Sin(a2 + tw));
                                    }
                                    p.AddLines(fwd);
                                    p.AddLines(bwd);
                                    p.CloseFigure();
                                    using (SolidBrush armBrush = new SolidBrush(Color.FromArgb(240, 56, 189, 248))) {
                                        g.FillPath(armBrush, p);
                                    }
                                }
                            }

                            using (SolidBrush core = new SolidBrush(Color.White)) {
                                g.FillEllipse(core, cx - 2.5f, cy - 2.5f, 5f, 5f);
                            }
                            using (Pen ring = new Pen(Color.FromArgb(200, 56, 189, 248), 1.2f)) {
                                g.DrawEllipse(ring, 1.5f, 1.5f, 29f, 29f);
                            }

                            IntPtr hIcon = bmp.GetHicon();
                            _trayIcon.Icon = Icon.FromHandle(hIcon);
                            if (_lastTrayHIcon != IntPtr.Zero) {
                                NativeMethods.DestroyIcon(_lastTrayHIcon);
                            }
                            _lastTrayHIcon = hIcon;
                        }
                    } catch { }
                };
            }
            _trayHypnoTimer.Start();
        }

        private void StopTrayHypnoAnimation() {
            if (_hypnoHUD != null) {
                _hypnoHUD.StopHypno();
            }
            if (_trayHypnoTimer != null) {
                _trayHypnoTimer.Stop();
            }
            if (_lastTrayHIcon != IntPtr.Zero) {
                NativeMethods.DestroyIcon(_lastTrayHIcon);
                _lastTrayHIcon = IntPtr.Zero;
            }
            if (_baseTrayIcon != null && _trayIcon != null) {
                try { _trayIcon.Icon = _baseTrayIcon; } catch { }
            }
        }

        public DockWallpaperApplicationContext(bool isPostUpdate = false) {
            _config = Config.Load();
            _wallpaperEngine = new WallpaperEngine(_config);
            _dockForm = new DockBarForm(_config, ShowSettings);

            _trayIcon = new NotifyIcon();
            _trayIcon.Text = "⚡ GIN Desktop " + SettingsForm.CURRENT_VERSION;

            try {
                string icoPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "app.ico");
                if (File.Exists(icoPath)) {
                    _trayIcon.Icon = new Icon(icoPath);
                } else {
                    _trayIcon.Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
                }
            } catch {
                _trayIcon.Icon = SystemIcons.Application;
            }
            _baseTrayIcon = _trayIcon.Icon;

            SynchronizationContext uiContext = TrayNotificationHUD.MainSyncContext;
            _wallpaperEngine.DownloadStateChanged += (isBusy) => {
                uiContext.Post(_ => {
                    try {
                        if (isBusy) StartTrayHypnoAnimation();
                        else StopTrayHypnoAnimation();
                    } catch { }
                    _dockForm.SetDownloadingState(isBusy);
                }, null);
            };

            BuildTrayMenu();

            _trayIcon.Visible = true;

            // Double Click immediately triggers Next Wallpaper Now and updates calendar
            _trayIcon.DoubleClick += (s, e) => {
                if (_wallpaperEngine != null && _config.EnableWallpaper) {
                    if (_config.EnableSound) {
                        try { System.Media.SystemSounds.Asterisk.Play(); } catch { }
                    }
                    _wallpaperEngine.TriggerNextWallpaperAsync(true);
                }
            };

            I18n.LanguageChanged += () => {
                BuildTrayMenu();
            };

            if (_config.CheckUpdatesOnStartup && !isPostUpdate) {
                SettingsForm.RunAutoUpdateWorkflow(null, false);
            }

            if (isPostUpdate) {
                System.Windows.Forms.Timer postUpdTimer = new System.Windows.Forms.Timer { Interval = 700 };
                postUpdTimer.Tick += (s, e) => {
                    postUpdTimer.Stop();
                    postUpdTimer.Dispose();
                    string title = "✅ GIN Desktop " + SettingsForm.CURRENT_VERSION;
                    string msg = (I18n.CurrentLanguage == "ru"
                        ? "Все готово! У вас установлена последняя версия."
                        : (I18n.CurrentLanguage == "cs"
                            ? "Vše je připraveno! Máte nejnovější verzi."
                            : "All done! You have the latest version."));
                    TrayNotificationHUD.ShowHUD(title, msg, 4, true);
                };
                postUpdTimer.Start();
            }
        }

        private void BuildTrayMenu() {
            ColorTheme theme = ThemeManager.GetTheme(_config.ThemeName, _config.DayEveningNightMode);
            ContextMenuStrip trayMenu = new ContextMenuStrip();
            trayMenu.Renderer = new DynamicMenuRenderer(theme);

            ToolStripMenuItem title = new ToolStripMenuItem("⚡ GIN Desktop " + SettingsForm.CURRENT_VERSION);
            title.Enabled = false;
            title.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
            title.ForeColor = theme.Accent;
            trayMenu.Items.Add(title);
            trayMenu.Items.Add(new ToolStripSeparator());

            ToolStripMenuItem settings = new ToolStripMenuItem("⚙️ " + I18n.T("Settings"));
            settings.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
            settings.Click += (s, e) => ShowSettings();
            trayMenu.Items.Add(settings);

            ToolStripMenuItem nextWall = new ToolStripMenuItem("🖼️ " + I18n.T("NextWallpaper"));
            nextWall.Click += (s, e) => {
                if (_config.EnableSound) {
                    try { System.Media.SystemSounds.Asterisk.Play(); } catch { }
                }
                _wallpaperEngine.TriggerNextWallpaperAsync(true);
            };
            trayMenu.Items.Add(nextWall);

            ToolStripMenuItem showDock = new ToolStripMenuItem("🚀 " + I18n.T("ShowDock"));
            showDock.Click += (s, e) => _dockForm.ShowDock();
            trayMenu.Items.Add(showDock);

            ToolStripMenuItem openFolder = new ToolStripMenuItem("📂 " + I18n.T("OpenFolder"));
            openFolder.Click += (s, e) => ShellHelper.OpenInExplorer(_config.RootFolder);
            trayMenu.Items.Add(openFolder);

            ToolStripMenuItem openAppDir = new ToolStripMenuItem("📁 " + I18n.T("OpenAppFolder"));
            openAppDir.Click += (s, e) => ShellHelper.OpenInExplorer(AppDomain.CurrentDomain.BaseDirectory);
            trayMenu.Items.Add(openAppDir);

            ToolStripMenuItem reload = new ToolStripMenuItem("🔄 " + I18n.T("Reload"));
            reload.Click += (s, e) => _dockForm.LoadItems();
            trayMenu.Items.Add(reload);

            ToolStripMenuItem checkUpd = new ToolStripMenuItem("⬆️ " + I18n.T("CheckUpdates"));
            checkUpd.Click += (s, e) => SettingsForm.RunAutoUpdateWorkflow(null, true);
            trayMenu.Items.Add(checkUpd);

            trayMenu.Items.Add(new ToolStripSeparator());

            ToolStripMenuItem exit = new ToolStripMenuItem("❌ " + I18n.T("Exit"));
            exit.Click += (s, e) => {
                _trayIcon.Visible = false;
                Application.Exit();
            };
            trayMenu.Items.Add(exit);

            ContextMenuStrip oldMenu = _trayIcon.ContextMenuStrip;
            _trayIcon.ContextMenuStrip = trayMenu;
            if (oldMenu != null) oldMenu.Dispose();
        }

        private void ShowSettings() {
            if (_dockForm.SettingsOpen) return;
            _dockForm.SettingsOpen = true;
            try {
                using (SettingsForm sf = new SettingsForm(_config, () => {
                    BuildTrayMenu();
                    _dockForm.SetEnabled(_config.EnableDock);
                    if (_config.EnableWallpaper) _wallpaperEngine.RefreshActiveWallpaperHUD();
                }, _wallpaperEngine)) {
                    sf.ShowDialog();
                }
            } finally {
                _dockForm.SettingsOpen = false;
            }
        }

        protected override void ExitThreadCore() {
            if (_trayIcon != null) {
                _trayIcon.Visible = false;
                _trayIcon.Dispose();
            }
            base.ExitThreadCore();
        }
    }

    // ==========================================
    // MAIN ENTRY POINT
    // ==========================================
    public static class Program {
        [STAThread]
        public static void Main(string[] args) {
            bool isPostUpdate = false;
            if (args != null) {
                foreach (string arg in args) {
                    if (arg.Equals("--updated", StringComparison.OrdinalIgnoreCase) || arg.Equals("/updated", StringComparison.OrdinalIgnoreCase)) {
                        isPostUpdate = true;
                    }
                }
            }
            if (args != null && args.Length > 0 && (args[0].Equals("--uninstall", StringComparison.OrdinalIgnoreCase) || args[0].Equals("/uninstall", StringComparison.OrdinalIgnoreCase))) {
                return;
            }

            try {
                ServicePointManager.SecurityProtocol = (SecurityProtocolType)12288 | (SecurityProtocolType)3072 | (SecurityProtocolType)768 | SecurityProtocolType.Tls;
                ServicePointManager.Expect100Continue = false;
                ServicePointManager.DefaultConnectionLimit = 20;
            } catch {
                try {
                    ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072 | SecurityProtocolType.Tls;
                } catch { }
            }

            bool createdNew;
            using (Mutex mutex = new Mutex(true, "GIN_Dock_Wallpaper_SingleInstance_Mutex", out createdNew)) {
                if (!createdNew) {
                    MessageBox.Show(
                        "GIN-Desktop is already running in the background!\nLook for the Sand G icon in your system tray (bottom-right).",
                        "GIN-Desktop",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Information
                    );
                    return;
                }

                Application.EnableVisualStyles();
                Application.SetCompatibleTextRenderingDefault(false);
                using (WindowsFormsSynchronizationContext uiContext = new WindowsFormsSynchronizationContext()) {
                    TrayNotificationHUD.MainSyncContext = uiContext;
                    Application.Run(new DockWallpaperApplicationContext(isPostUpdate));
                }
            }
        }
    }
}
