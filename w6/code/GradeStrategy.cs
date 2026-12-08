// Жобалау үлгісі: Strategy
// Мәселе: баға қою/есептеу ережесі өзгереді (100 балдық, 5 балдық, GPA).
namespace CollegeJournal.Grading;

public interface IGradeStrategy
{
    string Name { get; }
    string Convert(int score);          // 0..100 -> көрсетілетін баға
}

public class FivePointStrategy : IGradeStrategy
{
    public string Name => "5 балдық";
    public string Convert(int score) => score switch
    {
        >= 90 => "5",
        >= 75 => "4",
        >= 50 => "3",
        _ => "2"
    };
}

public class LetterStrategy : IGradeStrategy
{
    public string Name => "Әріптік (A-F)";
    public string Convert(int score) => score switch
    {
        >= 90 => "A",
        >= 80 => "B",
        >= 70 => "C",
        >= 60 => "D",
        _ => "F"
    };
}

public class GradeCalculator
{
    private IGradeStrategy _strategy;

    public GradeCalculator(IGradeStrategy strategy) => _strategy = strategy;

    public void SetStrategy(IGradeStrategy strategy) => _strategy = strategy;

    public string Calculate(int score)
    {
        if (score < 0 || score > 100)
            throw new ArgumentOutOfRangeException(nameof(score), "Баға 0-100 аралығында болуы керек");
        return _strategy.Convert(score);
    }
}
