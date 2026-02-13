import 'package:supabase_flutter/supabase_flutter.dart';
import 'network_service.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;
  
  // Auth methods
  static User? get currentUser => client.auth.currentUser;
  static bool get isLoggedIn => currentUser != null;
  
  // Sign up with network diagnostics
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    try {
      return await client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );
    } catch (e) {
      // Perform network diagnostics on error
      final diagnostics = await NetworkService.performNetworkDiagnostics();
      print('Network diagnostics: $diagnostics');
      
      if (!diagnostics['hasInternet']) {
        throw Exception('No internet connection available. Please check your network settings.');
      } else if (!diagnostics['canReachSupabase']) {
        throw Exception('Cannot reach Supabase servers. Please try again later.');
      }
      
      rethrow;
    }
  }
  
  // Sign in with network diagnostics
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      // Perform network diagnostics on error
      final diagnostics = await NetworkService.performNetworkDiagnostics();
      print('Network diagnostics: $diagnostics');
      
      if (!diagnostics['hasInternet']) {
        throw Exception('No internet connection available. Please check your network settings.');
      } else if (!diagnostics['canReachSupabase']) {
        throw Exception('Cannot reach Supabase servers. Please try again later.');
      }
      
      rethrow;
    }
  }
  
  // Sign out
  static Future<void> signOut() async {
    await client.auth.signOut();
  }
  
  // Database operations
  static PostgrestQueryBuilder from(String table) {
    return client.from(table);
  }
  
  // Real-time subscriptions
  static RealtimeChannel channel(String channelName) {
    return client.channel(channelName);
  }
}