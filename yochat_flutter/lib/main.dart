import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_list_screen.dart';

import 'services/cache_service.dart';
import 'services/data_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Local Cache FIRST for Instant Cold Start
  await CacheService.init();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const YoChatApp(),
    ),
  );
}

class YoChatApp extends StatelessWidget {
  const YoChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YoChat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          // Only show splash if we are truly at a cold start with no user found yet
          if (auth.isLoading && auth.user == null) {
            return const _SplashScreen();
          }
          
          if (auth.user != null) {
            return PresenceManager(
              uid: auth.user!.uid,
              child: const ChatListScreen(),
            );
          }
          
          return const AuthScreen();
        },
      ),
    );
  }
}

class PresenceManager extends StatefulWidget {
  final String uid;
  final Widget child;
  const PresenceManager({super.key, required this.uid, required this.child});

  @override
  State<PresenceManager> createState() => _PresenceManagerState();
}

class _PresenceManagerState extends State<PresenceManager> with WidgetsBindingObserver {
  final _dataService = DataService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setPresence(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _setPresence(true);
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _setPresence(false);
    }
  }

  void _setPresence(bool isOnline) {
    _dataService.setUserOnline(widget.uid, isOnline);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'YO/CHAT',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 48, letterSpacing: -2.0),
            ),
            const SizedBox(height: 20),
            Container(
              width: 40,
              height: 4,
              color: Colors.black,
            ),
            const SizedBox(height: 20),
            const Text(
              'INITIALIZING PROTOCOL...',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 2.0),
            ),
          ],
        ),
      ),
    );
  }
}
