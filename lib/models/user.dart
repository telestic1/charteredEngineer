class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // 'Founder' or 'Engineer'
  final String? phone;
  final String? firmName;
  final String? specialization;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.firmName,
    this.specialization,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'Engineer',
      phone: json['phone'],
      firmName: json['firmName'],
      specialization: json['specialization'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'firmName': firmName,
      'specialization': specialization,
    };
  }

  bool get isFounder => role.toLowerCase() == 'founder';
}
