import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ecotaqa/models/bill.dart';
import 'package:ecotaqa/models/home_profile.dart';

class StorageService {
  static const String _keyBills = 'bills';
  static const String _keyHomeProfile = 'home_profile';
  static const String _keyOnboardingComplete = 'onboarding_complete';

  late SharedPreferences _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Bills
  Future<void> saveBill(Bill bill) async {
    final bills = getBills();
    bills.removeWhere((b) => b.id == bill.id);
    bills.add(bill);
    await _saveBills(bills);
  }

  Future<void> _saveBills(List<Bill> bills) async {
    final jsonList = bills.map((b) => b.toJson()).toList();
    await _prefs.setString(_keyBills, jsonEncode(jsonList));
  }

  List<Bill> getBills() {
    final jsonString = _prefs.getString(_keyBills);
    if (jsonString == null) return [];
    
    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((j) => Bill.fromJson(j)).toList()
        ..sort((a, b) => b.billingPeriodEnd.compareTo(a.billingPeriodEnd));
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteBill(String billId) async {
    final bills = getBills();
    bills.removeWhere((b) => b.id == billId);
    await _saveBills(bills);
  }

  // Home Profile
  Future<void> saveHomeProfile(HomeProfile profile) async {
    await _prefs.setString(_keyHomeProfile, jsonEncode(profile.toJson()));
  }

  HomeProfile? getHomeProfile() {
    final jsonString = _prefs.getString(_keyHomeProfile);
    if (jsonString == null) return null;
    
    try {
      return HomeProfile.fromJson(jsonDecode(jsonString));
    } catch (e) {
      return null;
    }
  }

  // Onboarding
  Future<void> setOnboardingComplete(bool complete) async {
    await _prefs.setBool(_keyOnboardingComplete, complete);
  }

  bool isOnboardingComplete() {
    return _prefs.getBool(_keyOnboardingComplete) ?? false;
  }

  bool hasCompletedOnboarding() {
    return isOnboardingComplete();
  }

  // Statistics
  Map<String, dynamic> getStatistics() {
    final bills = getBills();
    if (bills.isEmpty) {
      return {
        'totalBills': 0,
        'avgConsumption': 0.0,
        'avgCost': 0.0,
      };
    }

    double totalConsumption = 0;
    double totalCost = 0;
    
    for (final bill in bills) {
      totalConsumption += bill.consumptionKWh;
      totalCost += bill.amountJOD;
    }

    return {
      'totalBills': bills.length,
      'avgConsumption': totalConsumption / bills.length,
      'avgCost': totalCost / bills.length,
      'latestBill': bills.first,
    };
  }

  // Clear all data
  Future<void> clearAllData() async {
    await _prefs.clear();
  }
}
