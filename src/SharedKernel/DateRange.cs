namespace SharedKernel;

public sealed record DateRange
{

    public DateOnly From { get; }
    public DateOnly To { get; }

    public DateRange(DateOnly from, DateOnly to)
    {
        ArgumentOutOfRangeException.ThrowIfGreaterThan(from, to);
        this.From = from;
        this.To = to;
    }

}
