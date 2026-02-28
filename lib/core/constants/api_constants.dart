/// API configuration constants for Bangumi API
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.bgm.tv';

  // Endpoints
  static const String calendar = '/calendar';
  static const String searchSubjects = '/v0/search/subjects';
  static const String subjects = '/v0/subjects';
  static const String users = '/v0/users';
  static const String collections = '/collections';

  // Image URLs
  static const String imageBaseUrl = 'https://lain.bgm.tv';

  /// Build full image URL from relative path
  static String buildImageUrl(String? path, {String size = 'large'}) {
    if (path == null || path.isEmpty) {
      return '';
    }
    if (path.startsWith('http')) {
      return path;
    }
    return '$imageBaseUrl/pic/$size/$path';
  }

  /// Build subject image URL
  static String buildSubjectImageUrl(int subjectId, {String type = 'cover'}) {
    return '$imageBaseUrl/subject/$type/$subjectId.jpg';
  }
}
