// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UpdateMemberPage extends StatefulWidget {
  const UpdateMemberPage({super.key});

  @override
  State<UpdateMemberPage> createState() => _UpdateMemberPageState();
}

class _UpdateMemberPageState extends State<UpdateMemberPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _addressController;
  late TextEditingController _hnameController;
  late TextEditingController _hphoneController;
  late TextEditingController _hemailController;
  late TextEditingController _hwebController;
  late TextEditingController _noRoomsController;
  late TextEditingController _tariffController;
  late TextEditingController _lmapController;
  late TextEditingController _pnameController;
  late TextEditingController _pphoneController;
  late TextEditingController _pemailController;
  late TextEditingController _pdobController;
  late TextEditingController _anniversaryController;
  late TextEditingController _vlinkController;
  late TextEditingController _remarksController;
  late TextEditingController _pcityController;

  Map<String, dynamic>? propertyData;
  String _propertyId = '';
  String _rawPropertyId = ''; // Store the original ID like "GT1009"
  bool isUpdating = false;
  bool isLoadingDistricts = false;
  bool _isInitialized = false;

  File? _memberPhoto;
  File? _pp1;
  File? _pp2;
  File? _pp3;
  File? _pp4;

  String? _existingMemberPhoto;
  String? _existingPp1;
  String? _existingPp2;
  String? _existingPp3;
  String? _existingPp4;

  String _selectedStatus = 'Active';
  final List<String> _statusOptions = ['Active', 'Inactive'];

  String? _selectedMemberCategory;
  String? _selectedPropertyType;
  String? _selectedMembershipType;
  String? _selectedDistrictId;

  final List<Map<String, String>> _memberCategories = [
    {'id': '1', 'name': 'Hotel (food & accommodation)'},
    {'id': '2', 'name': 'Lodge'},
    {'id': '3', 'name': 'Restaurant'},
    {'id': '4', 'name': 'Home stays (service apartments)'},
    {'id': '5', 'name': 'Sweets and Bakery'},
    {'id': '6', 'name': 'Function hall'},
    {'id': '7', 'name': 'Cafe'},
    {'id': '8', 'name': 'Caterer'},
  ];

  final Map<String, List<Map<String, String>>> _propertyTypes = {
    '1': [
      {'id': '1', 'name': 'Single Star'},
      {'id': '2', 'name': 'Two Star'},
      {'id': '3', 'name': 'Three Star'},
      {'id': '4', 'name': 'Four Star'},
      {'id': '5', 'name': 'Five Star'},
      {'id': '6', 'name': 'Resorts'},
    ],
    '2': [
      {'id': '1', 'name': 'Lodge'},
    ],
    '3': [
      {'id': '1', 'name': 'Restaurant'},
    ],
    '4': [
      {'id': '1', 'name': 'Home Stays'},
    ],
    '5': [
      {'id': '1', 'name': 'Sweets and Bakery'},
    ],
    '6': [
      {'id': '1', 'name': 'Function hall'},
    ],
    '7': [
      {'id': '1', 'name': 'Cafe'},
    ],
    '8': [
      {'id': '1', 'name': 'Catering'},
    ],
  };

  final List<Map<String, String>> _membershipTypes = [
    {'id': 'Life', 'name': 'Life'},
    {'id': 'Normal', 'name': 'Normal'},
  ];

  List<Map<String, String>> get _availablePropertyTypes {
    if (_selectedMemberCategory != null) {
      return _propertyTypes[_selectedMemberCategory] ?? [];
    }
    return [];
  }

  List<Map<String, String>> _districtsList = [];

  final Map<String, List<String>> _citiesByDistrict = {
    'ANANTHAPUR': [
      'Anantapur',
      'Dharmavaramm',
      'Gooty',
      'Guntakal',
      'Hindupur',
      'Kadiri',
      'Kakkalapalle',
      'Kalyandurg',
      'Narayanapuram',
      'Papampeta',
      'Rayadurg',
      'Somandepalle',
      'Tadpatri',
      'Uravakonda',
      'Yenumalapalle',
    ],
    'CHITTOOR': [
      'Akkarampalle',
      'Avilala',
      'Cherlopalle',
      'Chittoor',
      'Kuppam',
      'Madanapalle',
      'Mangalam',
      'Mangasamudram',
      'Murakambattu',
      'Nagari',
      'Narayanavanam',
      'Palamaner',
      'Perur',
      'Pileru',
      'Punganur',
      'Puttur',
      'Renigunta',
      'Srikalahasti',
      'Tiruchanur',
      'Tirumala',
      'Tirupati',
      'Kanipakam',
    ],
    'EAST GODAVARI': [
      'Amalapuram',
      'Arempudi',
      'Bandarulanka',
      'Chidiga',
      'Dowleswaram',
      'Hukumpeta',
      'Kakinada',
      'Katheru',
      'Mandapeta',
      'Morampudi',
      'Peddapuram',
      'Pithapuram',
      'Rajahmundry',
      'Ramachandrapuram',
      'Ramanayyapeta',
      'Rampachodavaram',
      'Samalkot',
      'Suryaraopeta',
      'Tuni',
      'Yetapaka',
      'Rajamahendravaram',
    ],
    'GUNTUR': [
      'Bapatla',
      'Chilakaluripet',
      'Guntur',
      'Macherla',
      'Mangalagiri',
      'Narasaraopet',
      'Piduguralla',
      'Ponnur',
      'Repalle',
      'Sattenapalle',
      'Tadepalle',
      'Tenali',
      'Vaddeswaram',
      'Vinukonda',
    ],
    'KRISHNA': [
      'Gudivada',
      'Guntupalle',
      'Ibrahimpatnam',
      'Jaggaiahpeta',
      'Kankipadu',
      'Kanuru',
      'Kondapalle',
      'Machilipatnam',
      'Nadim Tiruvuru',
      'Nuzvid',
      'Pedana',
      'Poranki',
      'Prasadampadu',
      'Ramavarappadu',
      'Tadigadapa',
      'Vijayawada',
      'Yenamalakuduru',
    ],
    'KURNOOL': [
      'Adoni',
      'Banaganapalle',
      'Banumukkala',
      'Bethamcherla',
      'Dhone',
      'Kurnool',
      'Mamidalapadu',
      'Nandyal',
      'Ramapuram',
      'Srisailam',
      'Thummalamenta',
      'Yemmiganur',
    ],
    'PRAKASAM': [
      'Badvel',
      'Chennamukkapalle',
      'Chirala',
      'Cumbum',
      'Giddaluru',
      'Kandukur',
      'Kanigiri U',
      'Markapur',
      'Mulaguntadapadu',
      'Ongole',
      'Pamur',
      'Podili',
      'Singarayakonda',
      'Vetapalem',
    ],
    'SRIKAKULAM': [
      'Amadalavalasa',
      'Balaga',
      'Hiramandalam',
      'Ichchapuram',
      'Narasannapeta',
      'Palakonda',
      'Palasa Kasibugga',
      'Ponduru',
      'Rajam',
      'Sompeta',
      'Srikakulam',
      'Tekkali',
    ],
    'SPSR NELLORE': [
      'Buja Buja Nellore',
      'Gudur',
      'Kavali',
      'L.A.Sagaram',
      'Nellore',
      'Sullurpeta',
      'Tada Khandrika',
      'Venkatagiri',
      'Vinnamala',
      'Yerrabalem',
    ],
    'VISAKHAPATANAM': [
      'Anakapalle',
      'Bheemunipatnam',
      'Bowluvada',
      'Chintapalle',
      'Chodavaram',
      'Gudivada',
      'Kantabamsuguda',
      'Mulakuddu',
      'Nakkapalle',
      'Narsipatnam',
      'Payakaraopeta',
      'Peda Boddepalle',
      'Upper Sileru Project Site Camp',
      'Visakhapatnam',
      'Yelamanchili',
    ],
    'VIZIANAGARAM': [
      'Bobbili',
      'Cheepurupalle',
      'Chintalavalasa',
      'Gajapathinagaram',
      'Jarjapupeta',
      'Kanapaka',
      'Kothavalasa',
      'Malicherla',
      'Nellimarla',
      'Parvathipuram',
      'Salur',
      'Sriramnagar',
      'Tummikapalle',
      'Vizianagaram',
    ],
    'WEST GODAVARI': [
      'Bhimavaram',
      'Dwarakatirumala',
      'Eluru',
      'Gavaravaram',
      'Kovvur',
      'Narasapur',
      'Nidadavolu',
      'Palakollu',
      'Chintalapudi',
      'Satrampadu',
      'Tadepalligudem',
      'Jangareddy Gudem',
      'Tanuku',
    ],
    'YSR KADAPA': [
      'Dommara Nandyala',
      'Gopavaram',
      'Jammalamadugu',
      'Kadapa',
      'Mangampeta',
      'Modameedipalle',
      'Moragudi',
      'Muddanur',
      'Nagireddipalle',
      'Proddatur',
      'Pulivendula',
      'Rajampet',
      'Rameswaram',
      'Rayachoti',
      'Veparala',
      'Yerraguntla',
    ],
  };

  String? _currentDistrictName;
  String? _selectedCity;

  @override
  void initState() {
    super.initState();

    // Initialize all controllers with empty values
    _addressController = TextEditingController();
    _hnameController = TextEditingController();
    _hphoneController = TextEditingController();
    _hemailController = TextEditingController();
    _hwebController = TextEditingController();
    _noRoomsController = TextEditingController(text: '0');
    _tariffController = TextEditingController(text: '0');
    _lmapController = TextEditingController();
    _pnameController = TextEditingController();
    _pphoneController = TextEditingController();
    _pemailController = TextEditingController();
    _pdobController = TextEditingController();
    _anniversaryController = TextEditingController();
    _vlinkController = TextEditingController();
    _remarksController = TextEditingController();
    _pcityController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Only initialize once
    if (!_isInitialized) {
      _isInitialized = true;
      _initializeData();
    }
  }

  void _initializeData() {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

    if (args == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No member data received. Please try again.'),
        ),
      );
      Navigator.pop(context);
      return;
    }

    propertyData = args;

    // Debug: Print all received keys
    print('📋 UpdateMemberPage - All received keys: ${args.keys.toList()}');

    // Fixed: Extract ID from multiple possible keys
    _rawPropertyId =
        args['mid']?.toString() ??
        args['id']?.toString() ??
        args['property_id']?.toString() ??
        args['pid']?.toString() ??
        '';

    // Extract only numeric part from ID like "GT1009" -> "1009"
    _propertyId = _extractNumericId(_rawPropertyId);

    print('📌 Raw ID from args: $_rawPropertyId');
    print('🔢 Extracted Numeric ID: $_propertyId');

    if (_propertyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Property ID not found. Cannot update.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _addressController.text = args['address']?.toString() ?? '';
    _hnameController.text =
        args['hname']?.toString() ?? args['hotel_name']?.toString() ?? '';
    _hphoneController.text =
        args['hphone']?.toString() ?? args['owner_phone']?.toString() ?? '';
    _hemailController.text =
        args['hemail']?.toString() ?? args['owner_email']?.toString() ?? '';
    _hwebController.text = args['hweb']?.toString() ?? '';
    _noRoomsController.text = args['nrs']?.toString() ?? '0';
    _tariffController.text = args['ntariff']?.toString() ?? '0';
    _lmapController.text = args['lmap']?.toString() ?? '';
    _pnameController.text =
        args['pname']?.toString() ?? args['owner_name']?.toString() ?? '';
    _pphoneController.text = args['pphone']?.toString() ?? '';
    _pemailController.text = args['pemail']?.toString() ?? '';
    _vlinkController.text =
        args['vlink']?.toString() ?? args['video_link']?.toString() ?? '';
    _remarksController.text = args['remarks']?.toString() ?? '';
    _pcityController.text =
        args['city']?.toString() ?? args['city_name']?.toString() ?? '';

    _pdobController.text = _formatDateFromApi(args['pdob']);
    _anniversaryController.text = _formatDateFromApi(args['pand']);

    final status = args['mstatus']?.toString() ?? '2';
    _selectedStatus = (status == '3') ? 'Inactive' : 'Active';

    _selectedMemberCategory = args['prcat']?.toString();
    _selectedPropertyType = args['prtype']?.toString();
    _selectedMembershipType = (args['mtype']?.toString() == '1')
        ? 'Life'
        : 'Normal';

    _currentDistrictName = args['district_name']?.toString();
    final dtid = args['dtid']?.toString();
    if (dtid != null && dtid.isNotEmpty) {
      _selectedDistrictId = dtid;
    }

    if (_pcityController.text.isNotEmpty) {
      _selectedCity = _pcityController.text.trim();
    }

    _existingMemberPhoto = _safePhotoUrl(args['mp']);
    _existingPp1 = _safePhotoUrl(args['pp1']);
    _existingPp2 = _safePhotoUrl(args['pp2']);
    _existingPp3 = _safePhotoUrl(args['pp3']);
    _existingPp4 = _safePhotoUrl(args['pp4']);

    _loadDistricts();
  }

  String _safePhotoUrl(dynamic url) {
    if (url == null ||
        url.toString().trim().isEmpty ||
        url.toString() == 'null')
      return '';
    return url.toString().trim();
  }

  /// Extract numeric part from IDs like "GT1009" -> "1009"
  String _extractNumericId(String id) {
    if (id.isEmpty) return '';

    // Remove all non-numeric characters
    final numericPart = id.replaceAll(RegExp(r'[^0-9]'), '');

    print('🔢 Extracting numeric ID: "$id" -> "$numericPart"');
    return numericPart;
  }

  String _formatDateFromApi(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty || dateStr == '0000-00-00')
      return '';
    try {
      final DateTime date = DateTime.parse(dateStr);
      return DateFormat('dd-MM-yyyy').format(date);
    } catch (e) {
      return '';
    }
  }

  Future<void> _loadDistricts() async {
    setState(() {
      isLoadingDistricts = true;
    });

    try {
      final response = await http
          .get(Uri.parse('https://apha.in/api/get_districts_api.php'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          final List<dynamic> data = jsonResponse['data'];
          List<Map<String, String>> districts = [];

          for (var item in data) {
            String name = (item['name'] as String?)?.trim() ?? '';
            if (name.isNotEmpty) {
              districts.add({'id': item['id'].toString(), 'name': name});
            }
          }

          final seen = <String>{};
          districts = districts.where((d) => seen.add(d['name']!)).toList();
          districts.sort((a, b) => a['name']!.compareTo(b['name']!));

          setState(() {
            _districtsList = districts;

            if (_currentDistrictName != null &&
                _currentDistrictName!.isNotEmpty) {
              final matched = districts.firstWhere(
                (d) =>
                    d['name']!.toUpperCase() ==
                    _currentDistrictName!.toUpperCase(),
                orElse: () => {'id': '', 'name': ''},
              );
              if (matched['id']!.isNotEmpty) {
                _selectedDistrictId = matched['id'];
              }
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load districts: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingDistricts = false;
        });
      }
    }
  }

  List<String> get _availableCities {
    if (_selectedDistrictId == null) return [];
    final selectedDistrictName =
        _districtsList.firstWhere(
          (d) => d['id'] == _selectedDistrictId,
          orElse: () => {'name': ''},
        )['name'] ??
        '';
    return _citiesByDistrict[selectedDistrictName.toUpperCase()] ?? [];
  }

  void _incrementNumber(TextEditingController controller) {
    int currentValue = int.tryParse(controller.text) ?? 0;
    controller.text = (currentValue + 1).toString();
  }

  void _decrementNumber(TextEditingController controller) {
    int currentValue = int.tryParse(controller.text) ?? 0;
    if (currentValue > 0) {
      controller.text = (currentValue - 1).toString();
    }
  }

  Future<void> _showImageSourceDialog(String fileType) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Choose Photo Source',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildImageSourceButton(
                            icon: Icons.camera_alt,
                            label: 'Camera',
                            onTap: () {
                              Navigator.pop(context);
                              _pickImage(ImageSource.camera, fileType);
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: _buildImageSourceButton(
                            icon: Icons.photo_library,
                            label: 'Gallery',
                            onTap: () {
                              Navigator.pop(context);
                              _pickImage(ImageSource.gallery, fileType);
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSourceButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xFF006837), width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Color(0xFF006837)),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF006837),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, String fileType) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          switch (fileType) {
            case 'mp':
              _memberPhoto = File(pickedFile.path);
              break;
            case 'pp1':
              _pp1 = File(pickedFile.path);
              break;
            case 'pp2':
              _pp2 = File(pickedFile.path);
              break;
            case 'pp3':
              _pp3 = File(pickedFile.path);
              break;
            case 'pp4':
              _pp4 = File(pickedFile.path);
              break;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('Photo selected successfully!'),
              ],
            ),
            backgroundColor: Color(0xFF006837),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate(TextEditingController controller) async {
    DateTime initialDate = DateTime.now();

    if (controller.text.isNotEmpty) {
      try {
        initialDate = DateFormat('dd-MM-yyyy').parse(controller.text);
      } catch (e) {
        try {
          initialDate = DateFormat('yyyy-MM-dd').parse(controller.text);
        } catch (e) {
          initialDate = DateTime.now();
        }
      }
    }

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF006837),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        controller.text = DateFormat('dd-MM-yyyy').format(pickedDate);
      });
    }
  }

  String _formatDateForDatabase(String dateString) {
    if (dateString.trim().isEmpty || dateString == 'dd-mm-yyyy') return '';

    try {
      DateTime date = DateFormat('dd-MM-yyyy').parse(dateString);
      return DateFormat('yyyy-MM-dd').format(date);
    } catch (e) {
      try {
        DateTime date = DateFormat('yyyy-MM-dd').parse(dateString);
        return DateFormat('yyyy-MM-dd').format(date);
      } catch (e2) {
        return '';
      }
    }
  }

  Future<void> _updateProperty() async {
    if (_propertyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Property ID not found. Cannot update.'),
          backgroundColor: Colors.red,
        ),
      );
      print('ERROR: Property ID is empty!');
      print('Available data: $propertyData');
      return;
    }

    print('🔄 Updating property with ID: $_propertyId');

    setState(() {
      isUpdating = true;
    });

    try {
      final url = 'https://apha.in/api/update_property_api.php';
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Send property ID with BOTH field names to ensure API accepts it
      request.fields['pid'] = _propertyId;
      request.fields['id'] = _propertyId;
      request.fields['mid'] = _propertyId;

      print(
        '📤 Sending property ID as: pid=$_propertyId, id=$_propertyId, mid=$_propertyId',
      );

      if (_selectedMemberCategory != null &&
          _selectedMemberCategory!.isNotEmpty)
        request.fields['prcat'] = _selectedMemberCategory!;
      if (_selectedPropertyType != null && _selectedPropertyType!.isNotEmpty)
        request.fields['prtype'] = _selectedPropertyType!;
      if (_selectedDistrictId != null && _selectedDistrictId!.isNotEmpty)
        request.fields['district'] = _selectedDistrictId!;

      if (_selectedCity != null && _selectedCity!.isNotEmpty) {
        request.fields['city'] = _selectedCity!;
      } else if (_pcityController.text.trim().isNotEmpty) {
        request.fields['city'] = _pcityController.text.trim();
      }

      if (_addressController.text.trim().isNotEmpty)
        request.fields['address'] = _addressController.text.trim();
      if (_hnameController.text.trim().isNotEmpty)
        request.fields['hname'] = _hnameController.text.trim();
      if (_hphoneController.text.trim().isNotEmpty)
        request.fields['hphone'] = _hphoneController.text.trim();
      if (_hemailController.text.trim().isNotEmpty)
        request.fields['hemail'] = _hemailController.text.trim();
      if (_hwebController.text.trim().isNotEmpty) {
        String website = _hwebController.text.trim();
        if (!website.startsWith('http')) website = 'https://$website';
        request.fields['hweb'] = website;
      }
      if (_noRoomsController.text.trim().isNotEmpty)
        request.fields['nrs'] = _noRoomsController.text.trim();
      if (_tariffController.text.trim().isNotEmpty)
        request.fields['ntariff'] = _tariffController.text.trim();
      if (_lmapController.text.trim().isNotEmpty)
        request.fields['lmap'] = _lmapController.text.trim();
      if (_pnameController.text.trim().isNotEmpty)
        request.fields['pname'] = _pnameController.text.trim();
      if (_pphoneController.text.trim().isNotEmpty)
        request.fields['pphone'] = _pphoneController.text.trim();
      if (_pemailController.text.trim().isNotEmpty)
        request.fields['pemail'] = _pemailController.text.trim();

      String dobValue = _formatDateForDatabase(_pdobController.text.trim());
      if (dobValue.isNotEmpty) request.fields['pdob'] = dobValue;

      String anniversaryValue = _formatDateForDatabase(
        _anniversaryController.text.trim(),
      );
      if (anniversaryValue.isNotEmpty)
        request.fields['pand'] = anniversaryValue;

      request.fields['mstatus'] = _selectedStatus == 'Active' ? '2' : '3';

      if (_vlinkController.text.trim().isNotEmpty)
        request.fields['vlink'] = _vlinkController.text.trim();
      if (_remarksController.text.trim().isNotEmpty)
        request.fields['remarks'] = _remarksController.text.trim();

      if (_selectedMembershipType != null &&
          _selectedMembershipType!.isNotEmpty) {
        String mtypeValue = _selectedMembershipType == 'Life' ? '1' : '2';
        request.fields['mtype'] = mtypeValue;
      }

      if (_memberPhoto != null)
        request.files.add(
          await http.MultipartFile.fromPath('mp', _memberPhoto!.path),
        );
      if (_pp1 != null)
        request.files.add(await http.MultipartFile.fromPath('pp1', _pp1!.path));
      if (_pp2 != null)
        request.files.add(await http.MultipartFile.fromPath('pp2', _pp2!.path));
      if (_pp3 != null)
        request.files.add(await http.MultipartFile.fromPath('pp3', _pp3!.path));
      if (_pp4 != null)
        request.files.add(await http.MultipartFile.fromPath('pp4', _pp4!.path));

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      var response = await http.Response.fromStream(streamedResponse);

      print('📥 API Response Status: ${response.statusCode}');
      print('📥 API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success' || data['success'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(child: Text('Member updated successfully!')),
                  ],
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 3),
              ),
            );
            print('✅ Update successful!');
            Navigator.pop(context, true);
          }
        } else {
          if (mounted) {
            final errorMsg = data['message'] ?? 'Update failed';
            print('❌ Update failed: $errorMsg');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(errorMsg), backgroundColor: Colors.red),
            );
          }
        }
      } else {
        if (mounted) {
          print('❌ Server error: ${response.statusCode}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Server error: ${response.statusCode}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        print('❌ Exception: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isUpdating = false;
        });
      }
    }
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
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Update Member',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 62),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _buildDropdown(
                      label: 'Member Category',
                      value: _selectedMemberCategory,
                      items: _memberCategories,
                      onChanged: (val) {
                        setState(() {
                          _selectedMemberCategory = val;
                          _selectedPropertyType = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Property Type',
                      value: _selectedPropertyType,
                      items: _availablePropertyTypes,
                      onChanged: _selectedMemberCategory == null
                          ? null
                          : (val) =>
                                setState(() => _selectedPropertyType = val),
                      isDisabled: _selectedMemberCategory == null,
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'District',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedDistrictId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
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
                              borderSide: const BorderSide(
                                color: Color(0xFF006837),
                                width: 2.5,
                              ),
                            ),
                          ),
                          hint: isLoadingDistricts
                              ? const Text('Loading districts...')
                              : const Text('Select District'),
                          items: _districtsList
                              .map(
                                (district) => DropdownMenuItem(
                                  value: district['id'],
                                  child: Text(district['name']!),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedDistrictId = val;
                              _selectedCity = null;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'City',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedCity,
                          isExpanded: true,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: _selectedDistrictId == null
                                ? Colors.grey.shade200
                                : Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                                width: 1.5,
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
                              borderSide: const BorderSide(
                                color: Color(0xFF006837),
                                width: 2.5,
                              ),
                            ),
                          ),
                          hint: _selectedDistrictId == null
                              ? const Text('Select District first')
                              : const Text('Select City'),
                          items: _availableCities
                              .map(
                                (city) => DropdownMenuItem(
                                  value: city,
                                  child: Text(city),
                                ),
                              )
                              .toList(),
                          onChanged: _selectedDistrictId == null
                              ? null
                              : (val) => setState(() => _selectedCity = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _addressController,
                      label: 'Address',
                      hint: 'Enter complete address',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _hnameController,
                      label: 'Hotel Name',
                      hint: 'Enter hotel/business name',
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _hphoneController,
                      label: 'Hotel Phone',
                      hint: 'Enter phone number',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _hemailController,
                      label: 'Hotel Email',
                      hint: 'Enter email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _hwebController,
                      label: 'Website',
                      hint: 'Enter website URL',
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 16),
                    _buildNumberSpinnerField(
                      controller: _noRoomsController,
                      label: 'No Rooms/Seats',
                      hint: '0',
                    ),
                    const SizedBox(height: 16),
                    _buildNumberSpinnerField(
                      controller: _tariffController,
                      label: 'Tariff',
                      hint: '0',
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _lmapController,
                      label: 'Location Map (Google Map Embed)',
                      hint: 'Google Maps embed link',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    Divider(thickness: 2, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Membership Status',
                      value: _selectedStatus,
                      items: _statusOptions
                          .map((s) => {'id': s, 'name': s})
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _selectedStatus = val!),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _pnameController,
                      label: 'Proprietor/MD Name',
                      hint: 'Enter owner name',
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _pphoneController,
                      label: 'Personal Phone',
                      hint: 'Enter phone',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _pemailController,
                      label: 'Personal Email',
                      hint: 'Enter email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(
                      controller: _pdobController,
                      label: 'Date Of Birth',
                    ),
                    const SizedBox(height: 16),
                    _buildDateField(
                      controller: _anniversaryController,
                      label: 'Anniversary Date',
                    ),
                    const SizedBox(height: 24),
                    _buildFilePickerButton(
                      'Member Photo',
                      'mp',
                      _memberPhoto,
                      _existingMemberPhoto,
                    ),
                    const SizedBox(height: 12),
                    _buildFilePickerButton(
                      'Property Photo 1',
                      'pp1',
                      _pp1,
                      _existingPp1,
                    ),
                    const SizedBox(height: 12),
                    _buildFilePickerButton(
                      'Property Photo 2',
                      'pp2',
                      _pp2,
                      _existingPp2,
                    ),
                    const SizedBox(height: 12),
                    _buildFilePickerButton(
                      'Property Photo 3',
                      'pp3',
                      _pp3,
                      _existingPp3,
                    ),
                    const SizedBox(height: 12),
                    _buildFilePickerButton(
                      'Property Photo 4',
                      'pp4',
                      _pp4,
                      _existingPp4,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _vlinkController,
                      label: 'Video Link',
                      hint: 'Enter video URL',
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: _remarksController,
                      label: 'Remarks',
                      hint: 'Enter any remarks',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown(
                      label: 'Membership Type',
                      value: _selectedMembershipType,
                      items: _membershipTypes,
                      onChanged: (val) =>
                          setState(() => _selectedMembershipType = val),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: isUpdating ? null : _updateProperty,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006837),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isUpdating)
                            const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          else
                            const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 24,
                            ),
                          const SizedBox(width: 12),
                          Text(
                            isUpdating ? 'Updating...' : 'Update',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberSpinnerField({
    required TextEditingController controller,
    required String label,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 15,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: Colors.grey.shade300, width: 1.5),
                  ),
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => _incrementNumber(controller),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Icon(
                          Icons.arrow_drop_up,
                          color: Color(0xFF006837),
                          size: 24,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _decrementNumber(controller),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Icon(
                          Icons.arrow_drop_down,
                          color: Color(0xFF006837),
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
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
      ],
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: () => _selectDate(controller),
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: 'dd-MM-yyyy',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: Icon(Icons.calendar_today, color: Color(0xFF006837)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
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
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<Map<String, String>> items,
    required Function(String?)? onChanged,
    bool isDisabled = false,
  }) {
    String? validValue = value;
    if (value != null && items.isNotEmpty) {
      bool valueExists = items.any((item) => item['id'] == value);
      if (!valueExists) validValue = null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: validValue,
          style: const TextStyle(fontSize: 16, color: Colors.black87),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDisabled ? Colors.grey.shade200 : Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF006837),
                width: 2.5,
              ),
            ),
          ),
          hint: Text(
            isDisabled && items.isEmpty
                ? 'Select ${label == "Property Type" ? "Category" : "District"} first'
                : 'Select $label',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 15),
          ),
          items: items.isEmpty
              ? null
              : items
                    .map(
                      (item) => DropdownMenuItem<String>(
                        value: item['id'],
                        child: Text(
                          item['name']!,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    )
                    .toList(),
          onChanged: isDisabled ? null : onChanged,
        ),
      ],
    );
  }

  Widget _buildFilePickerButton(
    String label,
    String fileType,
    File? file,
    String? existingUrl,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showImageSourceDialog(fileType),
          child: Container(
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF006837),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.add_a_photo, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Choose file',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      file != null
                          ? file.path.split('/').last
                          : (existingUrl != null && existingUrl.isNotEmpty
                                ? 'Current photo available'
                                : 'No file chosen'),
                      style: TextStyle(
                        color:
                            file != null ||
                                (existingUrl != null && existingUrl.isNotEmpty)
                            ? Colors.black87
                            : Colors.grey.shade600,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (file != null ||
                    (existingUrl != null && existingUrl.isNotEmpty))
                  Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.check_circle,
                      color: Color(0xFF006837),
                      size: 24,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (file != null ||
            (existingUrl != null && existingUrl.isNotEmpty)) ...[
          SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: file != null
                ? Image.file(
                    file,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : (existingUrl != null && existingUrl.isNotEmpty
                      ? Image.network(
                          existingUrl,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 150,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_not_supported,
                                    size: 40,
                                    color: Colors.grey[600],
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Image not available',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : SizedBox()),
          ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _hnameController.dispose();
    _hphoneController.dispose();
    _hemailController.dispose();
    _hwebController.dispose();
    _noRoomsController.dispose();
    _tariffController.dispose();
    _lmapController.dispose();
    _pnameController.dispose();
    _pphoneController.dispose();
    _pemailController.dispose();
    _pdobController.dispose();
    _anniversaryController.dispose();
    _vlinkController.dispose();
    _remarksController.dispose();
    _pcityController.dispose();
    super.dispose();
  }
}
