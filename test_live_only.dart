// Test file for LIVE-ONLY Flutterwave API (No Mock Data)
// Run this with: dart test_live_only.dart

import 'lib/core/services/bank_verification_service.dart';

void main() async {
  print('🔥 Testing LIVE-ONLY Flutterwave API (No Mock Data)...\n');
  
  // Test 1: API Info
  print('📋 API Configuration:');
  final apiInfo = BankVerificationService.getApiInfo();
  apiInfo.forEach((key, value) {
    print('   $key: $value');
  });
  print('');
  
  // Test 2: Connection Test
  print('🔗 Testing Live API Connection...');
  final connectionTest = await BankVerificationService.testConnection();
  if (connectionTest['success']) {
    print('   ✅ Live API connection successful!');
    print('   📝 Test result: ${connectionTest['data']}');
  } else {
    print('   ❌ Live API connection failed: ${connectionTest['error']}');
  }
  print('');
  
  // Test 3: Get Banks List (Live Only)
  print('🏦 Loading Banks from Flutterwave (Live Only)...');
  try {
    final banks = await BankVerificationService.getBanks();
    print('   ✅ Found ${banks.length} banks from live API');
    print('   📝 Sample banks:');
    for (int i = 0; i < 5 && i < banks.length; i++) {
      print('      ${banks[i]['name']} (${banks[i]['code']})');
    }
  } catch (e) {
    print('   ❌ Failed to load banks: $e');
    print('   🚨 NO FALLBACK - This will cause app errors!');
  }
  print('');
  
  // Test 4: Account Verification (Live Only)
  print('💳 Testing Live Account Verification...');
  
  final testCases = [
    {'account': '0690000031', 'bank': '044', 'desc': 'Valid Flutterwave Test Account'},
    {'account': '0690000032', 'bank': '044', 'desc': 'Another Valid Test Account'},
    {'account': '1234567890', 'bank': '044', 'desc': 'Invalid Account Number'},
    {'account': '0690000031', 'bank': '058', 'desc': 'Valid Account, Different Bank'},
  ];
  
  for (var testCase in testCases) {
    print('   Testing: ${testCase['desc']}');
    print('   Account: ${testCase['account']} | Bank: ${testCase['bank']}');
    
    try {
      final result = await BankVerificationService.verifyAccount(
        accountNumber: testCase['account']!,
        bankCode: testCase['bank']!,
      );
      
      if (result['success']) {
        print('      ✅ SUCCESS: ${result['account_name']}');
        print('         Bank: ${result['bank_name']}');
        print('         Live Data: ${result['is_live'] == true ? 'YES' : 'NO'}');
      } else {
        print('      ❌ FAILED: ${result['error']}');
        print('         Status Code: ${result['statusCode']}');
      }
    } catch (e) {
      print('      💥 EXCEPTION: $e');
    }
    
    print(''); // Add spacing between tests
    await Future.delayed(const Duration(seconds: 1)); // Rate limiting
  }
  
  print('🎯 LIVE-ONLY Test Summary:');
  print('✅ All data comes from Flutterwave API');
  print('❌ No mock data fallbacks');
  print('🚨 API failures will cause real errors');
  print('🔥 This is production-ready behavior');
  print('');
  print('💡 For production use:');
  print('   - Monitor API usage and errors');
  print('   - Implement proper error handling in UI');
  print('   - Consider caching bank lists');
  print('   - Add retry mechanisms for network issues');
}