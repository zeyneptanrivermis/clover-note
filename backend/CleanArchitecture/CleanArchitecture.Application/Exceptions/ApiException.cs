using System;
using System.Globalization;

namespace CleanArchitecture.Core.Exceptions
{
    public class ApiException : AppException
    {
        public ApiException() : base() { }

        public ApiException(string message) : base(message) { }

        public ApiException(string message, params object[] args)
            : base(message, args)
        {
        }
    }
}
