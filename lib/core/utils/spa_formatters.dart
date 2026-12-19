import 'package:intl/intl.dart';

abstract final class SpaFormatters {
  static final NumberFormat _vndFormat = NumberFormat('#,##0', 'vi_VN');

  static String vnd(num amount) => '${_vndFormat.format(amount.round())}đ';

  static String vndSigned(num amount) {
    final rounded = amount.round();
    if (rounded > 0) return '+${_vndFormat.format(rounded)}đ';
    if (rounded < 0) return '-${_vndFormat.format(rounded.abs())}đ';
    return '0đ';
  }

  static String date(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';

  static String dateShort(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';

  static String time(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  static String dateTime(DateTime dt) => '${date(dt)} · ${time(dt)}';

  static String weekdayVi(DateTime dt) {
    switch (dt.weekday) {
      case DateTime.monday:
        return 'Thứ Hai';
      case DateTime.tuesday:
        return 'Thứ Ba';
      case DateTime.wednesday:
        return 'Thứ Tư';
      case DateTime.thursday:
        return 'Thứ Năm';
      case DateTime.friday:
        return 'Thứ Sáu';
      case DateTime.saturday:
        return 'Thứ Bảy';
      case DateTime.sunday:
        return 'Chủ nhật';
      default:
        return '';
    }
  }

  static String weekdayShortVi(DateTime dt) {
    if (dt.weekday == DateTime.sunday) return 'CN';
    return 'T${dt.weekday + 1}';
  }

  static String maskPhone(String phone) {
    final clean = phone.replaceAll(' ', '');
    if (clean.length < 7) return phone;
    return '${clean.substring(0, 2)}•• ••• ${clean.substring(clean.length - 3)}';
  }

  static String hours(double value) {
    return '${value.toStringAsFixed(2).replaceAll('.', ',')} giờ';
  }

  /// Loại bỏ dấu tiếng Việt để hỗ trợ tìm kiếm có dấu/không dấu nhất quán (KH01)
  static String normalizeSearch(String input) {
    const map = {
      'à': 'a', 'á': 'a', 'ả': 'a', 'ã': 'a', 'ạ': 'a',
      'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ẳ': 'a', 'ẵ': 'a', 'ặ': 'a',
      'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ẩ': 'a', 'ẫ': 'a', 'ậ': 'a',
      'đ': 'd',
      'è': 'e', 'é': 'e', 'ẻ': 'e', 'ẽ': 'e', 'ẹ': 'e',
      'ê': 'e', 'ề': 'e', 'ế': 'e', 'ể': 'e', 'ễ': 'e', 'ệ': 'e',
      'ì': 'i', 'í': 'i', 'ỉ': 'i', 'ĩ': 'i', 'ị': 'i',
      'ò': 'o', 'ó': 'o', 'ỏ': 'o', 'õ': 'o', 'ọ': 'o',
      'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ổ': 'o', 'ỗ': 'o', 'ộ': 'o',
      'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ở': 'o', 'ỡ': 'o', 'ợ': 'o',
      'ù': 'u', 'ú': 'u', 'ủ': 'u', 'ũ': 'u', 'ụ': 'u',
      'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ử': 'u', 'ữ': 'u', 'ự': 'u',
      'ỳ': 'y', 'ý': 'y', 'ỷ': 'y', 'ỹ': 'y', 'ỵ': 'y',
    };
    final lower = input.toLowerCase().trim();
    final sb = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      sb.write(map[ch] ?? ch);
    }
    return sb.toString();
  }
}
