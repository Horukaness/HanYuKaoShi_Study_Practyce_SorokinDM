using System.Security.Cryptography;
using System.Text.Json;
using Microsoft.Extensions.Options;

namespace HanYuKaoShi.Api.Content;

public sealed class ContentFileStore(IOptions<ContentStorageOptions> options, IHostEnvironment environment)
{
    public async Task<ContentFile> Save(Guid version, MediaUpload upload, CancellationToken cancellationToken)
    {
        if (upload.Data.Length is < 1 or > 4 * 1024 * 1024 || string.IsNullOrWhiteSpace(upload.License)) throw new ArgumentException("Invalid media");
        var extension = (upload.Kind, upload.MimeType) switch
        {
            ("audio", "audio/mpeg") => "mp3",
            ("audio", "audio/ogg") => "ogg",
            ("audio", "audio/wav") => "wav",
            ("image", "image/png") => "png",
            ("image", "image/jpeg") => "jpg",
            ("image", "image/webp") => "webp",
            ("strokes", "application/json") => "json",
            _ => throw new ArgumentException("Unsupported media")
        };
        var bytes = upload.Data;
        if (extension == "json")
        {
            using var json = JsonDocument.Parse(bytes);
            if (!json.RootElement.TryGetProperty("strokes", out var strokes) || !json.RootElement.TryGetProperty("medians", out var medians) ||
                strokes.ValueKind != JsonValueKind.Array || medians.ValueKind != JsonValueKind.Array || strokes.GetArrayLength() == 0 || strokes.GetArrayLength() != medians.GetArrayLength()) throw new ArgumentException("Invalid strokes");
        }
        else
        {
            var valid = extension switch
            {
                "png" => bytes.AsSpan().StartsWith(new byte[] { 137, 80, 78, 71, 13, 10, 26, 10 }),
                "jpg" => bytes.AsSpan().StartsWith(new byte[] { 255, 216, 255 }),
                "webp" => bytes.Length > 12 && bytes.AsSpan(0, 4).SequenceEqual("RIFF"u8) && bytes.AsSpan(8, 4).SequenceEqual("WEBP"u8),
                "wav" => bytes.Length > 12 && bytes.AsSpan(0, 4).SequenceEqual("RIFF"u8) && bytes.AsSpan(8, 4).SequenceEqual("WAVE"u8),
                "ogg" => bytes.AsSpan().StartsWith("OggS"u8),
                "mp3" => bytes.AsSpan().StartsWith("ID3"u8) || (bytes.Length > 2 && bytes[0] == 255 && (bytes[1] & 224) == 224),
                _ => false
            };
            if (!valid) throw new ArgumentException("File format does not match media type");
        }
        var id = Guid.NewGuid(); var relative = $"uploads/{version:D}/{id:D}.{extension}";
        var root = Path.GetFullPath(options.Value.MediaRoot, environment.ContentRootPath);
        var directory = root;
        foreach (var part in new[] { "uploads", version.ToString("D") })
        {
            Directory.CreateDirectory(directory);
            if ((File.GetAttributes(directory) & FileAttributes.ReparsePoint) != 0) throw new ArgumentException("Invalid media directory");
            directory = Path.Combine(directory, part);
        }
        Directory.CreateDirectory(directory);
        if ((File.GetAttributes(directory) & FileAttributes.ReparsePoint) != 0) throw new ArgumentException("Invalid media directory");
        var path = Path.Combine(root, relative.Replace('/', Path.DirectorySeparatorChar));
        await using (var stream = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None, 65536, FileOptions.Asynchronous))
            await stream.WriteAsync(bytes, cancellationToken);
        return new ContentFile(id, relative, upload.Kind, upload.MimeType, bytes.LongLength, Convert.ToHexStringLower(SHA256.HashData(bytes)), upload.SourceUrl, upload.License, upload.Attribution);
    }
    public async Task<FileStream?> Open(ContentFile file, CancellationToken cancellationToken)
    {
        FileStream? stream = null;
        var verified = false;
        try
        {
            if (string.IsNullOrWhiteSpace(file.Path) || file.Path.Contains('\\') || Path.IsPathRooted(file.Path))
                return null;
            var parts = file.Path.Split('/');
            if (parts.Any(part => part is "" or "." or "..")) return null;
            var root = Path.GetFullPath(options.Value.MediaRoot, environment.ContentRootPath);
            var path = root;
            foreach (var part in parts)
            {
                path = Path.Combine(path, part);
                if ((File.GetAttributes(path) & FileAttributes.ReparsePoint) != 0) return null;
            }
            stream = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read,
                bufferSize: 64 * 1024, FileOptions.Asynchronous | FileOptions.SequentialScan);
            if (stream.Length != file.Bytes) return null;
            var hash = Convert.ToHexStringLower(await SHA256.HashDataAsync(stream, cancellationToken));
            if (!string.Equals(hash, file.Sha256, StringComparison.Ordinal)) return null;
            stream.Position = 0;
            verified = true;
            return stream;
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException or ArgumentException)
        {
            return null;
        }
        finally
        {
            if (!verified && stream is not null) await stream.DisposeAsync();
        }
    }
}
