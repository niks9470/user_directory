import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../models/user_model.dart';

class UserRemoteDataSource {
  final http.Client _client;

  UserRemoteDataSource({http.Client? client})
      : _client = client ?? http.Client();

  Future<List<UserModel>> getUsers() async {
    print('[RemoteDS] Fetching users from: ${ApiConstants.usersEndpoint}');
    try {
      final response = await _client
          .get(
            Uri.parse(ApiConstants.usersEndpoint),
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120.0 Mobile Safari/537.36',
              'Accept': 'application/json',
            },
          )
          .timeout(ApiConstants.requestTimeout);

      print('[RemoteDS] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList =
            json.decode(response.body) as List<dynamic>;
        print('[RemoteDS] Parsed ${jsonList.length} users successfully');
        return jsonList
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        print('[RemoteDS] Server error: ${response.statusCode} — body: ${response.body}');
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      print('[RemoteDS] Exception: $e');
      print('[RemoteDS] StackTrace: $stackTrace');
      rethrow;
    }
  }
}
