using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Xml.Linq;
using Xunit;

namespace ProbablyStolenMod.Tests
{
    // Checks manifest.xml against the rules of the game's mod loader, without the game.
    public class ManifestTests
    {
        static readonly XElement Manifest = XDocument.Load(ModPaths.InMod("manifest.xml")).Root;
        static readonly Regex SemVer = new Regex(@"^\d+\.\d+\.\d+$");

        static string Field(string name) => Manifest.Element(name)?.Value.Trim();

        [Fact]
        public void Root_is_Manifest() => Assert.Equal("Manifest", Manifest.Name.LocalName);

        [Fact]
        public void Id_is_valid()
        {
            Assert.Matches(@"^[a-z0-9_.\-]{1,64}$", Field("ID"));
        }

        [Fact]
        public void Name_author_description_are_set()
        {
            Assert.False(string.IsNullOrWhiteSpace(Field("Name")), "<Name> is empty");
            Assert.False(string.IsNullOrWhiteSpace(Field("Author")), "<Author> is empty");
            Assert.False(string.IsNullOrWhiteSpace(Field("Description")), "<Description> is empty");
        }

        [Fact]
        public void ModVersion_is_major_minor_patch() => Assert.Matches(SemVer, Field("ModVersion"));

        [Fact]
        public void GameVersions_are_exact_versions()
        {
            var versions = Manifest.Element("GameVersions")?.Elements("Version").Select(v => v.Value.Trim()).ToList();
            Assert.NotNull(versions);
            Assert.NotEmpty(versions);
            Assert.All(versions, v => Assert.Matches(SemVer, v));
        }

        [Fact]
        public void Assemblies_list_the_mod_dll()
        {
            var assemblies = Manifest.Element("Assemblies")?.Elements("Assembly").Select(a => a.Value.Trim()).ToList();
            Assert.NotNull(assemblies);
            Assert.Contains(ModPaths.ModName + ".dll", assemblies);
        }

        [Fact]
        public void Capabilities_element_exists_and_has_none_the_game_refuses()
        {
            var caps = Manifest.Element("Capabilities");
            Assert.NotNull(caps);   // an empty <Capabilities /> is required
            var refused = new[] { "reflection-external", "native", "dynamic-code", "threads" };
            var declared = caps.Elements().Select(e => e.Value.Trim().ToLowerInvariant());
            Assert.Empty(declared.Intersect(refused));
        }

        [Fact]
        public void ModId_constant_matches_manifest()
        {
            // Every .cs file declaring `ModId = "..."` must use the manifest's ID.
            var id = Field("ID");
            var decl = new Regex(@"\bModId\s*=\s*""([^""]*)""");
            var files = Directory.GetFiles(ModPaths.ModDir, "*.cs", SearchOption.AllDirectories)
                .Where(f => !f.Contains(Path.DirectorySeparatorChar + "obj" + Path.DirectorySeparatorChar));
            foreach (var file in files)
                foreach (Match m in decl.Matches(File.ReadAllText(file)))
                    Assert.True(m.Groups[1].Value == id, $"{Path.GetFileName(file)}: ModId \"{m.Groups[1].Value}\" != manifest ID \"{id}\"");
        }
    }
}
