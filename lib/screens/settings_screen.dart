import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profile_screen.dart'; // Profile එකට යන්න මේක අනිවාර්යයි

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Toggle buttons වල values
  bool isDarkMode = true;
  bool isNotificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                "Profile Settings",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                ),
              ),
            ),
            
            // Settings Card එක
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 1. Profile Navigation
                  _buildSettingsItem(
                    icon: Icons.person_search_outlined,
                    title: "Profile",
                    subtitle: "Update your profile",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ProfileScreen()),
                      );
                    },
                  ),
                  
                  // 2. Interface Switch
                  _buildSwitchItem(
                    icon: Icons.wb_sunny_outlined,
                    title: "Interface",
                    subtitle: "Morning / Evening",
                    value: isDarkMode,
                    onChanged: (val) {
                      setState(() => isDarkMode = val);
                    },
                  ),
                  
                  // 3. Notification Switch
                  _buildSwitchItem(
                    icon: Icons.notifications_none_outlined,
                    title: "Receive notifications",
                    subtitle: "Get alerts on your registered email.",
                    value: isNotificationsEnabled,
                    onChanged: (val) {
                      setState(() => isNotificationsEnabled = val);
                    },
                  ),
                  
                  // 4. Other Items
                  _buildSettingsItem(
                    icon: Icons.language_outlined,
                    title: "Language",
                    onTap: () {},
                  ),
                  _buildSettingsItem(
                    icon: Icons.help_outline,
                    title: "Help Center",
                    onTap: () {},
                  ),
                  _buildSettingsItem(
                    icon: Icons.favorite_border,
                    title: "Send Donations",
                    onTap: () {},
                  ),
                ],
              ),
            ),
            
            const Spacer(),
            
            // Log out Button - මේක දැන් වැඩ කරනවා
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ElevatedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  // Logout වුණාම Login screen එකට යන්න මෙතනට code එකක් දාන්න
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                child: const Text(
                  "Log out",
                  style: TextStyle(color: Colors.redAccent, fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            
            // Bottom bar එක මම HomeScreen එකේ දාලා තියෙන නිසා මෙතනින් අයින් කළා.
            // ඒක තමයි නිවැරදි ක්‍රමය.
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets (මේවා අනිවාර්යයි code එක වැඩ කරන්න) ---

  Widget _buildSettingsItem({
    required IconData icon, 
    required String title, 
    String? subtitle, 
    required VoidCallback onTap
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: const Color(0xFF2D3142), size: 26),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
    );
  }

  Widget _buildSwitchItem({
    required IconData icon, 
    required String title, 
    required String subtitle, 
    required bool value, 
    required Function(bool) onChanged
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2D3142), size: 26),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Colors.green,
      ),
    );
  }
}