import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DatabaseService _dbService = DatabaseService();
  final user = FirebaseAuth.instance.currentUser;

  void _showEditNameDialog(String currentName) {
    TextEditingController _nameController = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Name"),
        content: TextField(controller: _nameController),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (user != null) {
                await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
                  'name': _nameController.text,
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        // User UID එක තියෙනවා නම් විතරක් stream එක වැඩ කරනවා
        stream: user != null 
            ? FirebaseFirestore.instance.collection('users').doc(user!.uid).snapshots()
            : null,
        builder: (context, snapshot) {
          // 1. Loading වෙලාවෙදී පෙන්වන UI එක
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // 2. දත්ත නැතිනම් හෝ Error එකක් ආවොත් (අර රතු Screen එක එන තැන)
          if (!snapshot.hasData || snapshot.data == null || !snapshot.data!.exists) {
            return const Center(child: Text("ප්‍රොෆයිල් දත්ත සොයාගත නොහැක."));
          }

          // 3. ආරක්ෂිතව දත්ත ටික Map එකකට ගැනීම
          final userData = snapshot.data!.data() as Map<String, dynamic>?;
          
          if (userData == null) {
            return const Center(child: Text("දත්ත හිස්ව පවතී."));
          }

          String name = userData['name'] ?? "User Name";
          String? profilePic = userData['profilePic'];

          return Column(
            children: [
              const SizedBox(height: 20),
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: profilePic != null ? NetworkImage(profilePic) : null,
                      child: profilePic == null ? const Icon(Icons.person, size: 50) : null,
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: GestureDetector(
                        onTap: () {
                          if (user != null) _dbService.uploadProfilePicture(user!.uid);
                        },
                        child: const CircleAvatar(
                          radius: 18, backgroundColor: Colors.white,
                          child: Icon(Icons.camera_alt_outlined, size: 18, color: Colors.blue),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.edit, size: 18, color: Colors.grey),
                    onPressed: () => _showEditNameDialog(name),
                  )
                ],
              ),
              const SizedBox(height: 30),
              
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white, 
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ]
                ),
                child: Column(
                  children: [
                    _buildProfileItem(Icons.phone_outlined, "Phone Number", userData['phone'] ?? "+94 123 456 678"),
                    _buildProfileItem(Icons.email_outlined, "E-mail", user?.email ?? "nilesh@gmail.com"),
                    _buildProfileItem(Icons.location_on_outlined, "Address", userData['address'] ?? "Galle Road, Colombo"),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: ElevatedButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("Log out", style: TextStyle(color: Colors.redAccent, fontSize: 18)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, String subTitle) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      subtitle: Text(subTitle, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
    );
  }
}