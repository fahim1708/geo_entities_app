import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/entity_provider.dart';
import '../services/api_service.dart';
import '../models/entity.dart';
import '../widgets/app_drawer.dart';
import 'entity_form_screen.dart';

class EntityListScreen extends StatefulWidget {
  const EntityListScreen({Key? key}) : super(key: key);

  @override
  _EntityListScreenState createState() => _EntityListScreenState();
}

class _EntityListScreenState extends State<EntityListScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<EntityProvider>(context, listen: false).loadEntities();
  }

  @override
  Widget build(BuildContext context) {
    final api = ApiService();
    return Scaffold(
      appBar: AppBar(title: Text('Entities')),
      drawer: AppDrawer(onNavigate: (route) {
        Navigator.pop(context);
        if (route == 'map') Navigator.pushReplacementNamed(context, '/');
        if (route == 'create') Navigator.pushNamed(context, '/create');
      }),
      body: Consumer<EntityProvider>(builder: (context, provider, _) {
        if (provider.loading) return Center(child: CircularProgressIndicator());
        if (provider.error != null) return Center(child: Text('Error: ${provider.error}'));
        if (provider.entities.isEmpty) return Center(child: Text('No entities yet'));

        return ListView.builder(
            itemCount: provider.entities.length,
            itemBuilder: (context, i) {
              Entity e = provider.entities[i];
              return ListTile(
                leading: Image.network(api.fullImageUrl(e.image),
                    width: 60, height: 60, fit: BoxFit.cover),
                title: Text(e.title),
                subtitle: Text('(${e.lat.toStringAsFixed(4)}, ${e.lon.toStringAsFixed(4)})'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => EntityFormScreen(entity: e)));
                      }),
                  IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () async {
                        final ok = await Provider.of<EntityProvider>(context, listen: false)
                            .deleteEntity(e.id);
                        final text = ok ? 'Deleted' : 'Delete failed';
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
                      }),
                ]),
              );
            });
      }),
    );
  }
}
