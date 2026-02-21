// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, prefer_final_fields

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  // Form Controllers
  final _addressCtrl = TextEditingController();
  final _hnameCtrl = TextEditingController();
  final _hphoneCtrl = TextEditingController();
  final _hemailCtrl = TextEditingController();
  final _hwebCtrl = TextEditingController();
  final _noRoomsCtrl = TextEditingController(text: '1');
  final _tariffRangeCtrl = TextEditingController(text: '1');
  final _lmapCtrl = TextEditingController();
  final _pnameCtrl = TextEditingController();
  final _pphoneCtrl = TextEditingController();
  final _pemailCtrl = TextEditingController();
  final _pdobCtrl = TextEditingController();
  final _anniversaryCtrl = TextEditingController();
  final _vlinkCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  // Dropdown values
  String? _prcat;
  String? _prtype;
  String? _dtid;
  String? _ctid;
  String? _selectedMemberStatus;
  String? _membershipType;

  // Member Categories
  final List<Map<String, String>> _categories = [
    {'id': '1', 'name': 'Hotel (food & accommodation)'},
    {'id': '2', 'name': 'Lodge'},
    {'id': '3', 'name': 'Restaurant'},
    {'id': '4', 'name': 'Home stays (service apartments)'},
    {'id': '5', 'name': 'Sweets and Bakery'},
    {'id': '6', 'name': 'Function hall'},
    {'id': '7', 'name': 'Cafe'},
    {'id': '8', 'name': 'Caterer'},
  ];

  // Property Types
  final Map<String, List<Map<String, String>>> _categoryPropertyTypes = {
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

  List<Map<String, String>> _memberTypes = [];

  final List<Map<String, String>> _memberStatus = [
    {'id': 'Active', 'name': 'Active'},
    {'id': 'Inactive', 'name': 'Inactive'},
  ];

  final List<Map<String, String>> _membershipTypes = [
    {'id': 'Life', 'name': 'Life'},
    {'id': 'Annual', 'name': 'Annual'},
  ];

  // Districts
  final List<Map<String, String>> _districts = [
    {'id': '1', 'name': 'ANANTHAPUR'},
    {'id': '2', 'name': 'CHITTOOR'},
    {'id': '3', 'name': 'EAST GODAVARI'},
    {'id': '4', 'name': 'GUNTUR'},
    {'id': '5', 'name': 'KRISHNA'},
    {'id': '6', 'name': 'KURNOOL'},
    {'id': '7', 'name': 'PRAKASAM'},
    {'id': '8', 'name': 'SRIKAKULAM'},
    {'id': '9', 'name': 'SPSR NELLORE'},
    {'id': '10', 'name': 'VISAKHAPATNAM'},
    {'id': '11', 'name': 'VIZIANAGARAM'},
    {'id': '12', 'name': 'WEST GODAVARI'},
    {'id': '13', 'name': 'YSR KADAPA'},
  ];

  final Map<String, List<Map<String, String>>> _districtCities = {
    '1': [
      {'id': '1', 'name': 'Anantapur'},
      {'id': '2', 'name': 'Hindupur'},
      {'id': '3', 'name': 'Guntakal'},
      {'id': '4', 'name': 'Dharmavaram'},
      {'id': '5', 'name': 'Kadiri'},
      {'id': '6', 'name': 'Tadipatri'},
      {'id': '7', 'name': 'Rayadurg'},
      {'id': '8', 'name': 'Gooty'},
      {'id': '9', 'name': 'Kalyandurg'},
      {'id': '10', 'name': 'Uravakonda'},
      {'id': '11', 'name': 'Pamidi'},
      {'id': '12', 'name': 'Puttaparthi'},
    ],
    '2': [
      {'id': '13', 'name': 'Chittoor'},
      {'id': '14', 'name': 'Tirupati'},
      {'id': '15', 'name': 'Madanapalle'},
      {'id': '16', 'name': 'Srikalahasti'},
      {'id': '17', 'name': 'Puttur'},
      {'id': '18', 'name': 'Palamaner'},
      {'id': '19', 'name': 'Nagari'},
      {'id': '20', 'name': 'Punganur'},
      {'id': '21', 'name': 'Kuppam'},
      {'id': '22', 'name': 'Bangarupalem'},
      {'id': '23', 'name': 'Chandragiri'},
      {'id': '24', 'name': 'Renigunta'},
    ],
    '3': [
      {'id': '25', 'name': 'Kakinada'},
      {'id': '26', 'name': 'Rajahmundry'},
      {'id': '27', 'name': 'Amalapuram'},
      {'id': '28', 'name': 'Tuni'},
      {'id': '29', 'name': 'Peddapuram'},
      {'id': '30', 'name': 'Ramachandrapuram'},
      {'id': '31', 'name': 'Mandapeta'},
      {'id': '32', 'name': 'Pithapuram'},
      {'id': '33', 'name': 'Samalkot'},
      {'id': '34', 'name': 'Gollaprolu'},
      {'id': '35', 'name': 'Yeleswaram'},
      {'id': '36', 'name': 'Ravulapalem'},
    ],
    '4': [
      {'id': '37', 'name': 'Guntur'},
      {'id': '38', 'name': 'Tenali'},
      {'id': '39', 'name': 'Narasaraopet'},
      {'id': '40', 'name': 'Bapatla'},
      {'id': '41', 'name': 'Mangalagiri'},
      {'id': '42', 'name': 'Ponnur'},
      {'id': '43', 'name': 'Sattenapalle'},
      {'id': '44', 'name': 'Piduguralla'},
      {'id': '45', 'name': 'Repalle'},
      {'id': '46', 'name': 'Chilakaluripet'},
      {'id': '47', 'name': 'Vinukonda'},
      {'id': '48', 'name': 'Macherla'},
    ],
    '5': [
      {'id': '49', 'name': 'Vijayawada'},
      {'id': '50', 'name': 'Machilipatnam'},
      {'id': '51', 'name': 'Gudivada'},
      {'id': '52', 'name': 'Nuzvid'},
      {'id': '53', 'name': 'Jaggaiahpet'},
      {'id': '54', 'name': 'Gannavaram'},
      {'id': '55', 'name': 'Tiruvuru'},
      {'id': '56', 'name': 'Pedana'},
      {'id': '57', 'name': 'Vuyyuru'},
      {'id': '58', 'name': 'Nandigama'},
      {'id': '59', 'name': 'Gudlavalleru'},
    ],
    '6': [
      {'id': '60', 'name': 'Kurnool'},
      {'id': '61', 'name': 'Nandyal'},
      {'id': '62', 'name': 'Adoni'},
      {'id': '63', 'name': 'Yemmiganur'},
      {'id': '64', 'name': 'Dhone'},
      {'id': '65', 'name': 'Allagadda'},
      {'id': '66', 'name': 'Gudur'},
      {'id': '67', 'name': 'Banganapalle'},
      {'id': '68', 'name': 'Bethamcherla'},
      {'id': '69', 'name': 'Nandikotkur'},
      {'id': '70', 'name': 'Atmakur'},
      {'id': '71', 'name': 'Pattikonda'},
    ],
    '7': [
      {'id': '72', 'name': 'Ongole'},
      {'id': '73', 'name': 'Chirala'},
      {'id': '74', 'name': 'Kandukur'},
      {'id': '75', 'name': 'Markapur'},
      {'id': '76', 'name': 'Addanki'},
      {'id': '77', 'name': 'Kanigiri'},
      {'id': '78', 'name': 'Giddalur'},
      {'id': '79', 'name': 'Podili'},
      {'id': '80', 'name': 'Cumbum'},
      {'id': '81', 'name': 'Yerragondapalem'},
      {'id': '82', 'name': 'Darsi'},
    ],
    '8': [
      {'id': '83', 'name': 'Srikakulam'},
      {'id': '84', 'name': 'Amadalavalasa'},
      {'id': '85', 'name': 'Palasa'},
      {'id': '86', 'name': 'Ichchapuram'},
      {'id': '87', 'name': 'Tekkali'},
      {'id': '88', 'name': 'Narasannapeta'},
      {'id': '89', 'name': 'Sompeta'},
      {'id': '90', 'name': 'Palakonda'},
      {'id': '91', 'name': 'Rajam'},
      {'id': '92', 'name': 'Ponduru'},
      {'id': '93', 'name': 'Kaviti'},
    ],
    '9': [
      {'id': '94', 'name': 'Nellore'},
      {'id': '95', 'name': 'Gudur'},
      {'id': '96', 'name': 'Kavali'},
      {'id': '97', 'name': 'Atmakur'},
      {'id': '98', 'name': 'Venkatagiri'},
      {'id': '99', 'name': 'Sullurpeta'},
      {'id': '100', 'name': 'Naidupeta'},
      {'id': '101', 'name': 'Udayagiri'},
      {'id': '102', 'name': 'Podalakur'},
      {'id': '103', 'name': 'Buchireddypalem'},
      {'id': '104', 'name': 'Kovur'},
      {'id': '105', 'name': 'Indukurpet'},
    ],
    '10': [
      {'id': '106', 'name': 'Visakhapatnam'},
      {'id': '107', 'name': 'Anakapalle'},
      {'id': '108', 'name': 'Narsipatnam'},
      {'id': '109', 'name': 'Yelamanchili'},
      {'id': '110', 'name': 'Bheemili'},
      {'id': '111', 'name': 'Gajuwaka'},
      {'id': '112', 'name': 'Madhurawada'},
      {'id': '113', 'name': 'Pendurthi'},
      {'id': '114', 'name': 'Payakaraopeta'},
      {'id': '115', 'name': 'Chodavaram'},
    ],
    '11': [
      {'id': '116', 'name': 'Vizianagaram'},
      {'id': '117', 'name': 'Bobbili'},
      {'id': '118', 'name': 'Parvathipuram'},
      {'id': '119', 'name': 'Salur'},
      {'id': '120', 'name': 'Gajapathinagaram'},
      {'id': '121', 'name': 'Srungavarapukota'},
      {'id': '122', 'name': 'Nellimarla'},
      {'id': '123', 'name': 'Cheepurupalli'},
      {'id': '124', 'name': 'Gantyada'},
      {'id': '125', 'name': 'Kothavalasa'},
    ],
    '12': [
      {'id': '126', 'name': 'Eluru'},
      {'id': '127', 'name': 'Bhimavaram'},
      {'id': '128', 'name': 'Tanuku'},
      {'id': '129', 'name': 'Tadepalligudem'},
      {'id': '130', 'name': 'Narasapuram'},
      {'id': '131', 'name': 'Palakollu'},
      {'id': '132', 'name': 'Jangareddygudem'},
      {'id': '133', 'name': 'Kovvur'},
      {'id': '134', 'name': 'Nidadavole'},
      {'id': '135', 'name': 'Bhimadole'},
      {'id': '136', 'name': 'Pentapadu'},
      {'id': '137', 'name': 'Akividu'},
    ],
    '13': [
      {'id': '138', 'name': 'Kadapa'},
      {'id': '139', 'name': 'Proddatur'},
      {'id': '140', 'name': 'Rayachoti'},
      {'id': '141', 'name': 'Jammalamadugu'},
      {'id': '142', 'name': 'Rajampet'},
      {'id': '143', 'name': 'Badvel'},
      {'id': '144', 'name': 'Mydukur'},
      {'id': '145', 'name': 'Pulivendula'},
      {'id': '146', 'name': 'Yerraguntla'},
      {'id': '147', 'name': 'Kamalapuram'},
      {'id': '148', 'name': 'Porumamilla'},
      {'id': '149', 'name': 'Muddanur'},
    ],
  };

  List<Map<String, String>> _cities = [];

  // File uploads
  File? _mpFile;
  File? _pp1File;
  File? _pp2File;
  File? _pp3File;
  File? _pp4File;

  @override
  void initState() {
    super.initState();
  }

  void _loadPropertyTypesForCategory(String? categoryId) {
    if (categoryId == null) {
      setState(() => _memberTypes = []);
      return;
    }
    setState(() {
      _memberTypes = _categoryPropertyTypes[categoryId] ?? [];
    });
  }

  void _loadCitiesForDistrict(String? districtId) {
    if (districtId == null) {
      setState(() => _cities = []);
      return;
    }
    setState(() {
      _cities = _districtCities[districtId] ?? [];
    });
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
              _mpFile = File(pickedFile.path);
              break;
            case 'pp1':
              _pp1File = File(pickedFile.path);
              break;
            case 'pp2':
              _pp2File = File(pickedFile.path);
              break;
            case 'pp3':
              _pp3File = File(pickedFile.path);
              break;
            case 'pp4':
              _pp4File = File(pickedFile.path);
              break;
          }
        });
        _showSuccessSnackbar('Photo selected successfully!');
      }
    } catch (e) {
      _showErrorSnackbar('Failed to pick image: $e');
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      _showErrorSnackbar('Please fill all required fields');
      return;
    }

    if (_mpFile == null) {
      _showErrorSnackbar('Please upload Member Photo');
      return;
    }

    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://apha.in/api/properties_add_api.php'),
      );

      request.fields['prcat'] = _prcat ?? '';
      request.fields['prtype'] = _prtype ?? '';
      request.fields['dtid'] = _dtid ?? '';
      request.fields['ctid'] = _ctid ?? '';
      request.fields['address'] = _addressCtrl.text.trim();
      request.fields['hname'] = _hnameCtrl.text.trim();
      request.fields['hphone'] = _hphoneCtrl.text.trim();
      request.fields['hemail'] = _hemailCtrl.text.trim();
      request.fields['hweb'] = _hwebCtrl.text.trim();
      request.fields['no_rooms'] = _noRoomsCtrl.text.trim();
      request.fields['tariff_range'] = _tariffRangeCtrl.text.trim();
      request.fields['lmap'] = _lmapCtrl.text.trim();
      request.fields['pname'] = _pnameCtrl.text.trim();
      request.fields['pphone'] = _pphoneCtrl.text.trim();
      request.fields['pemail'] = _pemailCtrl.text.trim();
      request.fields['pdob'] = _pdobCtrl.text.trim();
      request.fields['pand'] = _anniversaryCtrl.text.trim();
      request.fields['member_status'] = _selectedMemberStatus ?? 'Active';
      request.fields['vlink'] = _vlinkCtrl.text.trim();
      request.fields['remarks'] = _remarksCtrl.text.trim();
      request.fields['mtype'] = _membershipType ?? 'Life';

      if (_mpFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('mp', _mpFile!.path),
        );
      }
      if (_pp1File != null) {
        request.files.add(
          await http.MultipartFile.fromPath('pp1', _pp1File!.path),
        );
      }
      if (_pp2File != null) {
        request.files.add(
          await http.MultipartFile.fromPath('pp2', _pp2File!.path),
        );
      }
      if (_pp3File != null) {
        request.files.add(
          await http.MultipartFile.fromPath('pp3', _pp3File!.path),
        );
      }
      if (_pp4File != null) {
        request.files.add(
          await http.MultipartFile.fromPath('pp4', _pp4File!.path),
        );
      }

      var streamedResponse = await request.send().timeout(
        Duration(seconds: 30),
      );
      var response = await http.Response.fromStream(streamedResponse);

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        try {
          var jsonResponse = json.decode(response.body);
          if (jsonResponse['success'] == true ||
              jsonResponse['status'] == 'success') {
            _showSuccessSnackbar(
              jsonResponse['message'] ?? 'Member added successfully!',
            );
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Color(0xFF006837),
                      size: 32,
                    ),
                    SizedBox(width: 12),
                    Text('Success!'),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Member has been added successfully!'),
                    SizedBox(height: 12),
                    if (jsonResponse['data'] != null) ...[
                      Text(
                        'Member ID: ${jsonResponse['data']['member_id'] ?? 'N/A'}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Email: ${_pemailCtrl.text}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _clearForm();
                    },
                    child: Text(
                      'Add Another',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF006837),
                    ),
                    child: Text('Done', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          } else {
            _showErrorSnackbar(
              jsonResponse['message'] ?? 'Failed to add member',
            );
          }
        } catch (e) {
          _showErrorSnackbar('Invalid response from server');
        }
      } else {
        _showErrorSnackbar('Server error: ${response.statusCode}');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackbar('Network error: Please check your connection');
    }
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _addressCtrl.clear();
    _hnameCtrl.clear();
    _hphoneCtrl.clear();
    _hemailCtrl.clear();
    _hwebCtrl.clear();
    _noRoomsCtrl.text = '1';
    _tariffRangeCtrl.text = '1';
    _lmapCtrl.clear();
    _pnameCtrl.clear();
    _pphoneCtrl.clear();
    _pemailCtrl.clear();
    _pdobCtrl.clear();
    _anniversaryCtrl.clear();
    _vlinkCtrl.clear();
    _remarksCtrl.clear();

    setState(() {
      _prcat = null;
      _prtype = null;
      _dtid = null;
      _ctid = null;
      _selectedMemberStatus = null;
      _membershipType = null;
      _memberTypes = [];
      _cities = [];
      _mpFile = null;
      _pp1File = null;
      _pp2File = null;
      _pp3File = null;
      _pp4File = null;
    });
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF006837),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 4),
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
            // Header with Logo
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
                    SizedBox(width: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        height: 45,
                        width: 45,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Add Member',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 53),
                  ],
                ),
              ),
            ),

            // Loading Indicator or Form
            if (_isLoading)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: Color(0xFF006837),
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Adding member...',
                        style: TextStyle(
                          color: Color(0xFF006837),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildDropdown(
                          label: 'Member Category',
                          value: _prcat,
                          items: _categories,
                          onChanged: (val) {
                            setState(() {
                              _prcat = val;
                              _prtype = null;
                            });
                            _loadPropertyTypesForCategory(val);
                          },
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildDropdown(
                          label: 'Member Type',
                          value: _prtype,
                          items: _memberTypes,
                          onChanged: _memberTypes.isEmpty
                              ? null
                              : (val) => setState(() => _prtype = val),
                          isRequired: true,
                          isDisabled: _memberTypes.isEmpty,
                        ),
                        SizedBox(height: 16),
                        _buildDropdown(
                          label: 'District Name',
                          value: _dtid,
                          items: _districts,
                          onChanged: (val) {
                            setState(() {
                              _dtid = val;
                              _ctid = null;
                            });
                            _loadCitiesForDistrict(val);
                          },
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildDropdown(
                          label: 'City Name',
                          value: _ctid,
                          items: _cities,
                          onChanged: _cities.isEmpty
                              ? null
                              : (val) => setState(() => _ctid = val),
                          isRequired: true,
                          isDisabled: _cities.isEmpty,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _addressCtrl,
                          label: 'Address',
                          hint: 'Enter complete address',
                          maxLines: 2,
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _hnameCtrl,
                          label: 'Hotel Name',
                          hint: 'Enter hotel/business name',
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _hphoneCtrl,
                          label: 'Hotel Phone',
                          hint: 'Enter phone number',
                          keyboardType: TextInputType.phone,
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _hemailCtrl,
                          label: 'Hotel Email',
                          hint: 'Enter email',
                          keyboardType: TextInputType.emailAddress,
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _hwebCtrl,
                          label: 'Website',
                          hint: 'Enter website URL',
                          keyboardType: TextInputType.url,
                        ),
                        SizedBox(height: 16),
                        _buildNumberSpinnerField(
                          controller: _noRoomsCtrl,
                          label: 'No Rooms/Seats',
                          hint: '0',
                        ),
                        SizedBox(height: 16),
                        _buildNumberSpinnerField(
                          controller: _tariffRangeCtrl,
                          label: 'Tariff Range',
                          hint: '0',
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _lmapCtrl,
                          label: 'Location Map(Google Map Embeded)',
                          hint: 'Google Maps embed link',
                          maxLines: 3,
                        ),
                        SizedBox(height: 24),
                        Divider(thickness: 2, color: Colors.grey[300]),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _pnameCtrl,
                          label: 'Propritor/MD Name',
                          hint: 'Enter owner name',
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _pphoneCtrl,
                          label: 'Personal Phone',
                          hint: 'Enter phone',
                          keyboardType: TextInputType.phone,
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _pemailCtrl,
                          label: 'Personal Email',
                          hint: 'Enter email',
                          keyboardType: TextInputType.emailAddress,
                          isRequired: false,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _pdobCtrl,
                          label: 'Date Of Birth',
                          hint: 'dd-mm-yyyy',
                          keyboardType: TextInputType.datetime,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _anniversaryCtrl,
                          label: 'Aniversory Date',
                          hint: 'dd-mm-yyyy',
                          keyboardType: TextInputType.datetime,
                        ),
                        SizedBox(height: 16),
                        _buildDropdown(
                          label: 'Member Status',
                          value: _selectedMemberStatus,
                          items: _memberStatus,
                          onChanged: (val) =>
                              setState(() => _selectedMemberStatus = val),
                          isRequired: true,
                        ),
                        SizedBox(height: 24),
                        _buildFilePickerButton(
                          'Member Photo1',
                          'mp',
                          _mpFile,
                          isRequired: true,
                        ),
                        SizedBox(height: 12),
                        _buildFilePickerButton(
                          'Property Photo1',
                          'pp1',
                          _pp1File,
                        ),
                        SizedBox(height: 12),
                        _buildFilePickerButton(
                          'Property Photo2',
                          'pp2',
                          _pp2File,
                        ),
                        SizedBox(height: 12),
                        _buildFilePickerButton(
                          'Property Photo3',
                          'pp3',
                          _pp3File,
                        ),
                        SizedBox(height: 12),
                        _buildFilePickerButton(
                          'Property Photo4',
                          'pp4',
                          _pp4File,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _vlinkCtrl,
                          label: 'Video Link',
                          hint: 'Enter video URL',
                          keyboardType: TextInputType.url,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _remarksCtrl,
                          label: 'Remarks',
                          hint: 'Enter any remarks',
                          maxLines: 3,
                        ),
                        SizedBox(height: 16),
                        _buildDropdown(
                          label: 'Membership Type',
                          value: _membershipType,
                          items: _membershipTypes,
                          onChanged: (val) =>
                              setState(() => _membershipType = val),
                          isRequired: true,
                        ),
                        SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF006837),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                          ),
                          child: const Text(
                            'Add Member',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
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
    bool isPassword = false,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: isPassword ? 1 : maxLines,
          obscureText: isPassword,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2.5),
            ),
          ),
          validator: isRequired
              ? (val) {
                  if (val == null || val.isEmpty)
                    return 'This field is required';
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<Map<String, String>> items,
    required Function(String?)? onChanged,
    bool isRequired = false,
    bool isDisabled = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2.5),
            ),
          ),
          hint: Text(
            isDisabled && items.isEmpty
                ? 'Select ${label == "Member Type" ? "Category" : "District"} first'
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
          validator: isRequired
              ? (val) => val == null ? 'This field is required' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildFilePickerButton(
    String label,
    String fileType,
    File? file, {
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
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
                          : 'No file chosen',
                      style: TextStyle(
                        color: file != null
                            ? Colors.black87
                            : Colors.grey.shade600,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (file != null)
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
        if (file != null) ...[
          SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              file,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _hnameCtrl.dispose();
    _hphoneCtrl.dispose();
    _hemailCtrl.dispose();
    _hwebCtrl.dispose();
    _noRoomsCtrl.dispose();
    _tariffRangeCtrl.dispose();
    _lmapCtrl.dispose();
    _pnameCtrl.dispose();
    _pphoneCtrl.dispose();
    _pemailCtrl.dispose();
    _pdobCtrl.dispose();
    _anniversaryCtrl.dispose();
    _vlinkCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }
}
