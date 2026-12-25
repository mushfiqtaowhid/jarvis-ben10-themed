// Jarvis 10 Setup & Uninstaller — created by mushfiqtaowhid.
// Single-file Windows installer compiled with built-in C# compiler (C# 5, .NET Framework 4.8).
// Runs on any Windows 10 (1809+) or Windows 11 PC without administrator rights or prerequisites.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Jarvis 10 Setup")]
[assembly: AssemblyProduct("Jarvis 10")]
[assembly: AssemblyCompany("mushfiqtaowhid")]
[assembly: AssemblyVersion("1.1.0.0")]
[assembly: AssemblyFileVersion("1.1.0.0")]

static class Setup
{
    const string Key = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\Jarvis10";
    const string List = "installed.txt";
    public static string Version { get { return Assembly.GetExecutingAssembly().GetName().Version.ToString(3); } }
    public static string Home { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Itachi"); } }
    static string Menu { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "Jarvis 10.lnk"); } }
    static string Desk { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "Jarvis 10.lnk"); } }
    static string Boot { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Startup), "Jarvis 10.lnk"); } }

    [DllImport("ntdll.dll")] static extern int RtlGetVersion(ref OS v);
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct OS { public int Size, Major, Minor, Build, Platform; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string Pack; }
    static int Build() { var v = new OS(); v.Size = Marshal.SizeOf(v); return RtlGetVersion(ref v) == 0 ? v.Build : 0; }
    static Stream Payload() { return Assembly.GetExecutingAssembly().GetManifestResourceStream("payload.zip"); }

    // Jarvis10-Setup.exe                           normal interactive window (Start with Windows ON by default)
    // Jarvis10-Setup.exe /S [/D=folder] [/N]       silent install; /NOSTARTUP skips startup shortcut
    // Uninstall.exe [/S] [/ALL]                    /ALL also deletes memory, keys and models
    [STAThread] static int Main(string[] a)
    {
        Application.EnableVisualStyles(); Application.SetCompatibleTextRenderingDefault(false);
        var silent = a.Contains("/S"); var plain = a.Contains("/N"); var noStartup = a.Contains("/NOSTARTUP");
        var at = a.Where(x => x.StartsWith("/D=")).Select(x => x.Substring(3)).FirstOrDefault();
        bool remove; using (var p = Payload()) remove = p == null;
        try
        {
            if (remove)
            {
                var here = a.Where(x => x.StartsWith("/FROM=")).Select(x => x.Substring(6)).FirstOrDefault();
                if (here == null)
                {
                    here = Path.GetDirectoryName(Application.ExecutablePath);
                    if (!File.Exists(Path.Combine(here, List))) throw new InvalidOperationException("This isn't an installed copy of Jarvis 10.");
                    var copy = Path.Combine(Path.GetTempPath(), "Jarvis10-Uninstall-" + Guid.NewGuid().ToString("n").Substring(0, 8) + ".exe");
                    File.Copy(Application.ExecutablePath, copy);
                    Process.Start(new ProcessStartInfo(copy, "\"/FROM=" + here + "\" " + string.Join(" ", a)) { UseShellExecute = false, WorkingDirectory = Path.GetTempPath() });
                    return 0;
                }
                if (silent) { Remove(here, a.Contains("/ALL"), plain); return 0; }
                Application.Run(new Window(true, here)); return 0;
            }
            if (Build() < 17763) throw new InvalidOperationException("Jarvis 10 needs Windows 10 version 1809 (build 17763) or newer, or Windows 11.");
            if (silent) { Install(at ?? Default(), !plain, !plain, !plain && !noStartup, delegate { }); return 0; }
            Application.Run(new Window(false, at ?? Default())); return 0;
        }
        catch (Exception e)
        {
            if (silent) { Console.Error.WriteLine(e.Message); File.WriteAllText(Path.Combine(Path.GetTempPath(), "Jarvis10-setup-error.txt"), e.ToString()); }
            else MessageBox.Show(e.Message, "Jarvis 10", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return 1;
        }
    }

    public static string Default()
    {
        using (var k = Registry.CurrentUser.OpenSubKey(Key))
        {
            var was = k == null ? null : k.GetValue("InstallLocation") as string;
            if (!string.IsNullOrEmpty(was) && File.Exists(Path.Combine(was, List))) return was;
        }
        return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs", "Jarvis10");
    }

    public static string Proper(string dir)
    {
        dir = Path.GetFullPath(dir.Trim());
        if (File.Exists(Path.Combine(dir, List)) || !Directory.Exists(dir) || !Directory.EnumerateFileSystemEntries(dir).Any()) return dir;
        var own = Path.Combine(dir, "Jarvis10");
        if (File.Exists(Path.Combine(own, List)) || !Directory.Exists(own) || !Directory.EnumerateFileSystemEntries(own).Any()) return own;
        throw new InvalidOperationException("That folder already has other files in it. Choose an empty one.");
    }

    static void Quit(string dir)
    {
        var cli = Path.Combine(dir, "app", "itachi-cli.exe");
        Func<List<Process>> mine = () => Process.GetProcesses().Where(p => { try { return p.MainModule.FileName.StartsWith(dir.TrimEnd('\\') + "\\", StringComparison.OrdinalIgnoreCase) && p.Id != Process.GetCurrentProcess().Id; } catch { return false; } }).ToList();
        if (mine().Count == 0) return;
        if (File.Exists(cli)) try { using (var q = Process.Start(new ProcessStartInfo(cli, "quit") { UseShellExecute = false, CreateNoWindow = true })) q.WaitForExit(6000); } catch (System.ComponentModel.Win32Exception) { }
        for (int i = 0; i < 25 && mine().Count > 0; i++) Thread.Sleep(200);
        foreach (var p in mine()) try { p.Kill(); p.WaitForExit(4000); } catch (Exception e) { if (!(e is InvalidOperationException || e is System.ComponentModel.Win32Exception)) throw; }
    }

    public static void Install(string dir, bool menu, bool desktop, bool startup, Action<int> step)
    {
        dir = Proper(dir); var need = 0L;
        using (var s = Payload()) using (var z = new ZipArchive(s)) need = z.Entries.Sum(e => e.Length);
        var drive = new DriveInfo(Path.GetPathRoot(dir));
        if (drive.AvailableFreeSpace < need + 150000000) throw new InvalidOperationException("Not enough free space on " + drive.Name + ". Jarvis 10 needs about " + (need / 1000000 + 150) + " MB.");
        var list = Path.Combine(dir, List); var before = File.Exists(list) ? File.ReadAllLines(list) : new string[0];
        if (before.Length > 0) Quit(dir); Directory.CreateDirectory(dir);
        var root = dir.TrimEnd('\\') + "\\"; var now = new List<string>(); var done = 0L;
        using (var s = Payload()) using (var z = new ZipArchive(s))
        {
            foreach (var e in z.Entries) if (e.Name.Length > 0) now.Add(e.FullName.Replace('/', '\\'));
            File.WriteAllLines(list, before.Union(now).ToArray());
            foreach (var e in z.Entries)
            {
                if (e.Name.Length == 0) continue;
                var to = Path.GetFullPath(Path.Combine(dir, e.FullName.Replace('/', '\\')));
                if (!to.StartsWith(root, StringComparison.OrdinalIgnoreCase)) throw new InvalidDataException("The installer is damaged. Download it again.");
                Directory.CreateDirectory(Path.GetDirectoryName(to));
                e.ExtractToFile(to, true);
                done += e.Length;
                if (need > 0) step((int)(done * 100 / need));
            }
        }
        foreach (var old in before.Except(now, StringComparer.OrdinalIgnoreCase)) Delete(root, old);
        File.WriteAllLines(list, now.ToArray());
        var exe = Path.Combine(dir, "app", "ItachiSpatial.exe");
        if (!menu) return;
        Link(Menu, exe, "");
        if (desktop) Link(Desk, exe, "");
        if (startup) Link(Boot, exe, "--quiet-start --rest");
        using (var k = Registry.CurrentUser.CreateSubKey(Key))
        {
            var un = Path.Combine(dir, "Uninstall.exe");
            k.SetValue("DisplayName", "Jarvis 10");
            k.SetValue("Publisher", "mushfiqtaowhid");
            k.SetValue("DisplayVersion", Version);
            k.SetValue("DisplayIcon", exe);
            k.SetValue("InstallLocation", dir);
            k.SetValue("UninstallString", "\"" + un + "\"");
            k.SetValue("QuietUninstallString", "\"" + un + "\" /S");
            k.SetValue("EstimatedSize", (int)(need / 1024), RegistryValueKind.DWord);
            k.SetValue("NoModify", 1, RegistryValueKind.DWord);
            k.SetValue("NoRepair", 1, RegistryValueKind.DWord);
        }
    }

    static void Link(string at, string exe, string args)
    {
        var t = Type.GetTypeFromProgID("WScript.Shell"); var shell = Activator.CreateInstance(t);
        var l = t.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { at });
        Action<string, string> set = (n, v) => l.GetType().InvokeMember(n, BindingFlags.SetProperty, null, l, new object[] { v });
        set("TargetPath", exe); set("Arguments", args); set("WorkingDirectory", Path.GetDirectoryName(exe)); set("Description", "Jarvis 10 — Ben 10 Omnitrix & Ultimatrix AI Assistant");
        l.GetType().InvokeMember("Save", BindingFlags.InvokeMethod, null, l, null);
    }

    static void Unlink(string at, string dir)
    {
        if (!File.Exists(at)) return;
        var t = Type.GetTypeFromProgID("WScript.Shell"); var shell = Activator.CreateInstance(t);
        var l = t.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { at });
        var to = l.GetType().InvokeMember("TargetPath", BindingFlags.GetProperty, null, l, null) as string ?? "";
        if (to.StartsWith(dir.TrimEnd('\\') + "\\", StringComparison.OrdinalIgnoreCase)) File.Delete(at);
    }

    static void Delete(string root, string f)
    {
        var p = Path.GetFullPath(Path.Combine(root, f)); if (!p.StartsWith(root, StringComparison.OrdinalIgnoreCase)) return;
        for (int i = 0; File.Exists(p); i++) try { File.SetAttributes(p, FileAttributes.Normal); File.Delete(p); } catch (Exception e) { if (i > 15 || !(e is IOException || e is UnauthorizedAccessException)) throw; Thread.Sleep(200); }
        for (var d = Path.GetDirectoryName(p); d.Length >= root.Length && Directory.Exists(d) && !Directory.EnumerateFileSystemEntries(d).Any(); d = Path.GetDirectoryName(d)) Directory.Delete(d);
    }

    public static void Remove(string dir, bool all, bool plain)
    {
        var list = Path.Combine(dir, List); if (!File.Exists(list)) throw new InvalidOperationException("This isn't an installed copy of Jarvis 10.");
        var root = Path.GetFullPath(dir).TrimEnd('\\') + "\\"; Quit(dir);
        foreach (var f in File.ReadAllLines(list).Where(x => x.Length > 0)) Delete(root, f);
        foreach (var log in new[] { "app\\spatial.log", "app\\shell.log" }) Delete(root, log);
        Delete(root, List);
        if (Directory.Exists(dir) && !Directory.EnumerateFileSystemEntries(dir).Any()) Directory.Delete(dir);
        if (!plain) { Unlink(Menu, dir); Unlink(Desk, dir); Unlink(Boot, dir); Registry.CurrentUser.DeleteSubKeyTree(Key, false); }
        if (all && !plain) foreach (var d in new[] { "data", "models" }) { var p = Path.Combine(Home, d); if (Directory.Exists(p)) Directory.Delete(p, true); }
    }
}

