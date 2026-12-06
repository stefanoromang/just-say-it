using JustSayIt;

public class CiqLedgerTests
{
    static readonly DateTime T0 = new(2026, 11, 30, 12, 0, 0);
    static readonly string[] Notes = { "a.txt", "b.txt", "c.txt", "d.txt" };

    static CiqLedger Sample()
    {
        var l = new CiqLedger();
        l.MarkSent("a.txt", T0);
        l.MarkFailed("b.txt", CiqFailure.Offline, T0);
        l.MarkFailed("c.txt", CiqFailure.SignedOut, T0);
        return l;
    }

    [Fact]
    public void OwedAndUntriedAreSeparate()
    {
        var l = Sample();
        Assert.Equal(new[] { "b.txt", "c.txt" }, l.Owed(Notes));
        Assert.Equal(new[] { "d.txt" }, l.Untried(Notes));
    }

    [Fact]
    public void SavedOnlyWhenSeenInTheDdr()
    {
        var l = new CiqLedger();
        l.MarkSent("s.txt", T0);
        Assert.False(l.IsConfirmed("s.txt"));
        Assert.Equal(new[] { "s.txt" }, l.ToConfirm(new[] { "s.txt" }));
        l.MarkConfirmed("s.txt", T0);
        Assert.True(l.IsConfirmed("s.txt") && l.IsSent("s.txt"));
        Assert.Empty(l.ToConfirm(new[] { "s.txt" }));
        l.MarkSent("u.txt", T0); l.MarkUnverified("u.txt", T0);
        Assert.Empty(l.ToConfirm(new[] { "u.txt" }));
        Assert.Empty(l.Owed(new[] { "u.txt" }));
        Assert.Equal(new[] { "u.txt" }, l.UnverifiedNotes(new[] { "u.txt" }));
        Assert.Equal(new[] { "a.txt" }, CiqLedger.Load("{\"Entries\":{\"a.txt\":{\"Sent\":\"2026-11-30T12:00:00\"}}}").ToConfirm(new[] { "a.txt" }));
    }

    [Fact]
    public void SentNoteIsNeverOwedAgain()
    {
        var l = Sample();
        l.MarkFailed("a.txt", CiqFailure.NoResponse, T0);
        Assert.True(l.IsSent("a.txt"));
        Assert.DoesNotContain("a.txt", l.Owed(Notes));
    }

    [Fact]
    public void RetryWaitsDependOnCause()
    {
        var l = Sample();
        Assert.Equal(new[] { "b.txt" }, l.Due(Notes, T0.AddSeconds(301)));
        Assert.Equal(new[] { "b.txt", "c.txt" }, l.Due(Notes, T0.AddSeconds(901)));
    }

    [Fact]
    public void RecordSurvivesRoundTripAndCorruption()
    {
        var l = Sample();
        var back = CiqLedger.Load(l.ToJson());
        Assert.Equal(l.Owed(Notes), back.Owed(Notes));
        Assert.Equal(CiqFailure.SignedOut, back.Entries["c.txt"].Failure);
        Assert.Empty(CiqLedger.Load("not json").Entries);
        Assert.Empty(CiqLedger.Load(null).Entries);
    }

    [Fact]
    public void NotesSavedWhileOffGoOutWhenTurnedOn()
    {
        var l = new CiqLedger();
        l.MarkFailed("x.txt", CiqFailure.Off, T0);
        Assert.Equal(new[] { "x.txt" }, l.Due(new[] { "x.txt" }, T0));
    }

    [Theory]
    [InlineData(CiqFailure.Off)]
    [InlineData(CiqFailure.SignedOut)]
    [InlineData(CiqFailure.Offline)]
    [InlineData(CiqFailure.NoResponse)]
    [InlineData(CiqFailure.CouldNotStart)]
    [InlineData(CiqFailure.NoNotetaker)]
    public void EveryCauseExplainsWhyAndFix(CiqFailure f)
    {
        Assert.False(string.IsNullOrWhiteSpace(CiqFailureText.Why(f)));
        Assert.True(CiqFailureText.Fix(f).Length > 20);
        Assert.True(CiqFailureText.RetryAfter(f) >= 0);
    }
}
