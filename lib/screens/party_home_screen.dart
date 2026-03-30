import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/ui_state_provider.dart';
import '../models/request_model.dart';
import '../widgets/neo_container.dart';
import '../widgets/status_chip.dart';
import '../utils/toast_utils.dart';
import 'login_screen.dart';

class PartyHomeScreen extends StatefulWidget {
  const PartyHomeScreen({super.key});

  @override
  State<PartyHomeScreen> createState() => _PartyHomeScreenState();
}

class _PartyHomeScreenState extends State<PartyHomeScreen> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final uiState = context.read<UiStateProvider>();
    final selectedDateTime = uiState.partySelectedDateTime;
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              backgroundColor: const Color(0xFFFDFDF8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFF111111), width: 2),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      if (!mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDateTime),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              timePickerTheme: TimePickerThemeData(
                backgroundColor: const Color(0xFFFDFDF8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFF111111), width: 2),
                ),
              ),
            ),
            child: child!,
          );
        },
      );

      if (time != null) {
        uiState.setPartySelectedDateTime(
          DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          ),
        );
      }
    }
  }

  void _submitRequest() {
    final auth = context.read<AuthProvider>();
    final taskProvider = context.read<TaskProvider>();
    final uiState = context.read<UiStateProvider>();

    final newRequest = RequestModel(
      id: "R${DateTime.now().millisecondsSinceEpoch}",
      partyName: auth.user?.username ?? "Party",
      type: "Pick",
      dateTime: uiState.partySelectedDateTime,
      note: _noteController.text.trim(),
    );

    taskProvider.addRequest(newRequest);
    _noteController.clear();
    uiState.resetPartySelectedDateTime();

    ToastUtils.showCustomToast(context, "New pickup request scheduled!");
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final selectedDateTime = context.watch<UiStateProvider>().partySelectedDateTime;
    final requests = context.watch<TaskProvider>().requests.where((r) => r.partyName == auth.user?.username).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Create Request", style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black87),
            onPressed: () {
              auth.logout();
              context.read<UiStateProvider>().resetSessionUi();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          const NeoBackground(),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NeoContainer(
                    blur: 20,
                    opacity: 0.3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("New Pickup", style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        _buildReadOnlyField("Business Name", auth.user?.username ?? ""),
                        const SizedBox(height: 16),
                        _buildReadOnlyField("Service Type", "Pick", icon: Icons.local_shipping_outlined),
                        const SizedBox(height: 20),
                        
                        const Text("Schedule Time", style: TextStyle(color: Color(0xFF111111), fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: _pickDateTime,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDFDF8),
                              border: Border.all(color: const Color(0xFF111111), width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(DateFormat('dd MMM yyyy \n hh:mm a').format(selectedDateTime), 
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7D6),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF111111), width: 2),
                                  ),
                                  child: Icon(Icons.calendar_month, size: 20, color: Theme.of(context).primaryColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text("Instructions", style: TextStyle(color: Color(0xFF111111), fontSize: 13, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDFDF8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF111111), width: 2),
                          ),
                          child: TextField(
                            controller: _noteController,
                            maxLines: 3,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            decoration: InputDecoration(
                              hintText: "Add specific details...",
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton(
                          onPressed: _submitRequest,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: Color(0xFF111111), width: 2),
                            ),
                            shadowColor: const Color(0xFF111111),
                            elevation: 4,
                          ),
                          child: const Text("SCHEDULE PICKUP", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1.0)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  Text("Recent Requests", style: GoogleFonts.syne(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  if (requests.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text("No requests created yet. Schedule your first pickup above!", textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: NeoContainer(
                            blur: 10,
                            opacity: 0.3,
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7D6),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFF111111), width: 2),
                                  ),
                                  child: Icon(Icons.pin_drop_outlined, color: Theme.of(context).primaryColor),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(req.type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                      const SizedBox(height: 4),
                                      Text(DateFormat('dd MMM • hh:mm a').format(req.dateTime), style: const TextStyle(color: Color(0xFF111111), fontSize: 12, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                                StatusChip(status: req.status),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value, {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF111111), fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFDF8),
            border: Border.all(color: const Color(0xFF111111), width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: const Color(0xFF111111)),
                const SizedBox(width: 12),
              ],
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}