sealed class Window : Form
{
    static readonly Color Ground = Color.FromArgb(6, 17, 9), Ice = Color.FromArgb(236, 255, 239), Mist = Color.FromArgb(156, 200, 166), Green = Color.FromArgb(25, 250, 66);
    [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int a, ref int v, int n);
    readonly Label _say; readonly Button _go; readonly TextBox _dir; readonly CheckBox _a, _b, _c; readonly Panel _bar, _fill; readonly bool _remove; bool _busy, _done; string _at;

    public Window(bool remove, string dir)
    {
        _remove = remove; _at = dir;
        Text = remove ? "Remove Jarvis 10" : "Jarvis 10 Setup";
        AutoScaleDimensions = new SizeF(96, 96); AutoScaleMode = AutoScaleMode.Dpi;
        ClientSize = new Size(600, remove ? 300 : 440);
        BackColor = Ground; ForeColor = Ice; Font = new Font("Segoe UI", 10.5f);
        FormBorderStyle = FormBorderStyle.FixedSingle; MaximizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        Say("JARVIS 10", 40, 24, 24, Green);
        Say(remove ? "Remove Jarvis 10 from this PC?" : "Version " + Setup.Version + " · Omnitrix & Ultimatrix Edition by @mushfiqtaowhid", 42, 74, 10f, Mist);
        if (!remove)
        {
            Say("Install folder", 42, 122, 10.5f, Mist);
            _dir = new TextBox { Text = dir, Left = 44, Top = 150, Width = 410, BackColor = Color.FromArgb(12, 34, 18), ForeColor = Ice, BorderStyle = BorderStyle.FixedSingle, AccessibleName = "Install folder" };
            Controls.Add(_dir);
            var other = Press("Change", 466, 146, 92, false);
            other.Click += delegate { using (var d = new FolderBrowserDialog { Description = "Where should Jarvis 10 be installed?" }) if (d.ShowDialog(this) == DialogResult.OK) try { _dir.Text = Setup.Proper(d.SelectedPath); } catch (Exception e) { _say.Text = e.Message; } };
            _a = Tick("Create desktop shortcut", 198, true);
            _b = Tick("Start Jarvis 10 automatically with Windows (recommended)", 232, true);
            _c = Tick("Launch Jarvis 10 when setup finishes", 266, true);
        }
        else { _a = Tick("Also delete my memory, saved keys and downloaded models", 124, false); }
        _bar = new Panel { Left = 44, Top = ClientSize.Height - 122, Width = 512, Height = 5, BackColor = Color.FromArgb(20, 52, 28), Visible = false };
        _fill = new Panel { Left = 0, Top = 0, Width = 0, Height = 5, BackColor = Green };
        _bar.Controls.Add(_fill); Controls.Add(_bar);
        _say = Say(remove ? "Files you made yourself are never touched." : "No admin rights required. Self-contained Windows 10/11 build.", 42, ClientSize.Height - 102, 10, Mist);
        _say.AutoSize = false; _say.Size = new Size(516, 44);
        _go = Press(remove ? "Remove" : "Install", 418, ClientSize.Height - 54, 140, true);
        _go.Click += async delegate { await Go(); };
        AcceptButton = _go;
        HandleCreated += delegate { int on = 1, ground = 0x091106; DwmSetWindowAttribute(Handle, 20, ref on, 4); DwmSetWindowAttribute(Handle, 35, ref ground, 4); };
        FormClosing += (s, e) => { if (_busy) e.Cancel = true; };
    }

