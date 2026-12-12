/// Plain functions: testable without pumping a widget.
String? validateName(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Enter a name' : null;

String? validateEmail(String? v) {
  final s = v?.trim() ?? '';
  if (s.isEmpty) return 'Enter an email';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
    return 'Not a valid email';
  }
  return null;
}
