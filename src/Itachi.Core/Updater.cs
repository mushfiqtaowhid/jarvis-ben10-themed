using System.Net.Http;
using System.Reflection;
using System.Text.Json;

namespace Itachi.Core;

public sealed record UpdateInfo(bool HasUpdate, string CurrentVersion, string LatestVersion, string ReleaseUrl, string? DownloadUrl, string? Notes);

/// <summary>
/// Lightweight GitHub Releases auto-updater for Jarvis 10.
/// Checks https://api.github.com/repos/mushfiqtaowhid/jarvis-ben10-themed/releases/latest
/// with zero background blocking and never executes unsigned binaries silently.
/// </summary>
public static class AutoUpdater
{
    public const string Repo = "mushfiqtaowhid/jarvis-ben10-themed";
    const string LatestApi = $"https://api.github.com/repos/{Repo}/releases/latest";

    static readonly HttpClient Client = new() { Timeout = TimeSpan.FromSeconds(10) };

    public static string CurrentVersion
    {
        get
        {
            var v = Assembly.GetEntryAssembly()?.GetName().Version ?? typeof(AutoUpdater).Assembly.GetName().Version;
            return v != null ? $"{v.Major}.{v.Minor}.{v.Build}" : "1.2.0";
        }
    }

    public static async Task<UpdateInfo> CheckAsync(CancellationToken ct = default)
    {
        var current = CurrentVersion;
        using var req = new HttpRequestMessage(HttpMethod.Get, LatestApi);
        req.Headers.UserAgent.ParseAdd($"Jarvis10/{current} (https://mushfiqtaowhid.cv)");
        req.Headers.Accept.ParseAdd("application/vnd.github+json");

        using var res = await Client.SendAsync(req, ct);
        res.EnsureSuccessStatusCode();

        using var doc = JsonDocument.Parse(await res.Content.ReadAsStringAsync(ct));
        var root = doc.RootElement;
        var tag = (root.TryGetProperty("tag_name", out var t) ? t.GetString() : null) ?? current;
        var cleanTag = tag.TrimStart('v', 'V');
        var url = (root.TryGetProperty("html_url", out var u) ? u.GetString() : null)
            ?? $"https://github.com/{Repo}/releases/latest";
        var body = root.TryGetProperty("body", out var b) ? b.GetString() : null;

        string? exeUrl = null;
        if (root.TryGetProperty("assets", out var assets) && assets.ValueKind == JsonValueKind.Array)
        {
            foreach (var asset in assets.EnumerateArray())
            {
                var name = asset.TryGetProperty("name", out var n) ? n.GetString() ?? "" : "";
                if (name.EndsWith(".exe", StringComparison.OrdinalIgnoreCase))
                {
                    exeUrl = asset.TryGetProperty("browser_download_url", out var dl) ? dl.GetString() : null;
                    break;
                }
            }
        }

        bool hasUpdate = IsNewer(cleanTag, current);
        return new UpdateInfo(hasUpdate, current, cleanTag, url, exeUrl, body);
    }

    static bool IsNewer(string latest, string current)
    {
        if (Version.TryParse(Normalize(latest), out var l) && Version.TryParse(Normalize(current), out var c))
            return l > c;
        return !string.Equals(latest, current, StringComparison.OrdinalIgnoreCase);
    }

    static string Normalize(string v)
    {
        var core = v.Split('-', '+')[0].Trim();
        var parts = core.Split('.');
        return parts.Length switch
        {
            1 => $"{core}.0.0",
            2 => $"{core}.0",
            _ => string.Join('.', parts.Take(3))
        };
    }
}
