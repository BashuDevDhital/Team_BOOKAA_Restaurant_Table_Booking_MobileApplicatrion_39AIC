import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Repository/partner/partner_auth_repository.dart';
import 'Repository/partner/mock/mock_partner_auth_repository.dart';
import 'viewmodel/partner/partner_auth_view_model.dart';
import 'view/Authenciation/customer_authentication/auth_screens.dart';
import 'app_theme.dart';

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
        Provider<PartnerAuthRepository>(
          create: (_) => MockPartnerAuthRepository(),
        ),
        ChangeNotifierProvider<PartnerAuthViewModel>(
          create: (context) => PartnerAuthViewModel(
            repository: context.read<PartnerAuthRepository>(),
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
