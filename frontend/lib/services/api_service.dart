import 'dart:convert';

import 'package:http/http.dart' as http;

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

class ApiService {
  final http.Client _client;
  final String _base;

  ApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _base = (baseUrl ?? apiBaseUrl).replaceAll(RegExp(r'/+$'), '');

  // Users
  Future<Map<String, dynamic>> createUser(Map<String, dynamic> payload) async {
    final res = await _client.post(
      Uri.parse('$_base/api/v1/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _throwIfNotOk(res, expected: 201);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getUser(int id) async {
    final res = await _client.get(Uri.parse('$_base/api/v1/users/$id'));
    _throwIfNotOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> listUsers() async {
    final res = await _client.get(Uri.parse('$_base/api/v1/users'));
    _throwIfNotOk(res);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> updateUser(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _client.put(
      Uri.parse('$_base/api/v1/users/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _throwIfNotOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> deleteUser(int id) async {
    final res = await _client.delete(Uri.parse('$_base/api/v1/users/$id'));
    _throwIfNotOk(res, expected: 204);
  }

  // Hikes
  Future<Map<String, dynamic>> createHike(Map<String, dynamic> payload) async {
    final res = await _client.post(
      Uri.parse('$_base/api/v1/hikes'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _throwIfNotOk(res, expected: 201);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getHike(int id) async {
    final res = await _client.get(Uri.parse('$_base/api/v1/hikes/$id'));
    _throwIfNotOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> listHikes({int? userId}) async {
    final uri = userId == null
        ? Uri.parse('$_base/api/v1/hikes')
        : Uri.parse('$_base/api/v1/hikes?userId=$userId');
    final res = await _client.get(uri);
    _throwIfNotOk(res);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> updateHike(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _client.put(
      Uri.parse('$_base/api/v1/hikes/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _throwIfNotOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> deleteHike(int id) async {
    final res = await _client.delete(Uri.parse('$_base/api/v1/hikes/$id'));
    _throwIfNotOk(res, expected: 204);
  }

  // Observations
  Future<Map<String, dynamic>> createObservation(
    Map<String, dynamic> payload,
  ) async {
    final res = await _client.post(
      Uri.parse('$_base/api/v1/observations'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _throwIfNotOk(res, expected: 201);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getObservation(int id) async {
    final res = await _client.get(Uri.parse('$_base/api/v1/observations/$id'));
    _throwIfNotOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> listObservations({int? hikeId}) async {
    final uri = hikeId == null
        ? Uri.parse('$_base/api/v1/observations')
        : Uri.parse('$_base/api/v1/observations?hikeId=$hikeId');
    final res = await _client.get(uri);
    _throwIfNotOk(res);
    return jsonDecode(res.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> updateObservation(
    int id,
    Map<String, dynamic> payload,
  ) async {
    final res = await _client.put(
      Uri.parse('$_base/api/v1/observations/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _throwIfNotOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> deleteObservation(int id) async {
    final res = await _client.delete(
      Uri.parse('$_base/api/v1/observations/$id'),
    );
    _throwIfNotOk(res, expected: 204);
  }

  void _throwIfNotOk(http.Response res, {int expected = 200}) {
    if (res.statusCode != expected) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
