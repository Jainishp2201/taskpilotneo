import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _savedProfilePhotoPath;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get savedProfilePhotoPath => _savedProfilePhotoPath;

  Future<bool> login(String username, String password, UserRole role) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    bool success = false;
    if (role == UserRole.employee && username == "emp1" && password == "1234") {
      _user = UserModel(id: "1", username: username, role: role);
      success = true;
    } else if (role == UserRole.party && username == "party1" && password == "1234") {
      _user = UserModel(id: "2", username: username, role: role);
      success = true;
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  void logout() {
    _user = null;
    _savedProfilePhotoPath = null;
    notifyListeners();
  }

  void saveProfilePhotoPath(String imagePath) {
    _savedProfilePhotoPath = imagePath;
    notifyListeners();
  }
}

