# Whispers: adds Jason's and Lucia's contact photos to the app.
#
# The mod does not ship them: they belong to Rockstar Games. This script reads the two photos from YOUR copy of the game
# (data\ttdb\ui\ttdb_ui.ttpf) and writes them next to the mod's other portraits. The game's files are only read, and
# nothing goes online. Without the photos, the app shows the letters J and L.
#
# Right-click this file, then "Run with PowerShell". Once is enough.
param([string]$Game, [string]$Out, [switch]$Quiet)
$ErrorActionPreference = 'Stop'

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.IO.Compression;
using System.Text;

public static class WhispersPhotos {
    const int Side = 128, Page = 16384; // each photo is 128 x 128, one 16 KB page

    static ulong Turn(ulong v, int n) { return (v << n) | (v >> (64 - n)); }
    static ulong Mix(ulong v) {
        v = (v ^ (v >> 33)) * 0xFF51AFD7ED558CCDUL;
        v = (v ^ (v >> 33)) * 0xC4CEB9FE1A85EC53UL;
        return v ^ (v >> 33);
    }

    // The game files a texture under the MurmurHash3 of its name. Good for names up to 16 letters.
    public static ulong Key(string name) {
        byte[] b = new byte[16];
        Encoding.ASCII.GetBytes(name.ToLowerInvariant()).CopyTo(b, 0);
        ulong c1 = 0x87C37B91114253D5UL, c2 = 0x4CF5AD432745937FUL, n = (ulong)name.Length;
        ulong h1 = (Turn(BitConverter.ToUInt64(b, 0) * c1, 31) * c2) ^ n;
        ulong h2 = (Turn(BitConverter.ToUInt64(b, 8) * c2, 33) * c1) ^ n;
        h1 += h2; h2 += h1;
        return Mix(h1) + Mix(h2);
    }

    static byte[] Read(FileStream f, long at, int size) {
        byte[] b = new byte[size];
        f.Position = at;
        for (int n = 0; n < size; ) {
            int k = f.Read(b, n, size - n);
            if (k == 0) throw new InvalidDataException("the file ends too early");
            n += k;
        }
        return b;
    }

    public static void Extract(string pack, string name, string png) {
        byte[] body;
        using (FileStream f = new FileStream(pack, FileMode.Open, FileAccess.Read, FileShare.ReadWrite)) {
            byte[] head = Read(f, 0, 8);
            if (Encoding.ASCII.GetString(head, 0, 4) != "RDS5") throw new InvalidDataException("unknown pack format");
            int rows = BitConverter.ToInt32(head, 4) - 1;
            if (rows < 1 || rows > 1000000) throw new InvalidDataException("unknown pack format");
            byte[] row = Read(f, 24, rows * 8);
            long at = (24 + rows * 8L + 255) / 256 * 256;
            byte[] list = Read(f, at, 16);
            int count = BitConverter.ToInt32(list, 8);
            if (Encoding.ASCII.GetString(list, 0, 4) != "ETPF" || count < 1 || count > 1000000) throw new InvalidDataException("unknown texture list");
            byte[] info = Read(f, at + 16, count * 16), keys = Read(f, at + 16 + count * 16L, count * 8);
            ulong key = Key(name);
            int t = 0;
            while (t < count && BitConverter.ToUInt64(keys, t * 8) != key) t++;
            if (t == count) throw new InvalidDataException(name + " is not in the pack");
            uint page = BitConverter.ToUInt32(info, t * 16 + 8) / 4;
            int r = 0;
            while (r < rows && (BitConverter.ToUInt32(row, r * 8 + 4) & 0xFFFFF) != page) r++;
            if (r == rows) throw new InvalidDataException(name + " has no data of its own");
            f.Position = (BitConverter.ToUInt32(row, r * 8) & 0xFFFFFF) * 256L + 2; // after zlib's two bytes
            body = new byte[Page];
            using (DeflateStream z = new DeflateStream(f, CompressionMode.Decompress)) {
                for (int n = 0; n < Page; ) {
                    int k = z.Read(body, n, Page - n);
                    if (k == 0) throw new InvalidDataException(name + " is not the expected size");
                    n += k;
                }
                if (z.ReadByte() != -1) throw new InvalidDataException(name + " is not the expected size");
            }
        }
        using (Bitmap image = Decode(body)) image.Save(png, ImageFormat.Png);
    }

