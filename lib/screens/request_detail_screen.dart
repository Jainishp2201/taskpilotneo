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
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Capture Proof", style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Take Photo"),
                onTap: () => _pickImage(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Pick from Gallery"),
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ],
          ),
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
      builder: (context) => AlertDialog(
        title: const Text("Complete Request?"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("This will mark the request as completed with the selected proof."),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: kIsWeb 
                ? Image.network(path, height: 150, fit: BoxFit.cover)
                : Image.file(File(path), height: 150, fit: BoxFit.cover),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            onPressed: () {
              context.read<TaskProvider>().completeRequest(widget.requestId, path);
              Navigator.pop(context); // Close dialog
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Request completed!")));
            },
            child: const Text("COMPLETE"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final auth = context.read<AuthProvider>();
    final req = taskProvider.requests.firstWhere((r) => r.id == widget.requestId);

    return Scaffold(
      appBar: AppBar(
        title: Text("Request Details", style: GoogleFonts.syne(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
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
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(4)),
                    child: Text("Accepted by: ${req.acceptedBy}", style: const TextStyle(fontSize: 11, color: Colors.blue)),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(req.partyName, style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(DateFormat('EEEE, dd MMMM yyyy, hh:mm a').format(req.dateTime), style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 32),
            _buildInfoCard(
              children: [
                _detailItem("Type", req.type),
                const Divider(),
                _detailItem("Notes", req.note ?? "No notes provided"),
              ],
            ),
            if (req.photoPath != null) ...[
                const SizedBox(height: 32),
                Text("Completion Proof", style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb
                    ? Image.network(req.photoPath!, height: 200, width: double.infinity, fit: BoxFit.cover)
                    : Image.file(File(req.photoPath!), height: 200, width: double.infinity, fit: BoxFit.cover),
                ),
            ],
            const SizedBox(height: 48),
            if (req.status == RequestStatus.pending)
              ElevatedButton(
                onPressed: () {
                  taskProvider.acceptRequest(req.id, auth.user?.username ?? "Employee");
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Request accepted!")));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("ACCEPT REQUEST", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            if (req.status == RequestStatus.accepted)
              ElevatedButton(
                onPressed: _handleComplete,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00B87A),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("COMPLETE REQUEST", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E1DC)),
      ),
      child: Column(children: children),
    );
  }

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13, fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
        ],
      ),
    );
  }
}
