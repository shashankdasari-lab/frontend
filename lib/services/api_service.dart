import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sentrix/core/config/app_config.dart';

/// Real API Service for SENTRIX
/// Connects to the Python/FastAPI backend
class ApiService {
  static final ApiService _instance = ApiService._internal();
  String? _authToken;

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // Setters
  void setAuthToken(String token) => _authToken = token;
  void clearAuthToken() => _authToken = null;

  // Helper to build headers with auth token
  Map<String, String> _buildHeaders({bool includeAuth = true}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (includeAuth && _authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // Generic request handler
  Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint, {
    dynamic body,
    bool includeAuth = true,
  }) async {
    try {
      final url = Uri.parse(AppConfig.buildUrl(endpoint));
      http.Response response;

      final headers = _buildHeaders(includeAuth: includeAuth);

      switch (method.toUpperCase()) {
        case 'GET':
          response = await http.get(url, headers: headers).timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Request timeout'),
          );
          break;
        case 'POST':
          response = await http
              .post(
                url,
                headers: headers,
                body: jsonEncode(body),
              )
              .timeout(
                const Duration(seconds: 30),
                onTimeout: () => throw Exception('Request timeout'),
              );
          break;
        case 'PUT':
          response = await http
              .put(
                url,
                headers: headers,
                body: jsonEncode(body),
              )
              .timeout(
                const Duration(seconds: 30),
                onTimeout: () => throw Exception('Request timeout'),
              );
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers).timeout(
            const Duration(seconds: 30),
            onTimeout: () => throw Exception('Request timeout'),
          );
          break;
        default:
          throw Exception('Unsupported HTTP method: $method');
      }

      // Handle response
      final decodedResponse = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return decodedResponse as Map<String, dynamic>;
      } else {
        throw Exception(
          decodedResponse['detail'] ?? decodedResponse['message'] ?? 'API Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('API Request Failed: $e');
    }
  }

  // Authentication Endpoints
  Future<Map<String, dynamic>> login(String username, String password) async {
    return _makeRequest(
      'POST',
      AppConfig.authLoginEndpoint,
      body: {
        'username': username,
        'password': password,
        'device_id': 'flutter_device_${DateTime.now().millisecondsSinceEpoch}',
      },
      includeAuth: false,
    );
  }

  Future<Map<String, dynamic>> register(
    String username,
    String password,
    String role,
  ) async {
    return _makeRequest(
      'POST',
      AppConfig.authRegisterEndpoint,
      body: {
        'username': username,
        'password': password,
        'role': role,
      },
      includeAuth: false,
    );
  }

  Future<Map<String, dynamic>> logout() async {
    return _makeRequest(
      'POST',
      AppConfig.authLogoutEndpoint,
      body: {},
    );
  }


  // User Endpoints
  Future<Map<String, dynamic>> getUser(String userId) async {
    return _makeRequest('GET', '${AppConfig.getUserEndpoint}/$userId');
  }

  Future<Map<String, dynamic>> updateUser(
    String userId,
    Map<String, dynamic> userData,
  ) async {
    return _makeRequest(
      'PUT',
      '${AppConfig.updateUserEndpoint}/$userId',
      body: userData,
    );
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    return _makeRequest('GET', AppConfig.getUserProfileEndpoint);
  }

  // Chat Endpoints
  Future<Map<String, dynamic>> getChats() async {
    return _makeRequest('GET', AppConfig.getChatsEndpoint);
  }

  Future<Map<String, dynamic>> sendMessage(
    String chatId,
    String message, {
    String? receiverId,
  }) async {
    return _makeRequest(
      'POST',
      AppConfig.sendMessageEndpoint,
      body: {
        'chat_id': chatId,
        'message': message,
        if (receiverId != null) 'receiver_id': receiverId,
      },
    );
  }

  Future<Map<String, dynamic>> getMessages(String chatId, {int limit = 50}) async {
    return _makeRequest(
      'GET',
      '${AppConfig.getMessagesEndpoint}/$chatId/messages?limit=$limit',
    );
  }

  // Groups Endpoints
  Future<Map<String, dynamic>> getGroups() async {
    return _makeRequest('GET', AppConfig.getGroupsEndpoint);
  }

  Future<Map<String, dynamic>> createGroup(
    String name,
    List<String> members,
  ) async {
    return _makeRequest(
      'POST',
      AppConfig.createGroupEndpoint,
      body: {
        'name': name,
        'members': members,
      },
    );
  }

  Future<Map<String, dynamic>> getGroupMessages(
    String groupId, {
    int limit = 50,
  }) async {
    return getMessages(groupId, limit: limit);
  }

  // QR Endpoints
  Future<Map<String, dynamic>> generateQRCode({int expiresInMinutes = 15}) async {
    return _makeRequest(
      'POST',
      AppConfig.generateQRCodeEndpoint,
      body: {'expires_in_minutes': expiresInMinutes},
    );
  }

  Future<Map<String, dynamic>> scanQRCode(String code) async {
    return _makeRequest(
      'POST',
      AppConfig.scanQRCodeEndpoint,
      body: {'code': code},
    );
  }

  // Face Auth Endpoints
  Future<Map<String, dynamic>> registerFace(String faceData) async {
    return _makeRequest(
      'POST',
      AppConfig.faceRegisterEndpoint,
      body: {
        'image': faceData,
      },
    );
  }

  Future<Map<String, dynamic>> authenticateFace(String faceData) async {
    return _makeRequest(
      'POST',
      AppConfig.faceAuthEndpoint,
      body: {'image': faceData},
    );
  }

  // Admin Endpoints
  Future<Map<String, dynamic>> getPendingApprovals() async {
    return _makeRequest('GET', AppConfig.getPendingApprovalsEndpoint);
  }

  Future<Map<String, dynamic>> approveUser(String userId) async {
    return _makeRequest(
      'POST',
      AppConfig.approveUserEndpoint,
      body: {'user_id': userId},
    );
  }

  Future<Map<String, dynamic>> getStats() async {
    return _makeRequest('GET', '/admin/stats');
  }

  // Generic request methods
  Future<T> get<T>(String endpoint) => _makeRequest('GET', endpoint).then((data) => data as T);

  Future<T> post<T>(String endpoint, dynamic body) =>
      _makeRequest('POST', endpoint, body: body).then((data) => data as T);

  Future<T> put<T>(String endpoint, dynamic body) =>
      _makeRequest('PUT', endpoint, body: body).then((data) => data as T);

  Future<T> delete<T>(String endpoint) =>
      _makeRequest('DELETE', endpoint).then((data) => data as T);
}
