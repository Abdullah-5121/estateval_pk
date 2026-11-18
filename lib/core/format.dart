String _trim(double x) {
  var s = x.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

/// 48500000 -> "4.85 Cr", 4850000 -> "48.5 L"
String formatCompact(double v) {
  if (v >= 1e7) return '${_trim(v / 1e7)} Cr';
  if (v >= 1e5) return '${_trim(v / 1e5)} L';
  if (v >= 1e3) return '${_trim(v / 1e3)} K';
  return v.round().toString();
}

String formatPkr(double v) => 'PKR ${formatCompact(v)}';

/// 48500000 -> "PKR 4.85 Crore"
String formatPkrLong(double v) {
  if (v >= 1e7) return 'PKR ${_trim(v / 1e7)} Crore';
  if (v >= 1e5) return 'PKR ${_trim(v / 1e5)} Lakh';
  return 'PKR ${v.round()}';
}

String formatSize(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();

String formatDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}
