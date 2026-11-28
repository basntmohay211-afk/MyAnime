import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_service.dart';

/// The menu used by Home and Favourites.
/// Each page decides HOW to open the other one.
class AppDrawer extends StatelessWidget {
  final VoidCallback? onHome;
  final VoidCallback? onFavourites;

  /// Pass only the callback of the OTHER page; the null one is the current page.
  const AppDrawer({super.key, this.onHome, this.onFavourites});

  Future<void> _logOut(BuildContext context) async {
    await AuthService.logOut();
    if (!context.mounted) return;
    context.go('/login');
  }

  void _select(BuildContext context, VoidCallback? action) {
    Navigator.pop(context); // Close the drawer first.
    action?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(AuthService.currentUser ?? ''),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              selected: onHome == null,
              onTap: () => _select(context, onHome),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              selected: onFavourites == null,
              onTap: () => _select(context, onFavourites),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () => _logOut(context),
            ),
          ],
        ),
      ),
    );
  }
}
