class Profile {
  final String id;
  final String? name;
  final String? university;
  final String? department;
  final String? avatarUrl;
  final bool isAdmin;
  final String role;

  Profile({
    required this.id,
    this.name,
    this.university,
    this.department,
    this.avatarUrl,
    this.isAdmin = false,
    this.role = 'student',
  });

  factory Profile.fromMap(Map<String, dynamic> map) => Profile(
    id: map['id'].toString(),
    name: map['name'],
    university: map['university'],
    department: map['department'],
    avatarUrl: map['avatar_url'],
    isAdmin: map['is_admin'] ?? false,
    role: map['role'] ?? 'student',
  );
}