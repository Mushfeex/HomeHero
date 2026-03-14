import 'package:flutter/material.dart';
import '../screens/services_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              'HomeHero',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.build),
            title: const Text('Services'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ServicesScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('My Requests'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/requests');
            },
          ),

          ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Ratings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/ratings');
            },
          ),
        ],
      ),
    );
  }
}
