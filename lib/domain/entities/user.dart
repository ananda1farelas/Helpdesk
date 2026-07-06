class User {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String? phone;
  final String? department;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.phone,
    this.department,
    this.createdAt,
  });
}