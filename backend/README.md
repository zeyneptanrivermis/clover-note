# Academic Notes Platform (MAP) — Backend Architecture & Developer Guide

## 1. Architectural Overview

The backend is built with **ASP.NET Core 8.0** using the **Clean Architecture (Modular Monolith)** pattern. The design guarantees strict separation of concerns, high maintainability, domain independence, and seamless testability.

```
                      ┌─────────────────────────────────────────┐
                      │        CleanArchitecture.WebApi         │
                      │   (Presentation / Controllers / Hubs)   │
                      └───────────────────┬─────────────────────┘
                                          │
                                          ▼
                      ┌─────────────────────────────────────────┐
                      │       CleanArchitecture.Application     │
                      │ (Domain Entities / DTOs / IFileStorage) │
                      └───────────────────▲─────────────────────┘
                                          │
                                          │
                      ┌───────────────────┴─────────────────────┐
                      │      CleanArchitecture.Infrastructure   │
                      │ (EF Core / PostgreSQL / Cloudflare R2)  │
                      └─────────────────────────────────────────┘
```

### Key Architectural Tenets
- **Dependency Inversion**: `CleanArchitecture.Application` defines all domain entities, DTOs, and interface contracts (e.g. `IFileStorage`, `INoteService`, `IEmailService`). It has zero dependencies on external SDKs, EF Core, or cloud providers.
- **Infrastructure Implementations**: `CleanArchitecture.Infrastructure` implements the contracts (EF Core with PostgreSQL Npgsql, Cloudflare R2 S3 storage with local disk fallback, MailKit SMTP, Stripe payments, Azure Notification Hubs).
- **Presentation Gateway**: `CleanArchitecture.WebApi` acts as the composition root, exposing REST API endpoints and SignalR WebSockets without containing business logic.

---

## 2. Directory & Layer Breakdown

```
backend/
├── CleanArchitecture.sln                                # Solution file
├── Dockerfile                                           # Multi-stage container build (.NET 8 SDK -> Runtime)
├── docker-compose.yml                                   # Multi-container orchestration (PostgreSQL 16 + WebApi)
├── .dockerignore                                        # Excluded build context files
├── .env.example                                         # Environment variable template
├── README.md                                            # Technical & Developer Documentation
│
├── CleanArchitecture/
│   ├── CleanArchitecture.Application/                   # CORE / APPLICATION LAYER
│   │   ├── CleanArchitecture.Core.csproj
│   │   ├── ServiceExtensions.cs                         # Application DI (AutoMapper, FluentValidation)
│   │   ├── DTOs/                                        # Data Transfer Objects (Account, Notes, Communities, etc.)
│   │   ├── Entities/                                    # Domain Models (AuditableEntity, Notes, Communities, etc.)
│   │   ├── Enums/                                       # Strongly typed domain enums (Roles, Categories, etc.)
│   │   ├── Exceptions/                                  # ApiException, ValidationException, EntityNotFoundException
│   │   ├── Interfaces/                                  # Service & Repository contracts (IFileStorage, INoteService)
│   │   ├── Mappings/                                    # AutoMapper Profiles (GeneralProfile.cs)
│   │   ├── Parameters/                                  # Pagination query parameters
│   │   ├── Settings/                                    # Options (JWTSettings, R2Settings, MailSettings, StripeSettings)
│   │   └── Wrappers/                                    # Response<T>, PagedResponse<T>, ErrorResponse
│   │
│   ├── CleanArchitecture.Infrastructure/                # INFRASTRUCTURE LAYER
│   │   ├── CleanArchitecture.Infrastructure.csproj
│   │   ├── ServiceRegistration.cs                       # DI Service Registration for DbContext, Storage, Identity
│   │   ├── Contexts/
│   │   │   └── ApplicationDbContext.cs                  # EF Core DbContext with soft delete filters & UUID generator
│   │   ├── Migrations/                                  # 50+ EF Core migrations for PostgreSQL
│   │   ├── Models/ApplicationUser.cs                    # ASP.NET Identity User
│   │   ├── Repositories/                                # Concrete repositories (UserSearchRepository)
│   │   ├── Seeds/                                       # Seeds (DefaultRoles, SuperAdmin, TestUsers, TestContent)
│   │   └── Services/                                    # Service implementations:
│   │       ├── Storage/                                 # CloudflareR2StorageService, LocalStorageService, FileValidationService
│   │       ├── Note/                                    # NoteService, NoteBookmarkService, NoteInteractionService
│   │       ├── Community/                               # CommunityService, CommunityMemberService, CommunityStoryCleanupService
│   │       ├── DirectMessages/                          # DirectMessageService (1-on-1, Group chats, Message requests)
│   │       ├── Feed/                                    # FeedService (Following, Trending, For-You AI, Community)
│   │       ├── Payment/                                 # StripePaymentService, PaidAccessService
│   │       ├── Posts/                                   # PostService, PollService
│   │       ├── profile/                                 # AccountService, ProfileService, UserService
│   │       ├── Repository/                              # RepositoryService, MemberService, InvitationService
│   │       ├── Activity/ & Contribution/                # Activity audit log & GitHub-style streak calculation
│   │       └── core/                                    # BlobStorageService (R2 Adapter), EmailService, DateTimeService
│   │
│   └── CleanArchitecture.WebApi/                        # PRESENTATION / API LAYER
│       ├── CleanArchitecture.WebApi.csproj
│       ├── Program.cs                                   # App bootstrap, middleware pipeline, static files, auto-migrations
│       ├── appsettings.json                             # Base configuration (secrets parameterized)
│       ├── appsettings.Development.json                 # Development overrides
│       ├── Controllers/                                 # 28 REST Controllers
│       ├── Hubs/NotificationHub.cs                      # SignalR WebSocket Hub for real-time notifications
│       ├── Middlewares/ErrorHandlerMiddleware.cs        # Centralized error handling with structured logging
│       ├── Binders/                                     # Custom JsonModelBinder for multipart form data
│       └── Services/                                    # AuthenticatedUserService, SignalRNotifier
│
└── Tests/                                               # TEST SUITE
    ├── CleanArchitecture.Infrastructure.Tests/          # DbContext & LocalStorage integration tests
    └── CleanArchitecture.UnitTests/                     # FileValidation, FeedAlgorithm & ErrorHandler unit tests
```

