import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../auth/login_screen.dart'; // ඔයාගේ Login Screen path එක නිවැරදි කරගන්න

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // UI එකට අනුව Data set එක
  final List<Map<String, String>> _onboardingData = [
    {
      "title": "One App for\nEvery Emergency",
      "image": "assets/images/welcome_char.png", // Welcome.png රූපය මෙතනට දාන්න
    },
    {
      "title": "Your Safety\nOne Tap Away",
      "image": "assets/images/getting_start_char.png", // Getting Start.png රූපය මෙතනට දාන්න
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Gradient (Design එකේ තියෙන විදියට ලා පැහැති gradient එකක්)
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.7, -0.2),
                radius: 1.5,
                colors: [
                  const Color(0xFFFF3B30).withOpacity(0.15),
                  Colors.white,
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // App Logo/Name
                Text(
                  "Rescue",
                  style: GoogleFonts.montserrat(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemCount: _onboardingData.length,
                    itemBuilder: (context, index) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Character Image
                          Expanded(
                            child: Image.asset(
                              _onboardingData[index]["image"]!,
                              fit: BoxFit.contain,
                            ),
                          ),
                          
                          const SizedBox(height: 40),
                          
                          // Title with RichText for "Emergency" color change
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: _buildAnimatedTitle(_onboardingData[index]["title"]!),
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                  ),
                ),

                // Indicator & Buttons Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  child: Column(
                    children: [
                      // Page Indicator (Dots)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_onboardingData.length + 1, (index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 6,
                            width: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentPage == index 
                                  ? const Color(0xFFFF3B30) 
                                  : Colors.black12,
                            ),
                          );
                        }),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage < _onboardingData.length - 1) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOut,
                              );
                            } else {
                              // Getting Started logic
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD30000), // Dark Red from UI
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            "Continue",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Sign Up Link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don’t Have an Account? ",
                            style: GoogleFonts.poppins(color: Colors.black54, fontSize: 14),
                          ),
                          GestureDetector(
                            onTap: () {
                              // Navigate to Sign Up
                            },
                            child: Text(
                              "Sign Up",
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFFF3B30),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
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

  // Title එකේ "Emergency" කොටස විතරක් රතු කරන්න හදපු function එක
  Widget _buildAnimatedTitle(String fullText) {
    List<String> lines = fullText.split('\n');
    String lastLine = lines.last;
    
    return Column(
      children: [
        Text(
          lines.first,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.1,
            color: Colors.black,
          ),
        ),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: Colors.black,
            ),
            children: [
              if (lastLine.contains("Emergency")) ...[
                const TextSpan(text: "Every "),
                const TextSpan(
                  text: "Emergency",
                  style: TextStyle(color: Color(0xFFFF3B30)),
                ),
              ] else ...[
                TextSpan(text: lastLine),
              ]
            ],
          ),
        ),
      ],
    );
  }
}