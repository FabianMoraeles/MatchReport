import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'models/perfil.dart';
import 'services/perfiles_service.dart';
import 'screens/home_screen.dart';
import 'screens/reporte_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/nuevo_gasto_screen.dart';
import 'screens/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('es', null);
  runApp(const GastosApp());
}

class GastosApp extends StatelessWidget {
  const GastosApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF8A95), // rosa/coral suave
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
    );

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
      theme: baseTheme.copyWith(
        textTheme: GoogleFonts.nunitoTextTheme(baseTheme.textTheme),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const AppGate(),
    );
  }
}

/// Decide si mostrar el onboarding (elegir quién soy) o la app.
class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  final _perfilesService = PerfilesService();
  String? _miId;
  bool _idCargado = false;

  @override
  void initState() {
    super.initState();
    _cargarId();
    IdentidadLocal.version.addListener(_cargarId);
  }

  @override
  void dispose() {
    IdentidadLocal.version.removeListener(_cargarId);
    super.dispose();
  }

  Future<void> _cargarId() async {
    final id = await IdentidadLocal.obtener();
    if (!mounted) return;
    setState(() {
      _miId = id;
      _idCargado = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_idCargado) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<List<Perfil>>(
      stream: _perfilesService.perfilesStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final perfiles = snapshot.data!;
        final yo = perfiles.porId(_miId);

        // Sin identidad local, o mi perfil ya no existe → onboarding.
        if (_miId == null || yo == null) {
          return const OnboardingScreen();
        }

        return RootShell(perfiles: perfiles, miPerfilId: _miId!);
      },
    );
  }
}

/// Contenedor con BottomNavigationBar: Inicio, Reporte, Historial.
class RootShell extends StatefulWidget {
  final List<Perfil> perfiles;
  final String miPerfilId;

  const RootShell({
    super.key,
    required this.perfiles,
    required this.miPerfilId,
  });

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(perfiles: widget.perfiles, miPerfilId: widget.miPerfilId),
      ReporteScreen(perfiles: widget.perfiles),
      HistorialScreen(perfiles: widget.perfiles),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirNuevoGasto(
          context,
          perfiles: widget.perfiles,
          miPerfilId: widget.miPerfilId,
        ),
        icon: const Icon(Icons.add),
        label: const Text('Gasto'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Reporte'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
        ],
      ),
    );
  }
}
