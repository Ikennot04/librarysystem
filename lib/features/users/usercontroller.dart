import 'dart:convert';
import 'package:http/http.dart' as http;
import 'usermodel.dart';

class UserController {
  final List<UserModel> _users = [];

  // remote endpoint (read-only fake REST)
  final String endpoint =
      'https://my-json-server.typicode.com/Ikennot04/librarysystem/users';

  List<UserModel> get users => _users;

  /// Fetch users from remote JSON server and populate `_users`.
  Future<List<UserModel>> fetchUsers() async {
    final res = await http.get(Uri.parse(endpoint));
    if (res.statusCode == 200) {
      final decoded = json.decode(res.body);
      List<UserModel> fetched = [];
      if (decoded is List) {
        fetched = decoded
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (decoded is Map && decoded['data'] is List) {
        fetched = (decoded['data'] as List)
            .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _users
        ..clear()
        ..addAll(fetched);
      return _users;
    } else {
      throw Exception('Failed to load users (${res.statusCode})');
    }
  }

  void addUser(String name, String email) {
    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      memberSince: DateTime.now().toIso8601String().split('T').first,
      qrData: '${email}_${DateTime.now().millisecondsSinceEpoch}',
    );
    _users.add(newUser);
  }

  void editUser(String id, String name, String email) {
    final index = _users.indexWhere((u) => u.id == id);
    if (index != -1) {
      _users[index] = UserModel(
        id: _users[index].id,
        name: name,
        email: email,
        memberSince: _users[index].memberSince,
        qrData: _users[index].qrData,
      );
    }
  }

  void deleteUser(String id) {
    _users.removeWhere((u) => u.id == id);
  }
}
