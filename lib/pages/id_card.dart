// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, use_super_parameters

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class IdCardPage extends StatefulWidget {
  final String mid;
  final String memberName;

  const IdCardPage({
    Key? key,
    required this.mid,
    required this.memberName,
    // ignore: avoid_unused_constructor_parameters
    required String memberId,
  }) : super(key: key);

  @override
  State<IdCardPage> createState() => _IdCardPageState();
}

class _IdCardPageState extends State<IdCardPage> {
  bool isGenerating = false;
  bool hasGenerated = false;
  String? errorMessage;

  // ID Card Data from API
  String? cardHolderName;
  String? cardMid;
  String? idCardNumber;
  String? renewalYear;
  String? validTill;
  String? renewedOn;
  String? memberPhoto;

  @override
  void initState() {
    super.initState();
  }

  // ✅ Generate ID Card - API Call (FIXED!)
  Future<void> _generateIdCard() async {
    if (widget.mid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('⚠️ Member ID is required'),
          backgroundColor: const Color.fromARGB(255, 255, 0, 0),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      isGenerating = true;
      errorMessage = null;
    });

    try {
      print('🔄 Generating ID Card for MID: ${widget.mid}');

      final apiUrl = 'https://apha.in/api/create_idcard.php?mid=${widget.mid}';
      print('🌐 API URL: $apiUrl');

      final response = await http.get(Uri.parse(apiUrl));

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          final cardData = data['data'];

          // ✅ FIXED: Get photo path from API response
          String? photoPath = cardData['mp']?.toString();
          String? photoUrl;

          print('🖼️ Raw Photo Path from API: $photoPath');

          if (photoPath != null && photoPath.isNotEmpty) {
            // Handle different photo path formats
            if (photoPath.startsWith('http://') ||
                photoPath.startsWith('https://')) {
              // Already full URL
              photoUrl = photoPath;
            } else if (photoPath.startsWith('apha.in/')) {
              // Direct URL with apha.in prefix - just add https://
              photoUrl = 'https://$photoPath';
            } else if (photoPath.startsWith('/')) {
              // Absolute path
              photoUrl = 'https://apha.in$photoPath';
            } else {
              // Relative path without apha.in
              photoUrl = 'https://apha.in/$photoPath';
            }

            print('✅ Final Photo URL: $photoUrl');
          }

          setState(() {
            cardHolderName = widget.memberName;
            cardMid = cardData['mid']?.toString() ?? widget.mid;
            idCardNumber = cardData['idcard']?.toString() ?? '';
            renewalYear = cardData['ryear']?.toString() ?? '';
            validTill = cardData['valid']?.toString() ?? 'N/A';
            renewedOn = cardData['renewed']?.toString() ?? '';
            memberPhoto = photoUrl; // ✅ Set photo URL
            hasGenerated = true;
            isGenerating = false;
          });

          print('✅ ID Card Generated Successfully');
          print('📋 Name: $cardHolderName');
          print('📋 MID: $cardMid');
          print('📋 ID Card Number: $idCardNumber');
          print('📋 Valid Till: $validTill');
          print('📋 Photo URL: $memberPhoto');

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('ID Card generated successfully!'),
                ],
              ),
              backgroundColor: Color(0xFF006837),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          throw Exception(data['message'] ?? 'ID Card generation failed');
        }
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error generating ID card: $e');

      setState(() {
        errorMessage = e.toString();
        isGenerating = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to generate ID card: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFD7F0DD),
      body: Column(
        children: [
          // ✅ Header
          SafeArea(
            bottom: false,
            child: Container(
              margin: EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF006837), Color(0xFF004d28)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF006837).withOpacity(0.4),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                    SizedBox(width: 12),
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
                            child: Icon(
                              Icons.business_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'APHA',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'ID Card',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // ✅ Front Card
                  Container(
                    margin: EdgeInsets.only(bottom: 24),
                    constraints: BoxConstraints(maxWidth: 400),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF006837).withOpacity(0.15),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          // Base template image
                          Image.asset(
                            'assets/images/frontcard.jpg',
                            width: double.infinity,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 220,
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.badge_outlined,
                                  size: 80,
                                  color: Colors.grey[400],
                                ),
                              );
                            },
                          ),

                          // ✅ Data Overlay
                          if (hasGenerated)
                            Positioned.fill(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final width = constraints.maxWidth;
                                  final height = constraints.maxHeight;

                                  return Stack(
                                    children: [
                                      // ✅ Member Photo (LEFT SIDE) - FIXED!
                                      if (memberPhoto != null &&
                                          memberPhoto!.isNotEmpty)
                                        Positioned(
                                          top: height * 0.38,
                                          left: width * 0.08,
                                          child: Container(
                                            width: width * 0.32,
                                            height: width * 0.32,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: Colors.black,
                                                width: 3.5,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                              child: Image.network(
                                                memberPhoto!,
                                                fit: BoxFit.cover,
                                                loadingBuilder: (context, child, loadingProgress) {
                                                  if (loadingProgress == null)
                                                    // ignore: curly_braces_in_flow_control_structures
                                                    return child;
                                                  return Container(
                                                    color: Colors.grey[300],
                                                    child: Center(
                                                      child: CircularProgressIndicator(
                                                        value:
                                                            loadingProgress
                                                                    .expectedTotalBytes !=
                                                                null
                                                            ? loadingProgress
                                                                      .cumulativeBytesLoaded /
                                                                  loadingProgress
                                                                      .expectedTotalBytes!
                                                            : null,
                                                        strokeWidth: 2,
                                                        color: Color(
                                                          0xFF006837,
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                errorBuilder:
                                                    (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      print(
                                                        '❌ Photo Load Error: $error',
                                                      );
                                                      print(
                                                        '❌ Photo URL: $memberPhoto',
                                                      );
                                                      return Container(
                                                        color: Colors.grey[300],
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons.person,
                                                              size: 40,
                                                              color: Colors
                                                                  .grey[600],
                                                            ),
                                                            SizedBox(height: 4),
                                                            Text(
                                                              'No Photo',
                                                              style: TextStyle(
                                                                fontSize: 8,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                              ),
                                            ),
                                          ),
                                        ),

                                      // Name (RIGHT SIDE)
                                      Positioned(
                                        top: height * 0.43,
                                        right: width * 0.08,
                                        left: width * 0.45,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Name ',
                                              style: TextStyle(
                                                fontSize: width * 0.032,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black87,
                                                shadows: [
                                                  Shadow(
                                                    color: Colors.white
                                                        .withOpacity(0.85),
                                                    blurRadius: 3,
                                                    offset: Offset(0, 0),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                cardHolderName ?? '',
                                                style: TextStyle(
                                                  fontSize: width * 0.032,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.black,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.white
                                                          .withOpacity(0.85),
                                                      blurRadius: 3,
                                                      offset: Offset(0, 0),
                                                    ),
                                                  ],
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // ID Card (RIGHT SIDE)
                                      Positioned(
                                        top: height * 0.56,
                                        right: width * 0.08,
                                        left: width * 0.45,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'ID Card ',
                                              style: TextStyle(
                                                fontSize: width * 0.032,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black87,
                                                shadows: [
                                                  Shadow(
                                                    color: Colors.white
                                                        .withOpacity(0.85),
                                                    blurRadius: 3,
                                                    offset: Offset(0, 0),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                idCardNumber ?? '',
                                                style: TextStyle(
                                                  fontSize: width * 0.032,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.black,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.white
                                                          .withOpacity(0.85),
                                                      blurRadius: 3,
                                                      offset: Offset(0, 0),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // MID (RIGHT SIDE)
                                      Positioned(
                                        top: height * 0.65,
                                        right: width * 0.08,
                                        left: width * 0.45,
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'MID ',
                                              style: TextStyle(
                                                fontSize: width * 0.032,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black87,
                                                shadows: [
                                                  Shadow(
                                                    color: Colors.white
                                                        .withOpacity(0.85),
                                                    blurRadius: 3,
                                                    offset: Offset(0, 0),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                cardMid ?? '',
                                                style: TextStyle(
                                                  fontSize: width * 0.032,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.black,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.white
                                                          .withOpacity(0.85),
                                                      blurRadius: 3,
                                                      offset: Offset(0, 0),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),

                          // Generating overlay
                          if (isGenerating)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.95),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                        color: Color(0xFF006837),
                                        strokeWidth: 3,
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Generating ID Card...',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF006837),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // ✅ Back Card
                  Container(
                    margin: EdgeInsets.only(bottom: 32),
                    constraints: BoxConstraints(maxWidth: 400),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF006837).withOpacity(0.15),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/backcard.jpg',
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 220,
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.badge_outlined,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // ✅ Generate Button
                  Container(
                    constraints: BoxConstraints(maxWidth: 400),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isGenerating ? null : _generateIdCard,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF006837),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[400],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              hasGenerated
                                  ? Icons.check_circle
                                  : Icons.add_card,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              hasGenerated
                                  ? 'ID Card Generated ✓'
                                  : 'Generate ID Card',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
