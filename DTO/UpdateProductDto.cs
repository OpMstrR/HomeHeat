namespace ServerDB.DTO
{
    public class UpdateProductDto
    {
        public string Name { get; set; } = string.Empty;

        public string Category { get; set; } = string.Empty;

        public string SubCategory { get; set; } = string.Empty;

        public string? ShopType { get; set; }

        public decimal Price { get; set; }

        public string Description { get; set; } = string.Empty;
    }
}
