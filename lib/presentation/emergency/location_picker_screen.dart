import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LocationPickerScreen extends StatelessWidget {
  const LocationPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Map Placeholder (මෙතනට Google Map එක දාන්න පුළුවන්)
          Container(
            width: double.infinity, height: double.infinity,
            decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/map_sample.png'), fit: BoxFit.cover)), // asset එකක් නැත්නම් color එකක් දාන්න
            child: Center(child: Icon(Icons.map, size: 100, color: Colors.grey.withOpacity(0.5))),
          ),
          
          // Back Button
          Positioned(
            top: 50, left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => Navigator.pop(context)),
            ),
          ),

          // Center Marker
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFFC40000), borderRadius: BorderRadius.circular(12)),
                  child: Text("Choose Location", style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)),
                ),
                const Icon(Icons.location_on, color: Color(0xFFC40000), size: 45),
              ],
            ),
          ),

          // Submit Button
          Positioned(
            bottom: 40, left: 20, right: 20,
            child: SizedBox(
              width: double.infinity, height: 60,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, "R. José Ricardo, Arroios"),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC40000), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: Text("Submit", style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          )
        ],
      ),
    );
  }
}