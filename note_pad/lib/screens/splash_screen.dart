import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Setup Animation Controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // 2. Fade-in effect
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // 3. Subtle "Floating" effect (Slide up)
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    // Simulan ang animation
    _controller.forward();

    // 4. Navigation Timer
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 800),
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121826), // Ginawa nating consistent sa NoteCard mo
      body: Stack(
        children: [
          // BACKGROUND GLOWS (Updated positioning & colors)
          Positioned(
            top: -100,
            right: -50,
            child: _buildGlow(350, Colors.cyanAccent.withOpacity(0.12)), // Cyan glow para sa tech feel
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _buildGlow(300, Colors.indigoAccent.withOpacity(0.15)),
          ),

          // ANIMATED CENTER TEXT
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon placeholder para sa tech look
                    const Icon(
                      Icons.auto_awesome_outlined,
                      color: Colors.cyanAccent,
                      size: 40,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Notepad',
                      style: GoogleFonts.belanosima(
                        fontSize: 65,
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 2.0,
                        shadows: [
                          Shadow(
                            blurRadius: 20,
                            color: Colors.cyanAccent.withOpacity(0.3),
                            offset: const Offset(0, 0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Minimalist Loading Line
                    Container(
                      width: 100,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.cyanAccent.withOpacity(0.5),
                            Colors.transparent
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
        ),
      ),
    );
  }
}