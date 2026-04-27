import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart'; // මෙතන error එක එන්නේ පියවර 1 නොකළොත් පමණි

class EmergenciesScreen extends StatefulWidget {
  const EmergenciesScreen({super.key});

  @override
  State<EmergenciesScreen> createState() => _EmergenciesScreenState();
}

class _EmergenciesScreenState extends State<EmergenciesScreen> {
  // දුරකථන අංක ලැයිස්තුව - කිසිම අංකයක් අඩු කර නැත
  final List<Map<String, String>> hotlines = [
    {"name": "Sri Lanka Police", "number": "119"},
    {"name": "Suwaseriya", "number": "1990"},
    {"name": "Fire & rescue", "number": "110"},
    {"name": "General Hospital", "number": "011-2691111"},
    {"name": "Army Head Quarter", "number": "011-2432682"},
    {"name": "Blood Bank", "number": "011-2695728"},
    {"name": "Red Cross", "number": "011-2672727"},
  ];

  // Call function එක
  Future<void> _makeCall(String number) async {
    // ඉරි සහ හිස්තැන් ඉවත් කර අංකය සකස් කිරීම
    final String cleanNumber = number.replaceAll('-', '').replaceAll(' ', '');
    final Uri url = Uri(scheme: 'tel', path: cleanNumber);
    
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("අමතන්න අපහසුයි: $number")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light background
      appBar: AppBar(
        title: Text(
          "Emergency Phone Numbers",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: hotlines.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hotlines[index]['number']!,
                  style: GoogleFonts.poppins(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFC40000),
                  ),
                ),
                Text(
                  hotlines[index]['name']!,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: 130,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () => _makeCall(hotlines[index]['number']!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC40000),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Call Now",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
      
      // Bottom Navigation Bar - Image එකේ විදියටම
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFC40000),
          unselectedItemColor: Colors.grey,
          currentIndex: 1, // SOS පටිත්ත select වී ඇති බව පෙන්වීමට
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.error), label: "SOS"),
            BottomNavigationBarItem(icon: Icon(Icons.group), label: "Community"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      ),
    );
  }
}