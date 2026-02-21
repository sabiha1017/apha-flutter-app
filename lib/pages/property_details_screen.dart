// ignore_for_file: use_super_parameters, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';

class PropertyDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> property;

  const PropertyDetailsScreen({Key? key, required this.property})
    : super(key: key);

  String _getMemberTypeText(dynamic mtype) {
    if (mtype == null) return 'Normal';
    switch (int.tryParse(mtype.toString()) ?? 0) {
      case 1:
        return 'Life Member';
      case 2:
        return 'Normal';
      default:
        return 'Normal';
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberPhoto = property['mp']?.toString() ?? '';
    final hasPhoto = memberPhoto.isNotEmpty && memberPhoto != 'null';

    return Scaffold(
      backgroundColor: Color(0xFFD7F0DD),
      appBar: AppBar(
        backgroundColor: Color(0xFF006837),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.jpg',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 38,
                    height: 38,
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
              'APHA',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 32),
            // Profile Photo Circle - Centered
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: Color(0xFF006837), width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: hasPhoto
                    ? Image.network(
                        memberPhoto,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Color(0xFF006837).withOpacity(0.1),
                            child: Icon(
                              Icons.person,
                              color: Color(0xFF006837),
                              size: 60,
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF006837),
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Color(0xFF006837).withOpacity(0.1),
                        child: Icon(
                          Icons.person,
                          color: Color(0xFF006837),
                          size: 60,
                        ),
                      ),
              ),
            ),

            SizedBox(height: 24),

            // Details Card
            Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'Person Name',
                      property['pname'] ?? 'N/A',
                      Icons.person,
                    ),
                    SizedBox(height: 16),
                    _buildDetailRow(
                      'Hotel Name',
                      property['hname'] ?? 'N/A',
                      Icons.business,
                    ),
                    SizedBox(height: 16),
                    _buildDetailRow(
                      'Phone Number',
                      property['pphone'] ?? 'N/A',
                      Icons.phone,
                    ),
                    SizedBox(height: 16),
                    _buildDetailRow(
                      'Address',
                      property['address'] ?? 'N/A',
                      Icons.location_on,
                    ),
                    SizedBox(height: 16),
                    _buildDetailRow(
                      'Member Status',
                      _getMemberTypeText(property['mtype']),
                      Icons.workspace_premium,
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

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color(0xFFD7F0DD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF006837),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF006837),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
