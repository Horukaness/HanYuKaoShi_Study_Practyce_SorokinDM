import 'package:flutter/material.dart';

import 'dictionary/dictionary_page.dart';
import 'dictionary/word_repository.dart';

class MainMenu extends StatefulWidget {
  const MainMenu({super.key, required this.wordRepository});

  final WordRepository wordRepository;

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  final _homeNavigator = GlobalKey<NavigatorState>();
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          NavigatorPopHandler<Object?>(
            enabled: _selectedTab == 0,
            onPopWithResult: (result) =>
                _homeNavigator.currentState!.pop(result),
            child: Navigator(
              key: _homeNavigator,
              onGenerateRoute: (settings) => MaterialPageRoute<void>(
                settings: settings,
                builder: (_) =>
                    _HomeScreen(wordRepository: widget.wordRepository),
              ),
            ),
          ),
          Scaffold(
            appBar: AppBar(title: const Text('Уроки')),
            body: const Center(child: Text('Уроки пока недоступны')),
          ),
          Scaffold(
            appBar: AppBar(title: const Text('Профиль')),
            body: const Center(child: Text('Результатов обучения пока нет')),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Уроки',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.wordRepository});

  final WordRepository wordRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Главная')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'HanYuKaoShi',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('Словарь'),
                    subtitle: const Text('HSK 2.0 · Уровни 1–3'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            DictionaryPage(repository: wordRepository),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
