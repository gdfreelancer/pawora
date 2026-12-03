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
  String currencyCode = 'INR';

  String get currencySymbol => switch (currencyCode) {
    'USD' => '\u0024',
    'EUR' => '€',
    'GBP' => '£',
    'AED' => 'د.إ',
    'CAD' => 'C\u0024',
    'AUD' => 'A\u0024',
    _ => '₹',
  };

  void update({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String preferredClinic,
    required String emergencyInstructions,
    String? currencyCode,
  }) {
    this.name = name.trim().isEmpty ? 'Pet Parent' : name.trim();
    this.email = email.trim();
    this.phone = phone.trim();
    this.address = address.trim();
    this.preferredClinic = preferredClinic.trim();
    this.emergencyInstructions = emergencyInstructions.trim();
    if (currencyCode != null) this.currencyCode = currencyCode;
    notifyListeners();
  }
}
