import 'package:flutter/material.dart';
import '../models/user_model.dart';
class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _useMockMode = true; // Mock mode only since Firebase is not available
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get useMockMode => _useMockMode;
  // Mock Database of preconfigured users (Admin approved)
  final List<UserModel> _mockUsers = [
    UserModel(
      uid: 'dept_user_1',
      email: 'dept@athiwater.go.ke',
      name: 'Jane Doe',
      department: 'Finance',
      role: 'department_user',
    ),
    UserModel(
      uid: 'ict_staff_1',
      email: 'ict@athiwater.go.ke',
      name: 'John Smith',
      department: 'ICT',
      role: 'ict_staff',
    ),
  ];
  void setMockMode(bool enabled) {
    _useMockMode = enabled;
    notifyListeners();
  }
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      if (_useMockMode) {
        // Simulate network delay
        await Future.delayed(const Duration(milliseconds: 800));
        
        final mockUserIndex = _mockUsers.indexWhere(
          (u) => u.email.toLowerCase() == email.trim().toLowerCase() && password == 'password'
        );
        if (mockUserIndex != -1) {
          _currentUser = _mockUsers[mockUserIndex];
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          throw Exception("Invalid email or password. (Hint: Use dept@athiwater.go.ke or ict@athiwater.go.ke with password: 'password')");
        }
      } else {
        throw Exception("Firebase authentication is not available in this version.");
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }
  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
  }
}
