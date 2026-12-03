using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ServerDB.Data;
using ServerDB.Models;
using ServerDB.DTO;

namespace ServerDB.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProductsController : ControllerBase
    {
        private readonly AppDbContext _context;

        public ProductsController(AppDbContext context)
        {
            _context = context;
        }

        // Отримати список товарів
        [HttpGet]
        public async Task<IActionResult> GetProducts(string? shopType, string? category, string? subCategory)
        {
            var query = _context.Products.AsQueryable();

            if (!string.IsNullOrEmpty(shopType))
                query = query.Where(p => p.ShopType == shopType);

            if (!string.IsNullOrEmpty(category))
                query = query.Where(p => p.Category == category);

            if (!string.IsNullOrEmpty(subCategory))
                query = query.Where(p => p.SubCategory == subCategory);

            return Ok(await query.OrderBy(p => p.Id).ToListAsync());
        }

        // Додавання товару через JSON 
        [Authorize(Roles = "Admin")]
        [HttpPost]
        public async Task<IActionResult> AddProduct(Product product)
        {
            _context.Products.Add(product);
            await _context.SaveChangesAsync();
            return Ok(product);
        }

        // UPLOAD ФАЙЛУ
        [Authorize(Roles = "Admin")]
        [HttpPost("upload")]
        public async Task<IActionResult> UploadProduct(
            [FromForm] string name,
            [FromForm] string category,
            [FromForm] string subCategory,
            [FromForm] decimal price,
            [FromForm] string description,
            [FromForm] string shopType,
            IFormFile image)
        {
            if (image == null || image.Length == 0)
                return BadRequest("Файл не вибрано");

            var uploadsFolder = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/uploads");

            if (!Directory.Exists(uploadsFolder))
                Directory.CreateDirectory(uploadsFolder);

            var extension = Path.GetExtension(image.FileName).ToLowerInvariant();
            if (extension is not (".png" or ".jpg" or ".jpeg" or ".webp"))
                return BadRequest("Дозволені PNG, JPEG і WebP.");
            var fileName = Guid.NewGuid().ToString() + extension;
            var filePath = Path.Combine(uploadsFolder, fileName);

            var product = new Product
            {
                Name = name,
                Category = category,
                SubCategory = subCategory,
                Price = price,
                Description = description,
                ImagePath = "/uploads/" + fileName,
                ShopType = shopType
            };

            try
            {
                await using (var stream = new FileStream(filePath, FileMode.CreateNew))
                    await image.CopyToAsync(stream);

                _context.Products.Add(product);
                await _context.SaveChangesAsync();
            }
            catch
            {
                System.IO.File.Delete(filePath);
                throw;
            }

            return Ok(product);





        }

        // РЕДАГУВАННЯ ТОВАРУ
        [Authorize(Roles = "Admin")]
        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateProduct(int id, [FromBody] UpdateProductDto product)
        {
            var existing = await _context.Products.FindAsync(id);

            if (existing == null)
                return NotFound();

            existing.Name = product.Name;
            existing.Category = product.Category;
            existing.SubCategory = product.SubCategory;
            existing.Price = product.Price;
            existing.Description = product.Description;
            if (!string.IsNullOrEmpty(product.ShopType))
                existing.ShopType = product.ShopType;

            await _context.SaveChangesAsync();

            return Ok(existing);
        }


        // ВИДАЛЕННЯ ТОВАРУ
        [Authorize(Roles = "Admin")]
        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteProduct(int id)
        {
            var product = await _context.Products.FindAsync(id);

            if (product == null)
                return NotFound();

            _context.Products.Remove(product);

            await _context.SaveChangesAsync();

            return Ok(new { message = "Товар видалено" });
        }
    }




}
