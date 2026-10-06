using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Travi.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddPropertyCodeUniqueIndex : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "IX_Properties_Code",
                table: "Properties",
                column: "Code",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Properties_Code",
                table: "Properties");
        }
    }
}