    Label Say(string t, int x, int y, float size, Color c) { var l = new Label { Text = t, Left = x, Top = y, AutoSize = true, ForeColor = c, Font = new Font("Segoe UI", size) }; Controls.Add(l); return l; }
    CheckBox Tick(string t, int y, bool on) { var c = new CheckBox { Text = t, Left = 44, Top = y, AutoSize = true, Checked = on, ForeColor = Ice }; Controls.Add(c); return c; }
    Button Press(string t, int x, int y, int w, bool main) { var b = new Button { Text = t, Left = x, Top = y, Width = w, Height = 34, FlatStyle = FlatStyle.Flat, ForeColor = main ? Ground : Ice, BackColor = main ? Green : Ground }; b.FlatAppearance.BorderColor = main ? Green : Color.FromArgb(38, 86, 50); Controls.Add(b); return b; }

    async Task Go()
    {
        if (_done)
        {
            if (!_remove && _c != null && _c.Checked)
            {
                var exe = Path.Combine(_at, "app", "ItachiSpatial.exe");
                if (File.Exists(exe)) Process.Start(new ProcessStartInfo(exe) { UseShellExecute = true, WorkingDirectory = Path.GetDirectoryName(exe) });
            }
            Close(); return;
        }
        _busy = true; _go.Enabled = false; _bar.Visible = true;
        var at = _remove ? _at : _dir.Text; bool desk = !_remove && _a.Checked, boot = !_remove && _b.Checked, all = _remove && _a.Checked;
        try
        {
            await Task.Run(() =>
            {
                if (_remove) { Setup.Remove(at, all, false); return; }
                Setup.Install(at, true, desk, boot, p => BeginInvoke((Action)(() => { _fill.Width = _bar.Width * p / 100; })));
            });
            _at = _remove ? at : Setup.Proper(at); _fill.Width = _bar.Width; _done = true; _go.Text = "Finish";
            _say.Text = _remove ? "Removed." : "Installed! Jarvis 10 is ready (press Ctrl+Alt+Space to type or Ctrl+Alt+V to talk).";
        }
        catch (Exception e) { _say.Text = e.Message; _bar.Visible = false; }
        finally { _busy = false; _go.Enabled = true; }
    }
}
