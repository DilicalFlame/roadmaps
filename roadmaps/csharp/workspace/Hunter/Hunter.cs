// Hunter: the library that grows as you climb the ranks.
//
// Rule of two: the second time a quest needs the same helper, move it here
// with an XML doc comment and a test in Hunter.Tests. Quests reference this
// project with the `#:project ../Hunter/Hunter.csproj` directive and use it
// with `using Hunter;`.

namespace Hunter;

/// <summary>Facts about the hunter library itself.</summary>
public static class HunterInfo
{
    /// <summary>The rank this library was last reviewed at. Update it when you rank up.</summary>
    public const string Rank = "E";
}
