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

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: (json['id'] ?? json['ID'] ?? DateTime.now().millisecondsSinceEpoch).toString(),
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        memberSince: json['memberSince'] as String? ??
            (json['createdAt'] as String?) ??
            DateTime.now().toIso8601String().split('T').first,
        qrData: json['qrData'] as String? ??
            '${json['email'] ?? ''}_${DateTime.now().millisecondsSinceEpoch}',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'memberSince': memberSince,
        'qrData': qrData,
      };
}
