# Hapmasent Investment App - Setup Guide

## 🚀 Quick Start

This Flutter app is now ready to run! Here's what has been implemented:

### ✅ Completed Features

1. **Authentication System**
   - User registration and login
   - KYC verification with personal details
   - Secure authentication with Supabase

2. **Investment Tiers**
   - Tier 1 (Dawn): ₦25,000 minimum
   - Tier 2 (Dawn Plus): ₦50,000 minimum
   - Countdown timers for upcoming tiers
   - Slot availability tracking

3. **Merchant Selection**
   - 3 pre-configured merchants
   - Contact information (WhatsApp, Email)
   - Bank account details for payments

4. **Payment Flow**
   - 30-minute payment timer
   - Unique 6-digit reference code generation
   - Bank transfer instructions
   - Payment confirmation system

5. **Dashboard**
   - Investment tracking
   - ROI calculations
   - Payment schedules
   - User profile management

6. **Real-time Features**
   - Supabase integration for live updates
   - Admin-controlled investment activation
   - Weekly payment tracking

## 🛠 Setup Instructions

### 1. Install Dependencies
```bash
cd hapmasent
flutter pub get
```

### 2. Setup Supabase Database
1. Create a new Supabase project at https://supabase.com
2. Go to SQL Editor in your Supabase dashboard
3. Copy and paste the entire content from `supabase_schema.sql`
4. Run the SQL to create all tables and functions

### 3. Configure Environment
Update the `.env` file with your Supabase credentials:
```
SUPABASE_PROJECT_URL=your_project_url_here
SUPABASE_ANON_PUBLIC_KEY=your_anon_key_here
```

### 4. Run the App
```bash
flutter run
```

## 📱 App Flow

1. **Splash Screen** → Checks authentication status
2. **Login/Register** → User authentication
3. **KYC Verification** → Personal details collection
4. **Home Page** → Investment information and ROI calculations
5. **Tiers Page** → Available investment tiers with countdown
6. **Tier Details** → Slot selection and merchant choice
7. **Merchant Details** → Contact info and slot confirmation
8. **Payment Details** → 30-min timer, bank details, reference code
9. **Payment Success** → Confirmation and dashboard redirect
10. **Dashboard** → Investment tracking and earnings

## 🎨 Design Features

- **Green Theme**: Professional investment app aesthetic
- **Roboto Fonts**: Clean, readable typography
- **HeroIcons**: Consistent iconography
- **Nigerian Naira**: Proper currency formatting
- **Responsive Design**: Works on all screen sizes

## 🔐 Security Features

- Row Level Security (RLS) on all database tables
- User data isolation
- Secure authentication tokens
- Input validation and sanitization

## 📊 Admin Features (Database Ready)

The database is structured to support an admin web dashboard:
- Payment confirmation and investment activation
- Weekly ROI payment processing
- User management and KYC verification
- Tier management and slot control

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 📋 Database Tables

- `users` - User profiles and KYC data
- `tiers` - Investment tier configurations  
- `merchants` - Merchant information
- `investments` - User investments
- `weekly_payments` - ROI payment tracking

## 🔄 Real-time Updates

The app supports real-time synchronization:
- Investment status changes
- Payment confirmations  
- Weekly ROI distributions
- Admin dashboard updates

## 🚀 Deployment

For production deployment:
1. Update Supabase RLS policies as needed
2. Configure proper environment variables
3. Build release APK: `flutter build apk --release`
4. Test thoroughly on physical devices

## 📞 Support

For technical support or questions about the implementation, refer to the code comments and documentation within each feature module.

---

**The Hapmasent Investment App is now ready for use! 🎉**