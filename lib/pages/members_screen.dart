// ignore_for_file: use_super_parameters

import 'package:flutter/material.dart';

class MembersScreen extends StatelessWidget {
  final Map<String, dynamic> memberData;

  const MembersScreen({Key? key, required this.memberData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final memberPhoto = memberData['mp']?.toString() ?? '';
    final hasPhoto =
        memberPhoto.isNotEmpty && memberPhoto != 'null' && memberPhoto != '';

    return Scaffold(
      backgroundColor: const Color(0xFFD7F0DD),
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Row(
                  children: [
                    // Back Button
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    // Centered Logo and Title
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
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 50,
                                  height: 50,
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
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),

            // Profile Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Profile Photo Circle
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF006837).withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 80,
                        backgroundColor: Colors.white,
                        child: hasPhoto
                            ? ClipOval(
                                child: Image.network(
                                  memberPhoto,
                                  width: 150,
                                  height: 150,
                                  fit: BoxFit.cover,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Container(
                                          width: 150,
                                          height: 150,
                                          color: Colors.grey[200],
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              color: Color(0xFF006837),
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        );
                                      },
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 150,
                                      height: 150,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            const Color(
                                              0xFF006837,
                                            ).withOpacity(0.2),
                                            const Color(
                                              0xFF004d28,
                                            ).withOpacity(0.2),
                                          ],
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.person,
                                        size: 70,
                                        color: Color(0xFF006837),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      const Color(0xFF006837).withOpacity(0.2),
                                      const Color(0xFF004d28).withOpacity(0.2),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person,
                                  size: 70,
                                  color: Color(0xFF006837),
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Member Details Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _buildProfileDetailRow(
                              icon: Icons.person,
                              label: 'Person Name',
                              value:
                                  memberData['pname']?.toString().trim() ??
                                  'N/A',
                              iconColor: const Color(0xFF006837),
                            ),
                            const SizedBox(height: 12),
                            _buildProfileDetailRow(
                              icon: Icons.business,
                              label: 'Hotel Name',
                              value:
                                  memberData['hname']?.toString().trim() ??
                                  'N/A',
                              iconColor: const Color(0xFF006837),
                            ),
                            const SizedBox(height: 12),
                            _buildProfileDetailRow(
                              icon: Icons.phone,
                              label: 'Phone Number',
                              value:
                                  memberData['pphone']?.toString().trim() ??
                                  'N/A',
                              iconColor: const Color(0xFF006837),
                            ),
                            const SizedBox(height: 12),
                            _buildProfileDetailRow(
                              icon: Icons.location_on,
                              label: 'Address',
                              value:
                                  memberData['address']?.toString().trim() ??
                                  'N/A',
                              iconColor: const Color(0xFF006837),
                            ),
                            const SizedBox(height: 12),
                            _buildProfileDetailRow(
                              icon: Icons.workspace_premium,
                              label: 'Member Type',
                              value:
                                  memberData['mtype_text']?.toString() ??
                                  _getMemberTypeText(memberData['mtype']),
                              iconColor: const Color(0xFF006837),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF006837),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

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
}
