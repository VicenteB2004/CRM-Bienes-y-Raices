using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Travi.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddPropertyPhysicalDistribution : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "AreaUnit",
                table: "Properties",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "Bathrooms",
                table: "Properties",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "Bedrooms",
                table: "Properties",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<double>(
                name: "BuiltArea",
                table: "Properties",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "Floor",
                table: "Properties",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "Garages",
                table: "Properties",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "HalfBathrooms",
                table: "Properties",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "OfficialIdentifier",
                table: "Properties",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<double>(
                name: "PrivateArea",
                table: "Properties",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<double>(
                name: "TotalArea",
                table: "Properties",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "YearBuilt",
                table: "Properties",
                type: "integer",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "AreaUnit",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "Bathrooms",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "Bedrooms",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "BuiltArea",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "Floor",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "Garages",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "HalfBathrooms",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "OfficialIdentifier",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "PrivateArea",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "TotalArea",
                table: "Properties");

            migrationBuilder.DropColumn(
                name: "YearBuilt",
                table: "Properties");
        }
    }
}
