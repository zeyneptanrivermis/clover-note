using System;
using System.Collections.Generic;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.User;

public class DeleteUserRequest
{
    public bool isActive { get; set; }
    public DateTime? deletedAt { get; set; }
}