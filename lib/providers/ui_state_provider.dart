import 'package:flutter/material.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';

class UiStateProvider extends ChangeNotifier {
  UserRole _selectedLoginRole = UserRole.employee;
  int _employeeTabIndex = 0;
  RequestStatus? _employeeFilter;
  DateTime _partySelectedDateTime = DateTime.now();
  String? _profileDraftPhotoPath;

  UserRole get selectedLoginRole => _selectedLoginRole;
  int get employeeTabIndex => _employeeTabIndex;
  RequestStatus? get employeeFilter => _employeeFilter;
  DateTime get partySelectedDateTime => _partySelectedDateTime;
  String? get profileDraftPhotoPath => _profileDraftPhotoPath;

  void setSelectedLoginRole(UserRole role) {
    if (_selectedLoginRole == role) return;
    _selectedLoginRole = role;
    notifyListeners();
  }

  void setEmployeeTabIndex(int index) {
    if (_employeeTabIndex == index) return;
    _employeeTabIndex = index;
    notifyListeners();
  }

  void setEmployeeFilter(RequestStatus? filter) {
    if (_employeeFilter == filter) return;
    _employeeFilter = filter;
    notifyListeners();
  }

  void setPartySelectedDateTime(DateTime dateTime) {
    _partySelectedDateTime = dateTime;
    notifyListeners();
  }

  void resetPartySelectedDateTime() {
    _partySelectedDateTime = DateTime.now();
    notifyListeners();
  }

  void setProfileDraftPhotoPath(String? path) {
    _profileDraftPhotoPath = path;
    notifyListeners();
  }

  void clearProfileDraftPhotoPath() {
    _profileDraftPhotoPath = null;
    notifyListeners();
  }

  void resetSessionUi() {
    _selectedLoginRole = UserRole.employee;
    _employeeTabIndex = 0;
    _employeeFilter = null;
    _partySelectedDateTime = DateTime.now();
    _profileDraftPhotoPath = null;
    notifyListeners();
  }
}
