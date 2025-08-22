import 'dart:io';
import 'package:flutter/material.dart';
import '../models/entity.dart';
import '../services/api_service.dart';

class EntityProvider extends ChangeNotifier {
  final ApiService apiService;
  List<Entity> _entities = [];
  bool loading = false;
  String? error;

  EntityProvider({required this.apiService});

  List<Entity> get entities => _entities;

  // Future<void> loadEntities() async {
  //   loading = true;
  //   notifyListeners();
  //   try {
  //     _entities = await apiService.fetchEntities();
  //     error = null;
  //   } catch (e) {
  //     error = e.toString();
  //   } finally {
  //     loading = false;
  //     notifyListeners();
  //   }
  // }

  Future<void> loadEntities() async {
    loading = true;
    notifyListeners();
    try {
      _entities = await apiService.fetchEntities();
      // Sort entities so the newest appears first
      _entities.sort((a, b) => b.id.compareTo(a.id));
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // Future<bool> createEntity(String title, double lat, double lon, File image) async {
  //   try {
  //     final id = await apiService.createEntity(title: title, lat: lat, lon: lon, imageFile: image);
  //     await loadEntities();
  //     return true;
  //   } catch (e) {
  //     error = e.toString();
  //     notifyListeners();
  //     return false;
  //   }
  // }

  Future<bool> createEntity(String title, double lat, double lon, File image) async {
    try {
      final id = await apiService.createEntity(title: title, lat: lat, lon: lon, imageFile: image);

      // Create new Entity object
      final newEntity = Entity(
        id: id,
        title: title,
        lat: lat,
        lon: lon,
        image: 'images/${image.path.split('/').last}', // adjust if needed
      );

      // Insert at the beginning of the list
      _entities.insert(0, newEntity);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEntity(int id, String title, double lat, double lon, {File? image}) async {
    try {
      final ok =
          await apiService.updateEntity(id: id, title: title, lat: lat, lon: lon, imageFile: image);
      await loadEntities();
      return ok;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEntity(int id) async {
    try {
      final ok = await apiService.deleteEntity(id);
      if (ok) {
        _entities.removeWhere((e) => e.id == id);
        notifyListeners();
      }
      return ok;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
