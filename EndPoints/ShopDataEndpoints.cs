using Microsoft.EntityFrameworkCore;
using ServerDB.Data;

namespace ServerDB_Completed.EndPoints;

public static class ShopDataEndpoints
{
    public static void MapShopDataEndpoints(this WebApplication app)
    {
        app.MapGet("/api/shop-data", async (AppDbContext db, CancellationToken cancellation) =>
        {
            await db.Database.OpenConnectionAsync(cancellation);
            try
            {
                await using var command = db.Database.GetDbConnection().CreateCommand();
                command.CommandText = "SELECT payload::text FROM heat.shop_data";
                var json = (string?)await command.ExecuteScalarAsync(cancellation) ?? "{}";
                return Results.Text(json, "application/json; charset=utf-8");
            }
            finally
            {
                await db.Database.CloseConnectionAsync();
            }
        });
    }
}
