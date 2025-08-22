import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/entity_provider.dart';
import '../services/api_service.dart';
import '../models/entity.dart';
import '../widgets/app_drawer.dart';
import 'image_preview_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  static const CameraPosition _bangladesh = CameraPosition(
    target: LatLng(23.6850, 90.3563),
    zoom: 7.5,
  );
  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<EntityProvider>(context, listen: false);
      provider.loadEntities();
    });
  }

  void buildMarkers(List<Entity> entities) {
    markers.clear();
    final api = ApiService();
    for (var e in entities) {
      markers.add(Marker(
          markerId: MarkerId(e.id.toString()),
          position: LatLng(e.lat, e.lon),
          infoWindow: InfoWindow(
            title: e.title,
            snippet: '',
            onTap: () {
              // show enlarged image
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          ImagePreviewScreen(title: e.title, imageUrl: api.fullImageUrl(e.image))));
            },
          ),
          onTap: () {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Map')),
      drawer: AppDrawer(onNavigate: (route) {
        Navigator.pop(context);
        if (route == 'map') return;
        if (route == 'create') Navigator.pushNamed(context, '/create');
        if (route == 'list') Navigator.pushNamed(context, '/list');
      }),
      body: Consumer<EntityProvider>(
        builder: (context, provider, _) {
          if (provider.loading) return Center(child: CircularProgressIndicator());
          if (provider.error != null) return Center(child: Text('Error: ${provider.error}'));
          buildMarkers(provider.entities);
          return GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _bangladesh,
            markers: markers,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
            myLocationEnabled: true,
          );
        },
      ),
    );
  }
}
