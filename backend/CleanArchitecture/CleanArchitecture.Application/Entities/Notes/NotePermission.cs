using System;
using CleanArchitecture.Core.Entities.Auth;
using CleanArchitecture.Core.Entities.Common;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.Entities.Notes;

public class NotePermission : AuditableEntity
{
    public Guid NoteId { get; set; }
    public Note Note { get; set; }
    
    public Guid InvitedUserId { get; set; }
    public User InvitedUser { get; set; } = null!;
 
    public Guid InvitedByUserId { get; set; }
    public User InvitedBy { get; set; } = null!;
}
