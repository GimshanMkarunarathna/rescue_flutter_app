class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String address;

  UserModel({required this.uid, required this.name, required this.email, required this.phone, required this.address});

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
    );
  }
}