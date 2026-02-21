// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, unused_import

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';
import 'signup.dart';
import 'admin.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isPhoneNumber(String input) {
    return RegExp(r'^[0-9]+$').hasMatch(input);
  }

  String _getCorrectImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return '';
    }

    String url = imageUrl.trim();

    url = url.replaceAll(
      'apha.in/aap/images/apha.in/aap/images/',
      'apha.in/aap/images/',
    );

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    if (url.startsWith('apha.in')) {
      return 'https://$url';
    }

    return 'https://apha.in/aap/images/$url';
  }

  // ✅ USER LOGIN API
  Future<Map<String, dynamic>> loginApi(String phone, String password) async {
    final Uri url = Uri.parse(
      "https://apha.in/api/login.php?pphone=$phone&pword=$password",
    );

    try {
      print('==================== USER LOGIN API ====================');
      print('📤 Request URL: $url');

      final response = await http.get(url);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ User API Response: $data');
        return data;
      } else {
        return {
          'status': 'error',
          'message': 'Server error ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ User Login Error: $e');
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // ✅ ADMIN LOGIN API (NO CHANGES)
  Future<Map<String, dynamic>> adminLoginApi(
    String username,
    String password,
  ) async {
    final Uri url = Uri.parse(
      "https://apha.in/api/admin_login.php?admin_username=$username&admin_password=$password",
    );

    try {
      print('==================== ADMIN LOGIN API ====================');
      print('📤 Request URL: $url');

      final response = await http.get(url);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Admin API Response: $data');
        print('=========================================================');
        return data;
      } else {
        return {
          'status': 'error',
          'message': 'Server error ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Admin Login Error: $e');
      return {'status': 'error', 'message': e.toString()};
    }
  }

  // ✅ SAVE USER DATA - WITH DISTRICT ID
  Future<void> saveUserData(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();

    print('==================== SAVING USER DATA ====================');
    print('Full User Data: $user');

    // Basic user info
    await prefs.setString('user_id', user['id']?.toString() ?? '');
    await prefs.setString('property_id', user['id']?.toString() ?? '');
    await prefs.setString('user_mid', user['mid']?.toString() ?? '');
    await prefs.setString('user_pname', user['pname']?.toString() ?? '');
    await prefs.setString('user_name', user['pname']?.toString() ?? '');
    await prefs.setString('user_phone', user['pphone']?.toString() ?? '');
    await prefs.setString('user_email', user['pemail']?.toString() ?? '');
    await prefs.setString('user_address', user['address']?.toString() ?? '');
    await prefs.setString('user_hotel_name', user['hname']?.toString() ?? '');

    // QR Code and certificates
    await prefs.setString('user_qrcode', user['qrcode']?.toString() ?? '');
    await prefs.setString(
      'user_certificate',
      user['certificate']?.toString() ?? '',
    );
    await prefs.setString('user_idcard', user['idcard']?.toString() ?? '');
    await prefs.setString('user_valid_till', user['valid']?.toString() ?? '');

    // ✅ Fix image URL
    String photoFilename = user['mp']?.toString() ?? '';
    await prefs.setString('user_photo_filename', photoFilename);

    String photoUrl = _getCorrectImageUrl(photoFilename);
    await prefs.setString('user_photo_url', photoUrl);

    print('📷 Raw photo from API: $photoFilename');
    print('📸 Corrected photo URL: $photoUrl');

    // Additional fields
    await prefs.setString('user_renewed', user['renewed']?.toString() ?? '');
    await prefs.setString('user_city_id', user['ctid']?.toString() ?? '');
    await prefs.setString('user_hotel_phone', user['hphone']?.toString() ?? '');
    await prefs.setString('user_hotel_email', user['hemail']?.toString() ?? '');
    await prefs.setString('user_hotel_website', user['hweb']?.toString() ?? '');
    await prefs.setString(
      'user_member_status',
      user['mstatus']?.toString() ?? '',
    );
    await prefs.setString('user_views', user['views']?.toString() ?? '');
    await prefs.setString('user_likes', user['likes']?.toString() ?? '');

    // ✅✅ SAVE DISTRICT ID FROM LOGIN RESPONSE ✅✅
    String districtId = user['dtid']?.toString() ?? '';
    await prefs.setString('user_district_id', districtId);
    await prefs.setString(
      'selected_district_id',
      districtId,
    ); // ✅ For grievance page

    print('🏙️ District ID saved: $districtId');
    print('✅ selected_district_id: ${prefs.getString('selected_district_id')}');

    // Set login flags
    await prefs.setBool('is_admin', false);
    await prefs.setBool('isLoggedIn', true);

    print('✅ User data saved successfully');
    print('==========================================================');
  }

  // ✅ SAVE ADMIN DATA (NO CHANGES)
  Future<void> saveAdminData(Map<String, dynamic> admin) async {
    final prefs = await SharedPreferences.getInstance();

    print('==================== SAVING ADMIN DATA ====================');
    print('Full Admin Object: $admin');
    print('All Keys: ${admin.keys.toList()}');

    String adminId = admin['id']?.toString() ?? '';
    String adminUsername = admin['uname']?.toString() ?? '';
    String adminName = admin['name']?.toString() ?? '';
    String adminStateId = admin['stid']?.toString() ?? '';
    String adminStatus = admin['status']?.toString() ?? '';

    await prefs.setString('admin_id', adminId);
    await prefs.setString('admin_username', adminUsername);
    await prefs.setString('admin_name', adminName);
    await prefs.setString('admin_fullname', adminName);
    await prefs.setString('admin_state_id', adminStateId);
    await prefs.setString('admin_status', adminStatus);
    await prefs.setString('admin_district_id', adminId);

    await prefs.setBool('is_admin', true);
    await prefs.setBool('isLoggedIn', true);

    print('==================== SAVED ADMIN DATA ====================');
    print('✅ Admin ID: ${prefs.getString('admin_id')}');
    print('✅ Admin Username: ${prefs.getString('admin_username')}');
    print('✅ Admin Name: ${prefs.getString('admin_name')}');
    print('✅ Admin State ID: ${prefs.getString('admin_state_id')}');
    print('✅ Admin Status: ${prefs.getString('admin_status')}');
    print('✅ admin_district_id saved: ${prefs.getString('admin_district_id')}');
    print('✅ Is Admin: ${prefs.getBool('is_admin')}');
    print('✅ Is Logged In: ${prefs.getBool('isLoggedIn')}');
    print('==========================================================');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 120,
                    width: 120,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFF006837),
                        width: 3,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/logo.jpg'),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const Text(
                    'APHA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF006837),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Andhra Pradesh Hotel Association',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 40),

                  const Text(
                    'Login',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 30),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      labelText: 'Mobile / Username',
                      hintText: 'Enter mobile number or username',
                      labelStyle: TextStyle(color: Color(0xFF006837)),
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF006837),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2.5,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter mobile number or username';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Enter your password',
                      labelStyle: TextStyle(color: Color(0xFF006837)),
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Color(0xFF006837),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Color(0xFF006837),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2.5,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),

                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF006837),
                        width: 2,
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () async {
                              if (_formKey.currentState!.validate()) {
                                if (!mounted) return;
                                setState(() {
                                  _isLoading = true;
                                });

                                final input = _phoneController.text.trim();
                                final password = _passwordController.text;

                                Map<String, dynamic> result;

                                if (_isPhoneNumber(input) &&
                                    input.length == 10) {
                                  // USER LOGIN
                                  print('🔵 USER LOGIN DETECTED');
                                  result = await loginApi(input, password);

                                  if (!mounted) return;
                                  setState(() {
                                    _isLoading = false;
                                  });

                                  if (result['status'] == 'success') {
                                    final user = result['user'];
                                    if (user != null) {
                                      await saveUserData(user);

                                      if (!mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Welcome ${user['pname'] ?? 'User'}!',
                                          ),
                                          backgroundColor: Color(0xFF006837),
                                        ),
                                      );

                                      Navigator.pushReplacementNamed(
                                        context,
                                        '/home',
                                      );
                                    }
                                  } else {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          result['message'] ?? 'Login failed',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                } else {
                                  // ADMIN LOGIN
                                  print('🔴 ADMIN LOGIN DETECTED');
                                  result = await adminLoginApi(input, password);

                                  if (!mounted) return;
                                  setState(() {
                                    _isLoading = false;
                                  });

                                  if (result['status'] == 'success') {
                                    final admin = result['admin'];
                                    if (admin != null) {
                                      await saveAdminData(admin);

                                      final prefs =
                                          await SharedPreferences.getInstance();
                                      String? savedAdminId = prefs.getString(
                                        'admin_id',
                                      );

                                      if (savedAdminId == null ||
                                          savedAdminId.isEmpty) {
                                        print('❌ ERROR: Admin ID not saved!');
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Login error. Please try again.',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                        return;
                                      }

                                      print(
                                        '✅ LOGIN SUCCESSFUL - Admin ID: $savedAdminId',
                                      );

                                      if (!mounted) return;
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Welcome Admin ${admin['name'] ?? admin['uname'] ?? ''}!',
                                          ),
                                          backgroundColor: Color(0xFF006837),
                                        ),
                                      );

                                      Navigator.pushReplacementNamed(
                                        context,
                                        '/admin',
                                      );
                                    }
                                  } else {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          result['message'] ??
                                              'Admin login failed',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006837),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        shadowColor: Color(0xFF006837).withOpacity(0.5),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignupPage(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(50, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: Color(0xFFDC143C),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: const [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.phone,
                              size: 16,
                              color: Color(0xFF006837),
                            ),
                            SizedBox(width: 8),
                            Text(
                              '+91 9000093336',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.email,
                              size: 16,
                              color: Color(0xFF006837),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'contact@apha.in',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
