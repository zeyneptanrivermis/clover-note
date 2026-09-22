using System;
using System.Collections.Generic;
using System.Net;
using System.Text.Json;
using System.Threading.Tasks;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.Core.Wrappers;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;

namespace CleanArchitecture.WebApi.Middlewares
{
    public class ErrorHandlerMiddleware
    {
        private readonly RequestDelegate _next;
        private readonly ILogger<ErrorHandlerMiddleware> _logger;

        public ErrorHandlerMiddleware(RequestDelegate next, ILogger<ErrorHandlerMiddleware> logger)
        {
            _next = next;
            _logger = logger;
        }

        public async Task Invoke(HttpContext context)
        {
            try
            {
                await _next(context);
            }
            catch (Exception error)
            {
                var response = context.Response;
                response.ContentType = "application/json";
                var errorResponse = new ErrorResponse();

                switch (error)
                {
                    case AppException e:
                        _logger.LogWarning("Application Exception: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.BadRequest;
                        errorResponse.Message = e.Message;
                        break;

                    case ValidationException e:
                        _logger.LogWarning("Validation Exception: {Errors}", JsonSerializer.Serialize(e.Errors));
                        response.StatusCode = (int)HttpStatusCode.BadRequest;
                        errorResponse.Message = "Validation failed.";
                        errorResponse.Errors = e.Errors;
                        break;

                    case KeyNotFoundException e:
                        _logger.LogWarning("Key Not Found: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.NotFound;
                        errorResponse.Message = !string.IsNullOrWhiteSpace(e.Message) ? e.Message : "Resource not found.";
                        break;

                    case NotFoundException e:
                        _logger.LogWarning("Not Found Exception: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.NotFound;
                        errorResponse.Message = e.Message;
                        break;

                    case ForbiddenException e:
                        _logger.LogWarning("Forbidden Exception: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.Forbidden;
                        errorResponse.Message = e.Message;
                        break;

                    case ConflictException e:
                        _logger.LogWarning("Conflict Exception: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.Conflict;
                        errorResponse.Message = e.Message;
                        break;

                    case BusinessRuleException e:
                        _logger.LogWarning("Business Rule Exception: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.UnprocessableEntity;
                        errorResponse.Message = e.Message;
                        break;

                    case UnauthorizedAccessException e:
                        _logger.LogWarning("Unauthorized Access: {Message}", e.Message);
                        response.StatusCode = (int)HttpStatusCode.Forbidden;
                        errorResponse.Message = e.Message;
                        break;

                    default:
                        _logger.LogError(error, "Unhandled Exception on {Path}: {Message}", context.Request.Path, error.Message);
                        response.StatusCode = (int)HttpStatusCode.InternalServerError;
                        errorResponse.Message = "An unexpected error occurred. Please try again later.";
                        break;
                }

                var result = JsonSerializer.Serialize(errorResponse);
                await response.WriteAsync(result);
            }
        }
    }
}
