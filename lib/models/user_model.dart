class UserModel {
  final String uid;
  final String name;
  final String email;
  final double balance;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.balance,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      balance: (map['balance'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'balance': balance,
    };
  }
}