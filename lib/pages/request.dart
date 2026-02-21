// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RequestsPage extends StatefulWidget {
  // ignore: use_super_parameters
  const RequestsPage({Key? key}) : super(key: key);

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  List<dynamic> pendingRequests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPendingRequests();
  }

  Future<void> fetchPendingRequests() async {
    setState(() {
      isLoading = true;
    });

    try {
      print('=== FETCHING PENDING REQUESTS ===');
      print('URL: https://apha.in/api/admin_approval_api.php');

      final response = await http.post(
        Uri.parse('https://apha.in/api/admin_approval_api.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'action': 'list'}),
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body Length: ${response.body.length}');
      print('Raw Response Body: ${response.body}');
      print('Response Headers: ${response.headers}');

      if (response.statusCode == 200) {
        // Try to parse the response
        try {
          final data = json.decode(response.body);
          print('Parsed JSON: $data');
          print('Data type: ${data.runtimeType}');

          // Check different possible response structures
          List<dynamic> requests = [];

          if (data is Map) {
            // If response is a map, check for common keys
            if (data.containsKey('requests')) {
              requests = data['requests'] ?? [];
              print('Found requests in "requests" key: ${requests.length}');
            } else if (data.containsKey('data')) {
              requests = data['data'] ?? [];
              print('Found requests in "data" key: ${requests.length}');
            } else if (data.containsKey('pending')) {
              requests = data['pending'] ?? [];
              print('Found requests in "pending" key: ${requests.length}');
            } else {
              print('No standard key found. All keys: ${data.keys}');
            }
          } else if (data is List) {
            // If response is directly a list
            requests = data;
            print('Response is directly a list: ${requests.length} items');
          }

          setState(() {
            pendingRequests = requests;
            isLoading = false;
          });

          // Print first request for debugging
          if (requests.isNotEmpty) {
            print('First request data: ${requests[0]}');
            print('Available fields: ${(requests[0] as Map).keys}');
          }
        } catch (parseError) {
          print('JSON Parse Error: $parseError');
          setState(() {
            isLoading = false;
          });
          _showErrorSnackbar('Failed to parse response');
        }
      } else {
        print('HTTP Error: ${response.statusCode}');
        setState(() {
          isLoading = false;
        });
        _showErrorSnackbar('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('Network Error: $e');
      setState(() {
        isLoading = false;
      });
      _showErrorSnackbar('Network error: ${e.toString()}');
    }
  }

  Future<void> approveRequest(String userId, String userName) async {
    try {
      print('=== APPROVING REQUEST ===');
      print('User ID: $userId');
      print('User Name: $userName');

      final response = await http.post(
        Uri.parse('https://apha.in/api/admin_approval_api.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'action': 'approve', 'id': userId}),
      );

      print('Approve Response: ${response.statusCode}');
      print('Approve Body: ${response.body}');

      if (response.statusCode == 200) {
        _showSuccessSnackbar('$userName approved successfully!');
        fetchPendingRequests();
      } else {
        _showErrorSnackbar('Failed to approve request');
      }
    } catch (e) {
      print('Approve Error: $e');
      _showErrorSnackbar('Error: ${e.toString()}');
    }
  }

  Future<void> rejectRequest(String userId, String userName) async {
    try {
      print('=== REJECTING REQUEST ===');
      print('User ID: $userId');
      print('User Name: $userName');

      final response = await http.post(
        Uri.parse('https://apha.in/api/admin_approval_api.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'action': 'reject', 'id': userId}),
      );

      print('Reject Response: ${response.statusCode}');
      print('Reject Body: ${response.body}');

      if (response.statusCode == 200) {
        _showSuccessSnackbar('$userName rejected');
        fetchPendingRequests();
      } else {
        _showErrorSnackbar('Failed to reject request');
      }
    } catch (e) {
      print('Reject Error: $e');
      _showErrorSnackbar('Error: ${e.toString()}');
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF006837),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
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
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              width: 45,
                              height: 45,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.article_outlined,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Pending Requests',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),

            // Content Area - Debug banner removed
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: isLoading
                    ? _buildLoadingState()
                    : pendingRequests.isEmpty
                    ? _buildEmptyState()
                    : _buildRequestsList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF006837)),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFD7F0DD),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Color(0xFF006837),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Pending Requests',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF006837),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'All signup requests have been processed',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: fetchPendingRequests,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006837),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    return Column(
      children: pendingRequests.map((request) {
        return _buildRequestCard(request);
      }).toList(),
    );
  }

  Widget _buildRequestCard(dynamic request) {
    // Handle different possible field names from API
    final String userId =
        request['id']?.toString() ??
        request['user_id']?.toString() ??
        request['mid']?.toString() ??
        '';

    final String name =
        request['name'] ?? request['hname'] ?? request['pname'] ?? 'Unknown';

    final String email =
        request['email'] ?? request['hemail'] ?? request['pemail'] ?? '';

    final String phone =
        request['phone'] ?? request['hphone'] ?? request['pphone'] ?? '';

    // Try to construct location from district/city or use location field
    String location = request['location'] ?? '';
    if (location.isEmpty) {
      final district = request['district'] ?? request['dtname'] ?? '';
      final city = request['city'] ?? request['ctname'] ?? '';
      if (district.isNotEmpty && city.isNotEmpty) {
        location = '$city, $district';
      } else if (city.isNotEmpty) {
        location = city;
      } else if (district.isNotEmpty) {
        location = district;
      }
    }

    final String requestDate =
        request['created_at'] ??
        request['created'] ??
        request['reg_date'] ??
        '';

    final String category =
        request['category'] ?? request['prcat_name'] ?? request['mcat'] ?? '';

    final String memberType =
        request['type'] ?? request['prtype_name'] ?? request['mtype'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF006837).withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF006837).withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Name Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF006837), Color(0xFF004d28)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF006837),
                        ),
                      ),
                      if (category.isNotEmpty)
                        Text(
                          category,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // User Details
            if (email.isNotEmpty) ...[
              _buildDetailRow(Icons.email_outlined, 'Email', email),
              const SizedBox(height: 12),
            ],
            if (phone.isNotEmpty) ...[
              _buildDetailRow(Icons.phone_outlined, 'Phone', phone),
              const SizedBox(height: 12),
            ],
            if (location.isNotEmpty) ...[
              _buildDetailRow(Icons.location_on_outlined, 'Location', location),
              const SizedBox(height: 12),
            ],
            if (memberType.isNotEmpty) ...[
              _buildDetailRow(Icons.category_outlined, 'Type', memberType),
              const SizedBox(height: 12),
            ],
            if (requestDate.isNotEmpty)
              _buildDetailRow(
                Icons.calendar_today_outlined,
                'Requested',
                requestDate,
              ),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: userId.isEmpty
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Approve Request'),
                                content: Text(
                                  'Approve signup request for $name?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      approveRequest(userId, name);
                                    },
                                    child: const Text(
                                      'Approve',
                                      style: TextStyle(
                                        color: Color(0xFF006837),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                    icon: const Icon(Icons.check_circle_outline, size: 20),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF006837),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: userId.isEmpty
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Reject Request'),
                                content: Text(
                                  'Reject signup request for $name?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      rejectRequest(userId, name);
                                    },
                                    child: const Text(
                                      'Reject',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                    icon: const Icon(Icons.cancel_outlined, size: 20),
                    label: const Text('Reject'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.red, width: 1.5),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF006837).withOpacity(0.7)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isNotEmpty ? value : 'Not provided',
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
