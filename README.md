
# 🌿 Geo-Tagging Mobile Application (Flutter)

> **Smart Tree Mapping, Offline Capture & Synchronization App**

---

## 🧾 Overview

The **Geo-Tagging Flutter App** is designed to help surveyors and environmental field workers **capture tree data with GPS coordinates**, store it **offline using SQLite**, and **synchronize automatically** with the backend once connected to the internet.

Each captured tree is visualized on an interactive map, color-coded by its sync status:
- 🌳 **Green Tree** – Synced successfully with backend  
- 🍂 **Brown Tree** – Pending synchronization (stored locally)

The app is fully integrated with the **FastAPI backend (hosted on Render)** and supports user authentication, data persistence, and map visualization.

---

## 🧠 Features

| Feature | Description |
|----------|-------------|
| 🌍 **Geo-Tagging** | Capture trees with precise latitude & longitude |
| 📸 **Photo Capture** | Attach a photo for each tree |
| 💾 **Offline Mode (SQLite)** | Save trees locally when offline |
| ☁️ **Auto Sync** | Syncs data automatically when network is available |
| 🗺️ **Map Integration** | Visualize trees on map with colored icons |
| 🧩 **User Auth** | Login, register, and persist session using shared preferences |
| 📊 **Tree History** | View, edit, and sync pending trees manually |

---

## 🧩 Environment & Version Info

To ensure compatibility, the app has been built and tested with the following environment:

```bash
java --version
java 17.0.13 2024-10-15 LTS
Java(TM) SE Runtime Environment (build 17.0.13+10-LTS-268)
Java HotSpot(TM) 64-Bit Server VM (build 17.0.13+10-LTS-268, mixed mode, sharing)
````

```bash
flutter --version
Flutter 3.27.0 • channel stable • https://github.com/flutter/flutter.git
Framework • revision 8495dee1fd (2024-12-10)
Engine • revision 83bacfc525
Tools • Dart 3.6.0 • DevTools 2.40.2
```

---

## ⚙️ Prerequisites

Ensure you have the following installed before running the project:

| Tool                                                        | Version         | Purpose                             |
| ----------------------------------------------------------- | --------------- | ----------------------------------- |
| [Android Studio](https://developer.android.com/studio)      | Latest          | Main IDE for Flutter app            |
| [Flutter SDK](https://flutter.dev/docs/get-started/install) | 3.27.0 or above | Framework                           |
| [Dart SDK](https://dart.dev/get-dart)                       | 3.6.0           | Required for Flutter                |
| [Git](https://git-scm.com/)                                 | Latest          | Clone repository                    |
| Android SDK                                                 | 33+             | For emulator/device build           |
| Java                                                        | 17 LTS          | Required for Gradle & Android build |

---

## 🛠️ Installation & Setup (Step-by-Step)

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/CareersFactorial24/Geo-Tagging.git
cd Geo-Tagging/flutter_app
```

---

### 2️⃣ Open Project in Android Studio

* Launch **Android Studio**
* Click **File → Open**
* Select the `flutter_app` folder
* Wait for **Gradle** & **Flutter dependencies** to finish loading

---

### 3️⃣ Install Dependencies

```bash
flutter pub get
```

---

### 4️⃣ Connect Backend API

Navigate to:

```
lib/core/services/api_client.dart
```

Update the **base URL** with your deployed FastAPI endpoint:

```dart
baseUrl: 'https://geo-tagging-backend.onrender.com/api';
```

---

### 5️⃣ Run the App

#### ✅ Using Android Studio:

Click **▶ Run** (or **Shift + F10**)
Select a connected **device or emulator**

#### ✅ Using Command Line:

```bash
flutter run
```

---

### 6️⃣ Generate Release APK

To build a production-ready APK:

```bash
flutter build apk --release
```

Output location:

```
build/app/outputs/flutter-apk/app-release.apk
```

You can install it on a device using:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## 💾 Local Storage & Sync Architecture

| Component              | Function                                 |
| ---------------------- | ---------------------------------------- |
| **SQLite (Local DB)**  | Stores captured tree data offline        |
| **`serverId`**         | Links local entries with backend records |
| **`status`**           | Marks each tree as synced / unsynced     |
| **Shared Preferences** | Stores user login session and token      |
| **TreeProvider**       | Manages offline + online data sync logic |

### Data Flow:

1. User captures a tree → Data stored in local SQLite DB
2. Internet available → App syncs unsynced data via API
3. Backend assigns `serverId` and confirms upload
4. Local record updated as synced (green icon on map)

---

## 📱 Key Modules

| Folder                       | Purpose                                  |
| ---------------------------- | ---------------------------------------- |
| `lib/core/services/`         | API Client, Auth Provider, Tree Provider |
| `lib/data/local/`            | SQLite helper and model classes          |
| `lib/features/map/`          | Map screen with live tree markers        |
| `lib/features/tree_capture/` | Capture photo + form details             |
| `lib/features/tree_list/`    | List + History of captured trees         |
| `lib/features/auth/`         | Login, Signup, Logout                    |
| `lib/features/profile/`      | User profile and settings                |
| `lib/main.dart`              | Root entry point                         |

---

## 🌍 Map Marker Colors

| Color              | Meaning                        |
| ------------------ | ------------------------------ |
| 🌳 Green Tree Icon | Tree synced with backend       |
| 🍂 Brown Tree Icon | Tree pending sync (local only) |

---

## 🧭 Debugging Tips

| Issue                                | Fix                                                  |
| ------------------------------------ | ---------------------------------------------------- |
| ❌ `SQLite: no column named serverId` | Clear local DB and rebuild (added `serverId` column) |
| ⚠️ `Backend not connecting`          | Check `api_client.dart` base URL                     |
| 📱 App crashes on map load           | Ensure Google Maps API key is valid                  |
| 🚫 Sync not working                  | Verify internet + backend `/trees/` endpoint         |

---

## 🔐 Authentication

* Implemented using **JWT tokens**
* Token stored securely using **SharedPreferences**
* Auto-login maintained between app sessions

---

## 🧱 Tech Stack Summary

| Layer                 | Technology     | Description                 |
| --------------------- | -------------- | --------------------------- |
| **Frontend**          | Flutter 3.27.0 | UI and business logic       |
| **Backend**           | FastAPI        | REST API and authentication |
| **Database (Local)**  | SQLite         | Offline storage             |
| **Database (Server)** | PostgreSQL     | Cloud storage               |
| **State Management**  | Provider       | Manages app-wide data       |
| **Hosting**           | Render         | Backend API hosting         |

---