# 🏦 Bank Verification API Setup Guide - Paystack Implementation

## ✅ API Keys Already Configured!

Your Paystack API keys are already set up in the service:

- **Public Key:** `pk_test_22f63cc2ad29a5a787f796b4bb35a7d53463d627`
- **Secret Key:** `sk_test_3b8e820f2802e5ed7dada7ae307cf3f39d2678f8`
- **Status:** ✅ Ready to use (Test mode)

### Quick Test:
1. Open the KYC page in your app
2. Select any Nigerian bank
3. Enter a 10-digit account number (e.g., `0123456789`)
4. Watch real-time verification with Paystack API!

## 🆓 Your Free Tier Benefits

### 1. Bank Account Verification (FREE)
```
GET https://api.paystack.co/bank/resolve?account_number={account_number}&bank_code={bank_code}
```
**Free Tier:** 50,000 requests/month

**Response:**
```json
{
  "status": true,
  "message": "Account number resolved",
  "data": {
    "account_number": "0123456789",
    "account_name": "JOHN DOE",
    "bank_id": 1
  }
}
```

### 2. Get Banks List (FREE)
```
GET https://api.paystack.co/bank?country=nigeria
```

**Response:**
```json
{
  "status": true,
  "message": "Banks retrieved",
  "data": [
    {
      "name": "Access Bank",
      "slug": "access-bank",
      "code": "044",
      "longcode": "044150149",
      "gateway": "emandate",
      "pay_with_bank": true,
      "active": true,
      "country": "Nigeria",
      "currency": "NGN",
      "type": "nuban",
      "id": 1
    }
  ]
}
```

### 3. BVN Verification (PREMIUM)
```
GET https://api.paystack.co/bank/resolve_bvn/{bvn}
```
**Note:** Requires premium plan

### 4. Identity Matching (PREMIUM)
```
POST https://api.paystack.co/identity/verifications/resolve
```
**Body:**
```json
{
  "first_name": "John",
  "last_name": "Doe",
  "account_number": "0123456789",
  "bank_code": "044",
  "type": "bank_account"
}
```

## 🔧 Implementation Examples

### Basic Account Verification
```dart
final result = await BankVerificationService.verifyAccount(
  accountNumber: '0123456789',
  bankCode: '044', // Access Bank
);

if (result['success']) {
  print('Account Name: ${result['account_name']}');
} else {
  print('Error: ${result['error']}');
}
```

### Get Banks List
```dart
final banks = await BankVerificationService.getBanks();
for (var bank in banks) {
  print('${bank['name']} - ${bank['code']}');
}
```

### Test Connection
```dart
final isConnected = await BankVerificationService.testConnection();
if (isConnected) {
  print('Paystack API is working!');
}
```

## 🔒 Security Best Practices

### For Development:
- ✅ Use test keys only (`sk_test_...`)
- ✅ Never commit secret keys to git
- ✅ Use environment variables or config files
- ✅ Test with Paystack test account numbers

### For Production:
- ✅ Use live keys (`sk_live_...`)
- ✅ Move API calls to backend server
- ✅ Implement rate limiting
- ✅ Add request logging and monitoring
- ✅ Use HTTPS only

## 📱 Testing Account Numbers

### Paystack Test Account Numbers:
- **Access Bank (044):** `0123456789` → "JOHN DOE"
- **GTB (058):** `0123456789` → "JANE SMITH"  
- **Zenith (057):** `0123456789` → "TEST ACCOUNT"
- **First Bank (011):** `3123456789` → "DEMO USER"

### Error Testing:
- **Invalid Account:** `1234567890` → Returns error
- **Wrong Bank Code:** Use non-existent code → Returns error
- **Invalid Length:** Less than 10 digits → Returns error

## 🚀 Production Deployment

### Environment Variables:
```bash
# .env file
PAYSTACK_SECRET_KEY=sk_live_your_live_secret_key
PAYSTACK_PUBLIC_KEY=pk_live_your_live_public_key
```

### Backend Implementation (Node.js):
```javascript
const express = require('express');
const axios = require('axios');
const app = express();

app.post('/api/verify-account', async (req, res) => {
  const { account_number, bank_code } = req.body;
  
  try {
    const response = await axios.get(
      `https://api.paystack.co/bank/resolve?account_number=${account_number}&bank_code=${bank_code}`,
      {
        headers: {
          'Authorization': `Bearer ${process.env.PAYSTACK_SECRET_KEY}`,
        },
      }
    );
    
    res.json(response.data);
  } catch (error) {
    res.status(500).json({ 
      status: false, 
      message: 'Verification failed',
      error: error.response?.data || error.message 
    });
  }
});
```

### Flutter Environment Config:
```dart
class Config {
  static const String paystackSecretKey = String.fromEnvironment(
    'PAYSTACK_SECRET_KEY',
    defaultValue: 'sk_test_your_test_key',
  );
}
```

## 📊 Monitoring & Analytics

### Paystack Dashboard:
1. **API Requests:** Monitor usage in real-time
2. **Error Rates:** Track failed verification attempts
3. **Usage Limits:** Set alerts for approaching limits
4. **Performance:** Monitor response times

### Rate Limiting Strategy:
```dart
class RateLimiter {
  static DateTime? _lastRequest;
  static const Duration _minInterval = Duration(milliseconds: 500);
  
  static Future<void> throttle() async {
    if (_lastRequest != null) {
      final elapsed = DateTime.now().difference(_lastRequest!);
      if (elapsed < _minInterval) {
        await Future.delayed(_minInterval - elapsed);
      }
    }
    _lastRequest = DateTime.now();
  }
}
```

## 🎯 Quick Start Checklist

- [ ] **Create Paystack account** (5 minutes)
- [ ] **Get test API keys** from dashboard
- [ ] **Update service file** with your secret key
- [ ] **Add HTTP dependency** to pubspec.yaml
- [ ] **Test with sample account numbers**
- [ ] **Implement error handling**
- [ ] **Add rate limiting** (optional)
- [ ] **Deploy to production** with live keys

## 💡 Pro Tips

1. **Cache bank list** to reduce API calls
2. **Implement retry logic** for network failures
3. **Use debouncing** for real-time verification
4. **Log verification attempts** for debugging
5. **Monitor API usage** to avoid limits
6. **Implement fallback** for offline scenarios

The free tier gives you **50,000 requests per month** - more than enough for most applications! 🚀