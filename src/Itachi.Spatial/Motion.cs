using System.Numerics;
using System.Text.Json;
using Itachi.Core;

namespace Itachi.Spatial;

/// <summary>The moments sound and picture share. Both are made from this one file, so a part is heard on the frame it seats.</summary>
public static class Cue
{
    static readonly JsonElement R = JsonDocument.Parse(File.ReadAllText(Path.Combine(Assets.Root, "cues.json"))).RootElement;
    static float F(string a, string b) => R.GetProperty(a).GetProperty(b).GetSingle(); static float[] L(string a, string b) => [.. R.GetProperty(a).GetProperty(b).EnumerateArray().Select(x => x.GetSingle())];
    public static readonly float[] Cage = L("boot", "cage"), Gimbal = L("boot", "gimbal"), DeepCage = L("deepen", "cage");
    public static readonly float Lens = F("boot", "lens"), Ignite = F("boot", "ignite"), Travel = F("boot", "travel"), Dock = F("boot", "dock"), Unlock = F("deepen", "unlock"), Spin = F("deepen", "spin"), Peak = F("deepen", "peak"), DeepEnd = F("deepen", "end"), RelaxLock = F("relax", "lock"), RelaxEnd = F("relax", "end"), Lock = F("panel", "lock"), Glass = F("panel", "glass"), PanelEnd = F("panel", "end");
}

public static class Assets
{
    public static string Root { get; } = Find();
    static string Find() { for (var d = new DirectoryInfo(AppContext.BaseDirectory); d != null; d = d.Parent) { var p = Path.Combine(d.FullName, "assets"); if (File.Exists(Path.Combine(p, "cues.json"))) return p; } throw new FileNotFoundException("The assets folder is missing next to Jarvis 10."); }
}

public static class Mo
{
    public static float Sat(float t) => Math.Clamp(t, 0, 1);
    public static float Ease(float t) { t = Sat(t); return t * t * t * (t * (6 * t - 15) + 10); }
    public static float Out(float t) { t = Sat(t); return 1 - MathF.Pow(1 - t, 4); }
    /// <summary>A heavy part on a rail: it accelerates, arrives at speed and stops dead, because it has met something solid.</summary>
    public static float Seat(float t, float at, float travel) { var u = Sat((t - at + travel) / travel); return u * u * (2.2f - 1.2f * u); }
    /// <summary>What the structure does when a part hits it: a few milliseconds of ringing.</summary>
    public static float Knock(float t, float at, float f = 26, float d = .055f) { var u = t - at; return u < 0 || u > .5f ? 0 : MathF.Exp(-u / d) * MathF.Sin(u * f * MathF.Tau); }
    public static float Mix(float a, float b, float t) => a + (b - a) * t;
}

/// <summary>Follows a target like something with mass. <see cref="Still"/> lets the renderer stop when nothing moves.</summary>
public struct Spring(float v, float speed = 9, float damping = .86f)
{
    public float V = v, To = v, Vel = 0; readonly float _w = speed, _z = damping; public readonly bool Still => MathF.Abs(To - V) < .0015f * Math.Max(1, MathF.Abs(To)) && MathF.Abs(Vel) < .01f * Math.Max(1, MathF.Abs(To));
    public void Step(float dt) { for (int n = Math.Max(1, (int)(dt / .006f)), i = 0; i < n; i++) { var h = dt / n; Vel += (_w * _w * (To - V) - 2 * _z * _w * Vel) * h; V += Vel * h; } if (Still) { V = To; Vel = 0; } }
    public void Jump(float v) { V = To = v; Vel = 0; }
}

public static class Tone
{
    // Ben 10 Omnitrix / Ultimatrix palette. Cyan slot = Omnitrix electric green; Crimson slot = Ultimatrix evolution lime (or Albedo red in shader when Original=true).
    public static readonly Vector4 Ice = new(.91f, 1f, .93f, 1), Mist = new(.76f, .96f, .80f, .88f), Faint = new(.58f, .86f, .64f, .80f), Cyan = new(.10f, .98f, .26f, 1), Ink = new(.46f, 1f, .56f, 1), Crimson = new(.36f, 1f, .10f, 1), Albedo = new(1f, .14f, .16f, 1), Amber = new(1f, .80f, .22f, 1), Good = new(.22f, .98f, .46f, 1), Black = new(.008f, .042f, .016f, 1);
    public static Vector4 Al(this Vector4 c, float a) => c with { W = c.W * a };
}
