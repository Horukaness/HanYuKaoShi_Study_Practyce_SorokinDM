import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.status});

  final String message;
  final int? status;

  @override
  String toString() => message;
}

class DownloadCancelled extends ApiException {
  const DownloadCancelled() : super('Загрузка отменена.');
}

class ApiCancellation {
  bool cancelled = false;
  HttpClientRequest? _request;

  void check() {
    if (cancelled) throw const DownloadCancelled();
  }

  void cancel() {
    cancelled = true;
    _request?.abort(const DownloadCancelled());
  }

  void attach(HttpClientRequest request) {
    check();
    _request = request;
  }

  void detach(HttpClientRequest? request) {
    if (identical(_request, request)) _request = null;
  }
}

Uri parseServerAddress(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    throw const ApiException(
      'Укажите HTTPS-адрес сервера без пути, например https://example.ru.',
    );
  }
  return uri.replace(path: '');
}

class ApiClient {
  ApiClient({HttpClient? client}) : _client = client ?? _createClient() {
    _client.connectionTimeout = const Duration(seconds: 8);
  }

  final HttpClient _client;

  static HttpClient _createClient() {
    final context = SecurityContext(withTrustedRoots: true);
    const certificate = String.fromEnvironment('API_CERTIFICATE');
    if (kDebugMode && certificate.isNotEmpty) {
      context.setTrustedCertificatesBytes(base64Decode(certificate));
    }
    return HttpClient(context: context);
  }

  Future<Map<String, dynamic>> request(
    Uri server,
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    String? token,
    int maxResponseBytes = 65536,
    ApiCancellation? cancellation,
  }) async {
    HttpClientRequest? request;
    try {
      request = await _client
          .openUrl(method, server.resolve(path))
          .timeout(const Duration(seconds: 10));
      request.followRedirects = false;
      cancellation?.attach(request);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      return await _readResponse(
        request,
        maxResponseBytes,
      ).timeout(const Duration(seconds: 15));
    } on ApiException {
      rethrow;
    } on HandshakeException {
      throw const ApiException(
        'Не удалось проверить сертификат сервера. Проверьте адрес и настройки HTTPS.',
      );
    } on TimeoutException {
      throw const ApiException('Сервер не ответил вовремя. Повторите попытку.');
    } on IOException {
      cancellation?.check();
      throw const ApiException(
        'Нет соединения с сервером. Проверьте подключение и повторите попытку.',
      );
    } on FormatException {
      throw const ApiException('Сервер вернул некорректный ответ.');
    } finally {
      cancellation?.detach(request);
      request?.abort();
    }
  }

  Future<Map<String, dynamic>> _readResponse(
    HttpClientRequest request,
    int maxBytes,
  ) async {
    final response = await request.close();
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
      if (bytes.length > maxBytes) {
        throw const ApiException('Ответ сервера слишком большой.');
      }
    }
    Map<String, dynamic> data = {};
    if (bytes.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is Map<String, dynamic>) data = decoded;
      } on FormatException {
        if (response.statusCode < 400) rethrow;
      }
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errors = data['errors'];
      final messages = errors is Map
          ? errors.values
                .whereType<List>()
                .expand((items) => items)
                .whereType<String>()
                .toList()
          : <String>[];
      final title = data['title'];
      throw ApiException(
        messages.isNotEmpty
            ? messages.join('\n')
            : title is String
            ? title
            : 'Не удалось выполнить запрос. Повторите попытку.',
        status: response.statusCode,
      );
    }
    return data;
  }

  void close() => _client.close(force: true);

  Future<void> download(
    Uri server,
    String path,
    File destination, {
    String? token,
    required int expectedBytes,
    required String expectedHash,
    required ApiCancellation cancellation,
    required void Function(int) onProgress,
  }) async {
    HttpClientRequest? request;
    IOSink? sink;
    try {
      cancellation.check();
      request = await _client
          .openUrl('GET', server.resolve(path))
          .timeout(const Duration(seconds: 10));
      cancellation.attach(request);
      request.followRedirects = false;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode != 200) {
        throw ApiException(
          'Не удалось скачать учебный файл. Повторите попытку.',
          status: response.statusCode,
        );
      }
      if (response.contentLength >= 0 &&
          response.contentLength != expectedBytes) {
        throw const ApiException(
          'Размер учебного файла не совпадает с каталогом.',
        );
      }
      var received = 0;
      sink = destination.openWrite();
      await for (final chunk in response.timeout(const Duration(seconds: 20))) {
        cancellation.check();
        received += chunk.length;
        if (received > expectedBytes) {
          throw const ApiException(
            'Размер учебного файла превышает ожидаемый.',
          );
        }
        sink.add(chunk);
        onProgress(received);
      }
      await sink.flush();
      await sink.close();
      sink = null;
      cancellation.check();
      if (received != expectedBytes ||
          (await sha256.bind(destination.openRead()).first).toString() !=
              expectedHash) {
        throw const ApiException('Учебный файл повреждён. Повторите загрузку.');
      }
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Загрузка остановилась из-за отсутствия ответа сервера.',
      );
    } on HandshakeException {
      throw const ApiException('Не удалось проверить сертификат сервера.');
    } on IOException {
      cancellation.check();
      throw const ApiException(
        'Не удалось загрузить файл. Проверьте сеть и свободное место.',
      );
    } finally {
      await sink?.close();
      cancellation.detach(request);
      request?.abort();
    }
  }
}
