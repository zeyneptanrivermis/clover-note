using CleanArchitecture.Core.Interfaces;
using CleanArchitecture.Core.Interfaces.Payment;
using CleanArchitecture.Core.Wrappers;
using CleanArchitecture.Core.Settings;
using CleanArchitecture.Infrastructure.Contexts;
using CleanArchitecture.Infrastructure.Models;
using CleanArchitecture.Infrastructure.Services;
using CleanArchitecture.Infrastructure.Services.Payment;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using Newtonsoft.Json;
using CleanArchitecture.Application.Interfaces;
using CleanArchitecture.Core.Interfaces.Notes;
using CleanArchitecture.Infrastructure.Services.Note;
using CleanArchitecture.Core.Interfaces.Service;
using CleanArchitecture.Core.Interfaces.Community;
using CleanArchitecture.Infrastructure.Services.Community;
using CleanArchitecture.Core.Interfaces.Feed;
using CleanArchitecture.Infrastructure.Services.Feed;
using CleanArchitecture.Core.Interfaces.Posts;
using CleanArchitecture.Infrastructure.Services.Posts;
using CleanArchitecture.Core.Interfaces.DirectMessages;
using CleanArchitecture.Infrastructure.Services.DirectMessages;
using CleanArchitecture.Application.Services;
using CleanArchitecture.Infrastructure.Services.Contribution;
using CleanArchitecture.Core.Interfaces.Activity;
using CleanArchitecture.Infrastructure.Services.Activity;
using CleanArchitecture.Infrastructure.Services.Storage;
using CleanArchitecture.Core.Interfaces.Calendar;
using CleanArchitecture.Infrastructure.Services.Calendar;
using CleanArchitecture.Core.Interfaces.QA;
using CleanArchitecture.Infrastructure.Services.QA;
using CleanArchitecture.Core.Interfaces.Notifications;
using CleanArchitecture.Infrastructure.Services.Notifications;
using CleanArchitecture.Core.Interfaces.Admin;
using CleanArchitecture.Infrastructure.Services.Admin;
using System;
using System.Text;

