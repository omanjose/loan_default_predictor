import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/user_model.dart';
import '../repository/user_repository.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../utils/app_constants.dart';
import '../utils/app_utils.dart';


class AuthController extends GetxController {
  final _userRepository = UserRepository();
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isLoggedIn = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;

      if (loggedIn) {
        final userId = prefs.getInt(AppConstants.userIdKey);
        if (userId != null) {
          final user = await _userRepository.getUserById(userId);
          if (user != null) {
            currentUser.value = user;
            isLoggedIn.value = true;
          }
        }
      }
    } catch (e) {
      print('Error checking login status: $e');
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;

      // Validate inputs
      if (email.isEmpty || password.isEmpty) {
        AppUtils.showError('Please fill in all fields');
        return;
      }

      if (!AppUtils.isValidEmail(email)) {
        AppUtils.showError('Please enter a valid email');
        return;
      }

      // Attempt login
      final user = await _userRepository.validateLogin(email, password);

      if (user == null) {
        AppUtils.showError('Invalid email or password');
        return;
      }

      // Save login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.isLoggedInKey, true);
      await prefs.setInt(AppConstants.userIdKey, user.id!);
      await prefs.setString(AppConstants.userEmailKey, user.email);
      await prefs.setString(AppConstants.userNameKey, user.fullName);
      await prefs.setString(AppConstants.userRoleKey, user.role);

      // Update state
      currentUser.value = user;
      isLoggedIn.value = true;

      AppUtils.showSuccess('Welcome back, ${user.fullName}!');

      // Navigate to home
      Get.offAll(() => const HomeScreen());
    } catch (e) {
      AppUtils.showError('Login failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String confirmPassword,
  }) async {
    try {
      isLoading.value = true;

      // Validate inputs
      if (email.isEmpty || password.isEmpty || fullName.isEmpty || confirmPassword.isEmpty) {
        AppUtils.showError('Please fill in all fields');
        return;
      }

      if (!AppUtils.isValidEmail(email)) {
        AppUtils.showError('Please enter a valid email');
        return;
      }

      if (password.length < AppConstants.minPasswordLength) {
        AppUtils.showError('Password must be at least ${AppConstants.minPasswordLength} characters');
        return;
      }

      if (password != confirmPassword) {
        AppUtils.showError('Passwords do not match');
        return;
      }

      // Check if email exists
      final emailExists = await _userRepository.emailExists(email);
      if (emailExists) {
        AppUtils.showError('Email already registered');
        return;
      }

      // Create user
      final user = User(
        email: email,
        password: password, // In production, hash the password
        fullName: fullName,
      );

      final userId = await _userRepository.createUser(user);

      if (userId > 0) {
        AppUtils.showSuccess('Registration successful! Please login.');
        Get.off(() => const LoginScreen());
      }
    } catch (e) {
      AppUtils.showError('Registration failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;

      // Clear shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Update state
      currentUser.value = null;
      isLoggedIn.value = false;

      AppUtils.showInfo('Logged out successfully');

      // Navigate to login
      Get.offAll(() => const LoginScreen());
    } catch (e) {
      AppUtils.showError('Logout failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  String getUserRole() {
    return currentUser.value?.role ?? 'loan_officer';
  }

  bool isAdmin() {
    return getUserRole() == 'admin';
  }
}