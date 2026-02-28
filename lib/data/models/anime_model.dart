import 'package:equatable/equatable.dart';

/// Anime subject model for Bangumi API
class Anime extends Equatable {
  final int id;
  final String name;
  final String? nameCn;
  final String? summary;
  final String? image;
  final SubjectType type;
  final int? eps;
  final double? rating;
  final int? rank;
  final int? totalViews;
  final int? totalReviews;
  final List<String>? tags;
  final String? airDate;
  final String? airWeekday;
  final Map<String, dynamic>? images;

  const Anime({
    required this.id,
    required this.name,
    this.nameCn,
    this.summary,
    this.image,
    this.type = SubjectType.anime,
    this.eps,
    this.rating,
    this.rank,
    this.totalViews,
    this.totalReviews,
    this.tags,
    this.airDate,
    this.airWeekday,
    this.images,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      nameCn: json['name_cn'],
      summary: json['summary'],
      image: json['image'],
      type: SubjectType.fromString(json['type']),
      eps: json['eps'],
      rating: json['rating'] != null
          ? (json['rating'] is num
              ? (json['rating'] as num).toDouble()
              : double.tryParse(json['rating'].toString()))
          : null,
      rank: json['rank'],
      totalViews: json['total_views'] ?? json['collects']?['cnt'],
      totalReviews: json['total_reviews'] ?? json['comments']?['cnt'],
      tags: json['tags'] != null
          ? (json['tags'] as List).map((e) => e['name'].toString()).toList()
          : null,
      airDate: json['air_date'],
      airWeekday: json['air_weekday']?.toString(),
      images: json['images'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_cn': nameCn,
      'summary': summary,
      'image': image,
      'type': type.value,
      'eps': eps,
      'rating': rating,
      'rank': rank,
      'total_views': totalViews,
      'total_reviews': totalReviews,
      'tags': tags,
      'air_date': airDate,
      'air_weekday': airWeekday,
      'images': images,
    };
  }

  String get displayName => nameCn?.isNotEmpty == true ? nameCn! : name;

  String? get largeImage => images?['large'] as String?;
  String? get mediumImage => images?['medium'] as String?;
  String? get smallImage => images?['small'] as String?;

  @override
  List<Object?> get props => [id, name, nameCn, type];
}

/// Subject type enum
enum SubjectType {
  anime(1, 'anime', '动画'),
  book(2, 'book', '书籍'),
  music(3, 'music', '音乐'),
  game(4, 'game', '游戏'),
  real(6, 'real', '三次元');

  final int value;
  final String key;
  final String label;

  const SubjectType(this.value, this.key, this.label);

  static SubjectType fromString(dynamic value) {
    if (value == null) return SubjectType.anime;
    if (value is int) {
      return SubjectType.values.firstWhere(
        (e) => e.value == value,
        orElse: () => SubjectType.anime,
      );
    }
    return SubjectType.anime;
  }
}
