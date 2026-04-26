import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Imports
import '../emergency/emergencies_screen.dart'; 
import '../community/community_screen.dart'; 
import 'package:rescue_app/screens/settings_screen.dart'; 
import 'package:rescue_app/screens/profile_screen.dart'; 
import 'package:rescue_app/screens/report_emergency_screen.dart'; // අලුතින් හදපු screen එක
import '../../services/database_service.dart'; 

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeContent(),
    const EmergenciesScreen(),
    const CommunityScreen(),
    const ProfileScreen(), // මෙතන ProfileScreen එකට කෙලින්ම යන්න පුළුවන්
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFFFF3B30),
          unselectedItemColor: Colors.black38,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 11),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.error_outline), activeIcon: Icon(Icons.error_rounded), label: "SOS"),
            BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people_rounded), label: "Community"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  GoogleMapController? mapController;
  LatLng _currentPosition = const LatLng(6.9271, 79.8612);

  // SOS Function
  Future<void> _sendSOS() async {
    User? user = _auth.currentUser;
    if (user == null) return;
    try {
      await _firestore.collection('emergency_reports').add({
        'userId': user.uid,
        'category': 'SOS Alert',
        'location': GeoPoint(_currentPosition.latitude, _currentPosition.longitude),
        'reportedAt': FieldValue.serverTimestamp(),
        'status': 'Active',
        'description': 'Emergency SOS triggered from Home Screen',
      });
      _showSnackBar("SOS Alert Sent Successfully!", Colors.green);
    } catch (e) {
      _showSnackBar("Error: $e", Colors.red);
    }
  }

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) return;
    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
    });
    mapController?.animateCamera(CameraUpdate.newLatLngZoom(_currentPosition, 15));
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: GoogleFonts.poppins()), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    User? currentUser = _auth.currentUser;

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                  },
                  child: StreamBuilder<DocumentSnapshot>(
                    stream: currentUser != null ? _dbService.streamUser(currentUser.uid) : null,
                    builder: (context, snapshot) {
                      String? profileImageUrl;
                      if (snapshot.hasData && snapshot.data!.exists) {
                        var userData = snapshot.data!.data() as Map<String, dynamic>;
                        profileImageUrl = userData['profilePic'];
                      }
                      return CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFFF2F2F7),
                        backgroundImage: (profileImageUrl != null && profileImageUrl.isNotEmpty)
                            ? NetworkImage(profileImageUrl)
                            : null,
                        child: (profileImageUrl == null || profileImageUrl.isEmpty)
                            ? const Icon(Icons.person, color: Colors.black26)
                            : null,
                      );
                    },
                  ),
                ),
                Text("Rescue", style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                const SizedBox(width: 48),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          Text("Help is just a\nclick away!", 
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w800, height: 1.1),
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2),
          
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(color: Colors.black54, fontSize: 15),
              children: const [
                TextSpan(text: "Click "),
                TextSpan(text: "SOS button ", style: TextStyle(color: Color(0xFFFF3B30), fontWeight: FontWeight.bold)),
                TextSpan(text: "to call the help."),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // SOS Button
          GestureDetector(
            onTap: _sendSOS,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 240, height: 240,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFFF3B30).withOpacity(0.1)),
                ).animate(onPlay: (c) => c.repeat()).scale(duration: 2.seconds, begin: const Offset(1, 1), end: const Offset(1.3, 1.3)).fadeOut(),
                
                Container(
                  width: 180, height: 180,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Color(0xFFFF3B30), Color(0xFFD30000)], begin: Alignment.topLeft),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, 10))],
                  ),
                  child: Center(
                    child: Text("SOS", style: GoogleFonts.poppins(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 50),
          
          // Emergency Categories Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Report Emergency", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.8,
                  children: [
                    _buildCatItem("Accident", Icons.car_crash_rounded),
                    _buildCatItem("Fire", Icons.local_fire_department_rounded),
                    _buildCatItem("Flood", Icons.water_damage_rounded),
                    _buildCatItem("Quake", Icons.vibration_rounded),
                    _buildCatItem("Robbery", Icons.security_rounded),
                    _buildCatItem("Assault", Icons.front_hand_rounded),
                    _buildCatItem("Medical", Icons.medical_services_rounded),
                    _buildCatItem("Other", Icons.more_horiz_rounded),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Map Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Your Current Location", style: GoogleFonts.poppins(color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 15),
                Container(
                  height: 160,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.black12)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(target: _currentPosition, zoom: 14),
                      onMapCreated: (c) => mapController = c,
                      myLocationEnabled: true,
                      zoomControlsEnabled: false,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _getCurrentLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF3B30),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: Text("Update Location", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // === Updated Category Item with Navigation ===
  Widget _buildCatItem(String label, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReportEmergencyScreen(category: label),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)],
            ),
            child: Icon(icon, color: Colors.black87, size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}