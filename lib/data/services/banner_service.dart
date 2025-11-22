import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clubamgj/data/services/api_client.dart';

class BannerService {
  BannerService._private();
  static final BannerService instance = BannerService._private();

  final ValueNotifier<String?> bannerUrlNotifier = ValueNotifier(null);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    // First try backend
    try {
      final client = await ApiClient.create();
      final resp = await client.get('/banner');
      if (resp.statusCode == 200) {
        final body = jsonDecode(resp.body);
        final url = body['url'] as String?;
        bannerUrlNotifier.value = url;
        // persist locally as cache
        if (url != null) await prefs.setString('home_banner_url', url);
        return;
      }
    } catch (_) {
      // ignore and fallback to local
    }

    bannerUrlNotifier.value = prefs.getString('home_banner_url');
  }

  Future<void> setBannerUrl(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    // Try to persist on backend first
    try {
      final client = await ApiClient.create();
      final body = {'url': url};
      final resp = await client.put('/banner', body);
      if (resp.statusCode == 200) {
        final parsed = jsonDecode(resp.body);
        final saved = parsed['url'] as String?;
        if (saved == null) {
          await prefs.remove('home_banner_url');
          bannerUrlNotifier.value = null;
        } else {
          await prefs.setString('home_banner_url', saved);
          bannerUrlNotifier.value = saved;
        }
        return;
      }
    } catch (_) {
      // ignore and fallback to local persist
    }

    // fallback local
    if (url == null || url.isEmpty) {
      await prefs.remove('home_banner_url');
      bannerUrlNotifier.value = null;
    } else {
      await prefs.setString('home_banner_url', url);
      bannerUrlNotifier.value = url;
    }
  }
}
