import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/entity_provider.dart';
import 'services/api_service.dart';
import 'screens/map_screen.dart';
import 'screens/entity_form_screen.dart';
import 'screens/entity_list_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final ApiService apiService = ApiService();
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => EntityProvider(apiService: apiService),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Geo Entities',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (ctx) => MapScreen(),
          '/create': (ctx) => EntityFormScreen(),
          '/list': (ctx) => EntityListScreen(),
        },
      ),
    );
  }
}
