# ==========================================
# 1. Build & Publish Stage
# ==========================================
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy project definition files for layer caching
COPY ["CleanArchitecture/CleanArchitecture.Application/CleanArchitecture.Core.csproj", "CleanArchitecture/CleanArchitecture.Application/"]
COPY ["CleanArchitecture/CleanArchitecture.Infrastructure/CleanArchitecture.Infrastructure.csproj", "CleanArchitecture/CleanArchitecture.Infrastructure/"]
COPY ["CleanArchitecture/CleanArchitecture.WebApi/CleanArchitecture.WebApi.csproj", "CleanArchitecture/CleanArchitecture.WebApi/"]

# Restore NuGet dependencies
RUN dotnet restore "CleanArchitecture/CleanArchitecture.WebApi/CleanArchitecture.WebApi.csproj"

# Copy the entire source code
COPY CleanArchitecture/ CleanArchitecture/

# Build and publish release binaries
WORKDIR "/src/CleanArchitecture/CleanArchitecture.WebApi"
RUN dotnet publish "CleanArchitecture.WebApi.csproj" -c Release -o /app/publish /p:UseAppHost=false

# ==========================================
# 2. Runtime Stage
# ==========================================
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

EXPOSE 5000

ENV ASPNETCORE_URLS=http://+:5000
ENV ASPNETCORE_ENVIRONMENT=Development

COPY --from=build /app/publish .

ENTRYPOINT ["dotnet", "CleanArchitecture.WebApi.dll"]