    // The blocks of 4 x 4 pixels are not in reading order: each bit of a block's number moves it right or down.
    static readonly int[] Right = { 0, 0, 1, 2, 0, 4, 0, 8, 16, 0 }, Down = { 1, 2, 0, 0, 4, 0, 8, 0, 0, 16 };

    static Bitmap Decode(byte[] body) {
        Bitmap image = new Bitmap(Side, Side, PixelFormat.Format32bppArgb);
        for (int n = 0; n < Page / 16; n++) {
            int x = 0, y = 0;
            for (int b = 0; b < 10; b++) if ((n >> b & 1) != 0) { x += Right[b]; y += Down[b]; }
            int[] p = Block(body, n * 16);
            for (int i = 0; i < 16; i++) image.SetPixel(x * 4 + i % 4, y * 4 + i / 4, Color.FromArgb(p[i]));
        }
        return image;
    }

    // ---- BC7, the usual format for color textures ----
    // Per mode: subsets, partition bits, rotation bits, index selection bits, color bits, alpha bits, a P bit per end,
    // a P bit per subset, index bits, second index bits.
    static readonly int[][] Modes = {
        new[] { 3, 4, 0, 0, 4, 0, 1, 0, 3, 0 }, new[] { 2, 6, 0, 0, 6, 0, 0, 1, 3, 0 }, new[] { 3, 6, 0, 0, 5, 0, 0, 0, 2, 0 },
        new[] { 2, 6, 0, 0, 7, 0, 1, 0, 2, 0 }, new[] { 1, 0, 2, 1, 5, 6, 0, 0, 2, 3 }, new[] { 1, 0, 2, 0, 7, 8, 0, 0, 2, 2 },
        new[] { 1, 0, 0, 0, 7, 7, 1, 0, 4, 0 }, new[] { 2, 6, 0, 0, 5, 5, 1, 0, 2, 0 } };
    static readonly int[][] Weights = { null, null, new[] { 0, 21, 43, 64 }, new[] { 0, 9, 18, 27, 37, 46, 55, 64 },
        new[] { 0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64 } };
    // Which subset each of the 16 pixels belongs to, for the 64 partitions.
    static readonly string[] Two = (
        "0011001100110011 0001000100010001 0111011101110111 0001001100110111 " +
        "0000000100010011 0011011101111111 0001001101111111 0000000100110111 " +
        "0000000000010011 0011011111111111 0000000101111111 0000000000010111 " +
        "0001011111111111 0000000011111111 0000111111111111 0000000000001111 " +
        "0000100011101111 0111000100000000 0000000010001110 0111001100010000 " +
        "0011000100000000 0000100011001110 0000000010001100 0111001100110001 " +
        "0011000100010000 0000100010001100 0110011001100110 0011011001101100 " +
        "0001011111101000 0000111111110000 0111000110001110 0011100110011100 " +
        "0101010101010101 0000111100001111 0101101001011010 0011001111001100 " +
        "0011110000111100 0101010110101010 0110100101101001 0101101010100101 " +
        "0111001111001110 0001001111001000 0011001001001100 0011101111011100 " +
        "0110100110010110 0011110011000011 0110011010011001 0000011001100000 " +
        "0100111001000000 0010011100100000 0000001001110010 0000010011100100 " +
        "0110110010010011 0011011011001001 0110001110011100 0011100111000110 " +
        "0110110011001001 0110001100111001 0111111010000001 0001100011100111 " +
        "0000111100110011 0011001111110000 0010001011101110 0100010001110111").Split(' ');
    static readonly string[] Three = (
        "0011001102212222 0001001122112221 0000200122112211 0222002200110111 " +
        "0000000011221122 0011001100220022 0022002211111111 0011001122112211 " +
        "0000000011112222 0000111111112222 0000111122222222 0012001200120012 " +
        "0112011201120112 0122012201220122 0011011211221222 0011200122002220 " +
        "0001001101121122 0111001120012200 0000112211221122 0022002200221111 " +
        "0111011102220222 0001000122212221 0000001101220122 0000110022102210 " +
        "0122012200110000 0012001211222222 0110122112210110 0000011012211221 " +
        "0022110211020022 0110011020022222 0011012201220011 0000200022112221 " +
        "0000000211221222 0222002200120011 0011001200220222 0120012001200120 " +
        "0000111122220000 0120120120120120 0120201212010120 0011220011220011 " +
        "0011112222000011 0101010122222222 0000000021212121 0022112200221122 " +
        "0022001100220011 0220122102201221 0101222222220101 0000212121212121 " +
        "0101010101012222 0222011102220111 0002111200021112 0000211221122112 " +
        "0222011101110222 0002111211120002 0110011001102222 0000000021122112 " +
        "0110011022222222 0022001100110022 0022112211220022 0000000000002112 " +
        "0002000100020001 0222122202221222 0101222222222222 0111201122012220").Split(' ');
    // The pixel of the second and third subsets whose index has one bit less.
    static readonly int[] AnchorTwo = { 15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,2,8,2,2,8,8,15,2,8,2,2,8,8,2,2,
        15,15,6,8,2,8,15,15,2,8,2,2,2,15,15,6,6,2,6,8,15,15,2,2,15,15,15,15,15,2,2,15 };
    static readonly int[] AnchorThreeA = { 3,3,15,15,8,3,15,15,8,8,6,6,6,5,3,3,3,3,8,15,3,3,6,10,5,8,8,6,8,5,15,15,
        8,15,3,5,6,10,8,15,15,3,15,5,15,15,15,15,3,15,5,5,5,8,5,10,5,10,8,13,15,12,3,3 };
    static readonly int[] AnchorThreeB = { 15,8,8,3,15,15,3,8,15,15,15,15,15,15,15,8,15,8,15,3,15,8,15,8,3,15,6,10,15,15,10,8,
        15,3,15,10,10,8,9,10,6,15,8,15,3,6,6,8,15,3,15,15,15,15,15,15,15,15,15,15,3,15,15,8 };

