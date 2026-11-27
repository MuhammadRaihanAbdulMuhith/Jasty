class UserModel {
  final int id;
  final String name;
  final String email;
  final String? nik;
  final String? noTelepon;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.nik,
    this.noTelepon,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] ?? 0,
        name: json['name'] ?? 'Pengguna',
        email: json['email'] ?? '',
        nik: json['nik'],
        noTelepon: json['no_telepon'],
      );
}