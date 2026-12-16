import 'package:flutter/material.dart';
import 'package:superiper_app/router/router.dart';
import 'package:superiper_app/widgets/bottom_bar.dart';
import 'package:superiper_app/widgets/homepage/add_card_sheet.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _navKey = GlobalKey<NavigatorState>();
  int _index = 0;

  static const _tabs = [AppRoutes.homepage, AppRoutes.setting];

  void _onTap(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    _navKey.currentState!.pushReplacementNamed(_tabs[i]);
  }

  void _onAdd() async {
    final card = await showAddCardSheet(context);
    if (card == null) return;
    final ok = await AppRoutes.cardProvider.addCard(card);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Questa carta è già presente.')),
      );
    }
    // dopo il salvataggio torna sulle carte
    _onTap(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Navigator(
        key: _navKey,
        initialRoute: AppRoutes.homepage,
        onGenerateRoute: AppRoutes.onGenerateTab,
      ),
      bottomNavigationBar: BottomBar(
        index: _index,
        onTap: _onTap,
        onAdd: _onAdd,
      ),
    );
  }
}
