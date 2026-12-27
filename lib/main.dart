import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'Repository/customer/user_repo.dart';
import 'Repository/customer/user_repo_impl.dart';
import 'viewmodel/customer/user_view_model.dart';

import 'Repository/partner/partner_auth_repository.dart';
import 'Repository/partner/partner_auth_repository_impl.dart';
import 'Repository/partner/table_repository.dart';
import 'Repository/partner/mock/mock_table_repository.dart';
import 'Repository/partner/order_repository.dart';
import 'Repository/partner/mock/mock_order_repository.dart';
import 'Repository/partner/menu_repository.dart';
import 'Repository/partner/mock/mock_menu_repository.dart';
import 'viewmodel/partner/partner_auth_view_model.dart';
import 'viewmodel/partner/dashboard_view_model.dart';
import 'viewmodel/partner/orders_view_model.dart';
import 'viewmodel/partner/profile_view_model.dart';
import 'viewmodel/partner/partner_shell_view_model.dart';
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

        Provider<PartnerAuthRepository>(
          create: (_) => PartnerAuthRepositoryImpl(),
        ),
        Provider<TableRepository>(
          create: (_) => MockTableRepository(),
        ),
        Provider<OrderRepository>(
          create: (context) => MockOrderRepository(
            tableRepository: context.read<TableRepository>(),
          ),
        ),

        Provider<MenuRepository>(
          create: (_) => MockMenuRepository(),
        ),
        ChangeNotifierProvider<PartnerAuthViewModel>(
          create: (context) => PartnerAuthViewModel(
            repository: context.read<PartnerAuthRepository>(),
          ),
        ),
        ChangeNotifierProvider<DashboardViewModel>(
          create: (context) => DashboardViewModel(
            repository: context.read<TableRepository>(),
          ),
        ),
        ChangeNotifierProvider<OrdersViewModel>(
          create: (context) => OrdersViewModel(
            repository: context.read<OrderRepository>(),
          ),
        ),
        ChangeNotifierProvider<ProfileViewModel>(
          create: (context) => ProfileViewModel(
            tableRepository: context.read<TableRepository>(),
            menuRepository: context.read<MenuRepository>(),
          ),
        ),
        ChangeNotifierProvider<PartnerShellViewModel>(
          create: (_) => PartnerShellViewModel(),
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