---

## 3. Quick Start with Docker

The entire development stack (PostgreSQL + Backend API) can be started with a single command:

```bash
cd backend
docker compose up --build -d
```

### Operational Endpoints
- **Swagger UI**: [http://localhost:5000/swagger](http://localhost:5000/swagger)
- **Health Check**: [http://localhost:5000/health](http://localhost:5000/health) (Checks API liveness & PostgreSQL connectivity)
- **PostgreSQL Database**: `localhost:5432` (`academicnotes_db` / `postgres` / `postgres`)
- **SignalR Real-Time Hub**: `ws://localhost:5000/hubs/notification`

---

## 4. Common Docker & Developer Commands

| Action | Command |
| :--- | :--- |
| **Start all services** | `docker compose up -d` |
| **Start with rebuild** | `docker compose up --build -d` |
| **Stop all services** | `docker compose down` |
| **View API logs** | `docker compose logs -f backend` |
| **View PostgreSQL logs** | `docker compose logs -f postgres` |
| **Restart backend API** | `docker compose restart backend` |
| **Create new migration** | `dotnet ef migrations add <MigrationName> -s CleanArchitecture/CleanArchitecture.WebApi -p CleanArchitecture/CleanArchitecture.Infrastructure` |
| **Apply migrations manually** | `dotnet ef database update -s CleanArchitecture/CleanArchitecture.WebApi -p CleanArchitecture/CleanArchitecture.Infrastructure` |
| **Run test suite** | `dotnet test` |

---

## 5. File Storage & Cloudflare R2 Integration

The platform utilizes a provider-independent **`IFileStorage`** abstraction.

### Cloudflare R2 Configuration (S3-Compatible)
To enable Cloudflare R2 object storage, set the following environment variables in `.env`:

```env
R2Settings__AccountId=your_cloudflare_account_id
R2Settings__AccessKeyId=your_r2_access_key_id
R2Settings__SecretAccessKey=your_r2_secret_access_key
R2Settings__BucketName=academic-notes
R2Settings__PublicDomain=https://pub-yourdomain.r2.dev
```

### Local Storage Fallback
If `R2Settings__AccountId` or `R2Settings__AccessKeyId` is left blank, the application automatically falls back to **`LocalStorageService`**, saving files to `backend/uploads/` and serving them over HTTP at `/uploads/{key}`. This enables frictionless zero-credential offline local development.

### Image Optimization & Validation
- **Image Processing**: Profile avatars and banners are automatically validated, resized (e.g. 300x300 for avatars, 1200x400 for banners), and compressed into JPEG/WebP via `SixLabors.ImageSharp`.
- **Validation**: All documents and images pass through `FileValidationService` (checking size limits, MIME types, and sanitizing paths against directory traversal).

---

## 6. Database & Migration Lifecycle

1. **Docker Compose Startup**: PostgreSQL container starts and runs `pg_isready` health checks.
2. **Auto-Migration**: Upon API launch, `Program.cs` automatically invokes `await dbContext.Database.MigrateAsync()` applying any pending EF Core migrations.
3. **Automated Seeding**: `DefaultRoles`, `DefaultSuperAdmin`, `DefaultBasicUser`, and `DefaultTestUsers` (20+ realistic academic profiles with notes, tags, and communities) are automatically seeded if not present.
4. **Soft Delete**: Entities implementing `ISoftDeletable` are automatically filtered in EF Core queries when `DeletedAt != null`.

---

## 7. Security & Configuration Best Practices

- **Zero Hardcoded Secrets**: All secrets in `appsettings.json` have been parameterized. Configuration is loaded via `.env` or container environment variables.
- **Environment Isolation**: `.env` is ignored by git; developers should copy `.env.example` to `.env`.
- **Global Error Handling**: Unhandled exceptions are logged with full stack traces using Serilog, while returning sanitized JSON responses to clients (`400`, `403`, `404`, `500`).
- **CORS & JWT Authentication**: Pre-configured for mobile (`10.0.2.2`), web (`localhost:3000`), and production clients.
