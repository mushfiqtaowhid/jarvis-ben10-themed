namespace Itachi.Core;

public enum PerformanceTier { Auto, Low, Medium, High }

/// <summary>
/// Scales rendering fidelity, MSAA, bloom, raymarch cost, and frame rate cap
/// so JARVIS Ultimatrix runs smoothly from low-end integrated/older Windows PCs
/// all the way up to high-end gaming rigs.
/// </summary>
public sealed record RenderProfile(
    PerformanceTier Tier,
    int MsaaSamples,
    int BloomLevels,
    int MaxFps,
    bool LowCostShader,
    bool UseWarpFallback,
    float BloomStrength,
    string Summary)
{
    public static RenderProfile ForTier(PerformanceTier tier) => tier switch
    {
        PerformanceTier.Low => new(
            PerformanceTier.Low,
            MsaaSamples: 1,
            BloomLevels: 0,
            MaxFps: 30,
            LowCostShader: true,
            UseWarpFallback: true,
            BloomStrength: 0f,
            Summary: "Low-End (no MSAA, no bloom, 30 FPS, fast shader, WARP fallback)"),
        PerformanceTier.Medium => new(
            PerformanceTier.Medium,
            MsaaSamples: 2,
            BloomLevels: 3,
            MaxFps: 60,
            LowCostShader: false,
            UseWarpFallback: true,
            BloomStrength: 0.60f,
            Summary: "Balanced (2x MSAA, 3-pass bloom, 60 FPS)"),
        _ => new(
            PerformanceTier.High,
            MsaaSamples: 4,
            BloomLevels: 5,
            MaxFps: 120,
            LowCostShader: false,
            UseWarpFallback: true,
            BloomStrength: 0.85f,
            Summary: "High-End Ultimate (4x MSAA, 5-pass HDR bloom, up to 120 FPS)")
    };

    public static RenderProfile Detect(string[]? args = null)
    {
        var forced = ParseOverride(args);
        if (forced != PerformanceTier.Auto)
            return ForTier(forced);

        int cores = Environment.ProcessorCount;
        long ramBytes = 0;
        try { ramBytes = GC.GetGCMemoryInfo().TotalAvailableMemoryBytes; } catch { }
        double ramGb = ramBytes > 0 ? ramBytes / (1024.0 * 1024.0 * 1024.0) : 0;

        // Conservative auto-selection: low-end laptops / VMs / <=4 GB RAM / <=2 cores get Low immediately.
        if (cores <= 2 || (ramGb > 0 && ramGb <= 4.5))
            return ForTier(PerformanceTier.Low);
        if (cores <= 6 || (ramGb > 0 && ramGb <= 9.0))
            return ForTier(PerformanceTier.Medium);

        return ForTier(PerformanceTier.High);
    }

    static PerformanceTier ParseOverride(string[]? args)
    {
        if (args != null)
        {
            if (args.Contains("--low", StringComparer.OrdinalIgnoreCase) || args.Contains("--potato", StringComparer.OrdinalIgnoreCase))
                return PerformanceTier.Low;
            if (args.Contains("--medium", StringComparer.OrdinalIgnoreCase) || args.Contains("--balanced", StringComparer.OrdinalIgnoreCase))
                return PerformanceTier.Medium;
            if (args.Contains("--high", StringComparer.OrdinalIgnoreCase) || args.Contains("--ultimate", StringComparer.OrdinalIgnoreCase))
                return PerformanceTier.High;
        }

        var env = Environment.GetEnvironmentVariable("JARVIS_TIER")?.Trim().ToLowerInvariant();
        return env switch
        {
            "low" or "potato" or "lite" => PerformanceTier.Low,
            "medium" or "balanced" or "mid" => PerformanceTier.Medium,
            "high" or "ultra" or "ultimate" => PerformanceTier.High,
            _ => PerformanceTier.Auto
        };
    }

    public static bool ForceWarp(string[]? args = null) =>
        (args?.Contains("--warp", StringComparer.OrdinalIgnoreCase) ?? false) ||
        string.Equals(Environment.GetEnvironmentVariable("JARVIS_WARP"), "1", StringComparison.OrdinalIgnoreCase);
}
