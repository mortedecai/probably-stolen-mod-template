using System;
using System.IO;
using System.Linq;
using Xunit;

namespace ProbablyStolenMod.Tests
{
    // Checks the files that ship with the mod.
    public class AssetTests
    {
        static readonly byte[] PngSignature = { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A };

        static (int width, int height) ReadPngSize(string path)
        {
            var bytes = File.ReadAllBytes(path);
            Assert.True(bytes.Length > 24 && bytes.Take(8).SequenceEqual(PngSignature), $"{path} is not a PNG");
            int BigEndian(int at) => (bytes[at] << 24) | (bytes[at + 1] << 16) | (bytes[at + 2] << 8) | bytes[at + 3];
            return (BigEndian(16), BigEndian(20));
        }

        [Fact]
        public void Preview_exists_is_png_and_under_1MB()
        {
            var preview = ModPaths.InMod("preview.png");
            Assert.True(File.Exists(preview), "preview.png is missing (the Workshop needs one)");
            Assert.True(new FileInfo(preview).Length < 1024 * 1024, "preview.png must be under 1 MB for the Workshop");
            ReadPngSize(preview);
        }

        [Fact]
        public void Item_sprites_are_valid_pngs_with_lower_case_names()
        {
            var dir = ModPaths.InMod("Textures", "Items");
            if (!Directory.Exists(dir)) return;
            foreach (var png in Directory.GetFiles(dir, "*.png", SearchOption.AllDirectories))
            {
                var name = Path.GetFileNameWithoutExtension(png);
                Assert.Matches(@"^[a-z0-9_]+$", name);
                var (w, h) = ReadPngSize(png);
                Assert.True(w > 0 && h > 0 && w <= 512 && h <= 512, $"{name}.png is {w}x{h}");
            }
        }

        [Fact]
        public void Json_data_files_parse()
        {
            foreach (var folder in new[] { "LootTables", "Books" })
            {
                var dir = ModPaths.InMod(folder);
                if (!Directory.Exists(dir)) continue;
                foreach (var file in Directory.GetFiles(dir, "*.json", SearchOption.AllDirectories))
                {
                    try { System.Text.Json.JsonDocument.Parse(File.ReadAllText(file)).Dispose(); }
                    catch (Exception e) { Assert.Fail($"{folder}/{Path.GetFileName(file)}: {e.Message}"); }
                }
            }
        }
    }
}
