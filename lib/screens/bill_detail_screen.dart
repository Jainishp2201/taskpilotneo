import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/task_provider.dart';
import '../models/bill_model.dart';

class BillDetailScreen extends StatefulWidget {
  final String billId;
  const BillDetailScreen({super.key, required this.billId});

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  final _amountController = TextEditingController();
  final _kasarController = TextEditingController();
  final _collectedController = TextEditingController();

  void _shareReceipt(BillModel bill) {
    final netAmount = bill.amount - bill.kasar;
    final text = "💸 TaskPilot Payment Receipt\n"
        "--------------------------\n"
        "Party: ${bill.partyName}\n"
        "Bill Amount: ₹${bill.amount}\n"
        "Kasar: ₹${bill.kasar}\n"
        "Net Payable: ₹$netAmount\n"
        "Collected: ₹${bill.collectedAmount}\n"
        "Status: ${bill.status.name.toUpperCase()}\n"
        "--------------------------\n"
        "Thank you!";
    Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final bill = taskProvider.bills.firstWhere((b) => b.id == widget.billId);

    return Scaffold(
      appBar: AppBar(
        title: Text("Bill Details", style: GoogleFonts.syne(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareReceipt(bill),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(bill.partyName, style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE3E1DC)),
              ),
              child: Column(
                children: [
                   _rowItem("Bill ID", bill.id),
                   const Divider(),
                   _rowItem("Amount", "₹${bill.amount}"),
                   const Divider(),
                   _rowItem("Kasar", "₹${bill.kasar}"),
                   const Divider(),
                   _rowItem("Status", bill.status.name.toUpperCase()),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (bill.status == BillStatus.pending) ...[
                Text("Process Payment", style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildInputField("Bill Amount", _amountController, Icons.receipt),
                const SizedBox(height: 12),
                _buildInputField("Kasar (Discount)", _kasarController, Icons.discount),
                const SizedBox(height: 12),
                _buildInputField("Collected Amount", _collectedController, Icons.payments),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    final amount = double.tryParse(_amountController.text) ?? 0;
                    final kasar = double.tryParse(_kasarController.text) ?? 0;
                    final collected = double.tryParse(_collectedController.text) ?? 0;

                    if (amount <= 0 || collected <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter amount and collected value")));
                      return;
                    }

                    taskProvider.updateBillStatus(
                        bill.id,
                        BillStatus.taken,
                        amount: amount,
                        kasar: kasar,
                        collected: collected
                    );
                    
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment recorded successfully!")));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("MARK AS TAKEN & COLLECT", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
            ],
            if (bill.status == BillStatus.taken) 
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 48),
                    const SizedBox(height: 16),
                    const Text("Payment Collected", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green)),
                    const SizedBox(height: 8),
                    Text("Total Collected: ₹${bill.collectedAmount}", style: TextStyle(color: Colors.green[900], fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        prefixText: "₹ ",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _rowItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[500])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
