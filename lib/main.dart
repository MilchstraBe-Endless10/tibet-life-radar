import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'catalog.dart';
part 'ui.dart';
part 'home.dart';
part 'discover.dart';
part 'detail.dart';
part 'community.dart';
part 'personal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(RadarApp(Radar(prefs)));
}

class Radar extends ChangeNotifier {
  final SharedPreferences prefs;
  Radar(this.prefs);
  List<String> list(String key) => prefs.getStringList(key) ?? [];
  bool has(String key, String value) => list(key).contains(value);
  String read(String key, [String fallback = '']) =>
      prefs.getString(key) ?? fallback;
  int get area => areas.indexOf(read('area', '拉萨')).clamp(0, areas.length - 1);
  void save(String key, String value) {
    prefs.setString(key, value);
    notifyListeners();
  }

  void setList(String key, List<String> values) {
    prefs.setStringList(key, values);
    notifyListeners();
  }

  void toggle(String key, String value) {
    final a = [...list(key)];
    if (!a.remove(value)) a.insert(0, value);
    setList(key, a);
  }

  void add(String key, String value) => setList(
    key,
    [value, ...list(key).where((s) => s != value)].take(50).toList(),
  );
}

class Scope extends InheritedNotifier<Radar> {
  const Scope(Radar data, {required super.child}) : super(notifier: data);
}

Radar data(BuildContext c) =>
    c.dependOnInheritedWidgetOfExactType<Scope>()!.notifier!;

class RadarApp extends StatelessWidget {
  final Radar store;
  const RadarApp(this.store, {super.key});
  @override
  Widget build(BuildContext context) => Scope(
    store,
    child: MaterialApp(
      title: '西藏生活雷达',
      debugShowCheckedModeBanner: false,
      locale: const Locale('zh', 'CN'),
      supportedLocales: const [Locale('zh', 'CN')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          surface: paper,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleSpacing: 0,
          titleTextStyle: TextStyle(
            fontFamily: "Roboto",
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: soft,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const Root(),
    ),
  );
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  int index = 0;
  bool splash = true;
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => splash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = data(context);
    if (splash)
      return GestureDetector(
        onTap: () => setState(() => splash = false),
        child: const Splash(),
      );
    if (d.read('ready').isEmpty) return const Preferences(first: true);
    const tabs = ['首页', '社区', '发布', '收藏', '我的'];
    const icons = [
      Icons.home_outlined,
      Icons.explore_outlined,
      Icons.add,
      Icons.favorite_border,
      Icons.person_outline,
    ];
    const active = [
      Icons.home,
      Icons.explore,
      Icons.add,
      Icons.favorite,
      Icons.person,
    ];
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (ok, res) {
        if (!ok) setState(() => index = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: index,
          children: const [Home(), Community(), SizedBox(), Saved(), Profile()],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: shadow,
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 65,
              child: Row(
                children: [
                  for (var j = 0; j < tabs.length; j++)
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          if (j == 2) {
                            go(context, const Publish());
                          } else {
                            setState(() => index = j);
                          }
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            j == 2
                                ? const CircleAvatar(
                                    radius: 18,
                                    backgroundColor: green,
                                    child: Icon(Icons.add, color: Colors.white),
                                  )
                                : Icon(
                                    j == index ? active[j] : icons[j],
                                    size: 26,
                                    color: j == index ? green : slate,
                                  ),
                            gap(j == 2 ? 0 : 4),
                            txt(
                              tabs[j],
                              12,
                              j == index ? green : slate,
                              j == index,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
