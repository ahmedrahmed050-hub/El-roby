import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/library_provider.dart';
import 'screens/main_shell.dart';
import 'services/audio_player_controller.dart';
import 'services/firebase_service.dart';
import 'services/local_audio_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseService = FirebaseService();
  await firebaseService.initialize();

  final localAudioService = LocalAudioService();

  runApp(
    MusicApp(
      firebaseService: firebaseService,
      localAudioService: localAudioService,
    ),
  );
}

class MusicApp extends StatelessWidget {
  const MusicApp({
    super.key,
    required this.firebaseService,
    required this.localAudioService,
  });

  final FirebaseService firebaseService;
  final LocalAudioService localAudioService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirebaseService>.value(value: firebaseService),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(firebaseService: firebaseService),
        ),
        ChangeNotifierProvider<LibraryProvider>(
          create: (_) => LibraryProvider(
            firebaseService: firebaseService,
            localAudioService: localAudioService,
          )..initialize(),
        ),
        ChangeNotifierProvider<AudioPlayerController>(
          create: (_) => AudioPlayerController(
            firebaseService: firebaseService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'El roby',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.darkTheme(),
        home: const MainShell(),
      ),
    );
  }
}
