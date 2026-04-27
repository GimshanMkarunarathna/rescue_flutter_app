import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text.rich(
              TextSpan(
                style: GoogleFonts.poppins(
                  fontSize: 38, 
                  fontWeight: FontWeight.bold, 
                  color: Colors.black,
                ),
                children: const [
                  TextSpan(text: "Help ", style: TextStyle(color: Color(0xFFC40000))),
                  TextSpan(text: "is\nOn the Way"),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 50),
            
            // Icon එක නිවැරදි කර ඇත. Icons.life_preserver වෙනුවට Icons.support_agent 
            // හෝ Icons.medical_services වැනි එකක් භාවිතා කළ හැක.
            const Icon(
              Icons.support, // මෙය standard icon එකකි
              size: 150, 
              color: Color(0xFFFF8A80),
            ),
            
            const SizedBox(height: 30),
            Text(
              "Rescue", 
              style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 80),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: SizedBox(
                width: double.infinity, 
                height: 60,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC40000), 
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    "Return to home", 
                    style: GoogleFonts.poppins(
                      color: Colors.white, 
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            
            // Bottom Navigation Bar එක (UI එකේ පෙනුම සම්පූර්ණ කිරීමට)
            const SizedBox(height: 20),
          ],
        ),
      ),
      
      // පින්තූරයේ තිබුණු විදියටම Bottom Bar එක ඇතුළත් කළා
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFC40000),
        unselectedItemColor: Colors.grey,
        currentIndex: 1,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.error_outline), label: "SOS"),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), label: "Community"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
    );
  }
}