using System;
using System.IO;
using System.Threading.Tasks;
using CleanArchitecture.Core.Exceptions;
using CleanArchitecture.WebApi.Middlewares;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace CleanArchitecture.UnitTests;

public class ErrorHandlerTests
{
    [Fact]
    public async Task ErrorHandlerMiddleware_OnApiException_ReturnsBadRequest()
    {
        var loggerMock = new Mock<ILogger<ErrorHandlerMiddleware>>();
        var middleware = new ErrorHandlerMiddleware((innerContext) =>
        {
            throw new ApiException("Invalid operation requested.");
        }, loggerMock.Object);

        var context = new DefaultHttpContext();
        context.Response.Body = new MemoryStream();

        await middleware.Invoke(context);

        Assert.Equal(400, context.Response.StatusCode);
    }

    [Fact]
    public async Task ErrorHandlerMiddleware_OnAppException_ReturnsBadRequest()
    {
        var loggerMock = new Mock<ILogger<ErrorHandlerMiddleware>>();
        var middleware = new ErrorHandlerMiddleware((innerContext) =>
        {
            throw new AppException("Domain rule violation.");
        }, loggerMock.Object);

        var context = new DefaultHttpContext();
        context.Response.Body = new MemoryStream();

        await middleware.Invoke(context);

        Assert.Equal(400, context.Response.StatusCode);
    }

    [Fact]
    public async Task ErrorHandlerMiddleware_OnNotFoundException_ReturnsNotFound()
    {
        var loggerMock = new Mock<ILogger<ErrorHandlerMiddleware>>();
        var middleware = new ErrorHandlerMiddleware((innerContext) =>
        {
            throw new NotFoundException("Note", Guid.NewGuid());
        }, loggerMock.Object);

        var context = new DefaultHttpContext();
        context.Response.Body = new MemoryStream();

        await middleware.Invoke(context);

        Assert.Equal(404, context.Response.StatusCode);
    }

    [Fact]
    public async Task ErrorHandlerMiddleware_OnUnauthorizedAccessException_ReturnsForbidden()
    {
        var loggerMock = new Mock<ILogger<ErrorHandlerMiddleware>>();
        var middleware = new ErrorHandlerMiddleware((innerContext) =>
        {
            throw new UnauthorizedAccessException("Forbidden access.");
        }, loggerMock.Object);

        var context = new DefaultHttpContext();
        context.Response.Body = new MemoryStream();

        await middleware.Invoke(context);

        Assert.Equal(403, context.Response.StatusCode);
    }
}
