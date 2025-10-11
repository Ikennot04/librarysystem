class UserModel {
  final String id; // auto-generated unique ID
  final String name;
  final String email;
  final String memberSince;
  final String qrData;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.memberSince,
    required this.qrData,
  });
}
