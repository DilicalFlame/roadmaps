namespace Hunter.Tests;

public class HunterInfoTests
{
    [Fact]
    public void Rank_is_a_known_rank() =>
        Assert.Contains(HunterInfo.Rank, new[] { "E", "D", "C", "B", "A", "S", "N" });
}
