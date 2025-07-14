import 'dart:convert';
import 'package:upcomes_tv_app/services/auth_service/api_service.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/models/content_models/movie_model.dart';
import 'package:upcomes_tv_app/models/content_models/series_model.dart';
import 'package:upcomes_tv_app/models/content_models/live_channels_model.dart';
import 'package:upcomes_tv_app/models/content_models/categories_model.dart';

class ContentService {
  // ===================== MOVIES =====================
  Future<List<BasicContent>> fetchMovies() async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/movies/fetch', isAuthRequired: false);

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((json) => BasicContent.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch movies: ${res.body}");
    }
  }

  Future<Movie> fetchMovieById(String id) async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/movies/fetch/$id', isAuthRequired: false);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return Movie.fromJson(data);
    } else {
      throw Exception("Failed to fetch movie: ${res.body}");
    }
  }

  Future<List<BasicContent>> fetchFeaturedBanner() async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/movies/featured_banner', isAuthRequired: false);

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((json) => BasicContent.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch featured banner: ${res.body}");
    }
  }

  // ===================== SERIES =====================
  Future<List<BasicContent>> fetchSeries() async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/series/fetch', isAuthRequired: false);

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((json) => BasicContent.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch series: ${res.body}");
    }
  }

  Future<Series> fetchSeriesById(String id) async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/series/fetch/$id', isAuthRequired: false);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return Series.fromJson(data);
    } else {
      throw Exception("Failed to fetch series: ${res.body}");
    }
  }

  // ===================== LIVE CHANNELS =====================
  Future<List<BasicContent>> fetchLiveChannels() async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/channels/fetch', isAuthRequired: false);

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((json) => BasicContent.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch live channels: ${res.body}");
    }
  }

  Future<LiveChannel> fetchLiveChannelById(String id) async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/channels/fetch/$id', isAuthRequired: false);

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return LiveChannel.fromJson(data);
    } else {
      throw Exception("Failed to fetch live channel: ${res.body}");
    }
  }

  // ===================== CATEGORIES =====================
  Future<Map<String, List<Category>>> fetchAllCategories() async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/categories/fetch_all', isAuthRequired: false);

    if (res.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(res.body);
      return {
        "movies": (data["movies"] as List)
            .map((json) => Category.fromJson(json))
            .toList(),
        "series": (data["series"] as List)
            .map((json) => Category.fromJson(json))
            .toList(),
        "live_channels": (data["live_channels"] as List)
            .map((json) => Category.fromJson(json))
            .toList(),
      };
    } else {
      throw Exception("Failed to fetch categories: ${res.body}");
    }
  }

  // ===================== RECOMMENDATIONS =====================
  Future<List<BasicContent>> fetchRecommendations() async {
    final res = await sendRequest(
        method: 'GET', endpoint: '/recommendations/random', isAuthRequired: false);

    if (res.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(res.body);
      final List<dynamic> recommendations = data['recommendations'] ?? [];
      return recommendations.map((json) => BasicContent.fromJson(json)).toList();
    } else {
      throw Exception("Failed to fetch recommendations: ${res.body}");
    }
  }
}
