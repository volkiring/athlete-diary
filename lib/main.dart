import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/workout_store.dart';
import 'screens/home_screen.dart';
import 'style.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = WorkoutStore(SharedPreferencesAsync());
  runApp(AthleteDiaryApp(store: store));
}

class AthleteDiaryApp extends StatefulWidget {
  const AthleteDiaryApp({super.key, required this.store});
  final WorkoutStore store;

  @override
  State<AthleteDiaryApp> createState() => _AthleteDiaryAppState();
}

class _AthleteDiaryAppState extends State<AthleteDiaryApp> {
  // Читаем данные один раз при запуске, а не при каждой перерисовке.
  late Future<void> _loading = widget.store.load();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, home) => MaterialApp(
        title: 'Дневник спортсмена',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: widget.store.darkMode ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('ru'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('ru')],
        home: home,
      ),
      child: FutureBuilder<void>(
        future: _loading,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            // Не открываем пустую форму поверх нечитаемого дневника.
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Не удалось открыть дневник'),
                    TextButton(
                      onPressed: () => setState(() {
                        _loading = widget.store.load();
                      }),
                      child: const Text('Попробовать снова'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return HomeScreen(store: widget.store);
        },
      ),
    );
  }
}
