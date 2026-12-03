using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Identity;
using Microsoft.IdentityModel.Tokens;
using ServerDB.Data;
using ServerDB.Models;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace ServerDB.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private readonly AppDbContext _context;
        private readonly IConfiguration _config;
        private readonly IPasswordHasher<Admin> _hasher;

        public AuthController(AppDbContext context, IConfiguration config, IPasswordHasher<Admin> hasher)
        {
            _context = context;
            _config = config;
            _hasher = hasher;
        }

        //  LOGIN
        [HttpPost("login")]
        public IActionResult Login([FromBody] Admin login)   //  ВАЖЛИВО
        {
            var admin = _context.Admins.SingleOrDefault(a => a.Username == login.Username);
            if (admin == null ||
                _hasher.VerifyHashedPassword(admin, admin.Password, login.Password) == PasswordVerificationResult.Failed)
                return Unauthorized("Невірний логін або пароль");

            var claims = new[]
            {
                new Claim(ClaimTypes.Name, admin.Username),
                new Claim(ClaimTypes.Role, "Admin")
            };

            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(_config["Jwt:Key"]
                    ?? throw new InvalidOperationException("Set Jwt__Key.")));

            var token = new JwtSecurityToken(
                issuer: _config["Jwt:Issuer"],
                audience: null,
                claims: claims,
                expires: DateTime.UtcNow.AddHours(3),
                signingCredentials:
                    new SigningCredentials(key, SecurityAlgorithms.HmacSha256)
            );

            return Ok(new
            {
                token = new JwtSecurityTokenHandler().WriteToken(token)
            });
        }
    }
}
