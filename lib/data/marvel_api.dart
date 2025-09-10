import '../secrets.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class MarvelApi {
  MarvelApi({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://gateway.marvel.com/v1/public',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
            )) {
    // fail fast if missing keys
    Secrets.assertConfigured();
  }

  final Dio _dio;

  Map<String, dynamic> _authQuery() {
    final ts = DateTime.now().millisecondsSinceEpoch.toString();
    final bytes = utf8.encode('$ts${Secrets.privateKey}${Secrets.publicKey}');
    final hash = md5.convert(bytes).toString();
    return {'ts': ts, 'apikey': Secrets.publicKey, 'hash': hash};
  }

  Future<Response<Map<String, dynamic>>> get(
    String path, {
    Map<String, dynamic>? query,
  }) {
    return _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {...?query, ..._authQuery()},
    );
  }
}
