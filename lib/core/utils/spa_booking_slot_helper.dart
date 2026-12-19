import 'package:flutter/foundation.dart';
import '../../models/manager_ops_models.dart';
import '../../models/spa_models.dart';

/// Kết quả kiểm tra 1 mốc giờ đặt trên lưới 30 phút (áp dụng công thức thời lượng + 15 phút dọn)
@immutable
class BookingSlotAvailability {
  const BookingSlotAvailability({
    required this.startTime,
    required this.serviceEndTime,
    required this.cleanupEndTime,
    required this.isAvailable,
    this.assignedRoomBed,
    this.assignedTechnicians = const [],
    this.unavailableReason,
  });

  final DateTime startTime;
  final DateTime serviceEndTime;
  final DateTime cleanupEndTime;
  final bool isAvailable;
  final String? assignedRoomBed;
  final List<AppAccount> assignedTechnicians;
  final String? unavailableReason;
}

/// Bộ tính lưới mốc 30 phút & công thức chiếm tài nguyên (+15 phút dọn phòng) — QD04/QD05
/// Ví dụ chuẩn: dịch vụ 30p đặt 09:30 -> phục vụ xong 10:00, dọn xong 10:15 ->
/// mốc 10:00 bị khóa cho tài nguyên đó, chỉ mở từ mốc 10:30 kế tiếp.
abstract final class SpaBookingSlotHelper {
  static const int cleanupMinutes = 15;
  static const int gridStepMinutes = 30;

  /// Làm tròn thời điểm dọn xong lên mốc 30 phút kế tiếp
  static DateTime nextGridSlotFrom(DateTime cleanupEnd) {
    final rem = cleanupEnd.minute % gridStepMinutes;
    if (rem == 0) return cleanupEnd;
    return cleanupEnd.add(Duration(minutes: gridStepMinutes - rem));
  }

