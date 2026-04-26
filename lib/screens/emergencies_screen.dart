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
          title: Text(
            "Community",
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
                  Tab(text: "For You"),
                  Tab(text: "Others"),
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
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('emergency_reports')
          .orderBy('reportedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFFF3B30)));
        }

        var docs = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return isUserReport 
              ? data['userId'] == currentUserId 
              : data['userId'] != currentUserId;
        }).toList();

        if (docs.isEmpty) {
          return Center(child: Text("No reports yet.", style: GoogleFonts.poppins(color: Colors.black38)));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            var data = docs[index].data() as Map<String, dynamic>;
            DateTime dateTime = (data['reportedAt'] as Timestamp?)?.toDate() ?? DateTime.now();

            return _buildEmergencyCard(
              category: data['category'] ?? "Emergency",
              description: data['description'] ?? "",
              time: DateFormat('jm').format(dateTime),
              imageUrl: data['photoUrl'],
              status: data['status'] ?? "Active",
            );
          },
        );
      },
    );
  }

  Widget _buildEmergencyCard({
    required String category,
    required String description,
    required String time,
    String? imageUrl,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category, 
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status, 
                  style: GoogleFonts.poppins(color: const Color(0xFFFF3B30), fontWeight: FontWeight.bold, fontSize: 10)
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: GoogleFonts.poppins(color: Colors.black54, fontSize: 13),
          ),
          
          // Image Preview (පින්තූරයක් තිබේ නම් පමණක් පෙන්වයි)
          if (imageUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                imageUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
          ],

          const SizedBox(height: 12),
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