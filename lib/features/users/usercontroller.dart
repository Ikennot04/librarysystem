import 'usermodel.dart';

class UserController {
  final List<UserModel> _users = [
    UserModel(
      id: '1',
      name: 'Alice Johnson',
      email: 'alice@example.com',
      memberSince: '2025-01-15',
      qrData: 'alice@example.com_1',
    ),
    UserModel(
      id: '2',
      name: 'Bob Smith',
      email: 'bob@example.com',
      memberSince: '2025-03-20',
      qrData: 'bob@example.com_2',
    ),
  ];

  List<UserModel> get users => _users;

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
