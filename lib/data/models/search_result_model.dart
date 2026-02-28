import 'package:equatable/equatable.dart';
import 'anime_model.dart';

/// Search result model for subject search API
class SearchResult extends Equatable {
  final List<Anime> data;
  final int total;
  final int offset;
  final int limit;

  const SearchResult({
    required this.data,
    required this.total,
    required this.offset,
    required this.limit,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      data: (json['data'] as List?)
              ?.map((e) => Anime.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      offset: json['offset'] ?? 0,
      limit: json['limit'] ?? 20,
    );
  }

  bool get hasMore => offset + limit < total;

  @override
  List<Object?> get props => [data, total, offset, limit];
}