    static int Bits(byte[] d, int start, ref int at, int count) {
        int v = 0;
        for (int i = 0; i < count; i++, at++) v |= (d[start + at / 8] >> (at % 8) & 1) << i;
        return v;
    }

    // One block of 16 bytes: its 16 pixels, as ARGB.
    public static int[] Block(byte[] d, int start) {
        int[] pixels = new int[16];
        int mode = 0, at = 0;
        while (mode < 8 && Bits(d, start, ref at, 1) == 0) mode++;
        if (mode == 8) return pixels;
        int[] m = Modes[mode];
        int part = Bits(d, start, ref at, m[1]), turn = Bits(d, start, ref at, m[2]), swap = Bits(d, start, ref at, m[3]);
        int ends = m[0] * 2;
        int[,] e = new int[6, 4];
        for (int c = 0; c < 4; c++) for (int i = 0; i < ends; i++) e[i, c] = Bits(d, start, ref at, c < 3 ? m[4] : m[5]);
        int extra = m[6] + m[7];
        int[] pbit = new int[6];
        for (int i = 0; i < ends; i++) pbit[i] = m[6] == 1 ? Bits(d, start, ref at, 1) : m[7] == 1 ? (i % 2 == 0 ? Bits(d, start, ref at, 1) : pbit[i - 1]) : 0;
        for (int i = 0; i < ends; i++) for (int c = 0; c < 4; c++) {
            int size = c < 3 ? m[4] : m[5];
            if (size == 0) { e[i, c] = 255; continue; }
            int v = extra == 1 ? e[i, c] << 1 | pbit[i] : e[i, c];
            size += extra;
            v <<= 8 - size;
            e[i, c] = v | v >> size;
        }
        string sets = m[0] == 2 ? Two[part] : m[0] == 3 ? Three[part] : "0000000000000000";
        int[] first = new int[16], second = new int[16];
        for (int i = 0; i < 16; i++) {
            bool anchor = i == 0 || m[0] == 2 && i == AnchorTwo[part] || m[0] == 3 && (i == AnchorThreeA[part] || i == AnchorThreeB[part]);
            first[i] = Bits(d, start, ref at, m[8] - (anchor ? 1 : 0));
        }
        if (m[9] > 0) for (int i = 0; i < 16; i++) second[i] = Bits(d, start, ref at, m[9] - (i == 0 ? 1 : 0));
        for (int i = 0; i < 16; i++) {
            int s = (sets[i] - '0') * 2;
            int color = Weights[m[8]][first[i]], alpha = m[9] > 0 ? Weights[m[9]][second[i]] : color;
            if (swap == 1) { int w = color; color = alpha; alpha = w; }
            int[] v = new int[4];
            for (int c = 0; c < 4; c++) { int w = c < 3 ? color : alpha; v[c] = ((64 - w) * e[s, c] + w * e[s + 1, c] + 32) >> 6; }
            if (turn > 0) { int w = v[3]; v[3] = v[turn - 1]; v[turn - 1] = w; }
            pixels[i] = v[3] << 24 | v[0] << 16 | v[1] << 8 | v[2];
        }
        return pixels;
    }
}
'@

