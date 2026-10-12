using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Travi.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddPropertyAvailabilityAndLabel : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "Availability",
                table: "Properties",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<int>(
                name: "Label",
                table: "Properties",
                type: "integer",
                nullable: false,
                defaultValue: 0);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Availability",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "Label",
                table: "Properties");
        }
    }
}
