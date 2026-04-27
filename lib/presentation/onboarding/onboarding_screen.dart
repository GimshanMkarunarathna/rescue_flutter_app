import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rescue_app/presentation/auth/login_screen.dart'; // ඔයාගේ පවතින path එකට අනුව මෙය වෙනස් කරන්න
import 'package:rescue_app/presentation/auth/signup_screen.dart';   // ඔයාගේ පවතින path එකට අනුව මෙය වෙනස් කරන්න

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // UI එකට අනුව Screens 3 දත්ත
  final List<Map<String, String>> _onboardingData = [
    {
      "title": "One App for\nEvery Emergency",
      "subtitle": "Help is just a click away, anytime, anywhere. Your safety is our priority.",
      "image": "assets/images/welcome_char.png", // Welcome.png
    },
    {
      "title": "Your Safety\nOne Tap Away",
      "subtitle": "Quickly report incidents and get immediate help from authorities.",
      "image": "assets/images/getting_start_char.png", // Getting Start.png
    },
    {
      "title": "Community\nSafety Network",
      "subtitle": "Connect with others and keep your neighborhood safe through alerts.",
      "image": "assets/images/onboarding_char.png", // Onboarding.png
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Gradient Glow
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF3B30).withOpacity(0.08),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Logo
                Text(
                  "Rescue",
                  style: GoogleFonts.montserrat(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ).animate().fadeIn(),
                
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemCount: _onboardingData.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Illustration
                            Expanded(
                              child: Image.asset(
                                _onboardingData[index]["image"]!,
                                fit: BoxFit.contain,
                              ).animate(key: ValueKey(index)).scale(duration: 400.ms, curve: Curves.easeOutBack).fadeIn(),
                            ),
                            
                            const SizedBox(height: 40),
                            
                            // Highlighted Title
                            _buildStyledTitle(_onboardingData[index]["title"]!),
                            
                            const SizedBox(height: 15),
                            
                            // Subtitle
                            Text(
                              _onboardingData[index]["subtitle"]!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: Colors.black54,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ).animate().fadeIn(delay: 200.ms),
                            const SizedBox(height: 20),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Footer Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  child: Column(
                    children: [
                      // Page Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_onboardingData.length, (index) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: _currentPage == index ? 24 : 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: _currentPage == index 
                                  ? const Color(0xFFFF3B30) 
                                  : const Color(0xFFE0E0E0),
                            ),
                          );
                        }),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Primary Button (Continue / Get Started)
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage < _onboardingData.length - 1) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeInOutQuart,
                              );
                            } else {
                              // Register Screen එකට යන්න
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const SignUpScreen()),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF3B30),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            _currentPage == _onboardingData.length - 1 ? "GET STARTED" : "CONTINUE",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 25),
                      
                      // Bottom Link (Login)
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                          );
                        },
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(color: Colors.black54, fontSize: 14),
                            children: const [
                              TextSpan(text: "Already Have an Account? "),
                              TextSpan(
                                text: "Log In",
                                style: TextStyle(
                                  color: Color(0xFFFF3B30),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // අකුරු ලස්සන කරන function එක
  Widget _buildStyledTitle(String text) {
    List<String> words = text.split(' ');
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          height: 1.1,
          color: Colors.black,
        ),
        children: words.map((word) {
          // Highlight වචන රතු පාට කිරීම
          bool isRed = ["Emergency", "Tap", "Network", "Safety"].contains(word.replaceAll('\n', ''));
          return TextSpan(
            text: "$word ",
            style: TextStyle(color: isRed ? const Color(0xFFFF3B30) : Colors.black),
          );
        }).toList(),
      ),
    );
  }
}