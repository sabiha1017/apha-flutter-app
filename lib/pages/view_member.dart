import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ViewMemberScreen extends StatefulWidget {
  // ignore: use_super_parameters
  const ViewMemberScreen({Key? key}) : super(key: key);

  @override
  State<ViewMemberScreen> createState() => _ViewMemberScreenState();
}

class _ViewMemberScreenState extends State<ViewMemberScreen> {
  List<dynamic> properties = [];
  List<dynamic> filteredProperties = [];
  bool isLoading = true;
  String errorMessage = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProperties();
    _searchController.addListener(_filterMembers);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterMembers);
    _searchController.dispose();
    super.dispose();
  }

  void _filterMembers() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      if (query.isEmpty) {
        filteredProperties = properties;
      } else {
        filteredProperties = properties.where((property) {
          final hotelName = (property['hotel_name'] ?? '')
              .toString()
              .toLowerCase();
          final ownerName = (property['owner_name'] ?? '')
              .toString()
              .toLowerCase();
          final phone = (property['owner_phone'] ?? '')
              .toString()
              .toLowerCase();
          final address = (property['address'] ?? '').toString().toLowerCase();
          final city = (property['city_name'] ?? '').toString().toLowerCase();
          final district = (property['district_name'] ?? '')
              .toString()
              .toLowerCase();
          final mid = (property['mid'] ?? '').toString().toLowerCase();

          return hotelName.contains(query) ||
              ownerName.contains(query) ||
              phone.contains(query) ||
              address.contains(query) ||
              city.contains(query) ||
              district.contains(query) ||
              mid.contains(query);
        }).toList();
      }
    });
  }

  Future<void> fetchProperties() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = '';
      });

      final prefs = await SharedPreferences.getInstance();
      String? districtId = prefs.getString('admin_district_id');

      if (districtId == null) {
        final districtIdInt = prefs.getInt('admin_district_id');
        if (districtIdInt != null) {
          districtId = districtIdInt.toString();
        }
      }

      print('District ID from storage: $districtId');

      if (districtId == null || districtId.isEmpty) {
        setState(() {
          errorMessage = 'District ID not found. Please login again.';
          isLoading = false;
        });
        return;
      }

      final url =
          'https://apha.in/api/get_properties_api.php?district_id=$districtId';
      print('API URL: $url');

      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 30));

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is Map && data['success'] == false) {
          setState(() {
            errorMessage = data['message'] ?? 'Failed to load members';
            properties = [];
            filteredProperties = [];
            isLoading = false;
          });
          return;
        }

        setState(() {
          if (data is List) {
            properties = data;
          } else if (data is Map && data.containsKey('data')) {
            properties = data['data'] is List ? data['data'] : [];
          } else if (data is Map && data.containsKey('properties')) {
            properties = data['properties'] is List ? data['properties'] : [];
          } else {
            properties = [];
          }
          filteredProperties = List.from(properties);
          isLoading = false;
        });

        print('Loaded ${properties.length} properties');
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Connection error: $e';
        isLoading = false;
      });
      print('Error: $e');
    }
  }

  /// FIXED FUNCTION: Safely pass member data to UpdateMemberScreen
  Future<void> _navigateToUpdateMember(Map<String, dynamic> property) async {
    // Debug: See what keys are available in the property map
    print('=== Navigating to Update Member ===');
    print('Available keys: ${property.keys.toList()}');
    print('mid: ${property['mid']}');
    print('id: ${property['id']}');
    print('property_id: ${property['property_id']}');
    print('Hotel Name: ${property['hotel_name']}');
    print('===================================');

    // Try to extract ID from multiple possible keys
    String? memberId =
        property['mid']?.toString() ??
        property['id']?.toString() ??
        property['property_id']?.toString() ??
        property['pid']?.toString();

    if (memberId == null || memberId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Member ID not found. Cannot update this member.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Create a safe copy and ensure 'mid' key exists with the correct ID
    final Map<String, dynamic> dataToSend = Map.from(property);
    dataToSend['mid'] = memberId; // Force 'mid' key for Update screen

    print('Sending to Update screen with mid: $memberId');

    final result = await Navigator.pushNamed(
      context,
      '/update_member',
      arguments: dataToSend,
    );

    if (result == true) {
      print('Update successful, refreshing data...');
      await fetchProperties();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: Column(
        children: [
          // Header Section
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
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () => Navigator.pop(context),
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
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.business_rounded,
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

          // Search Bar + Results Count
          if (!isLoading && properties.isNotEmpty)
            Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText:
                          'Search by name, phone, address, city, district...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF006837),
                        size: 26,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _filterMembers();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF006837),
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${filteredProperties.length} member${filteredProperties.length != 1 ? 's' : ''} found',
                    style: const TextStyle(
                      color: Color(0xFF006837),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

          // Main Content
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF006837)),
                  )
                : errorMessage.isNotEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            errorMessage,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: fetchProperties,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF006837),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : properties.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No members found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Members will appear here once added',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                : filteredProperties.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No members match your search',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try different keywords',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: fetchProperties,
                    color: const Color(0xFF006837),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: filteredProperties.length,
                      itemBuilder: (context, index) {
                        final property = filteredProperties[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Card Header
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF006837),
                                      Color(0xFF004d28),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        property['hotel_name']
                                                ?.toString()
                                                .trim() ??
                                            'N/A',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    // Update Icon Button with debug print
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_note,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                      onPressed: () {
                                        print(
                                          'Edit button clicked for: ${property['hotel_name']} (mid: ${property['mid']})',
                                        );
                                        _navigateToUpdateMember(property);
                                      },
                                      padding: const EdgeInsets.all(8),
                                      constraints: const BoxConstraints(),
                                      tooltip: 'Update Member',
                                    ),
                                  ],
                                ),
                              ),
                              // Card Body
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    _buildDetailRow(
                                      Icons.person_outline,
                                      'Owner Name',
                                      property['owner_name'] ?? 'N/A',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDetailRow(
                                      Icons.phone_outlined,
                                      'Phone',
                                      property['owner_phone'] ?? 'N/A',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDetailRow(
                                      Icons.location_on_outlined,
                                      'Address',
                                      property['address'] ?? 'N/A',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDetailRow(
                                      Icons.location_city_outlined,
                                      'City',
                                      property['city_name'] ?? 'N/A',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDetailRow(
                                      Icons.map_outlined,
                                      'District',
                                      property['district_name'] ?? 'N/A',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDetailRow(
                                      Icons.access_time_outlined,
                                      'Valid Until',
                                      property['valid'] ?? 'N/A',
                                    ),
                                    const SizedBox(height: 10),
                                    _buildDetailRow(
                                      Icons.email_outlined,
                                      'Email',
                                      property['owner_email'] ?? 'N/A',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF006837).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF006837), size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value.toString().trim(),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
