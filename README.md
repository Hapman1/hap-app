# Hapmasent Investment App

A Flutter mobile application for Hapmasent Investment Enterprise that allows users to invest in tiers and earn weekly ROI.

## Features

- **User Authentication**: Register, login, and KYC verification
- **Investment Tiers**: Multiple investment tiers with different minimum amounts
- **Merchant Selection**: Choose from 3 trusted merchants for each investment
- **Real-time Payment**: 30-minute payment timer with unique reference codes
- **Dashboard**: Track investments, earnings, and payment schedules
- **Weekly ROI**: 7% weekly returns for 6 months + 25% capital return

## Investment Tiers

### Tier 1 (Dawn)
- Minimum Investment: ₦25,000
- Slots: 50 (max 5 per user)
- Slot Sales: Feb 12 - Mar 1, 2026
- Investment Period: Mar 1 - Aug 30, 2026
- Final Payment: Aug 31, 2026

### Tier 2 (Dusk)
- Minimum Investment: ₦50,000
- Slots: 50 (max 5 per user)
- Slot Sales: Apr 15 - Apr 30, 2026
- Investment Period: May 1 - Nov 30, 2026
- Final Payment: Nov 30, 2026

## Merchants

1. **Aminat Lawal**
   - WhatsApp: 08122336699
   - Email: aminat@gmail.com

2. **Collins Anifowose**
   - WhatsApp: 07022336699
   - Email: collins@gmail.com

3. **Edima Joy**
   - WhatsApp: 07055889911
   - Email: Edima@gmail.com

## Setup Instructions

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Dart SDK
- Android Studio / VS Code
- Supabase account

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd hapmasent
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Supabase**
   - Create a new Supabase project
   - Run the SQL schema from `supabase_schema.sql` in your Supabase SQL editor
   - Update the `.env` file with your Supabase credentials:
     ```
     SUPABASE_PROJECT_URL=your_supabase_url
     SUPABASE_ANON_PUBLIC_KEY=your_supabase_anon_key
     ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── core/
│   ├── models/          # Data models
│   ├── services/        # Supabase service
│   ├── theme/          # App theme and colors
│   └── router/         # Navigation routing
├── features/
│   ├── auth/           # Authentication (login, register, KYC)
│   ├── home/           # Home page with investment info
│   ├── tiers/          # Investment tiers
│   ├── merchants/      # Merchant selection
│   ├── payment/        # Payment flow
│   ├── dashboard/      # User dashboard
│   └── splash/         # Splash screen
└── main.dart           # App entry point
```

## Database Schema

The app uses Supabase with the following main tables:
- `users` - User profiles and KYC data
- `tiers` - Investment tier configurations
- `merchants` - Merchant information
- `investments` - User investments
- `weekly_payments` - ROI payment tracking

## Key Features Implementation

### Authentication Flow
1. Splash screen checks auth status
2. Login/Register with email and password
3. KYC form for user verification
4. Redirect to home after completion

### Investment Flow
1. View available tiers on home page
2. Select tier and view details
3. Choose number of slots (1-5)
4. Select merchant from 3 options
5. Payment page with 30-minute timer
6. Unique 6-digit reference code generation
7. Payment confirmation and success page

### Dashboard Features
- Investment summary cards
- Active investment tracking
- Weekly payment calendar
- ROI calculation and display

## Design Guidelines

- **Colors**: Green theme (primary: #22C55E, dark: #16A34A)
- **Typography**: Roboto font family
- **Icons**: HeroIcons package
- **Currency**: Nigerian Naira (₦) without decimals
- **UI**: Clean, professional, and modern design

## Real-time Features

The app supports real-time updates through Supabase:
- Investment status changes
- Payment confirmations
- Weekly ROI payments
- Admin dashboard synchronization

## Security

- Row Level Security (RLS) enabled on all tables
- Users can only access their own data
- Secure authentication with Supabase Auth
- Input validation and sanitization

## Admin Features

The database is designed to support an admin web dashboard that can:
- Confirm payments and activate investments
- Manage tier availability and dates
- Process weekly ROI payments
- Monitor user activities

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is proprietary to Hapmasent Investment Enterprise.