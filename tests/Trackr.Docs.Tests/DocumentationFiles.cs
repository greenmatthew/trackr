namespace Trackr.Docs.Tests;

/// <summary>
/// The tracked markdown that tells somebody, or an agent, what to run.
/// </summary>
/// <remarks>
/// Not the decision records or the tasks: they are history, and a record that names a script
/// deleted since is right to.
/// </remarks>
internal static class DocumentationFiles
{
    public static IEnumerable<string> All()
    {
        yield return "README.md";
        yield return "CLAUDE.md";
        yield return ".claude/manager.md";
        yield return ".claude/skills/task-board/SKILL.md";

        foreach (var page in RepoRoot.Glob("wiki", "*.md"))
        {
            yield return $"wiki/{Path.GetFileName(page)}";
        }
    }
}
