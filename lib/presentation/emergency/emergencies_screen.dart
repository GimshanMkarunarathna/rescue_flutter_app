import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class EmergenciesScreen extends StatelessWidget {
  const EmergenciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          title: Text(
            "Emergencies",
            style: GoogleFonts.poppins(
              color: Colors.black, 
              fontWeight: FontWeight.bold, 
              fontSize: 24
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(80),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F7),
                borderRadius: BorderRadius.circular(30),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)
                  ],
                ),
                labelColor: const Color(0xFFFF3B30),
                unselectedLabelColor: Colors.black54,
                labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(text: "Reported By You"),
                  Tab(text: "Reported By Other"),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            EmergencyList(isUserReport: true),
            EmergencyList(isUserReport: false),
          ],
        ),
      ),
    );
  }
}

class EmergencyList extends StatelessWidget {
  final bool isUserReport;
  const EmergencyList({super.key, required this.isUserReport});

  @override
  Widget build(BuildContext context) {
    // වර්තමාන User ගේ ID එක ලබා ගැනීම
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      // සරල snapshot එකක් පමණක් ලබා ගනිමු (Index ප්‍රශ්න මගහරවා ගැනීමට)
      stream: FirebaseFirestore.instance.collection('emergency_reports').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}", style: GoogleFonts.poppins()));
        }
        
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFFF3B30))
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              "No reports available yet.",
              style: GoogleFonts.poppins(color: Colors.black38),
            ),
          );
        }

        // 1. මුලින්ම ලැබෙන දත්ත list එකක් ලෙස ගනිමු
        List<QueryDocumentSnapshot> docs = snapshot.data!.docs;

        // 2. Filter Logic (ඔයාගේ දත්තද නැද්ද යන්න මත)
        var filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final String? reportUserId = data['userId'];
          
          if (isUserReport) {
            return reportUserId == currentUserId;
          } else {
            return reportUserId != currentUserId;
          }
        }).toList();

        // 3. දැන් Sorting කරමු (අලුත්ම එක උඩට එන ලෙස - Descending)
        filteredDocs.sort((a, b) {
          var aData = a.data() as Map<String, dynamic>;
          var bData = b.data() as Map<String, dynamic>;
          
          Timestamp? aTime = aData['reportedAt'] as Timestamp?;
          Timestamp? bTime = bData['reportedAt'] as Timestamp?;
          
          if (aTime == null || bTime == null) return 0;
          return bTime.compareTo(aTime);
        });

        if (filteredDocs.isEmpty) {
          return Center(
            child: Text(
              isUserReport ? "You haven't reported anything yet." : "No reports from others.",
              style: GoogleFonts.poppins(color: Colors.black38),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            var report = filteredDocs[index];
            var data = report.data() as Map<String, dynamic>;
            
            // DateTime Format කිරීම
            DateTime dateTime = DateTime.now();
            if (data['reportedAt'] != null) {
              dateTime = (data['reportedAt'] as Timestamp).toDate();
            }

            return _buildEmergencyCard(
              location: data['category'] == 'SOS Alert' ? "Live Location" : "Galle Road, Colombo", 
              category: data['category'] ?? "Emergency",
              description: data['description'] ?? "Emergency reported from the app.",
              time: DateFormat('jm').format(dateTime),
            );
          },
        );
      },
    );
  }

  Widget _buildEmergencyCard({
    required String location,
    required String category,
    required String description,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03), 
            blurRadius: 15, 
            offset: const Offset(0, 8)
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Color(0xFFFF3B30)),
                  const SizedBox(width: 6),
                  Text(
                    location, 
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "Active", 
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFFF3B30), 
                    fontWeight: FontWeight.bold, 
                    fontSize: 10
                  )
                ),
              )
            ],
          ),
          const SizedBox(height: 14),
          Text(
            category, 
            style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.black)
          ),
          const SizedBox(height: 8),
          Text(
            description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(color: Colors.black54, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              time, 
              style: GoogleFonts.poppins(color: Colors.black26, fontSize: 11, fontWeight: FontWeight.w600)
            ),
          ),
        ],
      ),
    );
  }
}