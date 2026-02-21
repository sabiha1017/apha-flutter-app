// ignore_for_file: unused_local_variable, prefer_const_literals_to_create_immutables, unnecessary_cast

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_chat.dart';

class AdminGrievancesPage extends StatefulWidget {
  const AdminGrievancesPage({super.key});

  @override
  State<AdminGrievancesPage> createState() => _AdminGrievancesPageState();
}

class _AdminGrievancesPageState extends State<AdminGrievancesPage> {
  List<dynamic> grievances = [];
  Map<int, int> unreadCounts = {};
  Map<int, DateTime?> lastMessageTimes = {};
  Timer? _periodicRefreshTimer;
  bool isLoading = true;
  String? errorMessage;
  String? adminId;
  String? adminName;

  @override
  void initState() {
    super.initState();
    _initializeAdminData();
  }

  @override
  void dispose() {
    _periodicRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    adminId = prefs.getString('admin_id');
    adminName = prefs.getString('admin_name');
    bool? isAdmin = prefs.getBool('is_admin');

    print('🔍 ====== ADMIN INITIALIZATION ======');
    print('Admin ID: $adminId');
    print('Admin Name: $adminName');
    print('Is Admin: $isAdmin');
    print('===================================');

    if (adminId == null || adminId!.isEmpty) {
      print('❌ ERROR: Admin ID not found!');
      setState(() {
        errorMessage = 'Admin ID not found. Please login again.';
        isLoading = false;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      });
      return;
    }

    if (isAdmin != true) {
      print('❌ ERROR: Not an admin user!');
      setState(() {
        errorMessage = 'Access denied. Admin privileges required.';
        isLoading = false;
      });
      return;
    }

    await _loadGrievances();

    _periodicRefreshTimer = Timer.periodic(const Duration(seconds: 10), (
      timer,
    ) {
      _loadGrievances(silent: true);
    });
  }

