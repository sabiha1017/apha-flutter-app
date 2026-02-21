// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = '';
  String userPhone = '';
  String userMid = '';
  String userAddress = '';
  String userHotelName = '';
  String userPhoto = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  String _getCorrectImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) return '';

    String url = imageUrl.trim();
    url = url.replaceAll(
      'apha.in/aap/images/apha.in/aap/images/',
      'apha.in/aap/images/',
    );

    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('apha.in')) return 'https://$url';

    return 'https://apha.in/aap/images/$url';
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      // 🔥 DEBUG: Check what's actually saved
      print('🔍 DEBUG - Saved values:');
      print('   property_id: ${prefs.getString('property_id')}');
      print('   user_id: ${prefs.getString('user_id')}');
      print('   user_mid: ${prefs.getString('user_mid')}');
      print('   All keys: ${prefs.getKeys()}');

      // 🔥 IMMEDIATELY show cached data (no loading state)
      setState(() {
        userName =
            prefs.getString('user_pname') ??
            prefs.getString('user_name') ??
            'N/A';
        userPhone =
            prefs.getString('user_phone') ??
            prefs.getString('user_pphone') ??
            'N/A';
        userAddress = prefs.getString('user_address') ?? 'N/A';
        userHotelName = prefs.getString('user_hotel_name') ?? '';
        userMid = prefs.getString('user_mid') ?? '';

        String? savedUrl = prefs.getString('user_photo_url');
        if (savedUrl != null && savedUrl.isNotEmpty) {
          userPhoto = _getCorrectImageUrl(savedUrl);
        }
      });

      // 🔥 Fetch fresh data in background (without blocking UI)
      _fetchProfileDataInBackground();
    } catch (e) {
      print('Error in _loadUserData: $e');
    }
  }

  // 🔥 Background fetch - doesn't show loading indicator
  Future<void> _fetchProfileDataInBackground() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 🔥 CRITICAL: Use user_id (numeric), NOT property_id (which is MID string)
      String userId = prefs.getString('user_id') ?? '';

      if (userId.isEmpty) {
        print('⚠️ No user_id found');
        return;
      }

      print('🔍 Fetching profile for property_id: $userId');

      final response = await http
          .get(
            Uri.parse(
              'https://apha.in/api/profile_view_api.php?property_id=$userId',
            ),
          )
          .timeout(const Duration(seconds: 10));

      print('📥 API Response: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success' &&
            jsonResponse['data'] != null) {
          final data = jsonResponse['data'];

          // 🔥 Just save mstatus, don't show dialog on profile load
          // Dialog should only show when user manually deletes account
          String mstatus = data['mstatus']?.toString() ?? '';
          await prefs.setString('user_mstatus', mstatus);
          print('ℹ️ Account mstatus: $mstatus (2=inactive, 1=active)');

          String hotelName = data['hname']?.toString().trim() ?? '';
          String pname = data['pname']?.toString().trim() ?? '';
          String pphone = data['pphone']?.toString().trim() ?? '';
          String address = data['address']?.toString().trim() ?? '';
          String? photoUrl = data['mp']?.toString().trim();

          String midValue = data['mid']?.toString().trim() ?? '';
          if (midValue.isNotEmpty) {
            await prefs.setString('user_mid', midValue);
          }

          String propertyIdValue = data['property_id']?.toString().trim() ?? '';
          if (propertyIdValue.isNotEmpty) {
            // Save NUMERIC property_id for future API calls
            await prefs.setString('user_id', propertyIdValue);
            print('✅ Property ID saved: $propertyIdValue');
          }

          if (photoUrl != null && photoUrl.isNotEmpty && photoUrl != 'null') {
            String correctedUrl = _getCorrectImageUrl(photoUrl);
            await prefs.setString('user_photo_url', correctedUrl);
            if (mounted) {
              setState(() => userPhoto = correctedUrl);
            }
          }

          if (!mounted) return;

          // 🔥 Update UI only if data actually changed
          bool hasChanges = false;

          if (hotelName.isNotEmpty && hotelName != userHotelName) {
            userHotelName = hotelName;
            await prefs.setString('user_hotel_name', hotelName);
            hasChanges = true;
          }
          if (pname.isNotEmpty && pname != userName) {
            userName = pname;
            await prefs.setString('user_pname', pname);
            await prefs.setString('user_name', pname);
            hasChanges = true;
          }
          if (pphone.isNotEmpty && pphone != userPhone) {
            userPhone = pphone;
            await prefs.setString('user_pphone', pphone);
            await prefs.setString('user_phone', pphone);
            hasChanges = true;
          }
          if (address.isNotEmpty && address != userAddress) {
            userAddress = address;
            await prefs.setString('user_address', address);
            hasChanges = true;
          }
          if (midValue.isNotEmpty && midValue != userMid) {
            userMid = midValue;
            hasChanges = true;
          }

          if (hasChanges && mounted) {
            setState(() {}); // Update UI only if something changed
          }

          print('✅ Profile loaded successfully');
        } else {
          print('⚠️ API returned no data or failed status');
        }
      } else {
        print('❌ HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching profile: $e');
    }
  }

  void _showAccountDeletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text(
              'Account Inactive',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          'Your account has been deactivated. Please contact support or login again to reactivate.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006837),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshProfile() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      // 🔥 CRITICAL: Use user_id (numeric), NOT property_id (which is MID string)
      String userId = prefs.getString('user_id') ?? '';

      if (userId.isEmpty) {
        if (mounted) setState(() => isLoading = false);
        _showErrorDialog('No user information found. Please login again.');
        return;
      }

      print('🔄 Refreshing profile for property_id: $userId');

      final response = await http
          .get(
            Uri.parse(
              'https://apha.in/api/profile_view_api.php?property_id=$userId',
            ),
          )
          .timeout(const Duration(seconds: 10));

      print('📥 Refresh Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success' &&
            jsonResponse['data'] != null) {
          final data = jsonResponse['data'];

          // 🔥 Just save mstatus, don't show dialog on refresh
          String mstatus = data['mstatus']?.toString() ?? '';
          await prefs.setString('user_mstatus', mstatus);

          String hotelName = data['hname']?.toString().trim() ?? '';
          String pname = data['pname']?.toString().trim() ?? '';
          String pphone = data['pphone']?.toString().trim() ?? '';
          String address = data['address']?.toString().trim() ?? '';
          String? photoUrl = data['mp']?.toString().trim();

          String midValue = data['mid']?.toString().trim() ?? '';
          if (midValue.isNotEmpty) {
            await prefs.setString('user_mid', midValue);
            userMid = midValue;
          }

          String propertyIdValue = data['property_id']?.toString().trim() ?? '';
          if (propertyIdValue.isNotEmpty) {
            // Save NUMERIC property_id for future API calls
            await prefs.setString('user_id', propertyIdValue);
          }

          if (photoUrl != null && photoUrl.isNotEmpty && photoUrl != 'null') {
            userPhoto = _getCorrectImageUrl(photoUrl);
            await prefs.setString('user_photo_url', userPhoto);
          }

          if (!mounted) return;

          setState(() {
            if (hotelName.isNotEmpty) {
              userHotelName = hotelName;
              prefs.setString('user_hotel_name', hotelName);
            }
            if (pname.isNotEmpty) {
              userName = pname;
              prefs.setString('user_pname', pname);
              prefs.setString('user_name', pname);
            }
            if (pphone.isNotEmpty) {
              userPhone = pphone;
              prefs.setString('user_pphone', pphone);
              prefs.setString('user_phone', pphone);
            }
            if (address.isNotEmpty) {
              userAddress = address;
              prefs.setString('user_address', address);
            }
            isLoading = false;
          });

          print('✅ Profile refreshed successfully');
        } else {
          if (mounted) setState(() => isLoading = false);
          _showErrorDialog('Failed to load profile data. Please try again.');
        }
      } else {
        if (mounted) setState(() => isLoading = false);
        _showErrorDialog('Server error. Please try again later.');
      }
    } catch (e) {
      print('❌ Error refreshing: $e');
      if (mounted) {
        setState(() => isLoading = false);
        _showErrorDialog('Network error. Please check your connection.');
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 12),
            Text(
              'Delete Account',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete your account? You can activate it again by logging in.',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldDelete == true) await _deleteAccount();
  }

  Future<void> _deleteAccount() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF006837)),
        ),
      );

      final prefs = await SharedPreferences.getInstance();

      // 🔥 Get both IDs
      final userId = prefs.getString('user_id') ?? '';
      final mid = prefs.getString('user_mid') ?? '';

      print('🔴 Attempting delete with:');
      print('   property_id (from user_id): $userId');
      print('   mid: $mid');

      if (userId.isEmpty || mid.isEmpty) {
        Navigator.pop(context);
        _showErrorDialog(
          'User information not found. Please try logging out and back in.',
        );
        return;
      }

      // 🔥 Try URL-encoded form data
      // 🔥 Try both 'id' and 'property_id' parameters (API might use either)
      final Map<String, String> body = {
        'id': userId, // Update API uses 'id'
        'property_id': userId, // Some endpoints use 'property_id'
        'mid': mid,
        'mstatus': '2',
      };

      print('🔴 Sending body: $body');

      final response = await http
          .post(
            Uri.parse('https://apha.in/api/update_property_api.php'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      Navigator.pop(context);

      print('🔴 Delete Response: ${response.statusCode}');
      print('🔴 Delete Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success') {
          await prefs.clear();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Account deleted successfully'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 2),
              ),
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/login',
              (route) => false,
            );
          }
        } else {
          _showErrorDialog(
            jsonResponse['message'] ?? 'Failed to delete account',
          );
        }
      } else {
        _showErrorDialog('Server error. Please try again.');
      }
    } catch (e) {
      Navigator.pop(context);
      print('❌ Error deleting account: $e');
      _showErrorDialog('Network error. Please check your connection.');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 12),
            Text('Error', style: TextStyle(color: Colors.red)),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006837),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Logout',
          style: TextStyle(
            color: Color(0xFF006837),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006837),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (mounted)
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: RefreshIndicator(
        color: const Color(0xFF006837),
        onRefresh: _refreshProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF006837), Color(0xFF004d28)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF006837).withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  'assets/images/logo.jpg',
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 50,
                                      height: 50,
                                      color: Colors.white.withOpacity(0.2),
                                      child: const Icon(
                                        Icons.business,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Text(
                                'APHA',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      offset: Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF006837,
                                    ).withOpacity(0.2),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: userPhoto.isNotEmpty
                                  ? CircleAvatar(
                                      radius: 55,
                                      backgroundColor: const Color(0xFFE8F5E9),
                                      child: ClipOval(
                                        child: Image.network(
                                          userPhoto,
                                          width: 110,
                                          height: 110,
                                          fit: BoxFit.cover,
                                          loadingBuilder:
                                              (
                                                context,
                                                child,
                                                loadingProgress,
                                              ) {
                                                if (loadingProgress == null)
                                                  return child;
                                                return const Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                        color: Color(
                                                          0xFF006837,
                                                        ),
                                                      ),
                                                );
                                              },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return const Icon(
                                                  Icons.person,
                                                  size: 70,
                                                  color: Color(0xFF006837),
                                                );
                                              },
                                        ),
                                      ),
                                    )
                                  : const CircleAvatar(
                                      radius: 55,
                                      backgroundColor: Color(0xFFE8F5E9),
                                      child: Icon(
                                        Icons.person,
                                        size: 70,
                                        color: Color(0xFF006837),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.more_vert,
                                color: Color(0xFF006837),
                                size: 28,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onSelected: (value) {
                                if (value == 'delete') _handleDeleteAccount();
                              },
                              itemBuilder: (BuildContext context) => [
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Delete Account',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (userMid.isNotEmpty)
                        Text(
                          userMid,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF006837),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        userName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF006837),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(height: 1, color: Colors.grey[200]),
                      const SizedBox(height: 24),
                      _buildInfoRow(
                        icon: Icons.phone,
                        title: 'Phone Number',
                        value: userPhone,
                        color: const Color(0xFF006837),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoRow(
                        icon: Icons.location_on,
                        title: 'Address',
                        value: userAddress,
                        color: const Color(0xFF006837),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoRow(
                        icon: Icons.apartment,
                        title: 'Hotel Name',
                        value: userHotelName.isEmpty ? 'N/A' : userHotelName,
                        color: const Color(0xFF006837),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF006837), Color(0xFF004d28)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF006837).withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _handleLogout,
                            borderRadius: BorderRadius.circular(16),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.logout,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Logout',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF006837),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
