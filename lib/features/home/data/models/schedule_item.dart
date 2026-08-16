import 'package:flutter/material.dart';

enum ActivityStatus { completed, active, upcoming }

/// One block of the nursery's daily routine.
///
/// [startMinutes]/[endMinutes] are minutes since midnight (UAE local time).
/// [ActivityStatus] is derived from them at read time via [statusAt] and never
/// stored — a `current` flag on the wire would go stale between polls, which is
/// why the contract does not carry one.
class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.startMinutes,
    required this.endMinutes,
    required this.title,
    required this.description,
    required this.iconKey,
  });

  final String id;
  final int startMinutes;
  final int endMinutes;
  final String title;
  final String description;
  final String? iconKey;

  factory ScheduleItem.fromJson(Map<String, dynamic> json) => ScheduleItem(
        id: json['id'] as String,
        startMinutes: (json['start_minutes'] as num).toInt(),
        endMinutes: (json['end_minutes'] as num).toInt(),
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        iconKey: json['icon_key'] as String?,
      );

  ActivityStatus statusAt(int nowMinutes) {
    if (nowMinutes >= endMinutes) return ActivityStatus.completed;
    if (nowMinutes >= startMinutes) return ActivityStatus.active;
    return ActivityStatus.upcoming;
  }

  String get startLabel => _formatMinutes(startMinutes);

  /// Unknown keys fall back rather than throwing — an admin can pick an icon
  /// this app has never seen (contract §2).
  IconData get icon => switch (iconKey) {
        'circle' => Icons.child_care,
        'breakfast' => Icons.free_breakfast_outlined,
        'learning' => Icons.menu_book_rounded,
        'arts' => Icons.palette_outlined,
        'sensory' => Icons.water_drop_outlined,
        'music' => Icons.music_note_outlined,
        'meal' => Icons.restaurant_outlined,
        'puzzle' => Icons.extension_outlined,
        'play' => Icons.sports_esports_outlined,
        _ => Icons.schedule,
      };
}

String _formatMinutes(int minutes) {
  final hour24 = (minutes ~/ 60) % 24;
  final minute = minutes % 60;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:${minute.toString().padLeft(2, '0')} $period';
}

/// Current time in the UAE (UTC+4, no daylight saving), as minutes since
/// midnight. Fixed offset rather than the device's zone: the routine is the
/// nursery's, so a travelling parent must still see the nursery's day.
int nowInUaeMinutes() {
  final uaeNow = DateTime.now().toUtc().add(const Duration(hours: 4));
  return uaeNow.hour * 60 + uaeNow.minute;
}
