// lib/screens/owner/owner_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class OwnerProfileScreen extends StatelessWidget {
  const OwnerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final initial = (user?.name.isNotEmpty == true)
        ? user!.name[0].toUpperCase()
        : 'O';

    return Scaffold(
      backgroundColor: const Color(0xFF7D0000),
      body: SafeArea(
        child: Column(
          children: [
            // ── HEADER ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OWNER PROFILE',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        'NETRAM MOLCHAND & SONS',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFFD4AF37),
                          letterSpacing: 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD4AF37), width: 1),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_rounded, color: Color(0xFFD4AF37), size: 14),
                        SizedBox(width: 4),
                        Text('Owner',
                            style: TextStyle(
                                color: Color(0xFFD4AF37),
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Avatar
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                color: Colors.white.withOpacity(0.15),
              ),
              child: Center(
                child: Text(initial,
                    style: const TextStyle(
                        fontSize: 30, color: Colors.white, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              user?.name ?? '',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              user?.email ?? '',
              style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12),
            ),
            const SizedBox(height: 16),

            // ── WHITE CONTENT ──
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Contact Information',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7D0000))),
                      const SizedBox(height: 12),

                      _InfoCard(value: user?.phone ?? '-', label: 'Phone Number', icon: Icons.phone_outlined),
                      _InfoCard(value: user?.email ?? '-', label: 'Email', icon: Icons.email_outlined),

                      const SizedBox(height: 20),

                      // Gold divider
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade200)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('✦',
                                style: TextStyle(
                                    color: const Color(0xFFD4AF37).withOpacity(0.6),
                                    fontSize: 12)),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade200)),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Owner Tips
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7D0000).withOpacity(0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFF7D0000).withOpacity(0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7D0000).withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.tips_and_updates_outlined,
                                      color: Color(0xFF7D0000), size: 16),
                                ),
                                const SizedBox(width: 10),
                                const Text('Owner Tips',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF7D0000),
                                        fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _Tip('Use Dashboard to monitor orders and revenue.'),
                            _Tip('Toggle product availability from the Products tab.'),
                            _Tip('Mark products as Today\'s Special from the toggle.'),
                            _Tip('Update stock quantities so customers see accurate info.'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Logout
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await context.read<AuthProvider>().logout();
                            if (!context.mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                              (_) => false,
                            );
                          },
                          icon: const Icon(Icons.logout, color: Color(0xFF7D0000), size: 20),
                          label: const Text('LOG OUT',
                              style: TextStyle(
                                  color: Color(0xFF7D0000),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  letterSpacing: 1)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF7D0000), width: 1.5),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Netram Molchand & Sons · Since 1854',
                          style: TextStyle(
                              color: Colors.grey.shade400, fontSize: 11, letterSpacing: 0.5),
                        ),
                      ),
                      const SizedBox(height: 8),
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
}

class _InfoCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const _InfoCard({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF7D0000).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF7D0000), size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 3),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D1B14),
                        fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  final String text;
  const _Tip(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('✦ ',
              style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10)),
          Expanded(
              child: Text(text,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600))),
        ],
      ),
    );
  }
}