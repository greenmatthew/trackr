using System.Text.RegularExpressions;

namespace Trackr.Docs.Tests;

/// <summary>
/// Every script the documentation or a justfile names must exist.
/// </summary>
/// <remarks>
/// The other half of <see cref="JustRecipeTests"/>: most of what a page tells someone to run is a
/// subcommand of a script rather than a recipe, and moving the device scripts out left some sixty
/// mentions of them that no test would have caught.
/// </remarks>
public sealed class ScriptReferenceTests
{
    private static readonly Regex Script =
        new(@"(?<![\w/])(?:\./)?(?<path>scripts/[\w-]+\.(?:sh|py))\b", RegexOptions.Compiled);

    public static TheoryData<string, string> NamedScripts()
    {
        var data = new TheoryData<string, string>();

        foreach (var (file, script) in Mentions().Distinct().Order())
        {
            data.Add(file, script);
        }

        return data;
    }

    [Theory]
    [MemberData(nameof(NamedScripts))]
    public void Every_script_named_exists(string file, string script)
    {
        Assert.True(
            File.Exists(Path.Combine(RepoRoot.Path, script)),
            $"{file} names {script}, which does not exist. Either the script was renamed or " +
            "deleted and the page was not, or the page has a typo.");
    }

    /// <summary>Guards the guard, as <see cref="JustRecipeTests"/> does.</summary>
    [Fact]
    public void The_documentation_and_the_justfiles_are_both_being_read()
    {
        Assert.Contains(("wiki/Development-Environment.md", "scripts/server.sh"), Mentions());
        Assert.Contains(("Justfile", "scripts/server.sh"), Mentions());
    }

    private static IEnumerable<(string File, string Script)> Mentions() =>
        from file in Files()
        from Match match in Script.Matches(RepoRoot.ReadText(file))
        select (file, match.Groups["path"].Value);

    private static IEnumerable<string> Files()
    {
        foreach (var page in DocumentationFiles.All())
        {
            yield return page;
        }

        yield return "Justfile";

        foreach (var module in RepoRoot.Glob("just", "*.just"))
        {
            yield return $"just/{Path.GetFileName(module)}";
        }
    }
}
