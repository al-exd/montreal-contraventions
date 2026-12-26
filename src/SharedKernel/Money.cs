namespace SharedKernel;

public sealed record Money
{
    public decimal Amount { get; }

    public Money(decimal amount)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(amount);
        ArgumentOutOfRangeException.ThrowIfNotEqual(amount, decimal.Round(amount, 2));
        this.Amount = amount;
    }

}
