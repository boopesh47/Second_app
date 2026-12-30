import 'package:intl/intl.dart';

class Helpers {
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static String formatShortDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String statusLabel(String status) {
    switch (status) {
      case 'PENDING':
        return 'Pending';
      case 'IN_PROGRESS':
        return 'In Progress';
      case 'FIXED':
        return 'Fixed';
      default:
        return status;
    }
  }

  static String roleLabel(String role) {
    switch (role) {
      case 'CITIZEN':
        return 'Citizen';
      case 'AUTHORITY':
        return 'Authority';
      case 'ADMIN':
        return 'Administrator';
      default:
        return role;
    }
  }

  static String friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('email-already-in-use')) return 'This email is already registered.';
    if (msg.contains('invalid-email')) return 'The email address is invalid.';
    if (msg.contains('weak-password')) return 'The password is too weak.';
    if (msg.contains('user-not-found')) return 'No account found for this email.';
    if (msg.contains('wrong-password') || msg.contains('invalid-credential')) {
      return 'Incorrect email or password.';
    }
    if (msg.contains('network-request-failed')) return 'Network error. Please check your connection.';
    if (msg.contains('too-many-requests')) return 'Too many attempts. Please try again later.';
    return 'Something went wrong. Please try again.';
  }
}
