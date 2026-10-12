using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Travi.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddPropertyBusinessTypes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "PropertyBusinessTypes",
                columns: table => new
                {
                    PropertyId = table.Column<Guid>(type: "uuid", nullable: false),
                    BusinessType = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PropertyBusinessTypes", x => new { x.PropertyId, x.BusinessType });
                    table.ForeignKey(
                        name: "FK_PropertyBusinessTypes_Properties_PropertyId",
                        column: x => x.PropertyId,
                        principalTable: "Properties",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.Sql(
                "INSERT INTO \"PropertyBusinessTypes\" (\"PropertyId\", \"BusinessType\") " +
                "SELECT \"Id\", \"BusinessType\" FROM \"Properties\";");

            migrationBuilder.DropColumn(
                name: "BusinessType",
                table: "Properties");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "BusinessType",
                table: "Properties",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.Sql(
                "UPDATE \"Properties\" AS p SET \"BusinessType\" = COALESCE(" +
                "(SELECT MIN(pbt.\"BusinessType\") FROM \"PropertyBusinessTypes\" AS pbt " +
                "WHERE pbt.\"PropertyId\" = p.\"Id\"), 0);");

            migrationBuilder.DropTable(
                name: "PropertyBusinessTypes");
        }
    }
}
