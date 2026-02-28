import 'package:equatable/equatable.dart';
import 'anime_model.dart';

/// User collection model
class UserCollection extends Equatable {
  final int id;
  final Anime subject;
  final CollectionStatus status;
  final int? epStatus;
  final int? totalEps;
  final int? lastWatchedEp;
  final String? lastTouch;
  final String? comment;
  final List<String>? tags;
  final int? rating;
  final bool? private;

  const UserCollection({
    required this.id,
    required this.subject,
    required this.status,
    this.epStatus,
    this.totalEps,
    this.lastWatchedEp,
    this.lastTouch,
    this.comment,
    this.tags,
    this.rating,
    this.private,
  });

  factory UserCollection.fromJson(Map<String, dynamic> json) {
    return UserCollection(
      id: json['id'] ?? 0,
      subject: Anime.fromJson(json['subject'] as Map<String, dynamic>),
      status: CollectionStatus.fromString(json['status']?['id']),
      epStatus: json['ep_status'],
      totalEps: json['subject']?['eps'],
      lastWatchedEp: json['last_ep_status'],
      lastTouch: json['last_touch'],
      comment: json['comment'],
      tags: json['tags'] != null
          ? (json['tags'] as List).map((e) => e.toString()).toList()
          : null,
      rating: json['rating'],
      private: json['private'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject': subject.toJson(),
      'status': {'id': status.value, 'name': status.label},
      'ep_status': epStatus,
      'last_ep_status': lastWatchedEp,
      'last_touch': lastTouch,
      'comment': comment,
      'tags': tags,
      'rating': rating,
      'private': private,
    };
  }

  double get progress {
    if (totalEps == null || totalEps == 0 || epStatus == null) return 0;
    return epStatus! / totalEps!;
  }

  @override
  List<Object?> get props => [id, subject, status, epStatus];
}

/// Collection status enum
enum CollectionStatus {
  wish(1, 'wish', '想看'),
  watch(2, 'watch', '在看'),
  watched(3, 'watched', '看完'),
  dropped(4, 'dropped', '抛弃'),
  onHold(5, 'on_hold', '搁置');

  final int value;
  final String key;
  final String label;

  const CollectionStatus(this.value, this.key, this.label);

  static CollectionStatus fromString(dynamic value) {
    if (value == null) return CollectionStatus.wish;
    if (value is int) {
      return CollectionStatus.values.firstWhere(
        (e) => e.value == value,
        orElse: () => CollectionStatus.wish,
      );
    }
    return CollectionStatus.wish;
  }
}