  /// Sinh toàn bộ lưới mốc 30 phút trong ngày (08:30 → 18:00) kèm trạng thái khả dụng
  static List<BookingSlotAvailability> generateSlots({
    required DateTime date,
    required DateTime now,
    required int durationMinutes,
    required int guestCount,
    required List<RoomBedResource> roomBeds,
    required List<BookingRecord> existingBookings,
    required List<AppAccount> branchTechnicians,
    String? preferredRoomBedId,
    String? ignoreBookingId,
  }) {
    final slots = <BookingSlotAvailability>[];
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    // 08:30 → 18:00 cách nhau đúng 30 phút
    var cursor = DateTime(date.year, date.month, date.day, 8, 30);
    final lastStart = DateTime(date.year, date.month, date.day, 18, 0);

    final activeBookings = existingBookings.where((b) {
      if (ignoreBookingId != null && b.id == ignoreBookingId) return false;
      if (b.statusLabel == 'Đã hủy' || b.statusLabel == 'Không đến') {
        return false;
      }
      return b.startTime.year == date.year &&
          b.startTime.month == date.month &&
          b.startTime.day == date.day;
    }).toList();

    final candidateRooms = preferredRoomBedId != null
        ? roomBeds.where((r) => r.id == preferredRoomBedId).toList()
        : roomBeds.where((r) => r.state != RoomBedState.maintenance).toList();

    while (!cursor.isAfter(lastStart)) {
      final serviceEnd = cursor.add(Duration(minutes: durationMinutes));
      final cleanupEnd = serviceEnd.add(const Duration(minutes: cleanupMinutes));

      if (isToday && cursor.isBefore(now)) {
        slots.add(
          BookingSlotAvailability(
            startTime: cursor,
            serviceEndTime: serviceEnd,
            cleanupEndTime: cleanupEnd,
            isAvailable: false,
            unavailableReason: 'Đã qua giờ hiện tại',
          ),
        );
        cursor = cursor.add(const Duration(minutes: gridStepMinutes));
        continue;
      }

      // Kiểm tra các phòng/giường trống suốt [cursor, cleanupEnd]
      final freeRooms = <RoomBedResource>[];
      String? cleanupBlockReason;

      for (final room in candidateRooms) {
        if (room.state == RoomBedState.maintenance) continue;

        // Nếu là hôm nay và phòng đang phục vụ / đang dọn -> phải >= cleanupEndTime!
        if (isToday && room.cleanupEndTime != null) {
          if (cursor.isBefore(room.cleanupEndTime!)) {
            final nextSlot = nextGridSlotFrom(room.cleanupEndTime!);
            final cEnd =
                '${room.cleanupEndTime!.hour.toString().padLeft(2, '0')}:${room.cleanupEndTime!.minute.toString().padLeft(2, '0')}';
            final nSlot =
                '${nextSlot.hour.toString().padLeft(2, '0')}:${nextSlot.minute.toString().padLeft(2, '0')}';
            cleanupBlockReason ??=
                '${room.name} đang dọn đến $cEnd (+15p dọn) → mở từ $nSlot';
            continue;
          }
        }

        // Kiểm tra trùng với các lịch hẹn đã đặt trên cùng phòng/giường (tính đủ +15p dọn!)
        var roomConflict = false;
        for (final b in activeBookings) {
          if (!b.roomBed.contains(room.name.split(' · ').first)) continue;
          final bStart = b.startTime;
          final bCleanupEnd = bStart
              .add(Duration(minutes: b.durationMinutes + cleanupMinutes));
          final overlaps =
              cursor.isBefore(bCleanupEnd) && cleanupEnd.isAfter(bStart);
          if (overlaps) {
            roomConflict = true;
            final nextSlot = nextGridSlotFrom(bCleanupEnd);
            final cEnd =
                '${bCleanupEnd.hour.toString().padLeft(2, '0')}:${bCleanupEnd.minute.toString().padLeft(2, '0')}';
            final nSlot =
                '${nextSlot.hour.toString().padLeft(2, '0')}:${nextSlot.minute.toString().padLeft(2, '0')}';
            cleanupBlockReason ??=
                'Trùng lịch ${b.code} (dọn xong $cEnd) → mở từ $nSlot';
            break;
          }
        }

        if (!roomConflict) {
          freeRooms.add(room);
        }
      }

      // Kiểm tra KTV rảnh suốt [cursor, serviceEnd]
      final freeKtvs = <AppAccount>[];
      for (final ktv in branchTechnicians) {
        var ktvBusy = false;
        for (final b in activeBookings) {
          if (b.technicianId != ktv.id) continue;
          final bStart = b.startTime;
          final bEnd = bStart.add(Duration(minutes: b.durationMinutes));
          if (cursor.isBefore(bEnd) && serviceEnd.isAfter(bStart)) {
            ktvBusy = true;
            break;
          }
        }
        if (!ktvBusy) freeKtvs.add(ktv);
      }

      final enoughRooms = freeRooms.length >= guestCount;
      final enoughKtvs = freeKtvs.length >= guestCount;

      if (enoughRooms && enoughKtvs) {
        final roomLabel = guestCount == 1
            ? freeRooms.first.name
            : '${freeRooms.first.name} + ${freeRooms[1].name}';
        slots.add(
          BookingSlotAvailability(
            startTime: cursor,
            serviceEndTime: serviceEnd,
            cleanupEndTime: cleanupEnd,
            isAvailable: true,
            assignedRoomBed: roomLabel,
            assignedTechnicians: freeKtvs.take(guestCount).toList(),
          ),
        );
      } else {
        slots.add(
          BookingSlotAvailability(
            startTime: cursor,
            serviceEndTime: serviceEnd,
            cleanupEndTime: cleanupEnd,
            isAvailable: false,
            unavailableReason: !enoughRooms
                ? (cleanupBlockReason ?? 'Không đủ phòng/giường trống (+15p dọn)')
                : 'Không đủ KTV rảnh chuyên môn phù hợp',
          ),
        );
      }

      cursor = cursor.add(const Duration(minutes: gridStepMinutes));
    }

    return slots;
  }
}
