/// Indian-rupee-aware formatting helpers used across the UI.
/// Keeps numbers calm and approximate per product philosophy —
/// never overly precise, never alarming.
class ArthaFormat {
  /// ₹85,000 style with Indian digit grouping (lakh/crore commas)
  static String rupees(double amount, {bool decimal = false}) {
    final isNegative = amount < 0;
    amount = amount.abs();
    final fixed = decimal ? amount.toStringAsFixed(2) : amount.round().toString();
    final parts = fixed.split('.');
    var intPart = parts[0];
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';

    String formatted;
    if (intPart.length <= 3) {
      formatted = intPart;
    } else {
      final last3 = intPart.substring(intPart.length - 3);
      var remaining = intPart.substring(0, intPart.length - 3);
      final buffer = StringBuffer();
      while (remaining.length > 2) {
        buffer.write(',${remaining.substring(remaining.length - 2)}');
        remaining = remaining.substring(0, remaining.length - 2);
      }
      formatted = '$remaining${buffer.toString().split('').reversed.join().split('').reversed.join()},$last3';
      // Simpler correct approach below replaces the above edge-case-prone one.
      formatted = _groupIndian(intPart);
    }
    return '${isNegative ? '−' : ''}₹$formatted$decPart';
  }

  static String _groupIndian(String digits) {
    if (digits.length <= 3) return digits;
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    return '${groups.join(',')},$last3';
  }

  /// Compact form: ₹3.8L, ₹85K — used in tight UI spaces
  static String compact(double amount) {
    final isNegative = amount < 0;
    amount = amount.abs();
    String result;
    if (amount >= 10000000) {
      result = '${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      result = '${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      result = '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}K';
    } else {
      result = amount.round().toString();
    }
    return '${isNegative ? '−' : ''}₹$result';
  }

  /// Approximate language wrapper — product philosophy avoids false precision
  static String approx(String value) => '~$value';

  static String monthsToReadable(int months) {
    if (months <= 0) return 'now';
    if (months == 1) return '1 month';
    if (months < 12) return '$months months';
    final years = months / 12;
    if (months % 12 == 0) return '${years.round()} ${years.round() == 1 ? 'year' : 'years'}';
    return '${years.toStringAsFixed(1)} years';
  }

  static String daysToReadable(int days) {
    if (days <= 0) return '0 days';
    if (days < 30) return '$days days';
    final months = days / 30;
    return '${months.toStringAsFixed(1)} months';
  }
}
