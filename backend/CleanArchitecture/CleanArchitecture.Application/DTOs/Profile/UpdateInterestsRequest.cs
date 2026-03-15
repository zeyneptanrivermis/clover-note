using System.Collections.Generic;
using CleanArchitecture.Core.Enums;

namespace CleanArchitecture.Core.DTOs.Profile;

public class UpdateInterestsRequest
{
    public List<Interests> Interests { get; set; } = new();
}