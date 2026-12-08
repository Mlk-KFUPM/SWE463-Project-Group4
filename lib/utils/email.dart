// The account email check on S1 and S2 (the Phase 3 feedback asked for a
// stronger one than "has an @ and a dot").

// name@domain.tld: the name uses letters, digits and . _ % + -; the domain is
// one or more labels (letters, digits, inner hyphens) and ends in a 2+ letter
// top-level domain.
final _emailPattern = RegExp(
  r'^[A-Za-z0-9._%+-]+@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$',
);

/// Whether [value] (spaces around it are ignored) looks like a real email.
bool isValidEmail(String value) {
  final email = value.trim();
  if (email.length > 254 || !_emailPattern.hasMatch(email)) return false;
  final name = email.substring(0, email.indexOf('@'));
  // A dot may not start or end the name or come twice in a row.
  return !name.startsWith('.') && !name.endsWith('.') && !email.contains('..');
}
