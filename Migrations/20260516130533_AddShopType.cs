using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace ServerDB.Migrations
{
    /// <inheritdoc />
    public partial class AddShopType : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "ShopType",
                table: "Products",
                type: "text",
                nullable: false,
                defaultValue: "");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "ShopType",
                table: "Products");
        }
    }
}
