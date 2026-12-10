using System.Security.Cryptography;
using Microsoft.Extensions.Options;

namespace HanYuKaoShi.Api.Content;

public sealed class ContentFileStore(IOptions<ContentStorageOptions> options, IHostEnvironment environment)
{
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