  Future<void> _loadGrievances({bool silent = false}) async {
    if (!silent) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      String? adminIdStr = prefs.getString('admin_id');

      print('🔑 Loading Grievances - Admin ID: $adminIdStr');

      if (adminIdStr == null || adminIdStr.isEmpty) {
        setState(() {
          errorMessage = 'Admin ID not found. Please login again.';
          isLoading = false;
        });
        return;
      }

      final url = Uri.parse(
        'https://apha.in/api/grivence_api.php?action=get_all_grievances&admin_id=$adminIdStr',
      );

      print('📡 API URL: $url');

      Map<String, String> headers = {'Content-Type': 'application/json'};

      print('📤 Sending request...');

      final response = await http
          .get(url, headers: headers)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception(
                'Request timeout - Please check your internet connection',
              );
            },
          );

      print('📥 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        dynamic data;
        try {
          data = json.decode(response.body);
        } catch (e) {
          print('❌ JSON Parse Error: $e');
          if (!silent) {
            setState(() {
              errorMessage = 'Invalid response from server';
              isLoading = false;
            });
          }
          return;
        }

        if (data is! Map<String, dynamic>) {
          if (!silent) {
            setState(() {
              errorMessage = 'Unexpected response format';
              isLoading = false;
            });
          }
          return;
        }

        print('📦 Parsed Data: $data');

        final isSuccess =
            data['success'] == true ||
            data['success'] == 'true' ||
            data['success'] == 1 ||
            data['success'] == '1' ||
            data['status'] == 'success';

        if (isSuccess) {
          final allGrievances = data['grievances'] ?? data['data'] ?? [];

          print('✅ Loaded ${(allGrievances as List).length} grievances');

          setState(() {
            grievances = (allGrievances as List).toList();
            isLoading = false;
            errorMessage = null;
          });

          await _fetchUnreadCounts();
          _sortGrievancesByRecentMessage();
        } else {
          final message =
              data['message'] ?? data['error'] ?? 'Failed to load grievances';
          print('❌ API Error: $message');

          if (!silent) {
            setState(() {
              errorMessage = message;
              isLoading = false;
            });
          }
        }
      } else if (response.statusCode == 401) {
        print('❌ 401 Unauthorized - Session expired');
        if (!silent) {
          setState(() {
            errorMessage = 'Session expired. Please login again.';
            isLoading = false;
          });
        }
      } else {
        print('❌ HTTP Error: ${response.statusCode}');
        if (!silent) {
          setState(() {
            errorMessage = 'Server error: ${response.statusCode}';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      print('❌ Exception: $e');
      if (!silent) {
        setState(() {
          errorMessage = 'Error: ${e.toString()}';
          isLoading = false;
        });
      }
    }
  }

  void _sortGrievancesByRecentMessage() {
    setState(() {
      grievances.sort((a, b) {
        final idA = int.tryParse(a['id']?.toString() ?? '0') ?? 0;
        final idB = int.tryParse(b['id']?.toString() ?? '0') ?? 0;

        final timeA = lastMessageTimes[idA];
        final timeB = lastMessageTimes[idB];

        if (timeA != null && timeB != null) {
          return timeB.compareTo(timeA);
        }

        if (timeA != null) return -1;
        if (timeB != null) return 1;

        try {
          final createdA = DateTime.tryParse(a['created_at']?.toString() ?? '');
          final createdB = DateTime.tryParse(b['created_at']?.toString() ?? '');

          if (createdA != null && createdB != null) {
            return createdB.compareTo(createdA);
          }
        } catch (e) {
          print('Error parsing dates: $e');
        }

        return idB.compareTo(idA);
      });
    });

    print('✅ Sorted ${grievances.length} grievances');
  }

  Future<void> _fetchUnreadCounts() async {
    for (var grievance in grievances) {
      final grievanceId = int.tryParse(grievance['id']?.toString() ?? '0') ?? 0;
      if (grievanceId > 0) {
        await _fetchUnreadCountForGrievance(grievanceId);
      }
    }
  }

  Future<void> _fetchUnreadCountForGrievance(int grievanceId) async {
    try {
      final url = Uri.parse(
        "https://apha.in/api/grivence_chatbox_api.php?action=get_messages&grievance_id=$grievanceId",
      );

      print('🔍 Fetching unread count for grievance $grievanceId');

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        print('📥 Messages Response for $grievanceId: $jsonResponse');

        if (jsonResponse["status"] == "success") {
          final dynamic messagesField =
              jsonResponse["messages"] ?? jsonResponse["data"];

          if (messagesField != null && messagesField is List) {
            int unreadCount = 0;
            DateTime? lastMessageTime;

            final prefs = await SharedPreferences.getInstance();
            final lastReadTime = prefs.getString(
              'admin_last_read_$grievanceId',
            );
            DateTime? lastRead = lastReadTime != null
                ? DateTime.tryParse(lastReadTime)
                : null;

            print('📖 Last read time for $grievanceId: $lastRead');
            print('📨 Total messages: ${messagesField.length}');

            for (var msg in messagesField) {
              final senderType = msg["sender_type"]?.toString() ?? "user";
              final msgTime = DateTime.tryParse(msg["created_at"] ?? "");

              print('   Message: sender=$senderType, time=$msgTime');

              if (msgTime != null) {
                if (lastMessageTime == null ||
                    msgTime.isAfter(lastMessageTime)) {
                  lastMessageTime = msgTime;
                }
              }

              // ✅ Count USER messages (not admin messages)
              if (senderType == "user") {
                if (lastRead != null) {
                  if (msgTime != null && msgTime.isAfter(lastRead)) {
                    unreadCount++;
                    print('   ✅ Unread user message detected!');
                  }
                } else {
                  unreadCount++;
                  print('   ✅ No last read time, counting as unread');
                }
              }
            }

            print('🎯 Final unread count for $grievanceId: $unreadCount');

            if (mounted) {
              setState(() {
                unreadCounts[grievanceId] = unreadCount;
                lastMessageTimes[grievanceId] = lastMessageTime;
              });
            }
          }
        }
      }
    } catch (e) {
      print("❌ Error fetching unread count for grievance $grievanceId: $e");
    }
  }

  void _navigateToChat(BuildContext context, dynamic grievance) async {
    final grievanceId = int.tryParse(grievance['id']?.toString() ?? '0') ?? 0;
    final userId = int.tryParse(grievance['user_id']?.toString() ?? '0') ?? 0;

    final districtId =
        int.tryParse(grievance['district_id']?.toString() ?? '0') ?? 0;

    if (grievanceId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid grievance ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User ID not found'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    String? adminIdStr = prefs.getString('admin_id');

    if (adminIdStr == null || adminIdStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Admin ID not found. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    int adminId = int.tryParse(adminIdStr) ?? 0;

    print('✅ Navigating to chat:');
    print('   Grievance: $grievanceId');
    print('   Admin: $adminId');
    print('   User: $userId');
    print('   District: $districtId');

    // ✅ Mark as read when opening chat
    await prefs.setString(
      'admin_last_read_$grievanceId',
      DateTime.now().toIso8601String(),
    );

    print(
      '✅ Marked as read: admin_last_read_$grievanceId = ${DateTime.now().toIso8601String()}',
    );

    // ✅ Reset unread count immediately
    setState(() {
      unreadCounts[grievanceId] = 0;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminChatPage(
          grievanceId: grievanceId,
          adminId: adminId,
          districtId: districtId > 0 ? districtId : null,
        ),
      ),
    ).then((_) {
      // ✅ Refresh grievances when coming back
      _loadGrievances(silent: true);
    });
  }

  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final month = months[date.month - 1];
      final day = date.day.toString().padLeft(2, '0');
      final year = date.year;
      final hour = date.hour > 12
          ? date.hour - 12
          : (date.hour == 0 ? 12 : date.hour);
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';
      return '$day-$month-$year ${hour.toString().padLeft(2, '0')}:$minute $period';
    } catch (e) {
      return dateString;
    }
  }

  String formatRelativeTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    if (difference.inSeconds < 60) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return formatDate(dateTime.toString());
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in_progress':
      case 'under_review':
        return Colors.blue;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return 'Resolved';
      case 'in_progress':
        return 'In Progress';
      case 'under_review':
        return 'Under Review';
      case 'rejected':
        return 'Rejected';
      case 'pending':
        return 'Pending';
      default:
        return 'Pending';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF006837), Color(0xFF004d28)],
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.jpg',
                width: 35,
                height: 35,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white,
                      size: 18,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'APHA',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Admin Grievances',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadGrievances,
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF006837)),
                  SizedBox(height: 16),
                  Text(
                    'Loading grievances...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      errorMessage!,
                      style: const TextStyle(fontSize: 16, color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _loadGrievances,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006837),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : grievances.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No grievances found',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: grievances.length,
              itemBuilder: (context, index) =>
                  _buildGrievanceCard(context, grievances[index]),
            ),
    );
  }

  Widget _buildGrievanceCard(BuildContext context, dynamic grievance) {
    final int grievanceId =
        int.tryParse(grievance['id']?.toString() ?? '0') ?? 0;
    final String issue =
        grievance['tracking_id'] ?? grievance['subject'] ?? 'No Issue';
    final String status = grievance['status'] ?? 'pending';
    final String priority = grievance['priority'] ?? 'medium';
    final String description = grievance['description'] ?? 'No description';
    final String timestamp = grievance['created_at'] ?? '';
    final int unreadCount = unreadCounts[grievanceId] ?? 0;
    final DateTime? lastMsgTime = lastMessageTimes[grievanceId];

    print(
      '🎨 Building card for grievance $grievanceId with unread count: $unreadCount',
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _navigateToChat(context, grievance),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Issue Row with Chat Icon
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Text(
                            'Issue: ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              issue,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                                color: Colors.black,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // ✅ Chat icon - Always GREEN with WHITE icon + White Badge
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF006837), // Always green
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline,
                            color: Colors.white, // Always white
                            size: 20,
                          ),
                        ),
                        // ✅ White badge with green border (shows USER message count)
                        if (unreadCount > 0)
                          Positioned(
                            right: -6,
                            top: -6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF006837),
                                  width: 2,
                                ),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              child: Center(
                                child: Text(
                                  unreadCount > 99
                                      ? '99+'
                                      : unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Color(0xFF006837),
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
                const SizedBox(height: 10),

                // Priority Row
                Row(
                  children: [
                    const Text(
                      'Priority: ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      priority,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _getPriorityColor(priority),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Description Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Description: ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Status Row
                Row(
                  children: [
                    const Text(
                      'Status: ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      _getStatusText(status),
                      style: TextStyle(
                        fontSize: 14,
                        color: _getStatusColor(status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Time Row
                Row(
                  children: [
                    const Text(
                      'Time: ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    Text(
                      formatDate(timestamp),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
