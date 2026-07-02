import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'models/perfil.dart';
import 'services/perfiles_service.dart';
import 'theme/app_theme.dart';
import 'theme/temas.dart';
import 'widgets/loading_skeleton.dart';
import 'screens/onboarding_screen.dart';
import 'screens/root_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Autenticación anónima: cada dispositivo obtiene una identidad de Firebase
  // sin pedir login, requerida por las reglas de Firestore (auth != null).
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
  await initializeDateFormatting('es', null);
  await PreferenciaTema.cargar();
  runApp(const GastosApp());
}

class GastosApp extends StatefulWidget {
  const GastosApp({super.key});

  @override
  State<GastosApp> createState() => _GastosAppState();
}

class _GastosAppState extends State<GastosApp> {
  final _perfilesService = PerfilesService();
  String? _activoId;
  bool _idCargado = false;

  @override
  void initState() {
    super.initState();
    _cargarActivo();
    IdentidadLocal.version.addListener(_cargarActivo);
    PreferenciaTema.oscuro.addListener(_rebuild);
    PreferenciaTema.temaId.addListener(_rebuild);
  }

  @override
  void dispose() {
    IdentidadLocal.version.removeListener(_cargarActivo);
    PreferenciaTema.oscuro.removeListener(_rebuild);
    PreferenciaTema.temaId.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _cargarActivo() async {
    final id = await IdentidadLocal.obtener();
    if (!mounted) return;
    setState(() {
      _activoId = id;
      _idCargado = true;
    });
  }

  Widget _wrap(ThemeData theme, Widget home) {
    return MaterialApp(
      title: 'Gastos Pareja',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('en')],
      theme: theme,
      home: home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final oscuro = PreferenciaTema.oscuro.value;
    final tema = temaPorId(PreferenciaTema.temaId.value);

    if (!_idCargado) {
      return _wrap(
        construirTema(tema, accentPorDefecto, oscuro),
        const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return StreamBuilder<List<Perfil>>(
      stream: _perfilesService.perfilesStream(),
      builder: (context, snapshot) {
        final perfiles = snapshot.data;
        final activo = perfiles?.porId(_activoId);
        final accent = activo?.color ?? accentPorDefecto;
        final theme = construirTema(tema, accent, oscuro);

        if (perfiles == null) {
          return _wrap(
            theme,
            const Scaffold(body: LoadingSkeleton()),
          );
        }

        final Widget home;
        if (_activoId == null || activo == null) {
          home = const OnboardingScreen();
        } else {
          home = RootShell(perfiles: perfiles, activoId: _activoId!);
        }
        return _wrap(theme, home);
      },
    );
  }
}
