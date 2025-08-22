import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final Function(String) onNavigate;
  const AppDrawer({required this.onNavigate, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(child: Text('Geo Entities', style: TextStyle(fontSize: 24))),
          ListTile(leading: Icon(Icons.map), title: Text('Map'), onTap: () => onNavigate('map')),
          ListTile(
              leading: Icon(Icons.add),
              title: Text('Create Entity'),
              onTap: () => onNavigate('create')),
          ListTile(
              leading: Icon(Icons.list),
              title: Text('Entity List'),
              onTap: () => onNavigate('list')),
        ],
      ),
    );
  }
}
