import 'package:material_ui/material_ui.dart';
import 'cart.dart';
import 'models.dart';
import 'screens/categories_screen.dart';
import 'screens/category_screen.dart';

void main() => runApp(const GomlaApp());

const kBlue = Color(0xFF0A5CB8);

class GomlaApp extends StatelessWidget {
  const GomlaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'جملة الدولي',
      theme: ThemeData(
        colorSchemeSeed: kBlue,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
      ),
      // يخلّي كل التطبيق من اليمين لليسار
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  static const _titles = ['جملة الدولي', 'الأقسام', 'العروض', 'حسابي'];

  void _openCategory(Category c) {
    if (c.id == 'chips') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CategoryScreen(category: c)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('القسم ده هنضيفه بعدين')),
      );
    }
  }

  Widget _body() {
    if (_tab == 1) return CategoriesScreen(onOpen: _openCategory);
    return Center(
      child: Text(
        'شاشة ${_titles[_tab]} - قريبًا',
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_tab],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _body(),
      floatingActionButton: const CartFab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'الأقسام',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_offer_outlined),
            selectedIcon: Icon(Icons.local_offer),
            label: 'العروض',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}