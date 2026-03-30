import 'package:flutter/material.dart';
import '../models/request_model.dart';

class StatusChip extends StatelessWidget {
  final RequestStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case RequestStatus.pending: color = const Color(0xFFE8960A); break;
      case RequestStatus.accepted: color = const Color(0xFF027DFD); break;
      case RequestStatus.completed: color = const Color(0xFF00B87A); break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFF111111), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF111111),
            offset: Offset(2, 2),
            blurRadius: 0,
          )
        ],
      ),
      child: Text(
        status.name.toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
      ),
    );
  }
}

