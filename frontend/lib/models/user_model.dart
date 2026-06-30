class UserModel {
  final String token;
  final String email;
  final String nomAffiche;
  final String role;

  UserModel({
    required this.token,
    required this.email,
    required this.nomAffiche,
    required this.role,
  });

  // Convertit le JSON reçu du backend Spring Boot en objet Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      token: json['token'] ?? '',
      email: json['email'] ?? '',
      nomAffiche: json['nomAffiche'] ?? '',
      role: json['role'] ?? '',
    );
  }
}