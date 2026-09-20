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
using CleanArchitecture.Core.Interfaces.Service;
using CleanArchitecture.Core.Interfaces.Community;
using CleanArchitecture.Infrastructure.Services.Community;
using CleanArchitecture.Core.Interfaces.Feed;
using CleanArchitecture.Infrastructure.Services.Feed;
using CleanArchitecture.Core.Interfaces.Posts;
using CleanArchitecture.Infrastructure.Services.Posts;
using CleanArchitecture.Core.Interfaces.DirectMessages;
using CleanArchitecture.Infrastructure.Services.DirectMessages;
using CleanArchitecture.Infrastructure.Services.Note;
using CleanArchitecture.Application.Services;
using CleanArchitecture.Infrastructure.Services.Contribution;
using CleanArchitecture.Core.Interfaces.Activity;
using CleanArchitecture.Infrastructure.Services.Activity;
using CleanArchitecture.Infrastructure.Services.Storage;
using System;
using System.Text;

namespace CleanArchitecture.Infrastructure
{
    public static class ServiceRegistration
    {
        public static void AddPersistenceInfrastructure(this IServiceCollection services, IConfiguration configuration)
        {
            if (configuration.GetValue<bool>("UseInMemoryDatabase"))
            {
                services.AddDbContext<ApplicationDbContext>(options =>
                    options.UseInMemoryDatabase("ApplicationDb"));
            }
            else
            {
                services.AddDbContext<ApplicationDbContext>(options =>
               options.UseNpgsql(
                   configuration.GetConnectionString("DefaultConnection"),
                   b => b.MigrationsAssembly(typeof(ApplicationDbContext).Assembly.FullName)));
            }



            services.AddIdentity<ApplicationUser, IdentityRole>().AddEntityFrameworkStores<ApplicationDbContext>().AddDefaultTokenProviders();
            #region Services
            services.AddTransient<IAccountService, AccountService>();
            services.AddTransient<IProfileService, ProfileService>();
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
                            c.Response.StatusCode = 500;
                            c.Response.ContentType = "text/plain";
                            return c.Response.WriteAsync(c.Exception.ToString());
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
            services.AddScoped<INoteStorage, NoteStorage>();
            services.AddScoped<IFeedService, FeedService>();
            services.AddScoped<IPostService, PostService>();
            services.AddScoped<IPollService, PollService>();
            services.AddScoped<IUserContext, UserContext>();
            services.AddScoped<IRepositoryService, RepositoryService>();
            services.AddScoped<IRepositoryMemberService, RepositoryMemberService>();
            services.AddScoped<IRepositoryInvitationService, RepositoryInvitationService>();
            services.AddScoped<ICommunityService, CommunityService>();
            services.AddScoped<ICommunityMemberService, CommunityMemberService>();
            services.Configure<R2Settings>(configuration.GetSection("R2Settings"));
            services.Configure<SupabaseSettings>(configuration.GetSection("Supabase"));
            services.AddHttpClient();
            services.AddMemoryCache();
            var r2Settings = configuration.GetSection("R2Settings").Get<R2Settings>() ?? new R2Settings();
            if (!r2Settings.UseLocalStorageFallback)
            {
                services.AddScoped<IFileStorage, CloudflareR2StorageService>();
            }
            else
            {
                services.AddScoped<IFileStorage, LocalStorageService>();
            }

            services.AddScoped<IBlobService, BlobStorageService>();
            services.AddScoped<INoteStorage, NoteStorage>();
            services.AddScoped<IDirectMessageService, DirectMessageService>();
            services.AddScoped<INoteBookmarkService, NoteBookmarkService>();
            services.AddScoped<ICollectionService, CollectionService>();
            services.AddScoped<IContributionService, ContributionService>();
            services.AddScoped<IActivityService, ActivityService>();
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
