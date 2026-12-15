import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/service_card.dart';
import 'history_screen.dart';
import 'service_payment_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Map<String, dynamic>> services = const [
    {'name': 'الكهرباء', 'icon': Icons.bolt, 'label': 'رقم العداد', 'hint': 'مثال: 123456789'},
    {'name': 'شراء الرصيد', 'icon': Icons.phone_android, 'label': 'رقم الهاتف', 'hint': 'مثال: 0912345678'},
    {'name': 'سداد الفواتير', 'icon': Icons.receipt_long, 'label': 'رقم الفاتورة', 'hint': 'مثال: INV-98765'},
    {'name': 'الرسوم الجامعية', 'icon': Icons.school, 'label': 'الرقم الجامعي', 'hint': 'مثال: 20241234'},
    {'name': 'المياه', 'icon': Icons.water_drop, 'label': 'رقم المشترك', 'hint': 'مثال: 55443322'},
    {'name': 'الإنترنت', 'icon': Icons.wifi, 'label': 'اسم المستخدم', 'hint': 'مثال: user@isp.com'},
    {'name': 'التلفون الأرضي', 'icon': Icons.phone, 'label': 'رقم الهاتف الأرضي', 'hint': 'مثال: 0183456789'},
    {'name': 'التأمين الصحي', 'icon': Icons.health_and_safety, 'label': 'رقم البطاقة الصحية', 'hint': 'مثال: H-998877'},
    {'name': 'تجديد الرخصة', 'icon': Icons.directions_car, 'label': 'رقم الرخصة / الإقامة', 'hint': 'مثال: 445566'},
    {'name': 'الضرائب', 'icon': Icons.account_balance, 'label': 'الرقم الضريبي', 'hint': 'مثال: TAX-112233'},
    {'name': 'الشحن السريع', 'icon': Icons.flash_on, 'label': 'رقم الهاتف', 'hint': 'مثال: 0912345678'},
    {'name': 'بطاقات الألعاب', 'icon': Icons.sports_esports, 'label': 'نوع البطاقة', 'hint': 'مثال: PUBG / PSN'},
    {'name': 'التبرعات', 'icon': Icons.volunteer_activism, 'label': 'اسم الجهة', 'hint': 'مثال: الهلال الأحمر'},
    {'name': 'حجز المواعيد', 'icon': Icons.calendar_today, 'label': 'الجهة / التاريخ', 'hint': 'مثال: مستشفى - 2026/1/1'},
    {'name': 'الاستعلامات', 'icon': Icons.search, 'label': 'نوع الاستعلام', 'hint': 'مثال: استعلام رصيد'},
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    if (authProvider.error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 60),
                const SizedBox(height: 16),
                Text(
                  'حدث خطأ: ${authProvider.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => authProvider.signOut(),
                  child: const Text('تسجيل الخروج'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('جارٍ تحميل بيانات المستخدم...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('الخدمات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'مرحباً، ${user.name}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.account_balance_wallet, color: Theme.of(context).colorScheme.onPrimaryContainer),
                  const SizedBox(width: 8),
                  Text(
                    'الرصيد: \$${user.balance.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];
                  return ServiceCard(
                    title: service['name'],
                    icon: service['icon'],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ServicePaymentScreen(
                            serviceName: service['name'],
                            serviceIcon: service['icon'],
                            fieldLabel: service['label'],
                            fieldHint: service['hint'],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}