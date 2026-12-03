import 'package:bloc_with_native_auth/main.dart';
import 'package:bloc_with_native_auth/views/post_view.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'architecture_view.dart';
import 'profile_view.dart';
import 'todos_view.dart';
import 'users_view.dart';


class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.onLock,
    required this.relockStrategy,
    required this.onRelockStrategyChanged,
  });
  final VoidCallback onLock;
  final RelockStrategy relockStrategy;
  final ValueChanged<RelockStrategy> onRelockStrategyChanged;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _index = 0;

  static const _titles = ['Posts', 'Users', 'Todos', 'Architecture', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const PostsView(),
      const UsersView(),
      const TodosView(),
      ArchitectureView(
        onLock: widget.onLock,
        relockStrategy: widget.relockStrategy,
        onRelockStrategyChanged: widget.onRelockStrategyChanged,
      ),
      ProfileView(onLock: widget.onLock),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withOpacity(0.18),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.article_outlined),
            selectedIcon: Icon(Icons.article, color: AppColors.primary),
            label: 'Posts',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: AppColors.primary),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box, color: AppColors.primary),
            label: 'Todos',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_tree_outlined),
            selectedIcon:
                Icon(Icons.account_tree, color: AppColors.primary),
            label: 'Arch',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
