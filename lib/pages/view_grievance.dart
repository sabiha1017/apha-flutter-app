// ignore_for_file: unused_local_variable, prefer_const_literals_to_create_immutables, unnecessary_cast

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_chat.dart';

class ViewGrievancesPage extends StatefulWidget {
  const ViewGrievancesPage({super.key});

  @override
  State<ViewGrievancesPage> createState() => _ViewGrievancesPageState();
}

class _ViewGrievancesPageState extends State<ViewGrievancesPage> {
  List<dynamic> grievances = [];
  Map<int, int> unreadCounts = {}; // grievance_id -> unread count
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadGrievances();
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

      // Get user_id
      String? userIdStr = prefs.getString('user_id');
      if (userIdStr == null) {
        final userIdInt = prefs.getInt('user_id');
        userIdStr = userIdInt?.toString();
      }

      print('🔑 Loading Grievances - User ID: $userIdStr');

      if (userIdStr == null || userIdStr.isEmpty) {
        if (!silent) {
          setState(() {
            errorMessage = 'User not logged in. Please login again.';
            isLoading = false;
          });
        }
        return;
      }

      final url = Uri.parse(
        'https://apha.in/api/grievance_view.php?user_id=$userIdStr',
      );

      print('📡 API URL: $url');
      print('📤 Sending request...');

      final response = await http
          .get(url)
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
          print('❌ Response is not a map');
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
          final grievancesData =
              data['grievances'] ??
              data['data'] ??
              data['user_grievances'] ??
              [];

          print('✅ Loaded ${(grievancesData as List).length} grievances');

          setState(() {
            grievances = (grievancesData as List).toList();
            isLoading = false;
            errorMessage = null;
          });

          _fetchUnreadCounts();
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
      } else if (response.statusCode == 404) {
        print('❌ 404 Not Found - User has no grievances or API endpoint issue');
        if (!silent) {
          setState(() {
            grievances = [];
            errorMessage = null;
            isLoading = false;
          });
        }
      } else if (response.statusCode == 401) {
        print('❌ 401 Unauthorized');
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

  Future<void> _fetchUnreadCounts() async {
    for (var grievance in grievances) {
      final grievanceId = int.tryParse(grievance['id']?.toString() ?? '0') ?? 0;
      if (grievanceId > 0) {
        _fetchUnreadCountForGrievance(grievanceId);
      }
    }
  }

  Future<void> _fetchUnreadCountForGrievance(int grievanceId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String? userIdStr = prefs.getString('user_id');
      if (userIdStr == null) {
        final userIdInt = prefs.getInt('user_id');
        userIdStr = userIdInt?.toString();
      }

      if (userIdStr == null || userIdStr.isEmpty) return;

      final url = Uri.parse(
        "https://apha.in/api/chatbox_api.php?action=chat&user_id=$userIdStr&grievance_id=$grievanceId",
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse["status"] == "success") {
          final messagesData = jsonResponse["data"]?["messages"];

          if (messagesData != null && messagesData is List) {
            int unreadCount = 0;

            final lastReadTime = prefs.getString('last_read_$grievanceId');
            DateTime? lastRead = lastReadTime != null
                ? DateTime.tryParse(lastReadTime)
                : null;

            for (var msg in messagesData) {
              final senderType = msg["sender_type"]?.toString() ?? "user";

              if (senderType == "admin") {
                if (lastRead != null) {
                  final msgTime = DateTime.tryParse(msg["created_at"] ?? "");
                  if (msgTime != null && msgTime.isAfter(lastRead)) {
                    unreadCount++;
                  }
                } else {
                  unreadCount++;
                }
              }
            }

            if (mounted) {
              setState(() {
                unreadCounts[grievanceId] = unreadCount;
              });
            }
          }
        }
      }
    } catch (e) {
      print("Error fetching unread count for grievance $grievanceId: $e");
    }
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
      return '$year-$month-$day ${hour.toString().padLeft(2, '0')}:$minute $period';
    } catch (e) {
      return dateString;
    }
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
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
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
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Colors.white,
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.business_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'APHA',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'My Grievances',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _loadGrievances,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (isLoading)
            const SliverFillRemaining(
              child: Center(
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
              ),
            )
          else if (errorMessage != null)
            SliverFillRemaining(
              child: Center(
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (grievances.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No grievances found',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Your submitted grievances will appear here',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final grievance = grievances[index];
                  return _buildGrievanceCard(context, grievance, index + 1);
                }, childCount: grievances.length),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGrievanceCard(
    BuildContext context,
    dynamic grievance,
    int index,
  ) {
    final int grievanceId =
        int.tryParse(grievance['id']?.toString() ?? '0') ?? 0;
    final String status = grievance['status'] ?? 'under_review';
    final String category = grievance['subject'] ?? 'General Issue';
    final String priority = grievance['priority'] ?? 'MEDIUM';
    final String description =
        grievance['description'] ?? grievance['message'] ?? 'No description';
    final String timestamp = grievance['created_at'] ?? '';
    final int unreadCount = unreadCounts[grievanceId] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Issue:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Priority:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Description:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Status:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Time:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF006837),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    priority,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    description,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(status),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(status),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    formatDate(timestamp),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () async {
                if (context.mounted) {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          UserChatPage(grievanceId: grievanceId),
                    ),
                  );

                  _fetchUnreadCountForGrievance(grievanceId);
                }
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF006837),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        child: Center(
                          child: Text(
                            unreadCount > 99 ? '99+' : unreadCount.toString(),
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
            ),
          ],
        ),
      ),
    );
  }
}
