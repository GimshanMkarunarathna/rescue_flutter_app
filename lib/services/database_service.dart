import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // User details stream එකක් විදියට ගැනීම (Real-time updates සඳහා)
  Stream<DocumentSnapshot> streamUser(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  // Gallery එකෙන් රූපයක් තෝරාගෙන upload කිරීම
  Future<String?> uploadProfilePicture(String uid) async {
    final ImagePicker _picker = ImagePicker();
    
    // 1. Gallery එකෙන් image එකක් තෝරන්න
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    
    if (image == null) return null; // පින්තූරයක් තේරුවේ නැත්නම් අයින් වෙන්න

    File file = File(image.path);

    try {
      // 2. Firebase Storage එකේ path එක හදන්න (user_id/profile.jpg)
      String filePath = 'users/$uid/profile.jpg';
      
      // 3. File එක upload කරන්න
      UploadTask task = _storage.ref().child(filePath).putFile(file);
      TaskSnapshot snapshot = await task;

      // 4. Upload වුණු file එකේ Download URL එක ගන්න
      String downloadUrl = await snapshot.ref.getDownloadURL();

      // 5. Firestore වල user document එක update කරන්න
      await _db.collection('users').doc(uid).update({
        'profilePic': downloadUrl,
      });

      return downloadUrl; // නව URL එක return කරන්න
    } catch (e) {
      print("Error uploading image: $e");
      return null;
    }
  }
}