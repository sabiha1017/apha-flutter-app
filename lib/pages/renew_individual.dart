import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RenewIndividualScreen extends StatefulWidget {
  const RenewIndividualScreen({super.key});

  @override
  State<RenewIndividualScreen> createState() => _RenewIndividualScreenState();
}

class _RenewIndividualScreenState extends State<RenewIndividualScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  bool isLoading = false;
  bool isLoadingList = true;
  bool isBulkRenewing = false;

  Map<String, dynamic>? apiResponse;
  List<Map<String, dynamic>> districtProperties = [];
  List<Map<String, dynamic>> filteredProperties = [];
  Set<String> selectedProperties = {};
  String? errorMessage;
  bool isAdmin = false;

  String? currentlyRenewingPropertyId;

  @override
  void initState() {
    super.initState();
    _checkUserTypeAndLoad();
    _searchController.addListener(_filterProperties);
  }

  void _filterProperties() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      if (query.isEmpty) {
        filteredProperties = districtProperties;
      } else {
        filteredProperties = districtProperties.where((property) {
          final hotelName = (property['hotel_name'] ?? '')
              .toString()
              .toLowerCase();
          final address = (property['address'] ?? '').toString().toLowerCase();
          final city = (property['city_name'] ?? '').toString().toLowerCase();
          final ownerPhone = (property['owner_phone'] ?? '')
              .toString()
              .toLowerCase();

          return hotelName.contains(query) ||
              address.contains(query) ||
              city.contains(query) ||
              ownerPhone.contains(query);
        }).toList();
      }
    });
  }

  Future<void> _checkUserTypeAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    isAdmin = prefs.getBool('is_admin') ?? false;
    final String? districtId = prefs.getString('admin_district_id');

    if (isAdmin && districtId != null && districtId.isNotEmpty) {
      _loadDistrictProperties(districtId);
    } else {
      setState(() {
        isLoadingList = false;
      });
    }
  }

  Future<void> _loadDistrictProperties(String districtId) async {
    setState(() {
      isLoadingList = true;
      errorMessage = null;
      districtProperties.clear();
      filteredProperties.clear();
      selectedProperties.clear();
    });

    try {
      final url =
          'https://apha.in/api/get_properties_api.php?district_id=$districtId&t=${DateTime.now().millisecondsSinceEpoch}';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          final List<dynamic> propertiesList = data['data'] ?? [];

          setState(() {
            districtProperties = propertiesList
                .map((e) => e as Map<String, dynamic>)
                .toList();
            filteredProperties = districtProperties;
            isLoadingList = false;

            if (districtProperties.isEmpty) {
              errorMessage = 'No properties found in this district';
            }
          });

          print(
            'Loaded ${districtProperties.length} properties in renew screen',
          );
        } else {
          setState(() {
            errorMessage = data['message'] ?? 'Failed to load properties';
            isLoadingList = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          isLoadingList = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Network error: $e';
        isLoadingList = false;
      });
    }
  }

  Future<void> _navigateToUpdateMember(Map<String, dynamic> property) async {
    final result = await Navigator.pushNamed(
      context,
      '/update_member',
      arguments: property,
    );

    if (result == true) {
      print('Update successful in renew screen, refreshing data...');
      final prefs = await SharedPreferences.getInstance();
      final String? districtId = prefs.getString('admin_district_id');

      if (districtId != null && districtId.isNotEmpty) {
        await _loadDistrictProperties(districtId);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.refresh, color: Colors.white),
                SizedBox(width: 12),
                Text('Data refreshed successfully'),
              ],
            ),
            backgroundColor: Color(0xFF006837),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  DateTime? _parseDate(String dateStr) {
    try {
      if (dateStr.isEmpty || dateStr == 'N/A') return null;

      final parts = dateStr.split('-');
      if (parts.length != 3) return null;

      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day == null || month == null || year == null) return null;

      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }

  bool _canRenewProperty(String validDateStr) {
    final validDate = _parseDate(validDateStr);
    if (validDate == null) return true;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return todayDate.isAfter(validDate) ||
        todayDate.isAtSameMomentAs(validDate);
  }

  int _getRemainingDays(String validDateStr) {
    final validDate = _parseDate(validDateStr);
    if (validDate == null) return 0;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return validDate.difference(todayDate).inDays;
  }

  Future<void> _renewBulkProperties() async {
    if (selectedProperties.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one property'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    List<String> notEligible = [];
    for (var propId in selectedProperties) {
      final property = districtProperties.firstWhere(
        (p) => p['id'].toString() == propId,
        orElse: () => {},
      );
      if (property.isNotEmpty) {
        final validDate = property['valid']?.toString() ?? '';
        if (!_canRenewProperty(validDate)) {
          notEligible.add(property['hotel_name']?.toString() ?? 'Unknown');
        }
      }
    }

    if (notEligible.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Some properties cannot be renewed yet. Please remove them from selection.',
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 4),
        ),
      );
      return;
    }

    setState(() {
      isBulkRenewing = true;
    });

    try {
      final ids = selectedProperties.join(',');
      final url = 'https://apha.in/api/property_renew_bulk.php?renewvals=$ids';

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          final renewedCount = selectedProperties.length;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$renewedCount properties renewed successfully'),
              backgroundColor: Colors.green,
            ),
          );

          final renewedDate = DateTime.now();
          final formattedDate =
              '${renewedDate.day.toString().padLeft(2, '0')}-${renewedDate.month.toString().padLeft(2, '0')}-${renewedDate.year}';

          setState(() {
            for (var propId in selectedProperties) {
              for (var prop in districtProperties) {
                if (prop['id'].toString() == propId) {
                  _updatePropertyDates(prop, formattedDate);
                }
              }
            }
            selectedProperties.clear();
            _filterProperties();
          });

          _showBulkRenewalSuccessDialog(renewedCount);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'Bulk renewal failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server error: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        isBulkRenewing = false;
      });
    }
  }

  void _updatePropertyDates(Map<String, dynamic> prop, String renewedDate) {
    if (renewedDate.isNotEmpty) {
      final parts = renewedDate.split('-');
      if (parts.length == 3) {
        final int day = int.tryParse(parts[0]) ?? 24;
        final int month = int.tryParse(parts[1]) ?? 12;
        final int year = int.tryParse(parts[2]) ?? DateTime.now().year;

        final int fiscalYearEnd = month >= 4 ? year + 1 : year;
        prop['valid'] = '31-03-$fiscalYearEnd';

        final int fiscalYearStart = month >= 4 ? year : year - 1;
        prop['renewal_year'] =
            '$fiscalYearStart-${fiscalYearEnd.toString().substring(2)}';
        prop['renewed_on'] = renewedDate;
      }
    }
  }

  Future<void> _renewProperty({String? manualId}) async {
    final String id = manualId ?? _idController.text.trim();

    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter property ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      if (manualId != null) {
        currentlyRenewingPropertyId = manualId;
      } else {
        isLoading = true;
      }
      apiResponse = null;
    });

    try {
      final url = 'https://apha.in/api/property_single_renew.php?id=$id';
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          apiResponse = data;
          if (manualId != null) {
            currentlyRenewingPropertyId = null;
          } else {
            isLoading = false;
          }
        });

        if (data['status'] == 'success') {
          final String renewedPropertyId = (data['property_id'] ?? id)
              .toString();
          final String renewedDate = data['renewed_on']?.toString() ?? '';

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Property renewed successfully'),
              backgroundColor: Colors.green,
            ),
          );

          setState(() {
            for (var prop in districtProperties) {
              if (prop['id'].toString() == renewedPropertyId) {
                _updatePropertyDates(prop, renewedDate);
                break;
              }
            }
            _filterProperties();
          });

          _showRenewalSuccessDialog(renewedDate);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(data['message'] ?? 'Renew failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
          if (manualId != null) {
            currentlyRenewingPropertyId = null;
          } else {
            isLoading = false;
          }
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        if (manualId != null) {
          currentlyRenewingPropertyId = null;
        } else {
          isLoading = false;
        }
      });
    }
  }

  void _showRenewalSuccessDialog(String renewedDate) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF006837), size: 32),
            SizedBox(width: 12),
            Text('Renewal Success!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Property has been renewed successfully.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFD7F0DD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: Color(0xFF006837),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Renewed On: $renewedDate',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: Color(0xFF006837),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBulkRenewalSuccessDialog(int count) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF006837), size: 32),
            SizedBox(width: 12),
            Flexible(child: Text('Bulk Renewal Success!')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count properties have been renewed successfully.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFD7F0DD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.playlist_add_check,
                    color: Color(0xFF006837),
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'All selected properties renewed',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: Color(0xFF006837),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_ios_rounded,
                                color: Colors.white,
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
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              Container(
                                                width: 50,
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Icon(
                                                  Icons.business_rounded,
                                                  color: Colors.white,
                                                  size: 24,
                                                ),
                                              ),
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
                ),
                if (isAdmin) ...[
                  if (!isLoadingList && districtProperties.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Container(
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
                            hintText: 'Search by name, address, city...',
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Color(0xFF006837),
                              size: 28,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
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
                    ),
                  if (!isLoadingList &&
                      districtProperties.isNotEmpty &&
                      _searchController.text.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Text(
                          '${filteredProperties.length} result${filteredProperties.length != 1 ? 's' : ''} found',
                          style: const TextStyle(
                            color: Color(0xFF006837),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (!isLoadingList && filteredProperties.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            if (selectedProperties.isNotEmpty)
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF006837,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF006837),
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    '${selectedProperties.length} selected',
                                    style: const TextStyle(
                                      color: Color(0xFF006837),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            if (selectedProperties.isNotEmpty)
                              const SizedBox(width: 12),
                            Expanded(
                              flex: selectedProperties.isEmpty ? 1 : 2,
                              child: ElevatedButton.icon(
                                onPressed:
                                    selectedProperties.isEmpty || isBulkRenewing
                                    ? null
                                    : _renewBulkProperties,
                                icon: isBulkRenewing
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.autorenew,
                                        color: Colors.white,
                                      ),
                                label: Text(
                                  isBulkRenewing ? 'Renewing...' : 'Renew Bulk',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: selectedProperties.isEmpty
                                      ? Colors.grey
                                      : const Color(0xFF006837),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (isLoadingList)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF006837),
                        ),
                      ),
                    ),
                  if (!isLoadingList && errorMessage != null)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!isLoadingList &&
                      errorMessage == null &&
                      filteredProperties.isEmpty &&
                      _searchController.text.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Text(
                          'No properties found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ),
                    ),
                  if (!isLoadingList &&
                      errorMessage == null &&
                      filteredProperties.isEmpty &&
                      _searchController.text.isNotEmpty)
                    SliverFillRemaining(
                      child: Center(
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
                              'No properties match your search',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!isLoadingList &&
                      errorMessage == null &&
                      filteredProperties.isNotEmpty)
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final property = filteredProperties[index];
                        return _buildPropertyCard(property);
                      }, childCount: filteredProperties.length),
                    ),
                ] else
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(24),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Property ID',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF006837),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _idController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: 'Enter property ID',
                              filled: true,
                              fillColor: const Color(0xFFD7F0DD),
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
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => _renewProperty(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF006837),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      'Renew Property',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(Map<String, dynamic> property) {
    final String hotelName = (property['hotel_name'] ?? 'Unknown Hotel')
        .toString()
        .trim();
    final String address = property['address']?.toString() ?? 'N/A';
    final String city = property['city_name']?.toString() ?? '';
    final String ownerPhone = property['owner_phone']?.toString() ?? '';
    final String validTill = property['valid']?.toString() ?? 'N/A';
    final String renewalYear = property['renewal_year']?.toString() ?? '';
    final String propId = property['id']?.toString() ?? '';
    final String renewedOn = property['renewed_on']?.toString() ?? '';
    final bool isSelected = selectedProperties.contains(propId);
    final bool isThisPropertyRenewing = currentlyRenewingPropertyId == propId;

    final bool canRenew = _canRenewProperty(validTill);
    final int remainingDays = _getRemainingDays(validTill);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isSelected
            ? Border.all(color: const Color(0xFF006837), width: 3)
            : null,
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? const Color(0xFF006837).withOpacity(0.3)
                : Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                InkWell(
                  onTap: canRenew
                      ? () {
                          setState(() {
                            if (isSelected) {
                              selectedProperties.remove(propId);
                            } else {
                              selectedProperties.add(propId);
                            }
                          });
                        }
                      : null,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF006837)
                          : (canRenew ? Colors.white : Colors.grey[300]),
                      border: Border.all(
                        color: canRenew ? const Color(0xFF006837) : Colors.grey,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.business_rounded,
                  color: Color(0xFF006837),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hotelName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004d28),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    address + (city.isNotEmpty ? ', $city' : ''),
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (ownerPhone.isNotEmpty)
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    color: Colors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    ownerPhone,
                    style: const TextStyle(fontSize: 15, color: Colors.black87),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  color: Color(0xFF006837),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Valid Till: $validTill',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF006837),
                    ),
                  ),
                ),
              ],
            ),
            if (renewalYear.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Text(
                  'Renewal Year: $renewalYear',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ),
            if (renewedOn.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 32, top: 4),
                child: Text(
                  'Last Renewed: $renewedOn',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF006837),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            if (!canRenew && remainingDays > 0)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.orange.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.schedule, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Can renew after $remainingDays day${remainingDays > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.orange[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF006837),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF006837).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _navigateToUpdateMember(property),
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.all(16),
                        child: Icon(Icons.edit, color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        (isThisPropertyRenewing || isBulkRenewing || !canRenew)
                        ? null
                        : () => _renewProperty(manualId: propId),
                    icon: isThisPropertyRenewing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            canRenew ? Icons.access_time : Icons.lock_clock,
                            color: Colors.white,
                          ),
                    label: Text(
                      isThisPropertyRenewing
                          ? 'Renewing...'
                          : (canRenew ? 'Renew Now' : 'Not Yet Renewable'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canRenew
                          ? const Color(0xFF006837)
                          : Colors.grey[400],
                      disabledBackgroundColor: Colors.grey[400],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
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

  @override
  void dispose() {
    _idController.dispose();
    _searchController.dispose();
    super.dispose();
  }
}
