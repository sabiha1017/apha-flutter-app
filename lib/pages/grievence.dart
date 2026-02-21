// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'view_grievance.dart';

class GrievancePage extends StatefulWidget {
  const GrievancePage({super.key});

  @override
  State<GrievancePage> createState() => _GrievancePageState();
}

class _GrievancePageState extends State<GrievancePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedCategory;
  String? _selectedPriorityLevel;
  String? _districtId;
  String? _districtName;

  final List<String> _categories = [
    'Service Issue',
    'Billing Problem',
    'Staff Behavior',
    'Facility Complaint',
    'Other',
  ];

  final List<String> _priorityLevels = ['Low', 'Medium', 'High', 'Critical'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    // ✅ Load user name from profile
    String userName =
        prefs.getString('user_pname') ?? prefs.getString('user_name') ?? '';

    // ✅ Save user_name for chat if not already saved
    if (userName.isNotEmpty && prefs.getString('user_name') == null) {
      await prefs.setString('user_name', userName);
    }

    String districtId = prefs.getString('selected_district_id') ?? '';

    // ✅ Fetch district name from API if not available locally
    String districtName = prefs.getString('selected_district_name') ?? '';

    // If district_id exists but no name, fetch it
    if (districtId.isNotEmpty && districtName.isEmpty) {
      await _fetchDistrictName(districtId);
      districtName = prefs.getString('selected_district_name') ?? '';
    }

    print('==================== USER DATA CHECK ====================');
    print('user_name: $userName');
    print('district_id: "$districtId"');
    print('district_name: "$districtName"');
    print('=========================================================');

    setState(() {
      if (userName.isNotEmpty) {
        _nameController.text = userName;
      }
      _districtId = districtId.isNotEmpty ? districtId : null;
      _districtName = districtName.isNotEmpty ? districtName : null;
    });
  }

  // ✅ Fetch district name from API
  Future<void> _fetchDistrictName(String districtId) async {
    try {
      final response = await http
          .get(Uri.parse('https://apha.in/api/district_api.php'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          final districts = data['data'] as List;
          final district = districts.firstWhere(
            (d) => d['dtid'].toString() == districtId,
            orElse: () => null,
          );

          if (district != null) {
            final name = district['district_name'] ?? '';
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('selected_district_name', name);
            print('✅ Fetched district name: $name');
          }
        }
      }
    } catch (e) {
      print('❌ Error fetching district name: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitGrievance() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      String userId = prefs.getString('user_id') ?? '';

      if (userId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid user ID. Please login again.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // ✅ Profile నుండి district_id automatic గా pass అవుతోంది
      // Warning dialog పూర్తిగా తీసేసాం

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Color(0xFF006837)),
        ),
      );

      try {
        // Profile నుండి వచ్చిన district_id ని use చేస్తాం
        Map<String, String> queryParams = {
          'user_id': userId,
          'name': _nameController.text.trim(),
          'district_id': _districtId ?? '', // Profile నుండి automatic
          'category': _selectedCategory ?? '',
          'subject': _subjectController.text.trim(),
          'description': _descriptionController.text.trim(),
          'priority': _selectedPriorityLevel?.toLowerCase() ?? 'low',
        };

        Uri url = Uri.parse(
          'https://apha.in/api/grievance_register.php',
        ).replace(queryParameters: queryParams);

        print(
          '\n==================== GRIEVANCE SUBMISSION ====================',
        );
        print('User ID: $userId');
        print('District ID: $_districtId (from profile)');
        print('District Name: $_districtName');
        print('Category: $_selectedCategory');
        print('Priority: $_selectedPriorityLevel');
        print('URL: $url');
        print(
          '==============================================================\n',
        );

        final response = await http.get(url);

        Navigator.pop(context);

        print('\n==================== API RESPONSE ====================');
        print('Status Code: ${response.statusCode}');
        print('Response Body: ${response.body}');
        print('======================================================\n');

        if (response.statusCode == 200) {
          final data = json.decode(response.body);

          if (data['status'] == 'success' || data['success'] == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  data['message'] ?? 'Grievance submitted successfully!',
                ),
                backgroundColor: const Color(0xFF006837),
                duration: const Duration(seconds: 3),
              ),
            );

            _formKey.currentState!.reset();
            _nameController.clear();
            _subjectController.clear();
            _descriptionController.clear();
            setState(() {
              _selectedCategory = null;
              _selectedPriorityLevel = null;
            });

            _loadUserData();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(data['message'] ?? 'Failed to submit grievance'),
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
        Navigator.pop(context);
        print('Exception: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _viewGrievances() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ViewGrievancesPage()),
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
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        width: 50,
                        height: 50,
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
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFE8F5E9), Colors.white],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF006837).withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.report_problem_outlined,
                            size: 48,
                            color: Color(0xFF006837),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Submit Grievance',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF006837),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'We value your feedback',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (_districtName != null &&
                              _districtName!.isNotEmpty) ...[
                            SizedBox(height: 12),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFF006837).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Color(0xFF006837).withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    size: 18,
                                    color: Color(0xFF006837),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'District: $_districtName',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF006837),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    Text(
                      'Name *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: 'Enter your full name',
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: Color(0xFF006837),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your name'
                          : null,
                    ),
                    SizedBox(height: 20),

                    Text(
                      'Category *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.category_outlined,
                          color: Color(0xFF006837),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      hint: Text('Select Category'),
                      items: _categories
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please select a category'
                          : null,
                    ),
                    SizedBox(height: 20),

                    Text(
                      'Priority Level *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedPriorityLevel,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.flag_outlined,
                          color: Color(0xFF006837),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      hint: Text('Select Priority Level'),
                      items: _priorityLevels
                          .map(
                            (lvl) =>
                                DropdownMenuItem(value: lvl, child: Text(lvl)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedPriorityLevel = v),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please select priority level'
                          : null,
                    ),
                    SizedBox(height: 20),

                    Text(
                      'Subject *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _subjectController,
                      decoration: InputDecoration(
                        hintText: 'Brief subject of your grievance',
                        prefixIcon: Icon(
                          Icons.subject_outlined,
                          color: Color(0xFF006837),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter subject'
                          : null,
                    ),
                    SizedBox(height: 20),

                    Text(
                      'Description *',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Color(0xFF333333),
                      ),
                    ),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 6,
                      decoration: InputDecoration(
                        hintText: 'Describe your grievance in detail...',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Color(0xFF006837),
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter description';
                        }
                        if (value.length < 10) {
                          return 'Description must be at least 10 characters';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 32),

                    ElevatedButton(
                      onPressed: _submitGrievance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF006837),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                      ),
                      child: Text(
                        'Submit Grievance',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    OutlinedButton(
                      onPressed: _viewGrievances,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF006837),
                        backgroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 18),
                        side: BorderSide(color: Color(0xFF006837), width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'View Grievances',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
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
