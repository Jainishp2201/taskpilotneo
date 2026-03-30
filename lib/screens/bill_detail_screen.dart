import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/task_provider.dart';
import '../models/bill_model.dart';
import '../widgets/neo_container.dart';
import '../utils/toast_utils.dart';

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

  @override
  void dispose() {
    _amountController.dispose();
    _kasarController.dispose();
    _collectedController.dispose();
    super.dispose();
  }

  void _shareReceipt(BillModel bill) {
    final netAmount = bill.amount - bill.kasar;
    final collectedAmount = bill.collectedAmount ?? netAmount;
    final text = "Payment Receipt\n"
        "--------------------------\n"
        "Party: ${bill.partyName}\n"
        "Bill Amount: ₹${bill.amount}\n"
        "Discount (Kasar): ₹${bill.kasar}\n"
        "Net Payable: ₹$netAmount\n"
        "Collected: ₹$collectedAmount\n"
        "Status: ${bill.status.name.toUpperCase()}\n"
        "--------------------------\n"
        "Thank you!";
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    
    final int billIndex = taskProvider.bills.indexWhere((b) => b.id == widget.billId);
    if (billIndex == -1) {
      return Scaffold(appBar: AppBar(title: const Text("Not Found")), body: const Center(child: Text("Bill not found")));
    }
    final bill = taskProvider.bills[billIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Payment Details", style: GoogleFonts.syne(fontWeight: FontWeight.w700, color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black87),
            onPressed: () => _shareReceipt(bill),
            tooltip: "Share Receipt",
          ),
        ],
      ),
      body: Stack(
        children: [
          const NeoBackground(),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(bill.partyName, style: GoogleFonts.syne(fontSize: 28, fontWeight: FontWeight.w700)),
                  Text("Bill ID: ${bill.id}", style: const TextStyle(color: Color(0xFF111111), fontSize: 14)),
                  const SizedBox(height: 32),
                  
                  NeoContainer(
                    blur: 15,
                    opacity: 0.3,
                    child: Column(
                      children: [
                         _rowItem("Bill Amount", "₹${bill.amount}", isBold: true, size: 18),
                         const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Divider(color: Color(0xFF111111))),
                         _rowItem("Discount Applied", "₹${bill.kasar}", color: Colors.green[700]),
                         const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Divider(color: Color(0xFF111111))),
                         _rowItem("Current Status", bill.status.name.toUpperCase(), color: _getStatusColor(bill.status), isBold: true),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 48),
                  if (bill.status == BillStatus.pending) ...[
                      Text("Process Collection", style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      NeoContainer(
                        blur: 10,
                        opacity: 0.2,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _buildInputRow("Total Bill Amount", _amountController),
                            const SizedBox(height: 16),
                            _buildInputRow("Discount (Kasar)", _kasarController),
                            const SizedBox(height: 16),
                            _buildInputRow("Cash Collected", _collectedController, isAccent: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () {
                          final amount = double.tryParse(_amountController.text) ?? 0;
                          final kasar = double.tryParse(_kasarController.text) ?? 0;
                          final collected = double.tryParse(_collectedController.text) ?? 0;

                          if (amount <= 0 || collected <= 0) {
                            ToastUtils.showCustomToast(context, "Amount and collected values are required", isError: true);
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
                          ToastUtils.showCustomToast(context, "Payment recorded successfully!");
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 60),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: Color(0xFF111111), width: 2),
                          ),
                          shadowColor: const Color(0xFF111111),
                          elevation: 4,
                        ),
                        child: const Text("MARK TAKEN & COLLECT", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.0)),
                      ),
                      const SizedBox(height: 40),
                  ],
                  if (bill.status == BillStatus.taken) 
                    NeoContainer(
                      blur: 20,
                      opacity: 1,
                      backgroundColor: const Color(0xFF00B87A),
                      border: Border.all(color: const Color(0xFF111111), width: 2.4),
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(Icons.check_circle_outline, color: Colors.white, size: 60),
                          const SizedBox(height: 16),
                          const Text("Payment Collected", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)),
                          const SizedBox(height: 8),
                          Text(
                            "Total Received: ₹${bill.collectedAmount ?? (bill.amount - bill.kasar)}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BillStatus status) {
    switch (status) {
      case BillStatus.pending: return const Color(0xFFE8960A);
      case BillStatus.taken: return const Color(0xFF027DFD);
      case BillStatus.accepted: return const Color(0xFF00B87A);
    }
  }

  Widget _buildInputRow(String label, TextEditingController controller, {bool isAccent = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: isAccent ? Theme.of(context).primaryColor : const Color(0xFF111111), fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFDFDF8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF111111), width: 2),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            decoration: const InputDecoration(
              prefixText: "₹ ",
              prefixStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rowItem(String label, String value, {bool isBold = false, double size = 16, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF111111), fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.w800 : FontWeight.w600, fontSize: size, color: color ?? Colors.black87)),
      ],
    );
  }
}

