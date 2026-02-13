import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/kyc_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/tiers/presentation/pages/tiers_page.dart';
import '../../features/tiers/presentation/pages/tier_details_page.dart';
import '../../features/merchants/presentation/pages/merchant_details_page.dart';
import '../../features/payment/presentation/pages/payment_details_page.dart';
import '../../features/payment/presentation/pages/payment_success_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/kyc',
        name: 'kyc',
        builder: (context, state) => const KycPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/tiers',
        name: 'tiers',
        builder: (context, state) => const TiersPage(),
      ),
      GoRoute(
        path: '/tier-details/:tierId',
        name: 'tier-details',
        builder: (context, state) {
          final tierId = state.pathParameters['tierId']!;
          return TierDetailsPage(tierId: tierId);
        },
      ),
      GoRoute(
        path: '/merchant-details/:tierId/:merchantId/:slots',
        name: 'merchant-details',
        builder: (context, state) {
          final tierId = state.pathParameters['tierId']!;
          final merchantId = state.pathParameters['merchantId']!;
          final slots = int.parse(state.pathParameters['slots']!);
          return MerchantDetailsPage(
            tierId: tierId,
            merchantId: merchantId,
            selectedSlots: slots,
          );
        },
      ),
      GoRoute(
        path: '/payment-details/:tierId/:merchantId/:slots',
        name: 'payment-details',
        builder: (context, state) {
          final tierId = state.pathParameters['tierId']!;
          final merchantId = state.pathParameters['merchantId']!;
          final slots = int.parse(state.pathParameters['slots']!);
          return PaymentDetailsPage(
            tierId: tierId,
            merchantId: merchantId,
            numberOfSlots: slots,
          );
        },
      ),
      GoRoute(
        path: '/payment-success/:investmentId',
        name: 'payment-success',
        builder: (context, state) {
          final investmentId = state.pathParameters['investmentId']!;
          return PaymentSuccessPage(investmentId: investmentId);
        },
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
    ],
  );
}