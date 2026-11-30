/// Formats a number as Philippine Peso
String peso(double value) => '₱${value.toStringAsFixed(2)}';

/// Formats a DateTime as 12-hour time
String formatTime(DateTime t) {
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour >= 12 ? 'PM' : 'AM';
  return '${hour12.toString().padLeft(2, '0')}:$minute $suffix';
}