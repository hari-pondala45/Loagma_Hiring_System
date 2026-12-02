class AdminProfile {
  final String id;
  final String name;
  final String email;
  final String role;
  final bool isActive;

  const AdminProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
  });

  factory AdminProfile.fromJson(Map<String, dynamic> json) {
    return AdminProfile(
      id: (json['_id'] ?? '').toString(),
      name: (json['name'] ?? 'Hiring Admin').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'Hiring Lead').toString(),
      isActive: json['isActive'] == null ? true : json['isActive'] == true,
    );
  }
}
