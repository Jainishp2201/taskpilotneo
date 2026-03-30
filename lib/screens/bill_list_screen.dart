import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/bill_model.dart';
import '../widgets/neo_container.dart';
import 'bill_detail_screen.dart';

class BillListScreen extends StatefulWidget {
  const BillListScreen({super.key});

  @override
  State<BillListScreen> createState() => _BillListScreenState();
}

class _BillListScreenState extends State<BillListScreen> {
  @override
  Widget build(BuildContext context) {
    final bills = context.watch<TaskProvider>().bills;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 100),
      itemCount: bills.length,
      itemBuilder: (context, index) {
        final bill = bills[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => BillDetailScreen(billId: bill.id),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    const begin = Offset(1.0, 0.0);
                    const end = Offset.zero;
                    final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.easeOutQuart));
                    return SlideTransition(position: animation.drive(tween), child: child);
                  },
                )
              );
            },
            child: NeoContainer(
              padding: const EdgeInsets.all(20),
              blur: 15,
              opacity: 0.4,
              border: Border.all(color: const Color(0xFF111111), width: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Bill ${bill.id}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111111))),
                      _buildBillStatus(bill.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(bill.partyName, style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDFDF8),
                      border: Border.all(color: const Color(0xFF111111), width: 2),
                      borderRadius: BorderRadius.circular(12)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                         Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Amount", style: TextStyle(color: Color(0xFF111111), fontSize: 12, fontWeight: FontWeight.bold)),
                            Text("₹${bill.amount > 0 ? bill.amount : '-'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text("Discount", style: TextStyle(color: Color(0xFF111111), fontSize: 12, fontWeight: FontWeight.bold)),
                            Text("₹${bill.kasar > 0 ? bill.kasar : '-'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBillStatus(BillStatus status) {
    Color color;
    switch (status) {
      case BillStatus.pending: color = const Color(0xFFE8960A); break;
      case BillStatus.taken: color = const Color(0xFF027DFD); break;
      case BillStatus.accepted: color = const Color(0xFF00B87A); break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFF111111), width: 2),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }
}

