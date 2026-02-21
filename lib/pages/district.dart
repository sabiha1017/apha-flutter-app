// ignore_for_file: use_super_parameters, prefer_const_constructors, use_build_context_synchronously, avoid_unused_constructor_parameters, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'property_details_screen.dart';

class DistrictScreen extends StatefulWidget {
  const DistrictScreen({Key? key, required Map property}) : super(key: key);

  @override
  State<DistrictScreen> createState() => _DistrictScreenState();
}

class _DistrictScreenState extends State<DistrictScreen> {
  String? selectedDistrictId;
  String? selectedDistrictName;

  List<Map<String, dynamic>> districts = [];
  List<Map<String, dynamic>> properties = [];

  bool isLoadingDistricts = true;
  bool isLoadingProperties = false;
  String errorMessage = '';
  String searchQuery = '';

  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearchFocused = false;

  @override
  void initState() {
    super.initState();
    _loadDistricts();
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  String _extractJson(String responseBody) {
    int jsonStart = responseBody.indexOf('{');
    if (jsonStart == -1) jsonStart = responseBody.indexOf('[');
    return jsonStart != -1 ? responseBody.substring(jsonStart) : responseBody;
  }

  Future<void> _loadDistricts() async {
    setState(() {
      isLoadingDistricts = true;
      errorMessage = '';
    });

    try {
      final response = await http.get(
        Uri.parse('https://apha.in/api/get_districts_api.php'),
      );
      if (response.statusCode == 200) {
        String cleanJson = _extractJson(response.body);
        final data = json.decode(cleanJson);
        if (data['status'] == 'success' && data['data'] != null) {
          setState(() {
            districts = List<Map<String, dynamic>>.from(data['data']);
            isLoadingDistricts = false;
          });
        } else {
          setState(() {
            errorMessage = data['message'] ?? 'Failed to load districts';
            isLoadingDistricts = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          isLoadingDistricts = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error loading districts.';
        isLoadingDistricts = false;
      });
    }
  }

  Future<void> _loadProperties(String districtId, String districtName) async {
    setState(() {
      isLoadingProperties = true;
      properties = [];
      searchQuery = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_district_id', districtId);
      await prefs.setString('selected_district_name', districtName);

      final response = await http.get(
        Uri.parse('https://apha.in/api/property_view.php?dtid=$districtId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          if (data is List) {
            properties = List<Map<String, dynamic>>.from(data);
          } else if (data is Map && data.containsKey('data')) {
            properties = List<Map<String, dynamic>>.from(data['data'] ?? []);
          } else if (data is Map && data.containsKey('properties')) {
            properties = List<Map<String, dynamic>>.from(
              data['properties'] ?? [],
            );
          } else {
            properties = [];
          }
          isLoadingProperties = false;
        });
      } else {
        setState(() {
          isLoadingProperties = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoadingProperties = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> displayedProperties = properties;
    if (searchQuery.isNotEmpty) {
      final lowerQuery = searchQuery.toLowerCase();
      displayedProperties = properties.where((p) {
        return (p['hname'] ?? '').toLowerCase().contains(lowerQuery) ||
            (p['pname'] ?? '').toLowerCase().contains(lowerQuery) ||
            (p['address'] ?? '').toLowerCase().contains(lowerQuery) ||
            (p['mid'] ?? '').toString().contains(lowerQuery) ||
            (p['pphone'] ?? '').contains(lowerQuery);
      }).toList();
    }

    return Scaffold(
      backgroundColor: Color(0xFFD7F0DD),
      appBar: AppBar(
        backgroundColor: Color(0xFF006837),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.jpg',
                height: 38,
                width: 38,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.business_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: 12),
            Text(
              'District Wise Members',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: isLoadingDistricts
          ? Center(child: CircularProgressIndicator(color: Color(0xFF006837)))
          : errorMessage.isNotEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(errorMessage),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadDistricts,
                    child: Text('Retry'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select District To View District Wise Members ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selectedDistrictId != null
                            ? Color(0xFF006837)
                            : Colors.grey.shade300,
                        width: selectedDistrictId != null ? 2 : 1,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 10),
                              Text('Select District'),
                            ],
                          ),
                        ),
                        value: selectedDistrictId,
                        icon: Padding(
                          padding: EdgeInsets.only(right: 14),
                          child: Icon(
                            Icons.arrow_drop_down,
                            color: Color(0xFF006837),
                          ),
                        ),
                        onChanged: (newValue) {
                          if (newValue != null) {
                            final district = districts.firstWhere(
                              (d) => d['id'].toString() == newValue,
                            );
                            setState(() {
                              selectedDistrictId = newValue;
                              selectedDistrictName = district['name'];
                            });
                            _loadProperties(newValue, district['name']);
                          }
                        },
                        items: districts
                            .map(
                              (d) => DropdownMenuItem<String>(
                                value: d['id'].toString(),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 6,
                                  ),
                                  child: Text(d['name']),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  if (selectedDistrictId != null) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _isSearchFocused
                              ? Color(0xFF006837)
                              : Colors.grey.shade300,
                          width: _isSearchFocused ? 2 : 1,
                        ),
                      ),
                      child: TextField(
                        focusNode: _searchFocusNode,
                        onChanged: (value) =>
                            setState(() => searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Search members...',
                          border: InputBorder.none,
                          prefixIcon: Icon(
                            Icons.search,
                            color: Color(0xFF006837),
                          ),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(Icons.clear),
                                  onPressed: () {
                                    setState(() => searchQuery = '');
                                    _searchFocusNode.unfocus();
                                  },
                                )
                              : null,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    if (!isLoadingProperties && properties.isNotEmpty)
                      Text(
                        '${displayedProperties.length} members found',
                        style: TextStyle(
                          color: Color(0xFF006837),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    SizedBox(height: 16),
                  ],
                  if (selectedDistrictId != null) ...[
                    if (isLoadingProperties)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(
                            color: Color(0xFF006837),
                          ),
                        ),
                      )
                    else if (displayedProperties.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Text('No members found'),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: displayedProperties.length,
                        itemBuilder: (context, index) {
                          final property = displayedProperties[index];
                          final memberPhoto = property['mp']?.toString() ?? '';
                          final hasPhoto =
                              memberPhoto.isNotEmpty && memberPhoto != 'null';

                          return Container(
                            margin: EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  // Profile Icon
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFF006837),
                                    ),
                                    child: ClipOval(
                                      child: hasPhoto
                                          ? Image.network(
                                              memberPhoto,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Icon(
                                                      Icons.person,
                                                      color: Colors.white,
                                                      size: 28,
                                                    );
                                                  },
                                            )
                                          : Icon(
                                              Icons.person,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  // Names
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          property['hname'] ?? 'N/A',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          property['pname'] ?? 'N/A',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // View Details Button
                                  ElevatedButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => PropertyDetailsScreen(
                                          property: property,
                                        ),
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFF006837),
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      'View Details',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}
