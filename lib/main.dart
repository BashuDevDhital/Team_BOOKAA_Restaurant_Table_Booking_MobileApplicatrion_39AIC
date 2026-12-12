
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'repository/user_repo.dart';
import 'repository/user_repo_impl.dart';
import 'viewmodel/user_view_model.dart';

import 'Repository/partner/booking_repository.dart';
import 'Repository/partner/menu_repository.dart';
import 'Repository/partner/mock/mock_booking_repository.dart';
import 'Repository/partner/mock/mock_menu_repository.dart';
import 'Repository/partner/mock/mock_notification_repository.dart';
import 'Repository/partner/mock/mock_order_repository.dart';
import 'Repository/partner/mock/mock_partner_profile_repository.dart';
import 'Repository/partner/mock/mock_promotion_repository.dart';
import 'Repository/partner/mock/mock_queue_repository.dart';
import 'Repository/partner/mock/mock_review_repository.dart';
import 'Repository/partner/notification_repository.dart';
import 'Repository/partner/order_repository.dart';
import 'Repository/partner/partner_profile_repository.dart';
import 'Repository/partner/promotion_repository.dart';
import 'Repository/partner/queue_repository.dart';
import 'Repository/partner/review_repository.dart';

import 'viewmodel/partner/notifications_view_model.dart';
import 'viewmodel/partner/partner_profile_view_model.dart';

import 'view/Authenciation/customer_authentication/auth_screens.dart';
import 'app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase before starting the app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BooKaaApp());
}

class BooKaaApp extends StatelessWidget {
  const BooKaaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserRepo>(
          create: (_) => UserRepoImpl(),
        ),

        ChangeNotifierProvider<UserViewModel>(
          create: (context) => UserViewModel(
            userRepo: context.read<UserRepo>(),
          ),
        ),

        Provider<OrderRepository>(
          create: (_) => MockOrderRepository(),
        ),

        Provider<BookingRepository>(
          create: (_) => MockBookingRepository(),
        ),

        Provider<PartnerProfileRepository>(
          create: (_) => MockPartnerProfileRepository(),
        ),

        Provider<QueueRepository>(
          create: (_) => MockQueueRepository(),
        ),

        Provider<NotificationRepository>(
          create: (_) => MockNotificationRepository(),
        ),

        Provider<ReviewRepository>(
          create: (_) => MockReviewRepository(),
        ),

        Provider<PromotionRepository>(
          create: (_) => MockPromotionRepository(),
        ),

        Provider<MenuRepository>(
          create: (_) => MockMenuRepository(),
        ),

        ChangeNotifierProvider<PartnerProfileViewModel>(
          create: (context) => PartnerProfileViewModel(
            repository: context.read<PartnerProfileRepository>(),
          ),
        ),

        ChangeNotifierProvider<NotificationsViewModel>(
          create: (context) => NotificationsViewModel(
            repository: context.read<NotificationRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Boo-KAA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
