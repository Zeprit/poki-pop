param([string]$ProjectDir)

$code = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

public static class PopSynth {
    const int SR = 44100;

    // layer: tone = {0, f0, f1, dur, type(0 sine,1 tri,2 square), vol, delay}
    //        noise = {1, dur, vol, freq, q, delay}
    public static double[] Render(List<double[]> layers, int seed) {
        double len = 0;
        foreach (var l in layers) len = Math.Max(len, l[0] == 0 ? l[6] + l[3] + 0.02 : l[5] + l[1]);
        int n = (int)Math.Ceiling(len * SR) + 1;
        var mix = new double[n];
        var rnd = new Random(seed);

        foreach (var l in layers) {
            if (l[0] == 0) {
                double f0 = l[1], f1 = Math.Max(30, l[2]), dur = l[3], vol = l[5];
                int type = (int)l[4];
                int start = (int)Math.Floor(l[6] * SR), cnt = (int)Math.Floor((dur + 0.02) * SR);
                double ph = 0;
                for (int j = 0; j < cnt && start + j < n; j++) {
                    double t = (double)j / SR, k = Math.Min(t / dur, 1);
                    double f = f0 * Math.Pow(f1 / f0, k);
                    ph += f / SR; ph -= Math.Floor(ph);
                    double w = 0;
                    if (type == 0) w = Math.Sin(2 * Math.PI * ph);
                    else {
                        // band-limited, zoals de oscillators in de browser
                        for (int h = 1; h <= 41 && h * f < 20000; h += 2) {
                            double s = Math.Sin(2 * Math.PI * h * ph);
                            if (type == 1) w += (((h - 1) / 2) % 2 == 0 ? 1 : -1) * s / (h * h) * 8 / (Math.PI * Math.PI);
                            else w += s / h * 4 / Math.PI;
                        }
                    }
                    double g = vol * Math.Pow(0.001 / vol, k);
                    mix[start + j] += w * g;
                }
            } else {
                double dur = l[1], vol = l[2], freq = l[3], q = l[4];
                int start = (int)Math.Floor(l[5] * SR), cnt = (int)Math.Floor(dur * SR);
                double w0 = 2 * Math.PI * freq / SR, al = Math.Sin(w0) / (2 * q), a0 = 1 + al;
                double b0 = al / a0, b2 = -al / a0, a1 = -2 * Math.Cos(w0) / a0, a2 = (1 - al) / a0;
                double x1 = 0, x2 = 0, y1 = 0, y2 = 0;
                for (int j = 0; j < cnt && start + j < n; j++) {
                    double inp = (rnd.NextDouble() * 2 - 1) * Math.Pow(1 - (double)j / cnt, 2);
                    double o = b0 * inp + b2 * x2 - a1 * y1 - a2 * y2;
                    x2 = x1; x1 = inp; y2 = y1; y1 = o;
                    mix[start + j] += o * vol;
                }
            }
        }

        // te luid? dan het hele geluid zachter (geen clipping = geen gekraak)
        double peak = 0;
        foreach (var v in mix) peak = Math.Max(peak, Math.Abs(v));
        if (peak > 0.95) for (int i = 0; i < n; i++) mix[i] *= 0.95 / peak;
        // laatste 3 ms uitfaden
        int fade = (int)(0.003 * SR);
        for (int i = 0; i < fade && i < n; i++) mix[n - 1 - i] *= (double)i / fade;
        return mix;
    }

    public static double WriteWav(string path, double[] data) {
        using (var fs = new FileStream(path, FileMode.Create))
        using (var bw = new BinaryWriter(fs)) {
            int bytes = data.Length * 2;
            bw.Write(Encoding.ASCII.GetBytes("RIFF")); bw.Write(36 + bytes);
            bw.Write(Encoding.ASCII.GetBytes("WAVE"));
            bw.Write(Encoding.ASCII.GetBytes("fmt ")); bw.Write(16); bw.Write((short)1); bw.Write((short)1);
            bw.Write(SR); bw.Write(SR * 2); bw.Write((short)2); bw.Write((short)16);
            bw.Write(Encoding.ASCII.GetBytes("data")); bw.Write(bytes);
            foreach (var v in data) bw.Write((short)Math.Max(-32768, Math.Min(32767, Math.Round(v * 32767))));
        }
        return (double)data.Length / SR;
    }
}
"@
Add-Type -TypeDefinition $code -Language CSharp