$pack = 'data\ttdb\ui\ttdb_ui.ttpf'
function Find-Game {
    # Up from this folder: with VISE, "scripts" sits next to the game's program. VODKA notes the game's folder in its settings.
    $dir = $PSScriptRoot
    while ($dir) {
        if (Test-Path -LiteralPath (Join-Path $dir $pack)) { return $dir }
        $settings = Join-Path $dir 'launcher-config.json'
        if (Test-Path -LiteralPath $settings) {
            try { $found = (Get-Content -LiteralPath $settings -Raw -Encoding UTF8 | ConvertFrom-Json).paths.gameDir } catch { $found = $null }
            if ($found -and (Test-Path -LiteralPath (Join-Path $found $pack))) { return $found }
        }
        $dir = Split-Path -Parent $dir
    }
    Add-Type -AssemblyName System.Windows.Forms
    $ask = New-Object System.Windows.Forms.FolderBrowserDialog
    $ask.Description = "Where is GTA VI? Pick the game's folder, the one with the 'data' folder in it."
    if ($ask.ShowDialog() -eq 'OK') { return $ask.SelectedPath }
}

$code = 0
try {
    if (-not $Game) { $Game = Find-Game }
    if (-not $Game) { throw 'no game folder was picked' }
    $file = Join-Path $Game $pack
    if (-not (Test-Path -LiteralPath $file)) { throw "$file was not found" }
    if (-not $Out) { $Out = Join-Path (Split-Path -Parent $PSScriptRoot) 'portraits' }
    foreach ($who in 'jason', 'lucia') { [WhispersPhotos]::Extract($file, "CONTACT_$who", (Join-Path $Out "$who.png")) }
    Write-Host 'Done. Jason and Lucia have their photos. Restart the game if it is running.'
} catch {
    Write-Host "The photos could not be added: $($_.Exception.GetBaseException().Message)."
    Write-Host 'Whispers still works: it shows the letters J and L instead.'
    $code = 1
}
if (-not $Quiet) { Read-Host 'Press Enter to close' | Out-Null }
exit $code
