import 'dart:io';
import 'package:http/http.dart' as http;

class NetworkService {
  static Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }
  
  static Future<bool> canReachSupabase() async {
    try {
      final response = await http.get(
        Uri.parse('https://qchjdsowtzppajcdkuin.supabase.co/rest/v1/'),
        headers: {'apikey': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFjaGpkc293dHpwcGFqY2RrdWluIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc5MDY3MzUsImV4cCI6MjA4MzQ4MjczNX0.pCzZG0eWaxKzWhQdiTl1YZgOR4-fPxuXHQcTE0jAr8M'},
      ).timeout(const Duration(seconds: 10));
      
      return response.statusCode == 200 || response.statusCode == 401; // 401 is expected without proper auth
    } catch (e) {
      print('Supabase connectivity test failed: $e');
      return false;
    }
  }
  
  static Future<Map<String, dynamic>> performNetworkDiagnostics() async {
    final hasInternet = await hasInternetConnection();
    final canReachSupabase = hasInternet ? await NetworkService.canReachSupabase() : false;
    
    return {
      'hasInternet': hasInternet,
      'canReachSupabase': canReachSupabase,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}