using Xunit;

namespace CleanArchitecture.UnitTests;

public class DomainSanityTests
{
    [Fact]
    public void CleanArchitecture_DomainModel_IsInstantiable()
    {
        var note = new Core.Entities.Notes.Note
        {
            Title = "Mathematics 101",
            Description = "Calculus lecture notes"
        };

        Assert.Equal("Mathematics 101", note.Title);
        Assert.Equal("Calculus lecture notes", note.Description);
    }
}