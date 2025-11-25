import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/auth_service.dart';
import 'services/book_service.dart'; // ✅ ADICIONE ESTA LINHA
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Supabase
  await Supabase.initialize(
    url: Constants.supabaseUrl,
    anonKey: Constants.supabaseAnonKey,
  );

  print('✅ Supabase inicializado com sucesso!');

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<BookService>(
            create: (_) => BookService()), // ✅ ADICIONE ESTA LINHA
      ],
      child: MaterialApp(
        title: 'Supabase Auth App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final SupabaseClient _supabase = Supabase.instance.client;
  User? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkCurrentUser();
    _setupAuthListener();
  }

  void _checkCurrentUser() {
    final currentUser = _supabase.auth.currentUser;
    print('👤 Usuário atual: ${currentUser?.email ?? "Nenhum"}');

    setState(() {
      _currentUser = currentUser;
      _isLoading = false;
    });
  }

  void _setupAuthListener() {
    _supabase.auth.onAuthStateChange.listen((AuthState data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      print('🔄 Evento de auth: $event');
      print('📧 Usuário: ${session?.user.email ?? "Nenhum"}');

      setState(() {
        _currentUser = session?.user;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Carregando...'),
            ],
          ),
        ),
      );
    }

    return _currentUser != null ? HomeScreen() : LoginScreen();
  }
}
