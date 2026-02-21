// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, unused_import

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'profile_screen.dart';
import 'card_screen.dart';
import 'certificate_screen.dart';
import 'notifications_screen.dart';
import 'district.dart';
import 'grievence.dart';
import 'update_user.dart'; // PropertyUpdateScreen is in this file

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // Visible data on Home screen
  String userName = '';
  String userPhone = '';
  String userAddress = '';
  String userPhotoUrl = '';

  // Hidden data (saved but not shown in UI)
  // These are saved for future use (API calls, etc.)
  // They will appear in logs but not on screen

  // Unread notification count
  int notificationCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchNotificationCount();
  }

  // Fix image URLs (removes duplicates, adds https if needed)
  String _getCorrectImageUrl(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return '';
    }

    String url = imageUrl.trim();

    // Remove duplicate path issues
    url = url.replaceAll(
      'apha.in/aap/images/apha.in/aap/images/',
      'apha.in/aap/images/',
    );

    // Add protocol if missing
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    if (url.startsWith('apha.in')) {
      return 'https://$url';
    }

    // Default full URL for filename only
    return 'https://apha.in/aap/images/$url';
  }

  // Load visible data from SharedPreferences and update UI
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      userName = prefs.getString('user_name') ?? '';
      userPhone = prefs.getString('user_phone') ?? '';
      userAddress = prefs.getString('user_address') ?? '';

      // Load saved photo URL
      String? savedUrl = prefs.getString('user_photo_url');
      if (savedUrl != null && savedUrl.isNotEmpty) {
        userPhotoUrl = _getCorrectImageUrl(savedUrl);
      } else {
        userPhotoUrl = '';
      }
    });

    print(
      'Home UI: Name = $userName, Phone = $userPhone, Address = $userAddress, Photo = $userPhotoUrl',
    );
  }

  // Fetch unread notification count from API
  Future<void> _fetchNotificationCount() async {
    try {
      final response = await http.get(
        Uri.parse('https://apha.in/api/api_get_notifications.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          final List<dynamic> allNotifications = data['notifications'] ?? [];

          final prefs = await SharedPreferences.getInstance();
          final readNotifications =
              prefs.getStringList('read_notifications')?.toSet() ?? {};

          int unreadCount = 0;
          for (var notif in allNotifications) {
            String notifId =
                notif['id']?.toString() ?? notif['sent_at']?.toString() ?? '';
            if (!readNotifications.contains(notifId)) {
              unreadCount++;
            }
          }

          if (mounted && notificationCount != unreadCount) {
            setState(() {
              notificationCount = unreadCount;
            });
          }

          print('Unread notifications: $unreadCount');
        }
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    }
  }

  // NEW: Fetch latest data from server and save everything (visible + hidden)
  Future<void> _fetchAndSaveLatestUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? propertyId = prefs.getString('property_id');

      if (propertyId == null || propertyId.isEmpty) {
        print('Property ID not found in SharedPreferences');
        return;
      }

      final response = await http
          .get(
            Uri.parse(
              'https://apha.in/api/profile_view_api.php?property_id=$propertyId',
            ),
            headers: {
              'Cache-Control': 'no-cache, no-store, must-revalidate',
              'Pragma': 'no-cache',
              'Expires': '0',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success' &&
            jsonResponse['data'] != null) {
          final data = jsonResponse['data'];

          // VISIBLE DATA (shown on Home screen)
          String displayName = data['pname']?.toString().trim() ?? '';
          String displayPhone = data['pphone']?.toString().trim() ?? '';
          String displayAddress = data['address']?.toString().trim() ?? '';

          // HIDDEN DATA (saved but not shown in UI)
          String hiddenMid = data['mid']?.toString().trim() ?? '';
          String hiddenPropertyId =
              data['property_id']?.toString().trim() ??
              data['id']?.toString().trim() ??
              '';

          // Save visible data
          await prefs.setString('user_name', displayName);
          await prefs.setString('user_phone', displayPhone);
          await prefs.setString('user_address', displayAddress);

          // Save hidden IDs (for future use, not shown in UI)
          if (hiddenMid.isNotEmpty) {
            await prefs.setString('user_mid', hiddenMid);
            await prefs.setString('mid', hiddenMid); // extra key if needed
            print('Hidden MID saved: $hiddenMid');
          }

          if (hiddenPropertyId.isNotEmpty) {
            await prefs.setString('property_id', hiddenPropertyId);
            await prefs.setString('user_property_id', hiddenPropertyId);
            print('Hidden Property ID saved: $hiddenPropertyId');
          }

          // Save member photo
          String photoUrl = data['mp']?.toString().trim() ?? '';
          if (photoUrl.isNotEmpty && photoUrl != 'null') {
            String correctedUrl = _getCorrectImageUrl(photoUrl);
            await prefs.setString('user_photo_url', correctedUrl);
            print('Photo saved: $correctedUrl');
          } else {
            await prefs.remove('user_photo_url');
          }

          print('Latest data refreshed and saved successfully');
        }
      }
    } catch (e) {
      print('Error fetching latest data: $e');
    }
  }

  // Clickable user photo (opens Profile)
  Widget _buildUserPhoto() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        // Refresh when returning from Profile
        await _fetchAndSaveLatestUserData();
        _loadUserData();
      },
      child: userPhotoUrl.isEmpty
          ? Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF006837), Color(0xFF00954a)],
                ),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF006837).withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.person, size: 55, color: Colors.white),
            )
          : Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF006837).withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  userPhotoUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF006837), Color(0xFF00954a)],
                        ),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF006837), Color(0xFF00954a)],
                        ),
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 55,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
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
                    const SizedBox(width: 48),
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
                    Stack(
                      children: [
                        IconButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationsScreen(),
                              ),
                            );
                            _fetchNotificationCount();
                          },
                          icon: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        if (notificationCount > 0)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              child: Center(
                                child: Text(
                                  notificationCount > 9
                                      ? '9+'
                                      : '$notificationCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFE8F5E9), Color(0xFFFFFFFF)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF006837).withOpacity(0.12),
                          blurRadius: 15,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildUserPhoto(),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF006837).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'WELCOME',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF006837),
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ProfileScreen(),
                              ),
                            );
                            await _fetchAndSaveLatestUserData();
                            _loadUserData();
                          },
                          child: Text(
                            userName.isNotEmpty ? userName : 'User Name',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.phone,
                              color: Color(0xFF006837),
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              userPhone.isNotEmpty
                                  ? '+91 $userPhone'
                                  : 'Phone number not available',
                              style: const TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Color(0xFF006837),
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                userAddress.isNotEmpty
                                    ? userAddress
                                    : 'Address not available',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black,
                                  height: 1.4,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.2,
                        ),
                    delegate: SliverChildListDelegate([
                      _ActionCard(
                        title: 'Update My Data',
                        icon: Icons.edit_rounded,
                        iconColor: const Color(0xFF42A5F5),
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          String propertyId =
                              prefs.getString('property_id') ?? '';

                          final bool? updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PropertyUpdateScreen(
                                propertyId: propertyId,
                                propertyData: {},
                              ),
                            ),
                          );

                          if (updated == true) {
                            await _fetchAndSaveLatestUserData();
                            _loadUserData();

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile updated successfully!'),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                      ),
                      _ActionCard(
                        title: 'Member ID Card',
                        icon: Icons.badge_rounded,
                        iconColor: const Color.fromARGB(255, 39, 6, 45),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CardScreen(),
                            ),
                          );
                        },
                      ),
                      _ActionCard(
                        title: 'View Certificate',
                        icon: Icons.picture_as_pdf_rounded,
                        iconColor: const Color(0xFFEF5350),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CertificateScreen(),
                            ),
                          );
                        },
                      ),
                      _ActionCard(
                        title: 'Grievances',
                        icon: Icons.help_outline_rounded,
                        iconColor: const Color(0xFFFF9800),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const GrievancePage(),
                            ),
                          );
                        },
                      ),
                    ]),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: _ActionCard(
                          title: 'District',
                          icon: Icons.location_city_rounded,
                          iconColor: const Color(0xFF5C6BC0),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const DistrictScreen(property: {}),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),

          SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      isActive: _selectedIndex == 0,
                      onTap: () {
                        if (!mounted) return;
                        setState(() {
                          _selectedIndex = 0;
                        });
                      },
                    ),
                    _NavItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Profile',
                      isActive: _selectedIndex == 1,
                      onTap: () async {
                        if (!mounted) return;
                        setState(() {
                          _selectedIndex = 1;
                        });
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        );
                        await _fetchAndSaveLatestUserData();
                        _loadUserData();
                        if (!mounted) return;
                        setState(() {
                          _selectedIndex = 0;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Action Card Widget
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 36, color: iconColor),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Bottom Navigation Item Widget
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF006837).withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: const Color(0xFF006837)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: const Color(0xFF006837),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
