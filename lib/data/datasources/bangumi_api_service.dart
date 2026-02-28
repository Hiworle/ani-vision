import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/anime_model.dart';
import '../models/calendar_day_model.dart';
import '../models/collection_model.dart';
import '../models/search_result_model.dart';

/// Bangumi API service for fetching anime data
class BangumiApiService {
  final ApiClient _apiClient;

  BangumiApiService(this._apiClient);

  /// Get calendar (7-day broadcast schedule)
  Future<List<CalendarDay>> getCalendar() async {
    final response = await _apiClient.get<List<dynamic>>(ApiConstants.calendar);
    if (response.data == null) {
      return [];
    }
    return response.data!
        .map((e) => CalendarDay.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Search subjects (anime, book, etc.)
  Future<SearchResult> searchSubjects({
    required String keyword,
    String sort = 'match',
    int? type,
    List<String>? tags,
    int limit = 25,
    int offset = 0,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      'offset': offset,
    };

    final body = <String, dynamic>{
      'keyword': keyword,
      'sort': sort,
    };

    if (type != null) {
      body['filter'] = {'type': [type]};
    }

    if (tags != null && tags.isNotEmpty) {
      body['filter'] = (body['filter'] as Map<String, dynamic>? ?? {});
      body['filter']['tag'] = tags;
    }

    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiConstants.searchSubjects,
      data: body,
      queryParameters: queryParams,
    );

    return SearchResult.fromJson(response.data ?? {});
  }

  /// Get subject details by ID
  Future<Anime> getSubject(int id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${ApiConstants.subjects}/$id',
    );
    return Anime.fromJson(response.data ?? {});
  }

  /// Get user collections
  Future<List<UserCollection>> getUserCollections(
    String username, {
    int? status,
    int limit = 30,
    int offset = 0,
  }) async {
    final queryParams = <String, dynamic>{
      'limit': limit,
      'offset': offset,
    };

    if (status != null) {
      queryParams['status'] = status;
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      '${ApiConstants.users}/$username${ApiConstants.collections}',
      queryParameters: queryParams,
    );

    if (response.data == null) {
      return [];
    }

    final listData = response.data!['list'];
    if (listData == null) {
      return [];
    }

    return (listData as List)
        .map((e) => UserCollection.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Get image URL for a subject
  String getImageUrl(String? imagePath, {String size = 'large'}) {
    return ApiConstants.buildImageUrl(imagePath, size: size);
  }

  /// Get subject cover image URL
  String getSubjectImageUrl(int subjectId) {
    return ApiConstants.buildSubjectImageUrl(subjectId);
  }
}
