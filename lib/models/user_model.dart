class UserModel {
  final String uid;
  final String email;
  final String name;
  final String department;
  final String role; // 'department_user' or 'ict_staff'
  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.department,
    required this.role,
  });
  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      department: data['department'] ?? '',
      role: data['role'] ?? 'department_user',
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'department': department,
      'role': role,
    };
  }
}
