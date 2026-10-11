using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Travi.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddFeaturesAndPropertyFeatures : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "Features",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    Name = table.Column<string>(type: "text", nullable: false),
                    Category = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Features", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "PropertyFeatures",
                columns: table => new
                {
                    PropertyId = table.Column<Guid>(type: "uuid", nullable: false),
                    FeatureId = table.Column<Guid>(type: "uuid", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PropertyFeatures", x => new { x.PropertyId, x.FeatureId });
                    table.ForeignKey(
                        name: "FK_PropertyFeatures_Features_FeatureId",
                        column: x => x.FeatureId,
                        principalTable: "Features",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_PropertyFeatures_Properties_PropertyId",
                        column: x => x.PropertyId,
                        principalTable: "Properties",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.InsertData(
                table: "Features",
                columns: new[] { "Id", "Category", "Name" },
                values: new object[,]
                {
                    { new Guid("0c3d4e5f-6c7d-8e9f-0a1b-2c3d4e5f6071"), 0, "Terraza" },
                    { new Guid("1d4e5f60-7d8e-9f0a-1b2c-3d4e5f607182"), 1, "Área social" },
                    { new Guid("2e5f6071-8e9f-0a1b-2c3d-4e5f60718293"), 1, "Jardín" },
                    { new Guid("3f607182-9f0a-1b2c-3d4e-5f60718293a4"), 1, "Patio" },
                    { new Guid("40607183-a01b-2c3d-4e5f-60718293a4b5"), 1, "Cancha deportiva" },
                    { new Guid("51618294-b12c-3d4e-5f60-718293a4b5c6"), 1, "Gimnasio" },
                    { new Guid("627293a5-c23d-4e5f-6071-8293a4b5c6d7"), 1, "Piscina" },
                    { new Guid("7382a4b6-d34e-5f60-7182-93a4b5c6d7e8"), 1, "Ascensor" },
                    { new Guid("8493a4b7-e45f-6071-8293-a4b5c6d7e8f9"), 1, "Seguridad" },
                    { new Guid("a6d7e8f9-0c1d-2e3f-4a5b-6c7d8e9f0a1b"), 0, "Aire acondicionado" },
                    { new Guid("b7e8f90a-1d2e-3f4a-5b6c-7d8e9f0a1b2c"), 0, "Amoblado" },
                    { new Guid("c8f90a1b-2e3f-4a5b-6c7d-8e9f0a1b2c3d"), 0, "Balcón" },
                    { new Guid("d9a01b2c-3f4a-5b6c-7d8e-9f0a1b2c3d4e"), 0, "Internet" },
                    { new Guid("ea1b2c3d-4a5b-6c7d-8e9f-0a1b2c3d4e5f"), 0, "Jacuzzi" },
                    { new Guid("fb2c3d4e-5b6c-7d8e-9f0a-1b2c3d4e5f60"), 0, "Cocina equipada" }
                });

            migrationBuilder.CreateIndex(
                name: "IX_PropertyFeatures_FeatureId",
                table: "PropertyFeatures",
                column: "FeatureId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "PropertyFeatures");

            migrationBuilder.DropTable(
                name: "Features");
        }
    }
}
