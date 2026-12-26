
namespace SharedKernel.Tests;

public class MoneyTests
{
    [Fact]
    public void Constructor_NegativeAmount_Throws()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => new Money(-0.01m));
    }

    [Fact]
    public void Constructor_ZeroAmount_SetsAmount()
    {
        Money zeroMoney = new Money(0m);
        Assert.Equal(0m, zeroMoney.Amount);
    }

    [Fact]
    public void Equals_SameAmount_ReturnsTrue()
    {
        Assert.Equal(new Money(10m), new Money(10m));
    }

    [Fact]
    public void Constructor_AmountMoreThanTwoDecimalPlaces_Throws()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => new Money(0.001m));
    }

    [Theory]
    [InlineData(20)]
    [InlineData(20.5)]
    [InlineData(20.44)]
    public void Constructor_AtMostTwoDecimalPlaces_SetsAmount(decimal amount)
    {
        Assert.Equal(amount, (new Money(amount)).Amount);
    }
}
