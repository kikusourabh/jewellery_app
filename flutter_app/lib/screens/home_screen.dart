// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../core/constants.dart';
import 'bags_screen.dart';
import 'diamonds_screen.dart';
import 'process_screen.dart';
import 'simple_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _modules = [
    _Module('Bags',      Icons.inventory_2,      Color(0xFF7C3AED), 'bags'),
    _Module('Diamonds',  Icons.diamond,           Color(0xFFDB2777), 'diamonds'),
    _Module('Repairing', Icons.build,             Color(0xFF0891B2), 'repairing'),
    _Module('Filling',   Icons.opacity,           Color(0xFF059669), 'filling'),
    _Module('Polishing', Icons.auto_fix_high,     Color(0xFFF59E0B), 'polishing'),
    _Module('Setting',   Icons.settings_suggest,  Color(0xFFDC2626), 'setting'),
    _Module('Employees', Icons.people,            Color(0xFF2563EB), 'emp'),
    _Module('Clients',   Icons.person_pin,        Color(0xFF7C3AED), 'client'),
    _Module('Products',  Icons.category,          Color(0xFF0D9488), 'products'),
  ];

  void _navigate(BuildContext ctx, _Module m) {
    Widget screen;
    switch (m.key) {
      case 'bags':
        screen = const BagsScreen();
        break;
      case 'diamonds':
        screen = const DiamondsScreen();
        break;
      case 'repairing':
        screen = const ProcessScreen(type: ProcessType.repairing);
        break;
      case 'filling':
        screen = const ProcessScreen(type: ProcessType.filling);
        break;
      case 'polishing':
        screen = const ProcessScreen(type: ProcessType.polishing);
        break;
      case 'setting':
        screen = const ProcessScreen(type: ProcessType.setting);
        break;
      case 'emp':
        screen = SimpleListScreen(title: 'Employees', endpoint: 'emp',
            color: m.color, icon: m.icon);
        break;
      case 'client':
        screen = SimpleListScreen(title: 'Clients', endpoint: 'client',
            color: m.color, icon: m.icon);
        break;
      case 'products':
        screen = SimpleListScreen(title: 'Products', endpoint: 'products',
            color: m.color, icon: m.icon);
        break;
      default:
        return;
    }
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        // ── Hero header ────────────────────────────────────────────────────────
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          backgroundColor: AppColors.primary,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.diamond, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Jewellery Workshop',
                            style: TextStyle(color: Colors.white, fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        Text('Management System',
                            style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ]),
                    ]),
                    const SizedBox(height: 20),
                    const Text('Select a module to manage',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ]),
                ),
              ),
            ),
          ),
        ),

        // ── Module grid ────────────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (ctx, i) {
                final m = _modules[i];
                return GestureDetector(
                  onTap: () => _navigate(ctx, m),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: m.color.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: m.color.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(m.icon, color: m.color, size: 30),
                      ),
                      const SizedBox(height: 10),
                      Text(m.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                    ]),
                  ),
                );
              },
              childCount: _modules.length,
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ]),
    );
  }
}

class _Module {
  final String title;
  final IconData icon;
  final Color color;
  final String key;
  const _Module(this.title, this.icon, this.color, this.key);
}
