import 'package:flutter/foundation.dart';

class OwnerProfileStore extends ChangeNotifier {
  OwnerProfileStore._();
  static final instance = OwnerProfileStore._();

  String name = 'Pet Parent';
  String email = '';
  String phone = '';
  String address = '';
  String preferredClinic = '';
  String emergencyInstructions = '';

  void update({required String name, required String email, required String phone, required String address, required String preferredClinic, required String emergencyInstructions}) {
    this.name = name.trim().isEmpty ? 'Pet Parent' : name.trim();
    this.email = email.trim();
    this.phone = phone.trim();
    this.address = address.trim();
    this.preferredClinic = preferredClinic.trim();
    this.emergencyInstructions = emergencyInstructions.trim();
    notifyListeners();
  }
}
