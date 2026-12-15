import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final uid = authProvider.userModel?.uid;
    if (uid == null) return const Scaffold(body: Center(child: Text('غير مسجل')));

    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('سجل العمليات')),
      body: StreamBuilder(
        stream: firestoreService.getTransactionsStream(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('لا توجد عمليات سابقة'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final date = (data['date'] as dynamic)?.toDate();
              return ListTile(
                leading: const Icon(Icons.receipt),
                title: Text(data['service'] ?? 'خدمة'),
                subtitle: Text(
                  date != null
                      ? DateFormat('yyyy-MM-dd HH:mm').format(date)
                      : '...',
                ),
                trailing: Text(
                  '-\$${data['amount']}',
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              );
            },
          );
        },
      ),
    );
  }
}