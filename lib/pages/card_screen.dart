// ignore_for_file: unused_import, use_build_context_synchronously, prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CardScreen extends StatefulWidget {
  const CardScreen({super.key});

  @override
  State<CardScreen> createState() => _CardScreenState();
}

class _CardScreenState extends State<CardScreen> {
  String userName = '';
  String midNumber = '';
  String idNumber = '';
  String qrCodeUrl = '';
  String certificateUrl = '';
  String userPhotoUrl = '';
  bool isLoading = true;
  bool isDownloading = false;

  final GlobalKey _frontCardKey = GlobalKey();
  final GlobalKey _backCardKey = GlobalKey();

  static const String photoBaseUrl = 'https://apha.in/aap/images/';

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('user_pname') ?? 'N/A';
      midNumber = prefs.getString('user_mid') ?? 'N/A';
      idNumber = prefs.getString('user_idcard') ?? 'N/A';
      qrCodeUrl = prefs.getString('user_qrcode') ?? '';
      certificateUrl = prefs.getString('user_certificate') ?? '';

      String? savedPhotoUrl = prefs.getString('user_photo_url');
      if (savedPhotoUrl != null && savedPhotoUrl.isNotEmpty) {
        userPhotoUrl = savedPhotoUrl;
        print('✅ Loaded photo URL from SharedPreferences: $userPhotoUrl');
      } else {
        String? savedFileName = prefs.getString('user_photo_filename');
        if (savedFileName != null && savedFileName.isNotEmpty) {
          userPhotoUrl = photoBaseUrl + Uri.encodeComponent(savedFileName);
          print('✅ Built photo URL from filename: $userPhotoUrl');
        } else {
          final mpValue = prefs.getString('user_mp') ?? '';
          if (mpValue.isNotEmpty) {
            if (mpValue.startsWith('http')) {
              userPhotoUrl = mpValue;
            } else {
              userPhotoUrl = photoBaseUrl + Uri.encodeComponent(mpValue);
            }
            print('✅ Built photo URL from user_mp: $userPhotoUrl');
          }
        }
      }
    });

    await _fetchMemberPhoto();

    setState(() {
      isLoading = false;
    });

    print('==================== CARD SCREEN DATA ====================');
    print('User Name: $userName');
    print('MID Number: $midNumber');
    print('ID Card Number: $idNumber');
    print('QR Code URL: $qrCodeUrl');
    print('User Photo URL: $userPhotoUrl');
    print('=========================================================');
  }

  Future<void> _fetchMemberPhoto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final propertyId =
          prefs.getString('property_id') ?? prefs.getString('user_id') ?? '';

      if (propertyId.isEmpty) {
        print('⚠️ No property_id found for photo fetch');
        return;
      }

      print('🔍 Fetching photo with property_id: $propertyId');

      final response = await http
          .get(
            Uri.parse(
              'https://apha.in/api/profile_view_api.php?property_id=$propertyId',
            ),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success' && data['data'] != null) {
          final memberData = data['data'];
          String? photoUrl = memberData['mp']?.toString().trim();

          if (photoUrl != null && photoUrl.isNotEmpty) {
            print('📸 Got photo from API: $photoUrl');

            String finalPhotoUrl;

            if (photoUrl.startsWith('https://') ||
                photoUrl.startsWith('http://')) {
              finalPhotoUrl = photoUrl;
            } else {
              String filename = photoUrl.split('/').last;
              finalPhotoUrl = photoBaseUrl + Uri.encodeComponent(filename);
              await prefs.setString('user_photo_filename', filename);
            }

            setState(() {
              userPhotoUrl = finalPhotoUrl;
            });

            await prefs.setString('user_photo_url', finalPhotoUrl);
            print('✅ Updated photo URL: $finalPhotoUrl');
          }
        }
      }
    } catch (e) {
      print('❌ Error fetching photo: $e');
    }
  }

  Future<void> _openIDCard(String filePath) async {
    try {
      print('📂 Opening ID Card: $filePath');

      if (Platform.isAndroid) {
        final result = await OpenFile.open(filePath, type: 'application/pdf');
        print('Open result: ${result.message}');

        if (result.type != ResultType.done) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Opening file... ${result.message}'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } else {
        final result = await OpenFile.open(filePath);
        print('Open result: ${result.message}');
      }
    } catch (e) {
      print('❌ Error opening file: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please open the file from Downloads folder'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> downloadCard() async {
    setState(() {
      isDownloading = true;
    });

    try {
      print('📸 Capturing BOTH ID cards as images...');

      await Future.delayed(const Duration(milliseconds: 1200));

      RenderRepaintBoundary frontBoundary =
          _frontCardKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;

      ui.Image frontImage = await frontBoundary.toImage(pixelRatio: 5.0);
      ByteData? frontByteData = await frontImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List frontPngBytes = frontByteData!.buffer.asUint8List();

      print(
        '✅ Front Card captured: ${frontImage.width}x${frontImage.height} pixels',
      );

      RenderRepaintBoundary backBoundary =
          _backCardKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;

      ui.Image backImage = await backBoundary.toImage(pixelRatio: 5.0);
      ByteData? backByteData = await backImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List backPngBytes = backByteData!.buffer.asUint8List();

      print(
        '✅ Back Card captured: ${backImage.width}x${backImage.height} pixels',
      );

      print('📄 Creating PDF document with FRONT and BACK cards...');
      final pdf = pw.Document();

      final frontCardWidth = frontImage.width.toDouble();
      final frontCardHeight = frontImage.height.toDouble();
      final backCardWidth = backImage.width.toDouble();
      final backCardHeight = backImage.height.toDouble();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(
            frontCardWidth,
            frontCardHeight,
            marginAll: 0,
          ),
          margin: pw.EdgeInsets.zero,
          build: (context) {
            return pw.Image(pw.MemoryImage(frontPngBytes), fit: pw.BoxFit.fill);
          },
        ),
      );

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(
            backCardWidth,
            backCardHeight,
            marginAll: 0,
          ),
          margin: pw.EdgeInsets.zero,
          build: (context) {
            return pw.Image(pw.MemoryImage(backPngBytes), fit: pw.BoxFit.fill);
          },
        ),
      );

      print('✅ PDF created with 2 PAGES (Front + Back)');

      final pdfBytes = await pdf.save();
      final fileName = 'APHA_IDCard_$midNumber.pdf';

      if (Platform.isAndroid) {
        const downloadsPath = '/storage/emulated/0/Download';
        try {
          final directory = Directory(downloadsPath);

          if (!await directory.exists()) {
            print('📁 Creating Downloads directory...');
            await directory.create(recursive: true);
          }

          final filePath = '$downloadsPath/$fileName';
          final file = File(filePath);

          print('💾 Saving ID Card to: $filePath');
          await file.writeAsBytes(pdfBytes);
          print('✅ ID Card saved successfully with FRONT + BACK!');

          setState(() {
            isDownloading = false;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: const [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'ID Card (Front & Back) downloaded successfully!',
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFF006837),
                duration: const Duration(seconds: 3),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );

            Future.delayed(const Duration(milliseconds: 300), () {
              _openIDCard(filePath);
            });
          }
        } catch (e) {
          print('⚠️ Direct save failed: $e');

          setState(() {
            isDownloading = false;
          });

          await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => pdfBytes,
            name: fileName,
          );
        }
      } else {
        setState(() {
          isDownloading = false;
        });

        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdfBytes,
          name: fileName,
        );
      }

      print('✅ PDF process completed: $fileName');
    } catch (e, stackTrace) {
      setState(() {
        isDownloading = false;
      });

      print('❌ Download Error: $e');
      print('StackTrace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Widget _buildUserPhoto() {
    return Container(
      width: 85,
      height: 85,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        color: Colors.grey[100],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: userPhotoUrl.isNotEmpty
            ? Image.network(
                userPhotoUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    print('✅ ID Card photo loaded successfully!');
                    return child;
                  }
                  return Container(
                    color: Colors.grey[100],
                    child: Center(
                      child: SizedBox(
                        width: 25,
                        height: 25,
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                          color: const Color(0xFF006837),
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  print('🔴 ID Card photo load error: $error');
                  print('🔴 Photo URL: $userPhotoUrl');
                  return Container(
                    color: Colors.grey[100],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.person, size: 40, color: Color(0xFF757575)),
                        SizedBox(height: 4),
                        Text(
                          'No Photo',
                          style: TextStyle(
                            fontSize: 8,
                            color: Color(0xFF757575),
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              )
            : Container(
                color: Colors.grey[100],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.person, size: 40, color: Color(0xFF9E9E9E)),
                    SizedBox(height: 4),
                    Text(
                      'No Photo',
                      style: TextStyle(
                        fontSize: 8,
                        color: Color(0xFF9E9E9E),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCardFront() {
    return RepaintBoundary(
      key: _frontCardKey,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/frontcard.jpg', fit: BoxFit.cover),

            Positioned(
              left: 0,
              right: 0,
              bottom: 15,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildUserPhoto(),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            userName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              letterSpacing: 0.3,
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'MID: ',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF555555),
                                ),
                              ),
                              Text(
                                midNumber,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'ID: ',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF555555),
                                ),
                              ),
                              Text(
                                idNumber,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 15),

                    // ✅ QR Code - Proper size with grey shadow background
                    Container(
                      width: 85,
                      height: 85,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: const Color.fromARGB(
                              255,
                              153,
                              144,
                              144,
                            ).withOpacity(0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: qrCodeUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                qrCodeUrl.startsWith('http')
                                    ? qrCodeUrl
                                    : 'https://apha.in/$qrCodeUrl',
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: SizedBox(
                                          width: 25,
                                          height: 25,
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
                                            color: const Color(0xFF006837),
                                          ),
                                        ),
                                      );
                                    },
                                errorBuilder: (context, error, stackTrace) {
                                  return const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.qr_code_2,
                                        size: 61,
                                        color: Color(0xFF757575),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'QR',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Color.fromARGB(
                                            255,
                                            99,
                                            91,
                                            91,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.qr_code_2,
                                  size: 35,
                                  color: Color(0xFF9E9E9E),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'No QR',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardBack() {
    return RepaintBoundary(
      key: _backCardKey,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset('assets/images/backcard.jpg', fit: BoxFit.cover),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF006837), Color(0xFF004d28)],
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                Image.asset(
                  'assets/images/logo.jpg',
                  height: 32,
                  width: 32,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Member ID Card',
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ],
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        Text(
                          userName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF004d28),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        AspectRatio(
                          aspectRatio: 1.586,
                          child: _buildCardFront(),
                        ),

                        const SizedBox(height: 20),

                        AspectRatio(
                          aspectRatio: 1.586,
                          child: _buildCardBack(),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isDownloading ? null : downloadCard,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006837),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 2,
                        ),
                        icon: isDownloading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.download),
                        label: Text(
                          isDownloading ? 'Downloading...' : 'Download ID Card',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
