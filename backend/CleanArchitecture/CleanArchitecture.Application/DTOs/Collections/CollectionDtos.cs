namespace CleanArchitecture.Core.DTOs.Collections;

public class CreateCollectionDto
{
    public string Name { get; set; } = null!;
    public bool IsPublic { get; set; }
}

public class CollectionResponseDto
{
    public System.Guid Id { get; set; }
    public string Name { get; set; } = null!;
    public bool IsPublic { get; set; }
    public int NoteCount { get; set; }
    public System.Collections.Generic.List<string> Previews { get; set; } = new();
}
