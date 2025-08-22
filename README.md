# Geo Entities App

**Developer:** Md. Naimuzzaman Fahim  
**Course:** CSE 489 - Mobile Application Development  
**Date:** 13/08/2025  

---

## 📌 Introduction
The **Geo Entities App** is a Flutter-based Android application designed to manage and display geographic entities in Bangladesh.  
The app connects with a REST API to perform **CRUD** (Create, Read, Update, Delete) operations and displays entity locations on an interactive Google Map.  

Each entity consists of:
- ID
- Title
- Latitude & Longitude
- Image

---

## 🚀 Features
- **Map Integration**: Google Maps centered on Bangladesh (lat: `23.6850`, lon: `90.3563`).
- **Entity Management**:
  - Create: Add a new entity with GPS location and image upload.
  - Read: Fetch and display all entities on map and list view.
  - Update: Edit entity details.
  - Delete: Remove an entity.
- **Image Handling**: Images are resized to `800x600` before uploading.
- **Marker Info Windows**: Clicking a marker shows the entity’s title and image with enlargement option.
- **Drawer Navigation**:
  - Map View
  - Entity List
  - Entity Form

---

## 🌐 API Integration
**Base URL:**  
```

[https://labs.anontech.info/cse489/t3/api.php](https://labs.anontech.info/cse489/t3/api.php)

```

**Endpoints Used**:
| Operation       | Method | Parameters                          | Notes                          |
|-----------------|--------|-------------------------------------|--------------------------------|
| Create Entity   | POST   | title, lat, lon, image (multipart)  | Adds a new entity              |
| Retrieve Entities | GET  | None                                | Returns JSON array             |
| Update Entity   | PUT    | id, title, lat, lon, image(optional)| Updates an entity              |
| Delete Entity   | DELETE | id                                  | Deletes an entity              |

**Image URL Format**:  
Returned `"image": "images/image2.jpg"` → Full URL:  
```

[https://labs.anontech.info/cse489/t3/images/image2.jpg](https://labs.anontech.info/cse489/t3/images/image2.jpg)

````

---

## 🛠️ Technical Stack
- **Language**: Flutter (Dart)  
- **Google Maps SDK for Android** – Map rendering  
- **Retrofit / http package** – REST API calls  
- **Image Picker / CameraX** – Capture & select images  
- **Glide / CachedNetworkImage** – Display images efficiently  
- **Multipart Upload** – Upload images to API  

---

## ⚙️ Implementation Details
- **Google Maps Setup**  
  - Enabled Maps SDK for Android in Google Cloud Console.  
  - Added API key in `AndroidManifest.xml`:  
    ```xml
    <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_API_KEY"/>
    ```
- **Fetching Entities**: GET request → Place markers on map.  
- **Creating Entities**: Form with title, GPS location & image upload.  
- **Updating Entities**: Pre-filled form → PUT request.  
- **Deleting Entities**: DELETE request with entity ID.  
- **Error Handling**: Snackbar & AlertDialogs for failures.  

---

## ❗ Challenges & Solutions
| Challenge | Solution |
|-----------|----------|
| Google Maps API key not found | Added correct `<meta-data>` tag in `AndroidManifest.xml`, cleaned & rebuilt project |
| Image upload size | Resized images before upload (800x600) |
| API restrictions | Unrestricted during dev, restrict by package name & SHA-1 in production |
| Marker info window image loading | Used Glide/CachedNetworkImage |

---

## 🏗️ How to Build & Run
### Prerequisites
- Android Studio / Flutter SDK installed  
- Google Maps API key  

### Steps
```bash
# Clone repository
git clone <repo_url>
cd geo_entities_app

# Add your Google Maps API key in AndroidManifest.xml

# Clean & fetch dependencies
flutter clean
flutter pub get

# Run on emulator or device
flutter run
````

---

## 🎥 YouTube Demo

📺 [Watch Demo](https://youtu.be/lBjcF4f2UBI)

---

## 📜 License

This project is developed as part of **CSE 489 - Mobile Application Development** coursework.

