import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repository/user_repo.dart';
import 'repository/user_repo_impl.dart';
import 'viewmodel/user_view_model.dart';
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
        Provider<UserRepo>(create: (_) => UserRepoImpl()),
        ChangeNotifierProvider<UserViewModel>(
          create: (context) => UserViewModel(userRepo: context.read<UserRepo>()),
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
