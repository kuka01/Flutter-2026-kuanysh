import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// One of the two files that know `package:http` exists.
/// It also adds the Authorization header by itself: neither the repository
/// nor a screen ever sees the token.
class ApiClient {
  ApiClient(
    this._store, {
    http.Client? client,
    this.host = 'jsonplaceholder.typicode.com',
  }) : _client = client ?? http.Client();

  final SecureStore _store;
  final http.Client _client;
  final String host;

  Future<Map<String, String>> _headers({bool json = false}) async => {
    'Accept': 'application/json',
    if (json) 'Content-Type': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<http.Response> get(Uri uri) async {
    final headers = await _headers();
    final r = await _send(() => _client.get(uri, headers: headers));
    _log(r);
    _check(r);
    return r;
  }

  Future<http.Response> post(Uri uri, String jsonBody) async {
    final headers = await _headers(json: true);
    final r = await _send(
      () => _client.post(uri, headers: headers, body: jsonBody),
    );
    _log(r);
    _check(r);
    return r;
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  // Status first, body second - always.
  void _check(http.Response r) {
    if (r.statusCode == 401) throw const UnauthorizedException();
    if (r.statusCode == 404) throw const NotFoundException();
    if (r.statusCode >= 500) throw ServerException(r.statusCode);
  }

  dynamic decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  // Debug only, never the headers (the token lives there).
  void _log(http.Response r) {
    if (!kDebugMode) return;
    final req = r.request;
    dev.log('${req?.method} ${req?.url} -> ${r.statusCode}', name: 'api');
  }
}
