using System;
using System.IO;
using System.Linq;

namespace ProbablyStolenMod.Tests
{
    /// <summary>Finds the repository and the mod's folder from the test's output directory.</summary>
    static class ModPaths
    {
        public static readonly string RepoRoot = FindRepoRoot();

        /// <summary>src/&lt;Mod&gt;/: the one folder under src/ holding a manifest.xml.</summary>
        public static readonly string ModDir = Directory
            .GetDirectories(Path.Combine(RepoRoot, "src"))
            .Single(d => File.Exists(Path.Combine(d, "manifest.xml")));

        public static readonly string ModName = Path.GetFileName(ModDir);

        public static string InMod(params string[] parts) => Path.Combine(new[] { ModDir }.Concat(parts).ToArray());

        static string FindRepoRoot()
        {
            for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir != null; dir = dir.Parent)
                if (Directory.Exists(Path.Combine(dir.FullName, "src")) && File.Exists(Path.Combine(dir.FullName, "Directory.Build.props")))
                    return dir.FullName;
            throw new InvalidOperationException("Repository root not found above " + AppContext.BaseDirectory);
        }
    }
}
