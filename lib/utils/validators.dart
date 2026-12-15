String? validateEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Email wajib diisi';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
  if (!ok) return 'Format email tidak valid';
  return null;
}

String? validatePassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Password wajib diisi';
  if (v.length < 6) return 'Password minimal 6 karakter';
  return null;
}

String? validatePositiveInt(String? value, {String label = 'Jumlah'}) {
  final n = int.tryParse((value ?? '').trim());
  if (n == null) return '$label harus berupa angka';
  if (n <= 0) return '$label harus lebih dari 0';
  return null;
}

String? validatePrice(String? value) {
  final n = double.tryParse((value ?? '').trim());
  if (n == null) return 'Harga harus berupa angka';
  if (n < 0) return 'Harga tidak boleh negatif';
  return null;
}
