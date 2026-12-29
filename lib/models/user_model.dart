//UserModel:
// App ke user ka data represent karta hai.
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String serviceArea;
  final bool isAvailable;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    required this.role,
    this.serviceArea = '',
    this.isAvailable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'serviceArea': serviceArea,
      'isAvailable': isAvailable,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'customer',
      serviceArea: map['serviceArea'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
    );
  }
}