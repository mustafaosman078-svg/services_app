import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<void> updateBalanceAndLog({
    required String uid,
    required double newBalance,
    required String serviceName,
    required double amount,
  }) async {
    await _db.collection('users').doc(uid).update({'balance': newBalance});
    await _db.collection('users').doc(uid).collection('transactions').add({
      'service': serviceName,
      'amount': amount,
      'date': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getTransactionsStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots();
  }
}