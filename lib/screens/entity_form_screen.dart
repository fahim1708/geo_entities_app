import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/entity_provider.dart';
import '../services/image_utils.dart';
import '../services/location_service.dart';
import '../models/entity.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/api_service.dart';

class EntityFormScreen extends StatefulWidget {
  final Entity? entity;
  const EntityFormScreen({this.entity, Key? key}) : super(key: key);

  @override
  _EntityFormScreenState createState() => _EntityFormScreenState();
}

class _EntityFormScreenState extends State<EntityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  double? lat;
  double? lon;
  File? _imageFile;
  bool submitting = false;

  final ImagePicker _picker = ImagePicker();
  final LocationService _loc = LocationService();

  @override
  void initState() {
    super.initState();
    if (widget.entity != null) {
      title = widget.entity!.title;
      lat = widget.entity!.lat;
      lon = widget.entity!.lon;
    }
  }

  Future<void> pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      File f = File(picked.path);
      File resized = await resizeImageFile(f, width: 800, height: 600);
      setState(() => _imageFile = resized);
    }
  }

  Future<void> takePhoto() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      File f = File(picked.path);
      File resized = await resizeImageFile(f, width: 800, height: 600);
      setState(() => _imageFile = resized);
    }
  }

  Future<void> useCurrentLocation() async {
    final pos = await _loc.getCurrentLocation();
    if (pos == null) {
      Fluttertoast.showToast(msg: 'Could not get location. Check permissions.');
      return;
    }
    setState(() {
      lat = pos.latitude;
      lon = pos.longitude;
    });
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    if (lat == null || lon == null) {
      Fluttertoast.showToast(msg: 'Latitude and Longitude are required.');
      return;
    }
    if (widget.entity == null && _imageFile == null) {
      Fluttertoast.showToast(msg: 'Please select an image for new entity.');
      return;
    }
    setState(() => submitting = true);
    final provider = Provider.of<EntityProvider>(context, listen: false);

    bool ok;
    if (widget.entity == null) {
      ok = await provider.createEntity(title, lat!, lon!, _imageFile!);
      if (ok) {
        Fluttertoast.showToast(msg: 'Entity created');
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(msg: 'Failed to create entity: ${provider.error}');
      }
    } else {
      ok = await provider.updateEntity(widget.entity!.id, title, lat!, lon!, image: _imageFile);
      if (ok) {
        Fluttertoast.showToast(msg: 'Entity updated');
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(msg: 'Failed to update: ${provider.error}');
      }
    }
    setState(() => submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entity != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Entity' : 'Create Entity')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(children: [
              TextFormField(
                initialValue: title,
                decoration: InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.isEmpty ? 'Title required' : null,
                onSaved: (v) => title = v ?? '',
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Latitude'),
                      initialValue: lat?.toString(),
                      onSaved: (v) => lat = double.tryParse(v ?? ''),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: 'Longitude'),
                      initialValue: lon?.toString(),
                      onSaved: (v) => lon = double.tryParse(v ?? ''),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Row(children: [
                ElevatedButton.icon(
                    onPressed: useCurrentLocation,
                    icon: Icon(Icons.my_location),
                    label: Text('Use current')),
                SizedBox(width: 8),
                ElevatedButton.icon(
                    onPressed: pickImage, icon: Icon(Icons.photo), label: Text('Gallery')),
                SizedBox(width: 8),
                ElevatedButton.icon(
                    onPressed: takePhoto, icon: Icon(Icons.camera_alt), label: Text('Camera')),
              ]),
              SizedBox(height: 10),
              if (_imageFile != null)
                Image.file(_imageFile!, height: 200)
              else if (isEdit && widget.entity!.image.isNotEmpty)
                Image.network(ApiService().fullImageUrl(widget.entity!.image), height: 200),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: submitting ? null : submit,
                child:
                    submitting ? CircularProgressIndicator() : Text(isEdit ? 'Update' : 'Create'),
              )
            ]),
          ),
        ),
      ),
    );
  }
}