function T($f0, $f1, $dur, $type, $vol, $delay = 0) { , [double[]]@(0, $f0, $f1, $dur, $type, $vol, $delay) }
function N($dur, $vol, $freq, $q, $delay = 0) { , [double[]]@(1, $dur, $vol, $freq, $q, $delay) }
$SINE = 0; $TRI = 1; $SQR = 2

$sounds = [ordered]@{}
for ($l = 0; $l -le 4; $l++) {
    $sounds["sfxPopPrepop$l"] = @( (T (260 * (1 + $l * 0.3)) (520 * (1 + $l * 0.4)) (0.07 + $l * 0.03) $SINE 0.18) )
}
for ($l = 0; $l -le 3; $l++) {
    $ls = @( (N 0.09 1.1 2200 0.7), (T 900 140 0.14 $SINE 0.55), (T 1800 500 0.05 $TRI 0.25), (N 0.04 0.5 5000 1.5 0.03) )
    if ($l -gt 0) {
        $rs = @(1, 1.25, 1.5)
        for ($i = 0; $i -lt 3; $i++) {
            $f = 520 * (1 + $l * 0.25) * $rs[$i]
            $ls += , (T $f ($f * 1.02) 0.25 $TRI 0.1 (0.04 + $i * 0.03))
        }
        $ls += , (N 0.2 (0.5 + $l * 0.2) 600 0.6)
    }
    $sounds["sfxPopPop$l"] = $ls
}
$sounds["sfxPopUnpop"]       = @( (T 620 260 0.12 $SINE 0.25), (N 0.06 0.25 900 1) )
$sounds["sfxPopLand"]        = @( (N 0.05 0.25 500 1) )
$sounds["sfxPopBounceTone"]  = @( (T 380 220 0.07 $SINE 0.3) )
$sounds["sfxPopBounceNoise"] = @( (N 0.03 0.2 2500 2) )
$sounds["sfxPopBump"]        = @( (T 250 160 0.06 $SINE 0.15) )
$sounds["sfxPopNope"]        = @( (T 220 180 0.1 $SQR 0.06), (T 200 150 0.12 $SQR 0.06 0.12) )
$sounds["sfxPopFall"]        = @( (T 500 120 0.4 $TRI 0.15) )
$win = @(, (N 0.1 0.6 1500 0.8))
$notes = @(523, 659, 784, 1047, 1319)
for ($i = 0; $i -lt 5; $i++) { $win += , (T $notes[$i] ($notes[$i] * 1.01) 0.18 $TRI 0.18 (0.08 + $i * 0.08)) }
$sounds["sfxPopWin"]   = $win
$sounds["sfxPopFlick"] = @( (N 0.035 0.9 3200 1.2), (T 1400 350 0.05 $TRI 0.3) )

$seed = 1
foreach ($name in $sounds.Keys) {
    $dir = Join-Path $ProjectDir "sounds\$name"
    New-Item -ItemType Directory -Force $dir | Out-Null
    $list = New-Object 'System.Collections.Generic.List[double[]]'
    $layers = $sounds[$name]
    if ($layers[0] -isnot [array]) { $layers = , $layers }	# geluid met maar één laag
    foreach ($layer in $layers) { $list.Add([double[]]$layer) }
    $data = [PopSynth]::Render($list, $seed); $seed++
    $dur = [PopSynth]::WriteWav((Join-Path $dir "$name.wav"), $data)
    $yy = @"
{
  "`$GMSound":"v2",
  "%Name":"$name",
  "audioGroupId":{
    "name":"audiogroup_default",
    "path":"audiogroups/audiogroup_default",
  },
  "bitDepth":1,
  "channelFormat":0,
  "compression":0,
  "compressionQuality":4,
  "conversionMode":0,
  "duration":$($dur.ToString([Globalization.CultureInfo]::InvariantCulture)),
  "exportDir":"",
  "name":"$name",
  "parent":{
    "name":"poki stealth",
    "path":"poki stealth.yyp",
  },
  "preload":false,
  "resourceType":"GMSound",
  "resourceVersion":"2.0",
  "sampleRate":44100,
  "soundFile":"$name.wav",
  "volume":1.0,
}
"@
    [IO.File]::WriteAllText((Join-Path $dir "$name.yy"), $yy, (New-Object Text.UTF8Encoding $false))
    "{0}  {1:N3}s" -f $name, $dur
}
