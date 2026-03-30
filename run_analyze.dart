import 'dart:io';
void main() {
  Process.run('dart', ['analyze', 'lib/screens/employee_main_screen.dart']).then((result) {
    File('c:/Users/Jainish/Desktop/taskpilot/analyze_output_direct.txt').writeAsStringSync(result.stdout.toString() + "\nERR:\n" + result.stderr.toString());
  });
}
