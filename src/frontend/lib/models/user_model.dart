
class UserModel {
  final int id;
  final String name;
  final String email;
  final String? nik;
  final String? noTelepon;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.nik,
    this.noTelepon,
    this.role = 'unknown',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Pengguna',
      email: json['email']?.toString() ?? '',
      nik: json['nik']?.toString(),
      noTelepon: json['no_telepon']?.toString(),
      role: json['role']?.toString().trim().toLowerCase() ?? 'unknown',
    );
  }
}
