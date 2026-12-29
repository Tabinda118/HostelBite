import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/screens/auth/login_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:hostel_bite/repositories/auth_repository.dart';
import 'package:hostel_bite/screens/customer/customer_home_screen.dart';
import 'package:hostel_bite/screens/chef/chef_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // 2.5 seconds ke baad Login Screen open hogi
    Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      _checkLoginStatus();
    });
  }


  Future<void> _checkLoginStatus() async {
    try {
      final user = await FirebaseAuth.instance.authStateChanges().first;

      if (!mounted) return;

      if (user == null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
        );
        return;
      }

      final role = await AuthRepository().getUserRole(user.uid);

      if (!mounted) return;

      if (role == 'chef') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const ChefDashboardScreen(),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const CustomerHomeScreen(),
          ),
        );
      }
    } catch (e) {
      debugPrint('SPLASH ERROR: $e');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to verify your account. Please check your internet connection and try again.',
          ),
        ),
      );
    }
  }








  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.4),
            radius: 1.4,
            colors: [
              Color(0xFFFFE5D5),
              Color(0xFFFFF9F2),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main Content
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Food Logo
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFE67E45),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE67E45)
                                  .withOpacity(0.15),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(
                            'assets/images/logoimg.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.restaurant,
                                size: 55,
                                color: Color(0xFFE67E45),
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Brand Name
                      Text(
                        'HostelBite',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4A3025),
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '& Tiffin Share',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFE67E45),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Tagline
                      Text(
                        'Homemade Food, Made with Love.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF8C8C8C),
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Loading Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildDot(),
                          const SizedBox(width: 8),
                          _buildDot(),
                          const SizedBox(width: 8),
                          _buildDot(),
                        ],
                      ),
                      const SizedBox(height: 20),

                      TextButton(
                        onPressed: _checkLoginStatus,
                        child: const Text(
                          'Retry',
                          style: TextStyle(
                            color: Color(0xFFE67E45),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),

              // Footer
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Made with ❤ in Lahore',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF8C8C8C),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Loading Dot
  Widget _buildDot() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 1.0),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.9 + (value * 0.1),
            child: child,
          ),
        );
      },
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Color(0xFFE67E45),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
