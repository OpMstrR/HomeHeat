// See https://aka.ms/new-console-template for more information
using Microsoft.EntityFrameworkCore;
using ServerDB.Data;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using ServerDB_Completed.EndPoints;
using Microsoft.AspNetCore.Identity;
using ServerDB.Models;
using Npgsql;





var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddScoped<IPasswordHasher<Admin>, PasswordHasher<Admin>>();

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();


builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    var key = Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]
        ?? throw new InvalidOperationException("Set Jwt__Key."));

    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = true,
        ValidateAudience = false,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,
        ValidIssuer = builder.Configuration["Jwt:Issuer"],
        IssuerSigningKey = new SymmetricSecurityKey(key) 


    };
});

var app = builder.Build();

app.UseExceptionHandler(handler => handler.Run(async context =>
{
    var error = context.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>()?.Error;
    if (error is DbUpdateException { InnerException: PostgresException postgres }
        && postgres.SqlState is "23503" or "23514" or "23502" or "22003")
    {
        context.Response.StatusCode = StatusCodes.Status400BadRequest;
        await context.Response.WriteAsync("Перевірте категорію, підкатегорію та ціну товару.");
        return;
    }
    context.Response.StatusCode = StatusCodes.Status500InternalServerError;
}));

var initialPassword = app.Configuration["HomeHeat:AdminPassword"];
if (!string.IsNullOrEmpty(initialPassword))
{
    using var scope = app.Services.CreateScope();
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    var hasher = scope.ServiceProvider.GetRequiredService<IPasswordHasher<Admin>>();
    var admin = new Admin { Username = app.Configuration["HomeHeat:AdminUser"] ?? "admin" };
    admin.Password = hasher.HashPassword(admin, initialPassword);
    await db.Database.ExecuteSqlInterpolatedAsync($"""
        INSERT INTO public."Admins" ("Username", "Password")
        VALUES ({admin.Username}, {admin.Password}) ON CONFLICT ("Username") DO NOTHING
        """);
}


app.UseStaticFiles();


app.UseAuthentication();
app.UseAuthorization();

app.UseSwagger();
app.UseSwaggerUI();


app.MapGet("/", () => Results.Redirect("/main.html"));
app.MapControllers();


app.MapShopDataEndpoints();


app.Run();
