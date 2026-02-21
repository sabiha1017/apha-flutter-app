// ignore_for_file: use_super_parameters, curly_braces_in_flow_control_structures, unused_field

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({Key? key}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _hnameCtrl = TextEditingController();
  final TextEditingController _hphoneCtrl = TextEditingController();
  final TextEditingController _hemailCtrl = TextEditingController();
  final TextEditingController _hwebCtrl = TextEditingController();
  final TextEditingController _lmapCtrl = TextEditingController();
  final TextEditingController _pnameCtrl = TextEditingController();
  final TextEditingController _pphoneCtrl = TextEditingController();
  final TextEditingController _pemailCtrl = TextEditingController();
  final TextEditingController _pdobCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  final TextEditingController _nrsCtrl = TextEditingController();
  final TextEditingController _ntariffCtrl = TextEditingController();

  String? _prcat;
  String? _prtype;
  String? _dtid;
  String? _ctid;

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

  List<Map<String, String>> _cities = [];
  File? _mpFile;
  File? _pp1File;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _hnameCtrl.dispose();
    _hphoneCtrl.dispose();
    _hemailCtrl.dispose();
    _hwebCtrl.dispose();
    _lmapCtrl.dispose();
    _pnameCtrl.dispose();
    _pphoneCtrl.dispose();
    _pemailCtrl.dispose();
    _pdobCtrl.dispose();
    _passwordCtrl.dispose();
    _nrsCtrl.dispose();
    _ntariffCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();

    String? savedPrCat = prefs.getString('signup_prcat');
    String? savedPrType = prefs.getString('signup_prtype');
    String? savedDtId = prefs.getString('signup_dtid');
    String? savedCtId = prefs.getString('signup_ctid');

    _addressCtrl.text = prefs.getString('signup_address') ?? '';
    _hnameCtrl.text = prefs.getString('signup_hname') ?? '';
    _hphoneCtrl.text = prefs.getString('signup_hphone') ?? '';
    _hemailCtrl.text = prefs.getString('signup_hemail') ?? '';
    _hwebCtrl.text = prefs.getString('signup_hweb') ?? '';
    _lmapCtrl.text = prefs.getString('signup_lmap') ?? '';
    _pnameCtrl.text = prefs.getString('signup_pname') ?? '';
    _pphoneCtrl.text = prefs.getString('signup_pphone') ?? '';
    _pemailCtrl.text = prefs.getString('signup_pemail') ?? '';
    _pdobCtrl.text = prefs.getString('signup_pdob') ?? '';
    _nrsCtrl.text = prefs.getString('signup_nrs') ?? '';
    _ntariffCtrl.text = prefs.getString('signup_ntariff') ?? '';

    final mpPath = prefs.getString('signup_mp_path');
    final pp1Path = prefs.getString('signup_pp1_path');

    if (mpPath != null && mpPath.isNotEmpty) {
      final file = File(mpPath);
      if (file.existsSync()) _mpFile = file;
    }
    if (pp1Path != null && pp1Path.isNotEmpty) {
      final file = File(pp1Path);
      if (file.existsSync()) _pp1File = file;
    }

    // Load cities first if district is selected
    if (savedDtId != null && savedDtId.isNotEmpty) {
      _loadCitiesForDistrict(savedDtId);
    }

    setState(() {
      _prcat = (savedPrCat != null && savedPrCat.isNotEmpty)
          ? savedPrCat
          : null;

      // Only set prtype if prcat exists and the property type is valid for that category
      if (_prcat != null && savedPrType != null && savedPrType.isNotEmpty) {
        final availableTypes = _propertyTypes[_prcat] ?? [];
        if (availableTypes.any((type) => type['id'] == savedPrType)) {
          _prtype = savedPrType;
        } else {
          _prtype = null;
        }
      } else {
        _prtype = null;
      }

      _dtid = (savedDtId != null && savedDtId.isNotEmpty) ? savedDtId : null;

      // Only set ctid if it exists in the loaded cities
      if (savedCtId != null &&
          savedCtId.isNotEmpty &&
          _cities.any((city) => city['id'] == savedCtId)) {
        _ctid = savedCtId;
      } else {
        _ctid = null;
      }
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('signup_prcat', _prcat ?? '');
    await prefs.setString('signup_prtype', _prtype ?? '');
    await prefs.setString('signup_dtid', _dtid ?? '');
    await prefs.setString('signup_ctid', _ctid ?? '');
    await prefs.setString('signup_nrs', _nrsCtrl.text);
    await prefs.setString('signup_ntariff', _ntariffCtrl.text);

    await prefs.setString('signup_address', _addressCtrl.text);
    await prefs.setString('signup_hname', _hnameCtrl.text);
    await prefs.setString('signup_hphone', _hphoneCtrl.text);
    await prefs.setString('signup_hemail', _hemailCtrl.text);
    await prefs.setString('signup_hweb', _hwebCtrl.text);
    await prefs.setString('signup_lmap', _lmapCtrl.text);
    await prefs.setString('signup_pname', _pnameCtrl.text);
    await prefs.setString('signup_pphone', _pphoneCtrl.text);
    await prefs.setString('signup_pemail', _pemailCtrl.text);
    await prefs.setString('signup_pdob', _pdobCtrl.text);

    await prefs.setString('signup_mp_path', _mpFile?.path ?? '');
    await prefs.setString('signup_pp1_path', _pp1File?.path ?? '');
  }

  Future<void> _clearSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = [
      'signup_prcat',
      'signup_prtype',
      'signup_dtid',
      'signup_ctid',
      'signup_nrs',
      'signup_ntariff',
      'signup_address',
      'signup_hname',
      'signup_hphone',
      'signup_hemail',
      'signup_hweb',
      'signup_lmap',
      'signup_pname',
      'signup_pphone',
      'signup_pemail',
      'signup_pdob',
      'signup_mp_path',
      'signup_pp1_path',
    ];

    for (var key in keys) {
      await prefs.remove(key);
    }
  }

  void _loadCitiesForDistrict(String? districtId) {
    if (districtId == null) {
      setState(() {
        _cities = [];
        _ctid = null;
      });
      return;
    }

    final Map<String, List<Map<String, String>>> districtCities = {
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

    setState(() {
      _cities = districtCities[districtId] ?? [];
      if (_ctid != null && !_cities.any((city) => city['id'] == _ctid)) {
        _ctid = null;
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF006837),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _pdobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
      });
      await _saveData();
    }
  }

  Future<void> _pickFile(String fileType) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        switch (fileType) {
          case 'mp':
            _mpFile = File(result.files.single.path!);
            break;
          case 'pp1':
            _pp1File = File(result.files.single.path!);
            break;
        }
      });
      await _saveData();
    }
  }

  Future<void> _submitForm() async {
    if (_prcat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Member Category'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_prtype == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Property Type'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_dtid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select District'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_ctid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select City'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_mpFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload Member Photo'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields correctly'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await _saveData();

    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://apha.in/api/signup_api.php'),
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
      request.fields['nrs'] = _nrsCtrl.text.trim();
      request.fields['ntariff'] = _ntariffCtrl.text.trim();
      request.fields['lmap'] = _lmapCtrl.text.trim();
      request.fields['pname'] = _pnameCtrl.text.trim();
      request.fields['pphone'] = _pphoneCtrl.text.trim();
      request.fields['pemail'] = _pemailCtrl.text.trim();
      request.fields['pdob'] = _pdobCtrl.text.trim();
      request.fields['password'] = _passwordCtrl.text.trim();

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

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );
      var response = await http.Response.fromStream(streamedResponse);

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          await _clearSavedData();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration successful!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(jsonResponse['message'] ?? 'Failed'),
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
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006837),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.jpg',
              height: 40,
              width: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            const Text(
              'Member Signup',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF006837)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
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
                        _saveData();
                      },
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    if (_prcat != null &&
                        _propertyTypes.containsKey(_prcat) &&
                        _propertyTypes[_prcat]!.isNotEmpty)
                      _buildDropdown(
                        label: 'Property Type',
                        value: _prtype,
                        items: _propertyTypes[_prcat]!,
                        onChanged: (val) {
                          setState(() => _prtype = val);
                          _saveData();
                        },
                        isRequired: true,
                      ),
                    if (_prcat != null &&
                        _propertyTypes.containsKey(_prcat) &&
                        _propertyTypes[_prcat]!.isNotEmpty)
                      const SizedBox(height: 22),
                    _buildDropdown(
                      label: 'District Name',
                      value: _dtid,
                      items: _districts,
                      onChanged: (val) {
                        setState(() {
                          _dtid = val;
                          _ctid = null;
                          _loadCitiesForDistrict(val);
                        });
                        _saveData();
                      },
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    _buildDropdown(
                      label: 'City Name',
                      value: _ctid,
                      items: _cities,
                      onChanged: (val) {
                        setState(() => _ctid = val);
                        _saveData();
                      },
                      isRequired: true,
                      enabled: _cities.isNotEmpty,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _addressCtrl,
                      label: 'Address',
                      hint: 'Enter complete address',
                      maxLines: 3,
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _hnameCtrl,
                      label: 'Hotel Name',
                      hint: 'Enter hotel name',
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _hphoneCtrl,
                      label: 'Hotel Phone',
                      hint: 'Enter hotel phone number',
                      keyboardType: TextInputType.phone,
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _hemailCtrl,
                      label: 'Hotel Email',
                      hint: 'Enter hotel email',
                      keyboardType: TextInputType.emailAddress,
                      isRequired: false,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _hwebCtrl,
                      label: 'Website',
                      hint: 'Enter website URL',
                      keyboardType: TextInputType.url,
                      isRequired: false,
                    ),
                    const SizedBox(height: 22),
                    _buildNumberField(
                      controller: _nrsCtrl,
                      label: 'No Rooms/Seats',
                      hint: 'Enter number of rooms',
                    ),
                    const SizedBox(height: 22),
                    _buildNumberField(
                      controller: _ntariffCtrl,
                      label: 'Tariff Range',
                      hint: 'Enter tariff amount',
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _lmapCtrl,
                      label: 'Location Map',
                      hint: 'Enter Google Maps embed code or link',
                      maxLines: 3,
                      isRequired: false,
                    ),
                    const SizedBox(height: 34),
                    _buildSectionHeader('Owner/Contact Person Information'),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _pnameCtrl,
                      label: 'Proprietor/MD Name',
                      hint: 'Enter owner name',
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _pphoneCtrl,
                      label: 'Personal Phone',
                      hint: 'Enter personal phone number',
                      keyboardType: TextInputType.phone,
                      isRequired: true,
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _pemailCtrl,
                      label: 'Personal Email',
                      hint: 'Enter personal email',
                      keyboardType: TextInputType.emailAddress,
                      isRequired: false,
                    ),
                    const SizedBox(height: 22),
                    _buildDateField(
                      controller: _pdobCtrl,
                      label: 'Date Of Birth',
                      hint: 'dd-mm-yyyy',
                      onTap: () => _selectDate(context),
                    ),
                    const SizedBox(height: 22),
                    _buildTextField(
                      controller: _passwordCtrl,
                      label: 'Password',
                      hint: 'Enter password (min 6 characters)',
                      isPassword: true,
                      isRequired: true,
                    ),
                    const SizedBox(height: 34),
                    _buildSectionHeader('Upload Photos'),
                    const SizedBox(height: 22),
                    _buildFilePickerButton(
                      'Member Photo *',
                      'mp',
                      _mpFile,
                      isRequired: true,
                    ),
                    const SizedBox(height: 18),
                    _buildFilePickerButton(
                      'Property Photo 1',
                      'pp1',
                      _pp1File,
                      isRequired: false,
                    ),
                    const SizedBox(height: 42),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006837),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: const Color(0xFF006837).withOpacity(0.4),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              'Submit Signup Request',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.6,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNumberField({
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
            color: Color(0xFF2C2C2C),
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 16),
          onChanged: (value) {
            _saveData();
            if (value.isNotEmpty) {
              int num = int.tryParse(value) ?? 0;
              if (num < 0) {
                controller.text = '0';
                controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: controller.text.length),
                );
              }
            }
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF006837), width: 2),
            ),
            suffixIcon: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    int current = int.tryParse(controller.text) ?? 0;
                    controller.text = (current + 1).toString();
                    controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.text.length),
                    );
                    _saveData();
                  },
                  child: const Icon(
                    Icons.keyboard_arrow_up,
                    size: 20,
                    color: Color(0xFF006837),
                  ),
                ),
                InkWell(
                  onTap: () {
                    int current = int.tryParse(controller.text) ?? 0;
                    if (current > 0) {
                      controller.text = (current - 1).toString();
                      controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: controller.text.length),
                      );
                      _saveData();
                    }
                  },
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 20,
                    color: Color(0xFF006837),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF006837).withOpacity(0.1),
            const Color(0xFF006837).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF006837).withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF006837),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF006837),
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2C2C2C),
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF006837).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.calendar_today,
                color: Color(0xFF006837),
                size: 22,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF006837), width: 2),
            ),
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
              color: Color(0xFF2C2C2C),
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red, fontSize: 17),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: isPassword ? 1 : maxLines,
          obscureText: isPassword && !_isPasswordVisible,
          style: const TextStyle(fontSize: 16),
          onChanged: (value) => _saveData(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: const Color(0xFF006837),
                      size: 22,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  )
                : null,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: maxLines > 1 ? 18 : 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF006837), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
          ),
          validator: isRequired
              ? (val) {
                  if (val == null || val.isEmpty)
                    return 'This field is required';
                  if (isPassword && val.length < 6)
                    return 'Password must be at least 6 characters';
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
    required Function(String?) onChanged,
    bool isRequired = false,
    bool enabled = true,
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
              color: Color(0xFF2C2C2C),
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red, fontSize: 17),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: value,
          style: const TextStyle(fontSize: 16, color: Colors.black87),
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade100,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF006837), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
          hint: Text(
            enabled && items.isNotEmpty
                ? 'Select $label'
                : 'Please select previous field',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 16),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Color(0xFF006837),
            size: 26,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item['id'],
              child: Text(item['name']!, style: const TextStyle(fontSize: 16)),
            );
          }).toList(),
          onChanged: enabled ? onChanged : null,
          validator: isRequired
              ? (val) => val == null ? 'Required' : null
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
              color: Color(0xFF2C2C2C),
            ),
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => _pickFile(fileType),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: file != null
                    ? const Color(0xFF006837)
                    : (isRequired ? Colors.red.shade300 : Colors.grey.shade300),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF006837).withOpacity(0.1),
                        const Color(0xFF006837).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                  child: const Icon(
                    Icons.cloud_upload_outlined,
                    color: Color(0xFF006837),
                    size: 24,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      file != null ? file.path.split('/').last : 'Choose file',
                      style: TextStyle(
                        color: file != null
                            ? const Color(0xFF2C2C2C)
                            : Colors.grey.shade500,
                        fontSize: 16,
                        fontWeight: file != null
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (file != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF006837),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isRequired && file == null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              'This field is required',
              style: TextStyle(
                color: Colors.red.shade700,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
