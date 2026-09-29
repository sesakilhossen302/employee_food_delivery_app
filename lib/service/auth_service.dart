import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Core/AppRoute/app_route.dart';
import '../Utils/AppConst/app_const.dart';
import '../helper/shared_prefe/shared_prefe.dart';
import 'api_client.dart';
import '../View/Screen/Driver/Controller/driver_controller.dart';
import '../View/Screen/Employee/Orders/Controller/employee_orders_controller.dart';
import '../View/Screen/Employee/Home/Controller/employee_home_controller.dart';
import '../View/Screen/Profile/Controller/profile_controller.dart';

class AuthService {
  /// Centralized logout: Completely purges all stored tokens, cached data,
  /// in-memory static tokens, and deletes all active GetX controllers.
  static Future<void> logout() async {
    try {
      debugPrint('🚪 Logging out: Purging all user data, tokens, and GetX controllers...');

      // 1. Clear SharedPreferences completely
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // 2. Clear static ApiClient bearer token
      ApiClient.bearerToken = "";

      // 3. Clean up active controllers & timers
      if (Get.isRegistered<DriverController>()) {
        try {
          final driverCtrl = Get.find<DriverController>();
          driverCtrl.activeOrder.value = null;
          driverCtrl.availableOrders.clear();
          driverCtrl.completedDeliveries.clear();
          driverCtrl.todayEarnings.value = 0.0;
          driverCtrl.cashCollectedInHand.value = 0.0;
          driverCtrl.completedCount.value = 0;
          Get.delete<DriverController>(force: true);
        } catch (_) {}
      }

      if (Get.isRegistered<EmployeeOrdersController>()) {
        try {
          final ordersCtrl = Get.find<EmployeeOrdersController>();
          ordersCtrl.orders.clear();
          Get.delete<EmployeeOrdersController>(force: true);
        } catch (_) {}
      }

      if (Get.isRegistered<EmployeeHomeController>()) {
        try {
          final homeCtrl = Get.find<EmployeeHomeController>();
          homeCtrl.cartItems.clear();
          Get.delete<EmployeeHomeController>(force: true);
        } catch (_) {}
      }

      if (Get.isRegistered<ProfileController>()) {
        try {
          final profileCtrl = Get.find<ProfileController>();
          profileCtrl.notifications.clear();
          profileCtrl.addresses.clear();
          profileCtrl.userName.value = '';
          profileCtrl.userEmail.value = '';
          profileCtrl.userPhone.value = '';
          profileCtrl.userAddress.value = '';
          Get.delete<ProfileController>(force: true);
        } catch (_) {}
      }

      // 4. Force delete any remaining controllers to avoid state contamination
      Get.deleteAll(force: true);
    } catch (e) {
      debugPrint('Error during logout: $e');
    } finally {
      Get.offAllNamed(AppRoute.signInScreen);
    }
  }

  /// Save session on Sign In / Register / Verify OTP
  static Future<void> saveUserSession({
    required String token,
    required String role,
    required String email,
    String? id,
    String? name,
    String? phone,
  }) async {
    // 1. Set ApiClient bearer token immediately
    ApiClient.bearerToken = token;

    // 2. Clear any old controllers from prior session
    Get.deleteAll(force: true);

    // 3. Persist to SharedPreferences
    if (token.isNotEmpty) {
      await SharePrefsHelper.setString(AppConstants.bearerToken, token);
      await SharePrefsHelper.setString(SharedPreferenceValue.token, token);
    }
    await SharePrefsHelper.setString(SharedPreferenceValue.role, role);
    await SharePrefsHelper.setString(SharedPreferenceValue.email, email);

    if (id != null && id.isNotEmpty) {
      await SharePrefsHelper.setString('saved_user_id', id);
    }
    if (name != null && name.isNotEmpty) {
      await SharePrefsHelper.setString('saved_user_name', name);
    }
    if (phone != null && phone.isNotEmpty) {
      await SharePrefsHelper.setString('saved_user_phone', phone);
    }
  }
}
