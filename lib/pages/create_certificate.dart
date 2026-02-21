// ignore_for_file: prefer_const_constructors, unused_local_variable

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CreateCertificateScreen extends StatefulWidget {
  final String mid;
  final String memberName;

  const CreateCertificateScreen({
    super.key,
    required this.mid,
    required this.memberName,
  });

  @override
  State<CreateCertificateScreen> createState() =>
      _CreateCertificateScreenState();
}

class _CreateCertificateScreenState extends State<CreateCertificateScreen> {
  String userName = '';
  String userMid = '';
  String hotelName = '';
  String renewedDate = '';
  String validTill = '';
  String ryear = '';
  String certificateId = '';
  String certificateUrl = '';

  bool isLoading = true;
  bool hasGenerated = false;
  bool isGenerating = false;
  String? generatedFilePath;

  final GlobalKey _certificateKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadMemberData();
  }

  Future<void> _loadMemberData() async {
    try {
      print('==================== LOADING MEMBER DATA ====================');
      print('📌 MID: ${widget.mid}');
      print('📌 Member Name: ${widget.memberName}');

      setState(() {
        userMid = '';
        userName = '';
        hotelName = '';
        ryear = '';
        renewedDate = '';
        validTill = '';
        isLoading = false;
      });

      print('✅ Data Loaded - Ready for generation');
    } catch (e) {
      print('❌ Error loading member data: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _generateCertificateAPI() async {
    if (hasGenerated) {
      print('⚠️ Certificate already generated');
      _showCertificateOptionsSheet();
      return;
    }

    setState(() {
      isGenerating = true;
    });

    try {
      print('🔄 Generating certificate for MID: ${widget.mid}');

      final apiMid = widget.mid;
      final apiRyear = '2025-26';
      final apiRenewed = '01-04-2025';
      final apiValid = '31-03-2026';

      final apiUrl =
          'https://apha.in/api/create_certificate.php?mid=$apiMid&ryear=$apiRyear&renewed=$apiRenewed&valid=$apiValid&force=1';

      print('🌐 API URL: $apiUrl');

      final response = await http.get(Uri.parse(apiUrl));

      print('📡 Response Status: ${response.statusCode}');
      print('📡 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'success') {
          final certId = data['data']['certificate']?.toString().trim() ?? '';

          // ✅ Try multiple possible field names for hotel
          String apiHotelName = '';
          if (data['data']['hname'] != null) {
            apiHotelName = data['data']['hname'].toString().trim();
          } else if (data['data']['hotel_name'] != null) {
            apiHotelName = data['data']['hotel_name'].toString().trim();
          } else if (data['member'] != null &&
              data['member']['hname'] != null) {
            apiHotelName = data['member']['hname'].toString().trim();
          }

          // Remove trailing 'u' if exists
          if (apiHotelName.endsWith('u') && apiHotelName.length > 1) {
            apiHotelName = apiHotelName.substring(0, apiHotelName.length - 1);
          }

          setState(() {
            certificateId = certId;
            certificateUrl =
                'https://apha.in/api/view_certificate.php?mid=$apiMid';
            userName = widget.memberName;
            userMid = widget.mid;
            hotelName = apiHotelName;
            ryear = apiRyear;
            renewedDate = apiRenewed;
            validTill = apiValid;
            hasGenerated = true;
            isGenerating = false;
          });

          print('✅ Certificate Generated: $certificateId');
          print('🏨 Hotel Name: $hotelName');
          print('🔗 Certificate URL: $certificateUrl');
          print('📋 Full API Response: ${json.encode(data)}');
          print('📋 Full Data Keys: ${data.keys.toList()}');
          print('📋 Data[data] Keys: ${data['data']?.keys.toList()}');

          _showCertificateOptionsSheet();
        } else {
          setState(() {
            isGenerating = false;
          });
          throw Exception(data['message'] ?? 'Certificate generation failed');
        }
      } else {
        setState(() {
          isGenerating = false;
        });
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error generating certificate: $e');

      setState(() {
        isGenerating = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to generate certificate: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showCertificateOptionsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'Certificate Generated! 🎉',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF006837),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Certificate ID: $certificateId',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _downloadCertificatePDF();
                },
                icon: const Icon(Icons.download, size: 20),
                label: const Text(
                  'Download PDF',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF006837),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadCertificatePDF() async {
    try {
      print('📸 Capturing certificate as image...');
      await Future.delayed(const Duration(milliseconds: 100));

      RenderRepaintBoundary boundary =
          _certificateKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      print('✅ Certificate captured: ${pngBytes.length} bytes');

      print('📄 Creating PDF document...');
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: pw.EdgeInsets.zero,
          build: (context) {
            return pw.Center(
              child: pw.Image(pw.MemoryImage(pngBytes), fit: pw.BoxFit.contain),
            );
          },
        ),
      );

      final pdfBytes = await pdf.save();
      final fileName = 'Certificate_${userMid}_$certificateId.pdf';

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

          print('💾 Saving PDF to: $filePath');
          await file.writeAsBytes(pdfBytes);
          print('✅ PDF saved successfully!');

          setState(() {
            generatedFilePath = filePath;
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
                        'Certificate downloaded successfully!',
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
              _openCertificate(filePath);
            });
          }
        } catch (e) {
          print('⚠️ Direct save failed: $e');

          await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => pdfBytes,
            name: fileName,
          );
        }
      } else {
        await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdfBytes,
          name: fileName,
        );
      }
    } catch (e, stackTrace) {
      print('❌ ERROR downloading certificate:');
      print('Error: $e');
      print('StackTrace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Download failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _openCertificate(String filePath) async {
    try {
      print('📂 Opening file: $filePath');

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
          SnackBar(
            content: Text('Please open the file from Downloads folder'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006837),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Generate Certificate',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                isLoading = true;
                hasGenerated = false;
                isGenerating = false;
                generatedFilePath = null;
                certificateId = '';
                certificateUrl = '';
                userName = '';
                userMid = '';
                hotelName = '';
                ryear = '';
                renewedDate = '';
                validTill = '';
              });
              _loadMemberData();
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF006837)),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const SizedBox(height: 32),

                          const Text(
                            'A.P. Hotels Association',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Professional Excellence in Hotel Maintenance',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                            ),
                          ),
                          const SizedBox(height: 32),

                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  child: Text(
                                    hasGenerated
                                        ? 'Certificate of Membership'
                                        : 'Certificate Preview',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: hasGenerated
                                          ? Color(0xFF006837)
                                          : Color(0xFFFF9800),
                                    ),
                                  ),
                                ),

                                Container(
                                  margin: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 15,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Stack(
                                      children: [
                                        Opacity(
                                          opacity: isGenerating ? 0 : 1,
                                          child: RepaintBoundary(
                                            key: _certificateKey,
                                            child: Stack(
                                              children: [
                                                Image.asset(
                                                  'assets/images/create_certificate.png',
                                                  fit: BoxFit.contain,
                                                  width: double.infinity,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Container(
                                                      height: 400,
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[200],
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                      ),
                                                      child: const Center(
                                                        child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .workspace_premium,
                                                              size: 80,
                                                              color: Color(
                                                                0xFFFF9800,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              height: 16,
                                                            ),
                                                            Text(
                                                              'Certificate Template',
                                                              style: TextStyle(
                                                                fontSize: 20,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: Color(
                                                                  0xFF666666,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),

                                                if (hasGenerated)
                                                  Positioned.fill(
                                                    child: LayoutBuilder(
                                                      builder: (context, constraints) {
                                                        final width =
                                                            constraints
                                                                .maxWidth;
                                                        final height =
                                                            constraints
                                                                .maxHeight;

                                                        return Stack(
                                                          children: [
                                                            Positioned(
                                                              top:
                                                                  height *
                                                                  0.635,
                                                              left:
                                                                  width * 0.225,
                                                              right:
                                                                  width * 0.40,
                                                              child: Text(
                                                                userName,
                                                                maxLines: 1,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: TextStyle(
                                                                  fontSize:
                                                                      width *
                                                                      0.0265,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: const Color(
                                                                    0xFF000000,
                                                                  ),
                                                                  letterSpacing:
                                                                      0.8,
                                                                ),
                                                              ),
                                                            ),

                                                            if (hotelName
                                                                .isNotEmpty)
                                                              Positioned(
                                                                top:
                                                                    height *
                                                                    0.680,
                                                                left:
                                                                    width *
                                                                    0.305,
                                                                right:
                                                                    width *
                                                                    0.40,
                                                                child: Text(
                                                                  hotelName,
                                                                  maxLines: 1,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        width *
                                                                        0.0245,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: const Color(
                                                                      0xFF000000,
                                                                    ),
                                                                    letterSpacing:
                                                                        0.7,
                                                                  ),
                                                                ),
                                                              ),

                                                            Positioned(
                                                              top:
                                                                  height * 0.13,
                                                              right:
                                                                  width * 0.122,
                                                              child: Text(
                                                                userMid,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: TextStyle(
                                                                  fontSize:
                                                                      width *
                                                                      0.02,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                  color: const Color(
                                                                    0xFF000000,
                                                                  ),
                                                                  letterSpacing:
                                                                      1.0,
                                                                ),
                                                              ),
                                                            ),

                                                            Positioned(
                                                              top:
                                                                  height *
                                                                  0.740,
                                                              left:
                                                                  width * 0.595,
                                                              child: Text(
                                                                validTill,
                                                                style: TextStyle(
                                                                  fontSize:
                                                                      width *
                                                                      0.0225,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color: const Color(
                                                                    0xFF000000,
                                                                  ),
                                                                  letterSpacing:
                                                                      0.6,
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),

                                        if (isGenerating)
                                          Positioned.fill(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.95,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Center(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    const CircularProgressIndicator(
                                                      color: Color(0xFF006837),
                                                      strokeWidth: 3,
                                                    ),
                                                    const SizedBox(height: 20),
                                                    const Text(
                                                      'Generating Certificate...',
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Color(
                                                          0xFF006837,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      'Please wait',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.grey[600],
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

                                const SizedBox(height: 16),
                              ],
                            ),
                          ),

                          const SizedBox(height: 120),
                        ],
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7F0DD),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isGenerating
                            ? null
                            : _generateCertificateAPI,
                        icon: Icon(
                          hasGenerated ? Icons.check_circle : Icons.create,
                          size: 20,
                        ),
                        label: Text(
                          hasGenerated
                              ? 'Certificate Generated ✓'
                              : isGenerating
                              ? 'Generating...'
                              : 'Generate Certificate',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006837),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[400],
                          disabledForegroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 2,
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
