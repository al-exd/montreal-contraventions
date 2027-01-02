namespace SharedKernel.Tests;

public class DateRangeTests
{

    [Fact]
    public void Constructor_FromAfterTo_Throws()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => new DateRange(new DateOnly(2026, 12, 26), new DateOnly(2026, 12, 25)));
    }

    [Fact]
    public void Constructor_FromBeforeTo_SetsFromAndTo()
    {
        DateOnly from = new DateOnly(2026, 12, 01);
        DateOnly to = new DateOnly(2026, 12, 25);
        DateRange range = new DateRange(from, to);
        Assert.Equal(from, range.From);
        Assert.Equal(to, range.To);
    }

    [Fact]
    public void Constructor_FromEqualsTo_SetsFromAndTo()
    {
        DateOnly from = new(2026, 12, 25);
        DateOnly to = new(2026, 12, 25);
        DateRange range = new(from, to);
        Assert.Equal(from, range.From);
        Assert.Equal(to, range.To);
    }

    [Fact]
    public void Equals_SameDates_ReturnsTrue()
    {
        DateOnly from = new(2026, 12, 1);
        DateOnly to = new(2026, 12, 25);
        Assert.Equal(new DateRange(from, to), new DateRange(from, to));
    }
}
