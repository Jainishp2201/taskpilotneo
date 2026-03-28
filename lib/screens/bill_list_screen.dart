import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/bill_model.dart';
import 'bill_detail_screen.dart';

class BillListScreen extends StatelessWidget {
  const BillListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bills = context.watch<TaskProvider>().bills;

    return Scaffold(
      appBar: AppBar(
        title: Text("Bills & Payments", style: GoogleFonts.syne(fontWeight: FontWeight.w700)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bills.length,
        itemBuilder: (context, index) {
          final bill = bills[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => BillDetailScreen(billId: bill.id)),
                );
              },
              child: Card(
                child: ListTile(
                  title: Text(bill.partyName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Amount: ₹${bill.amount}"),
                  trailing: _buildBillStatusChip(bill.status),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBillStatusChip(BillStatus status) {
    Color color;
    switch (status) {
      case BillStatus.pending: color = Colors.orange; break;
      case BillStatus.taken: color = Colors.blue; break;
      case BillStatus.accepted: color = Colors.green; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(99)),
      child: Text(status.name.toUpperCase(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
