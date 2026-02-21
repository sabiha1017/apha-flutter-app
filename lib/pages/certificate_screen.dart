// ignore_for_file: prefer_const_constructors, unused_local_variable

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';

class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  String userName = '';
  String userMid = '';
  String hotelName = ''; // ← Hotel name add chesanu
  String validTill = '';
  bool isLoading = true;
  bool isDownloading = false;
  bool hasDownloaded = false;
  final GlobalKey _certificateKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      userName = prefs.getString('user_name') ?? 'Member Name';
      userMid = prefs.getString('user_mid') ?? 'GT1001';
      hotelName =
          prefs.getString('user_hotel_name') ?? ''; // ← Hotel name load chesanu
      validTill = prefs.getString('user_valid_till') ?? 'N/A';
      isLoading = false;
    });
  }

  Future<void> _openCertificate(String filePath) async {
    try {
      if (Platform.isAndroid) {
        final result = await OpenFile.open(filePath, type: 'application/pdf');
        if (result.type != ResultType.done && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening file... ${result.message}'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        await OpenFile.open(filePath);
      }
    } catch (e) {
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

  Future<void> _downloadAndOpenCertificate() async {
    if (isDownloading || hasDownloaded) return;

    try {
      setState(() => isDownloading = true);

      await Future.delayed(const Duration(milliseconds: 100));

      RenderRepaintBoundary boundary =
          _certificateKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: pw.EdgeInsets.zero,
          build: (context) => pw.Center(
            child: pw.Image(pw.MemoryImage(pngBytes), fit: pw.BoxFit.contain),
          ),
        ),
      );

      final pdfBytes = await pdf.save();
      final fileName = 'Certificate_${userMid.replaceAll(' ', '_')}.pdf';

      if (Platform.isAndroid) {
        const downloadsPath = '/storage/emulated/0/Download';
        final directory = Directory(downloadsPath);
        if (!await directory.exists()) await directory.create(recursive: true);

        final filePath = '$downloadsPath/$fileName';
        final file = File(filePath);
        await file.writeAsBytes(pdfBytes);

        setState(() {
          isDownloading = false;
          hasDownloaded = true;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'Certificate downloaded successfully!',
                    style: TextStyle(fontSize: 15),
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

          Future.delayed(
            const Duration(milliseconds: 300),
            () => _openCertificate(filePath),
          );
        }
      } else {
        setState(() {
          isDownloading = false;
          hasDownloaded = true;
        });
        await Printing.layoutPdf(
          onLayout: (_) async => pdfBytes,
          name: fileName,
        );
      }
    } catch (e) {
      setState(() => isDownloading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed'),
            backgroundColor: Colors.red,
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
        title: Row(
          children: [
            Image.asset(
              'assets/images/logo.jpg',
              height: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            const Text(
              'Certificate',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                isLoading = true;
                hasDownloaded = false;
              });
              _loadUserData();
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
                          'Professional Excellence in Hotel Maintanence',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Certificate Container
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
                                child: const Text(
                                  'Certificate of Membership',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color.fromARGB(255, 9, 89, 11),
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
                                  child: RepaintBoundary(
                                    key: _certificateKey,
                                    child: Stack(
                                      children: [
                                        Image.asset(
                                          'assets/images/certificate.jpg',
                                          fit: BoxFit.contain,
                                          width: double.infinity,
                                          errorBuilder:
                                              (context, error, stackTrace) {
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
                                                        SizedBox(height: 16),
                                                        Text(
                                                          'Certificate Preview',
                                                          style: TextStyle(
                                                            fontSize: 20,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                        ),

                                        Positioned.fill(
                                          child: LayoutBuilder(
                                            builder: (context, constraints) {
                                              final width =
                                                  constraints.maxWidth;
                                              final height =
                                                  constraints.maxHeight;

                                              String certificateDate =
                                                  validTill.isNotEmpty
                                                  ? validTill
                                                  : '31-03-2024';

                                              return Stack(
                                                children: [
                                                  // Member Name (existing)
                                                  Positioned(
                                                    top: height * 0.638,
                                                    left: width * 0.259,
                                                    right: width * 0.40,
                                                    child: Text(
                                                      userName,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize:
                                                            width * 0.0265,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: const Color(
                                                          0xFF000000,
                                                        ),
                                                        letterSpacing: 0.8,
                                                      ),
                                                    ),
                                                  ),

                                                  // Hotel Name (NEW - name kinda line lo "of" pakka)
                                                  if (hotelName.isNotEmpty)
                                                    Positioned(
                                                      top:
                                                          height *
                                                          0.683, // name kinda line
                                                      left:
                                                          width *
                                                          0.305, // "of" word tarwata position
                                                      right: width * 0.40,
                                                      child: Text(
                                                        hotelName,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize:
                                                              width * 0.0245,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: const Color(
                                                            0xFF000000,
                                                          ),
                                                          letterSpacing: 0.7,
                                                        ),
                                                      ),
                                                    ),

                                                  // Member ID (existing)
                                                  Positioned(
                                                    top: height * 0.13,
                                                    right: width * 0.122,
                                                    child: Text(
                                                      userMid,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: TextStyle(
                                                        fontSize: width * 0.02,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: const Color(
                                                          0xFF000000,
                                                        ),
                                                        letterSpacing: 1.0,
                                                      ),
                                                    ),
                                                  ),

                                                  // Valid Till Date (existing)
                                                  Positioned(
                                                    top: height * 0.740,
                                                    left: width * 0.595,
                                                    child: Text(
                                                      certificateDate,
                                                      style: TextStyle(
                                                        fontSize:
                                                            width * 0.0225,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                          0xFF000000,
                                                        ),
                                                        letterSpacing: 0.6,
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
                              ),

                              const SizedBox(height: 16),
                            ],
                          ),
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),

                // Download Button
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
                        onPressed: (isDownloading || hasDownloaded)
                            ? null
                            : _downloadAndOpenCertificate,
                        icon: isDownloading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Icon(
                                hasDownloaded
                                    ? Icons.check_circle
                                    : Icons.download,
                                size: 20,
                              ),
                        label: Text(
                          isDownloading
                              ? 'Downloading...'
                              : hasDownloaded
                              ? 'Downloaded'
                              : 'Download Certificate',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006837),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[600],
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 3,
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
