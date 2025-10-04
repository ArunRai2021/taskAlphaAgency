import 'package:http/http.dart' as http;
import 'package:warranty_keeper/utils/token_storage.dart';

class ApiService {
  static const baseUrl = 'https://warrantykeeper.thealphagency.com/apis/v1/';
  final TokenStorage _storage = TokenStorage();


  Future<http.Response> post(String path, Map<String, String> body, {bool auth = false}) async {
    final uri = Uri.parse(baseUrl + path);
    final headers = <String, String>{};
    if (auth) {
      final token = await _storage.getAccessToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    final response = await http.post(uri, body: body, headers: headers);
    return response;
  }


  Future<http.Response> get(String path) async {
    final uri = Uri.parse(baseUrl + path);
    final token = await _storage.getAccessToken();
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';
    final response = await http.get(uri, headers: headers);
    return response;
  }
}