namespace CleanArchitecture.Infrastructure
{
    public static class ServiceRegistration
    {
        public static void AddPersistenceInfrastructure(this IServiceCollection services, IConfiguration configuration)
        {
            var defaultConnection = configuration.GetConnectionString("DefaultConnection");
            var useInMemory = configuration.GetValue<bool>("UseInMemoryDatabase") || string.IsNullOrWhiteSpace(defaultConnection);

            if (useInMemory)
            {
                services.AddDbContext<ApplicationDbContext>(options =>
                    options.UseInMemoryDatabase("ApplicationDb"));
            }
            else
            {
                services.AddDbContext<ApplicationDbContext>(options =>
                    options.UseNpgsql(
                        defaultConnection,
                        b => b.MigrationsAssembly(typeof(ApplicationDbContext).Assembly.FullName)));
            }



            services.AddIdentity<ApplicationUser, IdentityRole>(options =>
            {
                // Brute-force koruması: 5 başarısız giriş → 15 dakika kilit
                options.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(15);
                options.Lockout.MaxFailedAccessAttempts = 5;
                options.Lockout.AllowedForNewUsers = true;
            })
            .AddEntityFrameworkStores<ApplicationDbContext>()
            .AddDefaultTokenProviders();
            #region Services
            services.AddTransient<IAccountService, AccountService>();
            services.AddTransient<IProfileService, ProfileService>();
            services.AddScoped<IUserDataPurgeService, CleanArchitecture.Infrastructure.Services.profile.UserDataPurgeService>();
            services.AddScoped<IFollowService, FollowService>();
            services.AddScoped<INotificationService, NotificationService>();
            services.AddTransient<IPushNotificationService, PushNotificationService>();
            services.AddTransient<IUserService, UserService>(); // Yeni eklendi

            // ── Payment ──────────────────────────────────────────────────
            services.Configure<StripeSettings>(configuration.GetSection("Stripe"));
            services.AddScoped<IStripePaymentService, StripePaymentService>();
            services.AddScoped<IPaidAccessService, PaidAccessService>();
            #endregion
            services.Configure<JWTSettings>(configuration.GetSection("JWTSettings"));
            services.Configure<NotificationHubSettings>(configuration.GetSection("NotificationHub"));
            services.Configure<FirebaseSettings>(configuration.GetSection("Firebase"));
            services.AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
            })
                .AddJwtBearer(o =>
                {
                    o.RequireHttpsMetadata = false;
                    o.SaveToken = false;
                    o.TokenValidationParameters = new TokenValidationParameters
                    {
                        ValidateIssuerSigningKey = true,
                        ValidateIssuer = true,
                        ValidateAudience = true,
                        ValidateLifetime = true,
                        ClockSkew = TimeSpan.Zero,
                        ValidIssuer = configuration["JWTSettings:Issuer"],
                        ValidAudience = configuration["JWTSettings:Audience"],
                        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(configuration["JWTSettings:Key"]))
                    };
                    o.Events = new JwtBearerEvents()
                    {
                        OnMessageReceived = context =>
                        {
                            var accessToken = context.Request.Query["access_token"];
                            var path = context.HttpContext.Request.Path;

                            if (!string.IsNullOrEmpty(accessToken) &&
                                path.StartsWithSegments("/hubs/notification"))
                            {
                                context.Token = accessToken;
                            }

                            return System.Threading.Tasks.Task.CompletedTask;
                        },
                        OnAuthenticationFailed = c =>
                        {
                            c.NoResult();
                            c.Response.StatusCode = 401;
                            c.Response.ContentType = "application/json";
                            // Stack trace gizlendi — iç sistem bilgisi sızdırılmıyor
                            return c.Response.WriteAsync("{\"error\": \"Authentication failed\"}");
                        },
                        OnChallenge = context =>
                        {
                            context.HandleResponse();
                            context.Response.StatusCode = 401;
                            context.Response.ContentType = "application/json";
                            var result = "You are not Authorized";
                            return context.Response.WriteAsync(result);
                        },
                        OnForbidden = context =>
                        {
                            context.Response.StatusCode = 403;
                            context.Response.ContentType = "application/json";
                            var result = "You are not authorized to access this resource";
                            return context.Response.WriteAsync(result);
                        },
                    };
                });




            services.Configure<MailSettings>(configuration.GetSection("MailSettings"));
            services.AddTransient<IDateTimeService, DateTimeService>();
            services.AddTransient<IEmailService, EmailService>();

            services.AddScoped<INoteService, NoteService>();
            services.AddScoped<IFeedService, FeedService>();
            services.AddScoped<IPostService, PostService>();
            services.AddScoped<IPollService, PollService>();
            services.AddScoped<IUserContext, UserContext>();
            services.AddScoped<IRepositoryService, RepositoryService>();
            services.AddScoped<IRepositoryMemberService, RepositoryMemberService>();
            services.AddScoped<IRepositoryInvitationService, RepositoryInvitationService>();
            services.AddScoped<ICommunityService, CommunityService>();
            services.AddScoped<ICommunityMemberService, CommunityMemberService>();
            services.Configure<SupabaseSettings>(configuration.GetSection("Supabase"));
            services.AddHttpClient();
            services.AddMemoryCache();
            services.AddScoped<IFileStorage, LocalStorageService>();

            services.AddScoped<IBlobService, BlobStorageService>();
            services.AddScoped<IDirectMessageService, DirectMessageService>();
            services.AddScoped<INoteBookmarkService, NoteBookmarkService>();
            services.AddScoped<ICollectionService, CollectionService>();
            services.AddScoped<IContributionService, ContributionService>();
            services.AddScoped<IActivityService, ActivityService>();
            services.AddScoped<ICalendarService, CalendarService>();
            services.AddScoped<IQaService, QaService>();
            services.AddScoped<IInlineCommentService, InlineCommentService>();
            services.AddScoped<IUserNotificationSettingsService, UserNotificationSettingsService>();
            services.AddScoped<IAdminService, AdminService>();
            services.AddHostedService<CommunityStoryCleanupService>();

            #region Repositories
            // services.AddTransient(typeof(IGenericRepositoryAsync<>), typeof(GenericRepositoryAsync<>));
            // services.AddTransient<IProductRepositoryAsync, ProductRepositoryAsync>();
            // services.AddTransient<ICategoryRepositoryAsync, CategoryRepositoryAsync>();
            services.AddScoped<IUserSearchRepository, CleanArchitecture.Infrastructure.Repositories.UserSearchRepository>();
            #endregion
        }
    }
}
