import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_routes.dart';
import 'cubit/ai_cubit.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/barbers_cubit.dart';
import 'cubit/bookings_cubit.dart';
import 'data/ai_service.dart';
import 'data/api_client.dart';
import 'data/prefs_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPrefs = await SharedPreferences.getInstance();
  final prefs = PrefsStore(sharedPrefs);
  runApp(SartaroshGoApp(prefs: prefs));
}

class SartaroshGoApp extends StatefulWidget {
  const SartaroshGoApp({super.key, required this.prefs});

  final PrefsStore prefs;

  @override
  State<SartaroshGoApp> createState() => _SartaroshGoAppState();
}

class _SartaroshGoAppState extends State<SartaroshGoApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final ApiClient _apiClient;
  late final AiService _aiService;
  late final AuthCubit _authCubit;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient(
      baseUrl: widget.prefs.baseUrl,
      onUnauthorized: _onUnauthorized,
    );
    _aiService = AiService();
    _authCubit = AuthCubit(_apiClient, widget.prefs);
  }

  void _onUnauthorized() {
    _authCubit.handleUnauthorized();
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  void dispose() {
    _authCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.prefs),
        RepositoryProvider.value(value: _apiClient),
        RepositoryProvider.value(value: _aiService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authCubit),
          BlocProvider(
            create: (_) => BarbersCubit(_apiClient, widget.prefs),
          ),
          BlocProvider(
            create: (_) => BookingsCubit(_apiClient),
          ),
          BlocProvider(
            create: (_) => AiCubit(_aiService, widget.prefs),
          ),
        ],
        child: MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'SartaroshGo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(),
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}
