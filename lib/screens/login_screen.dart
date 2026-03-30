import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/ui_state_provider.dart';
import '../widgets/neo_container.dart';
import '../utils/toast_utils.dart';
import 'party_home_screen.dart';
import 'employee_main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final selectedRole = context.read<UiStateProvider>().selectedLoginRole;

    if (username.isEmpty || password.isEmpty) {
      ToastUtils.showCustomToast(context, "Username and password are required", isError: true);
      return;
    }

    final success = await context.read<AuthProvider>().login(username, password, selectedRole);

    if (success) {
      if (!mounted) return;
      ToastUtils.showCustomToast(context, "Welcome back, $username!");
      Widget nextScreen = selectedRole == UserRole.employee
          ? const EmployeeMainScreen()
          : const PartyHomeScreen();

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        )
      );
    } else {
      if (!mounted) return;
      ToastUtils.showCustomToast(context, "Invalid credentials or wrong role selected.", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedRole = context.watch<UiStateProvider>().selectedLoginRole;
    return Scaffold(
      body: Stack(
        children: [
          const NeoBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text("Taskpilot",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.syne(fontSize: 42, fontWeight: FontWeight.w800, color: Colors.black87)),
                    ),
                    const SizedBox(height: 10),
                    Text("Field Operations Platform",
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF111111), letterSpacing: 1.2)),
                    const SizedBox(height: 48),
                    NeoContainer(
                      blur: 20,
                      opacity: 0.3,
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text("Welcome Back",
                              style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7D6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF111111), width: 2),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _RoleButton(
                                    role: UserRole.employee,
                                    label: "Employee",
                                    isSelected: selectedRole == UserRole.employee,
                                    onTap: () => context.read<UiStateProvider>().setSelectedLoginRole(UserRole.employee),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _RoleButton(
                                    role: UserRole.party,
                                    label: "Party",
                                    isSelected: selectedRole == UserRole.party,
                                    onTap: () => context.read<UiStateProvider>().setSelectedLoginRole(UserRole.party),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          _buildTextField(_usernameController, "Username", Icons.person_outline),
                          const SizedBox(height: 20),
                          _buildTextField(_passwordController, "Password", Icons.lock_outline, obscure: true),
                          const SizedBox(height: 40),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return ElevatedButton(
                                onPressed: auth.isLoading ? null : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(color: Color(0xFF111111), width: 2),
                                  ),
                                  shadowColor: const Color(0xFF111111),
                                  elevation: 4,
                                ),
                                child: auth.isLoading
                                    ? const SizedBox(
                                        height: 20, width: 20, 
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : const Text("LOGIN TO DASHBOARD",
                                        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool obscure = false}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDF8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF111111), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0xFF111111), offset: Offset(4, 4), blurRadius: 0),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF111111)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final UserRole role;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleButton({
    required this.role,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : const Color(0xFFF0E9C9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF111111),
            width: 2,
          ),
          boxShadow: isSelected
              ? const [BoxShadow(color: Color(0xFF111111), blurRadius: 0, offset: Offset(3, 3))]
              : const [BoxShadow(color: Color(0xFF111111), blurRadius: 0, offset: Offset(1, 1))],
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontFamily: GoogleFonts.inter().fontFamily,
            color: isSelected ? Colors.white : const Color(0xFF111111),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

