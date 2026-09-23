using System;

namespace CleanArchitecture.Core.Exceptions;

public class ForbiddenException : Exception
{
    public ForbiddenException(string message = "Bu kaynağa erişim yetkiniz bulunmamaktadır.") : base(message)
    {
    }
}
