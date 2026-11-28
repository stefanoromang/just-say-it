using JustSayIt;

public class StoryTests
{
    [Fact]
    public void EmbeddedStoryHasThreeSteps()
    {
        var story = Story.Bundled();
        Assert.NotNull(story);
        Assert.Equal(new[] { "1", "2", "3" }, story!.Steps.Select(s => s.Number));
        Assert.All(story.Steps, s => Assert.False(string.IsNullOrWhiteSpace(s.Tagline)));
    }

    [Fact]
    public void BrokenStoryIsRejected() => Assert.Null(Story.Parse("Title\nSub\n1|only two fields\nGo"));
}
