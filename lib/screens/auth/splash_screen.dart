// lib/screens/auth/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/auth_provider.dart';
import '../customer/customer_home.dart';
import '../owner/owner_home.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 7));
    if (!mounted) return;

    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    await authProvider.loadCurrentUser();
    if (!mounted) return;

    if (authProvider.isOwner) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OwnerHome()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CustomerHome()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFF7D0000),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Stack(
            children: [
              // TEXT + LOGO - top center, shifted down
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // LOGO - top center above text
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.storefront_rounded,
                              color: Color(0xFFD4AF37),
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Decorative top line
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(width: 40, height: 1, color: const Color(0xFFD4AF37)),
                          const SizedBox(width: 8),
                          const Text('✦', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
                          const SizedBox(width: 8),
                          Container(width: 40, height: 1, color: const Color(0xFFD4AF37)),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Est. label
                      Text(
                        'EST. 1854',
                        style: TextStyle(
                          color: const Color(0xFFD4AF37).withValues(alpha: .85),
                          fontSize: 11,
                          letterSpacing: 5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Main title
                      const Text(
                        'NETRAM',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                          height: 1.1,
                        ),
                      ),
                      const Text(
                        'MOLCHAND',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                          height: 1.1,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Subtitle
                      const Text(
                        '& S O N S',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 8,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Decorative bottom divider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(width: 40, height: 1, color: const Color(0xFFD4AF37)),
                          const SizedBox(width: 8),
                          const Text('✦', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 12)),
                          const SizedBox(width: 8),
                          Container(width: 40, height: 1, color: const Color(0xFFD4AF37)),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Tagline
                      Text(
                        'Prayagraj\'s Finest Mithai Since Generations',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .65),
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // IMAGE - bottom left
              Align(
                alignment: Alignment.bottomLeft,
                child: Image.asset(
                  'assets/images/sp_nobg.png',
                  width: MediaQuery.of(context).size.width * 1.4,
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.bottomLeft,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.image_not_supported,
                      size: 80,
                      color: Colors.white70,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}