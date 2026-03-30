import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../models/request_model.dart';
import '../widgets/status_chip.dart';
import '../widgets/glass_container.dart';
import 'request_detail_screen.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  RequestStatus? _currentFilter;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final requests = taskProvider.getFilteredRequests(_currentFilter);
    final pendingCount = taskProvider.requests.where((r) => r.status == RequestStatus.pending).length;
    final acceptedCount = taskProvider.requests.where((r) => r.status == RequestStatus.accepted).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
          child: GlassContainer(
            padding: const EdgeInsets.all(24),
            blur: 25,
            opacity: 0.15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hello, ${auth.user?.username ?? 'Employee'}!", 
                    style: GoogleFonts.syne(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 8),
                Text("Here's your field status for today.", 
                    style: TextStyle(color: Colors.grey[800], fontSize: 14)),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard("Pending", pendingCount, const Color(0xFFE8960A)),
                    _buildStatCard("In Progress", acceptedCount, const Color(0xFF027DFD)),
                  ],
                ),
              ],
            ),
          ),
        ),
        
        _buildFilterBar(),
        
        Expanded(
          child: requests.isEmpty 
            ? _buildEmptyState() 
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final req = requests[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => RequestDetailScreen(requestId: req.id),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              const begin = Offset(1.0, 0.0);
                              const end = Offset.zero;
                              final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.easeOutQuart));
                              return SlideTransition(position: animation.drive(tween), child: child);
                            },
                          )
                        );
                      },
                      child: GlassContainer(
                        padding: const EdgeInsets.all(20),
                        blur: 15,
                        opacity: 0.4,
                        border: Border.all(color: Colors.white.withOpacity(0.5)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(req.partyName, 
                                      style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 18)),
                                ),
                                StatusChip(status: req.status),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
                                  child: Icon(Icons.calendar_today, size: 16, color: Theme.of(context).primaryColor),
                                ),
                                const SizedBox(width: 12),
                                Text(DateFormat('dd MMM yyyy • hh:mm a').format(req.dateTime), 
                                    style: TextStyle(color: Colors.grey[800], fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            if (req.acceptedBy != null) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent.withOpacity(0.1), 
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.blueAccent.withOpacity(0.3))
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.person, size: 14, color: Colors.blueAccent),
                                      const SizedBox(width: 6),
                                      Text("Assigned to: ${req.acceptedBy}", 
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(count.toString(), style: GoogleFonts.syne(fontSize: 32, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text("No requests found", style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600])),
          Text("Take a break, you earned it.", style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _filterChip("All", null),
          _filterChip("Pending", RequestStatus.pending),
          _filterChip("In Progress", RequestStatus.accepted),
          _filterChip("Completed", RequestStatus.completed),
        ],
      ),
    );
  }

  Widget _filterChip(String label, RequestStatus? status) {
    bool isSelected = _currentFilter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) {
          setState(() {
            _currentFilter = status;
          });
        },
        backgroundColor: Colors.white.withOpacity(0.4),
        selectedColor: Theme.of(context).primaryColor,
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isSelected ? Theme.of(context).primaryColor : Colors.white.withOpacity(0.8))
        ),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        ),
      ),
    );
  }
}
