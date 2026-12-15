import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ServicePaymentScreen extends StatefulWidget {
  final String serviceName;
  final IconData serviceIcon;
  final String fieldLabel;
  final String fieldHint;

  const ServicePaymentScreen({
    super.key,
    required this.serviceName,
    required this.serviceIcon,
    required this.fieldLabel,
    required this.fieldHint,
  });

  @override
  State<ServicePaymentScreen> createState() => _ServicePaymentScreenState();
}

class _ServicePaymentScreenState extends State<ServicePaymentScreen> {
  final _amountController = TextEditingController();
  final _infoController = TextEditingController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _amountController.dispose();
    _infoController.dispose();
    super.dispose();
  }

  Future<void> _confirmPayment() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.userModel;

    if (user == null) return;

    final amountText = _amountController.text.trim();
    final infoText = _infoController.text.trim();

    if (amountText.isEmpty || infoText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إدخال المبلغ والمعلومات المطلوبة'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final double? amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إدخال مبلغ صحيح أكبر من صفر'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (amount > user.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرصيد غير كافٍ لإتمام العملية'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      await authProvider.performService(
        '${widget.serviceName} (${infoText})',
        amount,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تمت عملية ${widget.serviceName} بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشلت العملية: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.serviceName),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(widget.serviceIcon, size: 64, color: colorScheme.onPrimaryContainer),
                  const SizedBox(height: 12),
                  Text(
                    widget.serviceName,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (user != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الرصيد الحالي:', style: TextStyle(fontSize: 16)),
                    Text(
                      '\$${user.balance.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            TextField(
              controller: _infoController,
              decoration: InputDecoration(
                labelText: widget.fieldLabel,
                hintText: widget.fieldHint,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.info_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'المبلغ المطلوب',
                hintText: 'مثال: 50',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 28),
            _isProcessing
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _confirmPayment,
                      icon: const Icon(Icons.check_circle),
                      label: const Text(
                        'تأكيد الدفع',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}