using HanYuKaoShi.Database.Storage;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity;
using Npgsql;
using System.Security.Cryptography;
using System.Text;

Console.OutputEncoding = Encoding.UTF8;
try
{
    if (args.Length == 0)
    {
        Console.WriteLine("Команды: migrate, seed, publish <UUID> <медиа>, export <UUID> <JSON>, progress <UUID> <JSON>, daily <yyyy-MM-dd>. Подключение: HANYU_CONNECTION_STRING. Пользователь: HANYU_ACTOR_ID.");
        return;
    }
    await using var database = new DatabaseFactory().CreateDbContext([]);
    if (args[0] == "migrate")
    {
        await database.Database.MigrateAsync();
        Console.WriteLine("Миграции применены.");
        return;
    }
    await using var connection = new NpgsqlConnection(database.Database.GetConnectionString());
    await connection.OpenAsync();
    await using var transaction = await connection.BeginTransactionAsync(System.Data.IsolationLevel.Serializable);
    if (Guid.TryParse(Environment.GetEnvironmentVariable("HANYU_ACTOR_ID"), out var actor))
    {
        await using var context = new NpgsqlCommand("SELECT set_config('hanyu.user_id',@actor,true)", connection, transaction);
        context.Parameters.AddWithValue("actor", actor.ToString());
        await context.ExecuteScalarAsync();
    }
    switch (args[0])
    {
        case "seed":
            var adminPassword = Environment.GetEnvironmentVariable("HANYU_SEED_ADMIN_PASSWORD") ?? throw new InvalidOperationException("Задайте HANYU_SEED_ADMIN_PASSWORD.");
            var learnerPassword = Environment.GetEnvironmentVariable("HANYU_SEED_LEARNER_PASSWORD") ?? throw new InvalidOperationException("Задайте HANYU_SEED_LEARNER_PASSWORD.");
            if (adminPassword.Length < 12 || learnerPassword.Length < 12) throw new InvalidOperationException("Пароли должны содержать не менее 12 символов.");
            var hasher = new PasswordHasher<string>();
            await using (var settings = new NpgsqlCommand("SELECT set_config('hanyu.seed_admin_hash',@admin,true),set_config('hanyu.seed_learner_hash',@learner,true)", connection, transaction))
            {
                settings.Parameters.AddWithValue("admin", hasher.HashPassword("admin", adminPassword));
                settings.Parameters.AddWithValue("learner", hasher.HashPassword("learner", learnerPassword));
                await settings.ExecuteScalarAsync();
            }
            var assembly = typeof(DatabaseFactory).Assembly;
            var name = assembly.GetManifestResourceNames().Single(n => n.EndsWith("008_learning_data.sql"));
            using (var stream = assembly.GetManifestResourceStream(name)!)
            using (var reader = new StreamReader(stream))
            await using (var command = new NpgsqlCommand(await reader.ReadToEndAsync(), connection, transaction)) await command.ExecuteNonQueryAsync();
            Console.WriteLine("Данные загружены. Версия остаётся черновиком до проверки медиа и публикации.");
            break;
        case "publish" when args.Length == 3:
            var version = Guid.Parse(args[1]);
            var root = Path.GetFullPath(args[2]);
            var files = new List<(string Path, string Hash, long Size)>();
            await using (var command = new NpgsqlCommand("SELECT relative_path,sha256,byte_size FROM hanyu.media_asset WHERE content_version_id=@version", connection, transaction))
            {
                command.Parameters.AddWithValue("version", version);
                await using var reader = await command.ExecuteReaderAsync();
                while (await reader.ReadAsync()) files.Add((reader.GetString(0), reader.GetString(1), reader.GetInt64(2)));
            }
            foreach (var file in files)
            {
                var path = Path.GetFullPath(Path.Combine(root, file.Path));
                if (!path.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) throw new InvalidOperationException("Путь медиа выходит за пределы папки.");
                using var stream = File.OpenRead(path);
                var hash = Convert.ToHexStringLower(await SHA256.HashDataAsync(stream));
                if (stream.Length != file.Size || hash != file.Hash) throw new InvalidOperationException($"Контрольная сумма не совпала: {file.Path}");
            }
            await using (var command = new NpgsqlCommand("SELECT hanyu.publish_content_version(@version)", connection, transaction))
            {
                command.Parameters.AddWithValue("version", version);
                Console.WriteLine($"Медиа проверены: {files.Count}. SHA-256: {await command.ExecuteScalarAsync()}");
            }
            break;
        case "export" when args.Length == 3:
            await using (var command = new NpgsqlCommand("SELECT hanyu.export_content(@version)", connection, transaction))
            {
                command.Parameters.AddWithValue("version", Guid.Parse(args[1]));
                var json = (string)(await command.ExecuteScalarAsync())!;
                var target = Path.GetFullPath(args[2]);
                Directory.CreateDirectory(Path.GetDirectoryName(target)!);
                await File.WriteAllTextAsync(target, json, new UTF8Encoding(false));
                Console.WriteLine($"Пакет выгружен. SHA-256: {Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(json)))}");
            }
            break;
        case "progress" when args.Length == 3:
            await using (var command = new NpgsqlCommand("SELECT hanyu.export_user_progress(@user)::text", connection, transaction))
            {
                command.Parameters.AddWithValue("user", Guid.Parse(args[1]));
                var json = (string)(await command.ExecuteScalarAsync())!;
                var target = Path.GetFullPath(args[2]);
                Directory.CreateDirectory(Path.GetDirectoryName(target)!);
                await File.WriteAllTextAsync(target, json, new UTF8Encoding(false));
                Console.WriteLine("Собственный прогресс выгружен.");
            }
            break;
        case "daily" when args.Length == 2:
            await using (var command = new NpgsqlCommand("SELECT hanyu.refresh_daily_activity(@day)", connection, transaction))
            {
                command.Parameters.AddWithValue("day", DateOnly.ParseExact(args[1], "yyyy-MM-dd"));
                Console.WriteLine($"Строк суточного отчёта: {await command.ExecuteScalarAsync()}");
            }
            break;
        default: throw new ArgumentException("Неверная команда или параметры.");
    }
    await transaction.CommitAsync();
}
catch (Exception error)
{
    Console.Error.WriteLine(error is PostgresException pg ? $"Ошибка PostgreSQL {pg.SqlState}: {pg.MessageText}" : error.Message);
    Environment.ExitCode = 1;
}
