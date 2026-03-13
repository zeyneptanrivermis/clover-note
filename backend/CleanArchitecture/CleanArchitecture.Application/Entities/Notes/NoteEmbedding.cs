namespace CleanArchitecture.Core.Entities.Notes;

public class NoteEmbedding
{
    public int NoteVersionId { get; set; }

    public string Embedding { get; set; } = null!;

    public NoteVersion Version { get; set; } = null!;
}
