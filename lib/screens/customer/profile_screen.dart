// lib/screens/customer/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({super.key});
  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  bool _editing = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().currentUser;
    _nameCtrl.text = user?.name ?? '';
    _phoneCtrl.text = user?.phone ?? '';
    _addressCtrl.text = user?.address ?? '';
  }

  Future<void> _save() async {
    final error = await context.read<AuthProvider>().updateProfile(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error ?? 'Profile updated!'),
      backgroundColor:
          error != null ? Colors.red.shade700 : Colors.green.shade600,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final initial = (user?.name.isNotEmpty == true)
        ? user!.name[0].toUpperCase()
        : '?';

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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MY PROFILE',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3,
                        ),
                      ),
                      // Decorative subtitle with lines
                      Row(
                        children: [
                          Container(
                              width: 16, height: 1, color: const Color(0xFFD4AF37)),
                          const SizedBox(width: 6),
                          const Text(
                            'NETRAM MOLCHAND & SONS',
                            style: TextStyle(
                              fontSize: 8,
                              color: Color(0xFFD4AF37),
                              letterSpacing: 2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                              width: 16, height: 1, color: const Color(0xFFD4AF37)),
                        ],
                      ),
                    ],
                  ),
                  // Edit button
                  GestureDetector(
                    onTap: () => setState(() => _editing = !_editing),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 1.5),
                        color: const Color(0xFFD4AF37).withOpacity(0.1),
                      ),
                      child: Icon(
                        _editing ? Icons.close : Icons.edit_outlined,
                        color: const Color(0xFFD4AF37),
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── DOUBLE RING AVATAR ──
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFD4AF37).withOpacity(0.3),
                        width: 1),
                  ),
                ),
                // Inner ring with gradient
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: const Color(0xFFD4AF37), width: 2),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFA00000), Color(0xFF5A0000)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 30,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                // Star badge
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFD4AF37),
                      border: Border.all(color: const Color(0xFF7D0000), width: 2),
                    ),
                    child: const Icon(Icons.star_rounded,
                        color: Color(0xFF7D0000), size: 10),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Text(
              user?.name ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              user?.email ?? '',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 10),

            // VALUED MEMBER badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                    color: const Color(0xFFD4AF37).withOpacity(0.4)),
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFFD4AF37).withOpacity(0.08),
              ),
              child: const Text(
                '✦   VALUED MEMBER   ✦',
                style: TextStyle(
                  fontSize: 8,
                  color: Color(0xFFD4AF37),
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── CREAM BODY ──
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF7F4EF),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(26),
                    topRight: Radius.circular(26),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: _editing ? _buildEditForm() : _buildInfoView(user),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Edit Profile', sub: 'Update your details'),
        const SizedBox(height: 20),

        _buildField('Full Name', _nameCtrl, Icons.person_outline),
        const SizedBox(height: 14),
        _buildField('Phone', _phoneCtrl, Icons.phone_outlined,
            keyboard: TextInputType.phone),
        const SizedBox(height: 14),
        _buildField('Delivery Address', _addressCtrl,
            Icons.location_on_outlined,
            maxLines: 3),
        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D0000),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13)),
              elevation: 0,
            ),
            child: const Text(
              'SAVE CHANGES',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoView(user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
            title: 'Personal Information', sub: 'Your account details'),
        const SizedBox(height: 16),

        _InfoTile(value: user?.name ?? '', label: 'FULL NAME', icon: Icons.person_outline),
        _InfoTile(value: user?.phone ?? 'Not set', label: 'PHONE NUMBER', icon: Icons.phone_outlined),
        _InfoTile(value: user?.email ?? '', label: 'EMAIL ADDRESS', icon: Icons.email_outlined),
        _InfoTile(
          value: user?.address ?? 'Not set',
          label: 'DELIVERY ADDRESS',
          icon: Icons.location_on_outlined,
          muted: (user?.address == null || user!.address!.isEmpty),
        ),

        const SizedBox(height: 24),

        // Gold divider
        Row(
          children: [
            Expanded(child: Divider(color: Colors.brown.shade100)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('✦',
                  style: TextStyle(
                      color: const Color(0xFFD4AF37).withOpacity(0.7),
                      fontSize: 13)),
            ),
            Expanded(child: Divider(color: Colors.brown.shade100)),
          ],
        ),

        const SizedBox(height: 24),

        // Logout
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout, color: Color(0xFF7D0000), size: 18),
            label: const Text(
              'LOG OUT',
              style: TextStyle(
                color: Color(0xFF7D0000),
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 2,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF7D0000), width: 1.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13)),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Footer
        Column(
          children: [
            const Center(
              child: Text('✦',
                  style:
                      TextStyle(color: Color(0xFFD4AF37), fontSize: 13)),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'NETRAM MOLCHAND & SONS',
                style: TextStyle(
                  color: Colors.brown.shade200,
                  fontSize: 8,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Center(
              child: Text(
                'Est. 1854 · Purveyors of Fine Sweets',
                style: TextStyle(
                    color: Colors.brown.shade200,
                    fontSize: 9,
                    letterSpacing: 0.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: const Color(0xFF7D0000), size: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE8E0D5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFFE8E0D5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: Color(0xFF7D0000), width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String sub;
  const _SectionHeader({required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 3,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF7D0000),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D1B14),
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final bool muted;
  const _InfoTile({
    required this.value,
    required this.label,
    required this.icon,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFEDE8E0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF7D0000).withOpacity(0.07),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: const Color(0xFF7D0000), size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade400,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? 'Not set' : value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: muted ? FontWeight.w400 : FontWeight.w600,
                    color: muted
                        ? Colors.grey.shade400
                        : const Color(0xFF2D1B14),
                    fontStyle:
                        muted ? FontStyle.italic : FontStyle.normal,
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