import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../models/request_model.dart';
import '../widgets/status_chip.dart';
import '../widgets/neo_container.dart';
import '../utils/toast_utils.dart';

class RequestDetailScreen extends StatefulWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _handleComplete() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (context) => NeoContainer(
        blur: 30,
        opacity: 0.6,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 40,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFF111111),
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text("Capture Proof", style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              _buildBottomSheetAction(Icons.camera_alt_outlined, "Take Photo", () => _pickImage(ImageSource.camera)),
              const SizedBox(height: 12),
              _buildBottomSheetAction(Icons.photo_library_outlined, "Pick from Gallery", () => _pickImage(ImageSource.gallery)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheetAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFDFDF8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF111111), width: 2),
        ),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(width: 16),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context);
    final XFile? image = await _picker.pickImage(source: source, imageQuality: 50);

    if (image != null) {
      if (!mounted) return;
      _showConfirmationDialog(image.path);
    }
  }

  void _showConfirmationDialog(String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: NeoContainer(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Complete Task", style: GoogleFonts.syne(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text("Are you sure you want to mark this request as completed with this proof?",
                  style: TextStyle(color: Colors.black87), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: kIsWeb 
                  ? Image.network(path, height: 160, width: double.infinity, fit: BoxFit.cover)
                  : Image.file(File(path), height: 160, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context), 
                      child: const Text("CANCEL", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00B87A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFF111111), width: 2),
                        ),
                        shadowColor: const Color(0xFF111111),
                        elevation: 4,
                      ),
                      onPressed: () {
                        context.read<TaskProvider>().completeRequest(widget.requestId, path);
                        Navigator.pop(context);
                        ToastUtils.showCustomToast(context, "Request successfully completed!");
                      },
                      child: const Text("CONFIRM", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final auth = context.read<AuthProvider>();
    final int requestIndex = taskProvider.requests.indexWhere((r) => r.id == widget.requestId);
    if (requestIndex == -1) {
      return Scaffold(appBar: AppBar(title: const Text("Not Found")), body: const Center(child: Text("Request not found")));
    }
    final req = taskProvider.requests[requestIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Task Details", style: GoogleFonts.syne(fontWeight: FontWeight.w700, color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Stack(
        children: [
          const NeoBackground(),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusChip(status: req.status),
                      if (req.acceptedBy != null) 
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFB7D4FF),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF111111), width: 2),
                          ),
                          child: Text("Assigned to: ${req.acceptedBy}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(req.partyName, style: GoogleFonts.syne(fontSize: 28, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(DateFormat('EEEE, dd MMMM yyyy').format(req.dateTime), style: const TextStyle(color: Color(0xFF111111), fontSize: 16)),
                  Text(DateFormat('hh:mm a').format(req.dateTime), style: const TextStyle(color: Color(0xFF111111), fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  
                  NeoContainer(
                    blur: 15,
                    opacity: 0.3,
                    child: Column(
                      children: [
                        _detailItem(Icons.local_shipping_outlined, "Type", req.type),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: const Divider(color: Color(0xFF111111)),
                        ),
                        _detailItem(Icons.notes_outlined, "Notes", req.note == null || req.note!.isEmpty ? "No internal notes." : req.note!),
                        if (req.photoPath != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: const Divider(color: Color(0xFF111111)),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.verified_outlined, color: Color(0xFF111111), size: 20),
                                  const SizedBox(width: 12),
                                  const Text("Proof of Completion", style: TextStyle(color: Color(0xFF111111), fontSize: 13, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: kIsWeb
                                  ? Image.network(req.photoPath!, height: 200, width: double.infinity, fit: BoxFit.cover)
                                  : Image.file(File(req.photoPath!), height: 200, width: double.infinity, fit: BoxFit.cover),
                              ),
                            ],
                          )
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  if (req.status == RequestStatus.pending) ...[
                    ElevatedButton(
                      onPressed: () {
                        taskProvider.acceptRequest(req.id, auth.user?.username ?? "Employee");
                        ToastUtils.showCustomToast(context, "You accepted the request!");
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
                      child: const Text("ACCEPT TASK", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.0)),
                    ),
                    const SizedBox(height: 40),
                  ],
                  if (req.status == RequestStatus.accepted) ...[
                    ElevatedButton(
                      onPressed: _handleComplete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00B87A),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0xFF111111), width: 2),
                        ),
                        shadowColor: const Color(0xFF111111),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, color: Colors.white),
                          SizedBox(width: 12),
                          Text("COMPLETE TASK", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.0)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF111111), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Color(0xFF111111), fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            ],
          ),
        ),
      ],
    );
  }
}

