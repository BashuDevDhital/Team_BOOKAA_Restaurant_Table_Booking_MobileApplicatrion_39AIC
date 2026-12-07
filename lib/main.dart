import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repository/booking_repository.dart';
import 'repository/mock/mock_booking_repository.dart';
import 'repository/mock/mock_order_repository.dart';
import 'repository/mock/mock_partner_profile_repository.dart';
import 'repository/mock/mock_queue_repository.dart';
import 'repository/order_repository.dart';
import 'repository/partner_profile_repository.dart';
import 'repository/queue_repository.dart';
import 'viewmodel/partner/partner_profile_view_model.dart';
import 'view/Authenciation/Dashboard/auth_screens.dart';
import 'view/Authenciation/Widgets/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BooKaaApp());
}

class BooKaaApp extends StatelessWidget {
  const BooKaaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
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
        ChangeNotifierProvider<PartnerProfileViewModel>(
          create: (context) => PartnerProfileViewModel(
            repository: context.read<PartnerProfileRepository>(),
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
