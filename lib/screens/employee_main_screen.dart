import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'employee_home_screen.dart';
import 'bill_list_screen.dart';
import 'employee_profile_screen.dart';
import '../providers/auth_provider.dart';
import '../providers/ui_state_provider.dart';
import 'login_screen.dart';
import '../widgets/neo_container.dart';

class EmployeeMainScreen extends StatefulWidget {
  const EmployeeMainScreen({super.key});

  @override
  State<EmployeeMainScreen> createState() => _EmployeeMainScreenState();
}

class _EmployeeMainScreenState extends State<EmployeeMainScreen> {
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = const [
      EmployeeHomeScreen(),
      BillListScreen(),
      EmployeeProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final currentIndex = context.watch<UiStateProvider>().employeeTabIndex;
    
    return Scaffold(
      extendBody: true, 
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          currentIndex == 0 ? "Dashboard" : currentIndex == 1 ? "Payments" : "Profile", 
          style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.black87)
        ),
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
            tooltip: "Logout",
          ),
        ],
      ),
      body: Stack(
        children: [
          const NeoBackground(),
          SafeArea(
            bottom: false,
            child: _screens[currentIndex],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFFFFF7D6),
            border: Border.all(color: const Color(0xFF111111), width: 2.4),
            boxShadow: const [
              BoxShadow(
                color: Color(0xFF111111),
                blurRadius: 0,
                offset: Offset(5, 5),
              )
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                _buildNavItem(context, 0, Icons.dashboard_outlined, Icons.dashboard, "Tasks"),
                _buildNavItem(context, 1, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, "Bills"),
                _buildNavItem(context, 2, Icons.person_outline, Icons.person, "Profile"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon, IconData activeIcon, String label) {
    final isActive = context.watch<UiStateProvider>().employeeTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => context.read<UiStateProvider>().setEmployeeTabIndex(index),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFFF8F66) : const Color(0xFFFFF7D6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF111111), width: 2),
            boxShadow: isActive
                ? const [BoxShadow(color: Color(0xFF111111), offset: Offset(3, 3), blurRadius: 0)]
                : const [BoxShadow(color: Color(0xFF111111), offset: Offset(1, 1), blurRadius: 0)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: const Color(0xFF111111),
                size: 21,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.syne(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111111),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

