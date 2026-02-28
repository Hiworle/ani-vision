import 'package:equatable/equatable.dart';
import 'anime_model.dart';

/// Calendar day model representing a day's anime broadcast
class CalendarDay extends Equatable {
  final Weekday weekday;
  final List<Anime> items;

  const CalendarDay({
    required this.weekday,
    this.items = const [],
  });

  factory CalendarDay.fromJson(Map<String, dynamic> json) {
    final weekdayJson = json['weekday'] as Map<String, dynamic>?;
    return CalendarDay(
      weekday: weekdayJson != null
          ? Weekday.fromJson(weekdayJson)
          : const Weekday(en: '', cn: '', ja: '', id: 0),
      items: (json['items'] as List?)
              ?.map((e) => Anime.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [weekday, items];
}

/// Weekday model
class Weekday extends Equatable {
  final String en;
  final String cn;
  final String ja;
  final int id;

  const Weekday({
    required this.en,
    required this.cn,
    required this.ja,
    required this.id,
  });

  factory Weekday.fromJson(Map<String, dynamic> json) {
    return Weekday(
      en: json['en'] ?? '',
      cn: json['cn'] ?? '',
      ja: json['ja'] ?? '',
      id: json['id'] ?? 0,
    );
  }

  String get displayName => cn.isNotEmpty ? cn : en;

  @override
  List<Object?> get props => [en, cn, ja, id];
}
