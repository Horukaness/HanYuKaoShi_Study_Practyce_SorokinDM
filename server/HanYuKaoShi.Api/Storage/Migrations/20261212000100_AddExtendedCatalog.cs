using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

namespace HanYuKaoShi.Api.Storage.Migrations;

[DbContext(typeof(ApiDbContext))]
[Migration("20261212000100_AddExtendedCatalog")]
public sealed class AddExtendedCatalog : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        DO $$ DECLARE rule record; BEGIN
          FOR rule IN SELECT conname FROM pg_constraint
            WHERE conrelid='hanyu.hsk_level'::regclass AND contype='c'
            AND conkey=ARRAY[(SELECT attnum FROM pg_attribute WHERE attrelid='hanyu.hsk_level'::regclass AND attname='id')]
          LOOP EXECUTE format('ALTER TABLE hanyu.hsk_level DROP CONSTRAINT %I',rule.conname); END LOOP;
        END $$;
        ALTER TABLE hanyu.hsk_level ADD CONSTRAINT hsk_level_range CHECK(id BETWEEN 1 AND 4);
        INSERT INTO hanyu.hsk_level(id,vocabulary_minimum,listening_count,reading_count,writing_count,official_seconds,working_seconds)
          VALUES(4,1200,45,40,15,6300,6000) ON CONFLICT(id) DO NOTHING;
        ALTER TABLE hanyu.word_example ADD COLUMN source_url text NOT NULL DEFAULT '';
        ALTER TABLE hanyu.word_example ADD COLUMN attribution text NOT NULL DEFAULT '';
        """);

    protected override void Down(MigrationBuilder migrationBuilder) => migrationBuilder.Sql("""
        DELETE FROM hanyu.hsk_level WHERE id=4;
        ALTER TABLE hanyu.hsk_level DROP CONSTRAINT hsk_level_range;
        ALTER TABLE hanyu.hsk_level ADD CONSTRAINT hsk_level_range CHECK(id BETWEEN 1 AND 3);
        ALTER TABLE hanyu.word_example DROP COLUMN source_url;
        ALTER TABLE hanyu.word_example DROP COLUMN attribution;
        """);
}
