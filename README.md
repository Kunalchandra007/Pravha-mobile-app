# Pravha Mobile - AI-Powered Flood Management System

![Pravha Logo](https://img.shields.io/badge/Pravha-Flood%20Management-blue?style=for-the-badge&logo=flutter)
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

## 🌊 Overview

Pravha Mobile is an AI-powered flood management system that provides real-time emergency response capabilities through mesh networking technology. Built with Flutter, it offers both user and admin interfaces for comprehensive disaster management.

## ✨ Key Features

### 🚨 Emergency Response
- **SOS System**: Send emergency signals with location data via mesh network
- **Real-time Alerts**: Receive instant notifications about flood conditions
- **Location Services**: GPS-based emergency location sharing
- **Emergency Contacts**: Quick access to emergency services

### 🌐 Mesh Network Technology
- **Decentralized Communication**: Works without internet connectivity
- **Peer-to-Peer Alerts**: Direct device-to-device communication
- **Authority-Based Access**: Different capabilities for users and admins
- **Network Status Monitoring**: Real-time mesh network health

### 👥 User Roles

#### 👤 Regular Users
- Send SOS emergency signals
- Receive flood alerts and warnings
- Access emergency resources and contacts
- View GIS maps and evacuation routes
- Emergency kit and safety guidelines

#### 👨‍💼 Admin Users
- **SOS Management**: Monitor and respond to emergency requests
- **Mesh Network Control**: Manage network status and broadcasting
- **Emergency Broadcasting**: Send alerts to all connected devices
- **GIS Mapping**: Advanced mapping and location management
- **Real-time Monitoring**: Track all emergency activities

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- Android device or emulator (API level 21+)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-org/pravha-mobile.git
   cd pravha-mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure environment**
   ```bash
   cp env.example .env
   # Edit .env with your configuration
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Build for Production

#### Android APK
```bash
flutter build apk --release
```

#### Android App Bundle
```bash
flutter build appbundle --release
```

## 📱 App Structure

### 🏠 Landing Page
- Welcome screen with app introduction
- Login/Signup options
- Feature highlights

### 🔐 Authentication
- **User Login**: `user@pravaha.com` / `user12345`
- **Admin Login**: `admin@pravaha.com` / `admin12345`
- **Authority-based mesh network initialization**

### 📊 Dashboard
- **User Dashboard**: SOS, GIS, Emergency Kit, Alerts
- **Admin Dashboard**: SOS Management, GIS, Mesh Network status

### 🆘 SOS System
- **Location-based emergency signaling**
- **Mesh network broadcasting**
- **Emergency type selection**
- **Message and contact information**
- **Real-time status tracking**

### 🌐 Mesh Network Features
- **Automatic network discovery**
- **Peer-to-peer communication**
- **Authority-based message filtering**
- **Network status monitoring**
- **Emergency broadcasting**

## 🛠️ Technical Architecture

### 📁 Project Structure
```
lib/
├── main.dart                 # App entry point
├── src/
│   ├── app.dart             # App configuration
│   ├── models/              # Data models
│   │   └── disaster_alert.dart
│   ├── services/            # Core services
│   │   ├── api_client.dart
│   │   ├── mesh_service.dart
│   │   └── authority_manager.dart
│   └── screens/             # UI screens
│       ├── landing_screen.dart
│       ├── login_screen.dart
│       ├── dashboard_screen.dart
│       ├── sos_screen.dart
│       ├── admin_sos_screen.dart
│       ├── gis_screen.dart
│       └── mesh_dashboard_screen.dart
```

### 🔧 Core Services

#### MeshService
- Manages mesh network initialization
- Handles peer-to-peer communication
- Authority-based message filtering
- Network status monitoring

#### AuthorityManager
- User role management (User/Admin)
- Authentication state handling
- Permission-based feature access

#### ApiClient
- Backend API communication
- Authentication token management
- Error handling and retry logic

## 🌐 Mesh Network Implementation

### How It Works
1. **Network Discovery**: Automatic detection of nearby devices
2. **Authority Assignment**: Role-based network capabilities
3. **Message Broadcasting**: Peer-to-peer emergency communication
4. **Status Monitoring**: Real-time network health tracking

### Authority Levels
- **User**: Can send SOS and receive alerts
- **Admin**: Full network management and broadcasting
- **All**: Universal message access

### Message Types
- **SOS Signals**: Emergency requests from users
- **Status Updates**: Response updates from admins
- **Emergency Broadcasts**: Mass alerts to all devices

## 📱 User Interface

### 🎨 Design System
- **Material Design 3** components
- **Responsive layout** for different screen sizes
- **Dark/Light theme** support
- **Accessibility** features

### 🧭 Navigation
- **Bottom navigation** for main features
- **Drawer menu** for additional options
- **Tab-based** organization
- **Deep linking** support

## 🔒 Security Features

### 🛡️ Data Protection
- **Encrypted communication** via mesh network
- **Secure authentication** with token-based sessions
- **Location privacy** controls
- **Permission-based** data access

### 🔐 Privacy Controls
- **Location sharing** only when needed
- **Emergency data** minimal collection
- **User consent** for all data usage
- **Secure storage** of sensitive information

## 🚨 Emergency Features

### 📍 Location Services
- **GPS-based** emergency location
- **Accuracy indicators** for location data
- **Offline location** caching
- **Privacy controls** for location sharing

### 🆘 SOS Functionality
- **One-tap emergency** signaling
- **Automatic location** sharing
- **Emergency type** selection
- **Message customization**
- **Status tracking** and updates

### 📡 Alert System
- **Real-time notifications**
- **Priority-based** alert levels
- **Mesh network** broadcasting
- **Emergency contact** integration

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

## 📦 Dependencies

### Core Dependencies
- `flutter`: UI framework
- `dart`: Programming language
- `provider`: State management
- `shared_preferences`: Local storage

### Location & Permissions
- `geolocator`: GPS location services
- `permission_handler`: Runtime permissions

### Network & Communication
- `url_launcher`: External app integration
- `flutter_dotenv`: Environment configuration

## 🚀 Deployment

### Android
1. **Generate keystore**
   ```bash
   keytool -genkey -v -keystore ~/pravha-release-key.keystore -alias pravha -keyalg RSA -keysize 2048 -validity 10000
   ```

2. **Configure signing**
   ```bash
   # Add to android/app/build.gradle
   android {
       signingConfigs {
           release {
               keyAlias keystoreProperties['keyAlias']
               keyPassword keystoreProperties['keyPassword']
               storeFile keystoreProperties['storeFile']
               storePassword keystoreProperties['storePassword']
           }
       }
   }
   ```

3. **Build release**
   ```bash
   flutter build appbundle --release
   ```

## 🤝 Contributing

### Development Setup
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new features
5. Submit a pull request

### Code Style
- Follow Dart/Flutter conventions
- Use meaningful variable names
- Add comments for complex logic
- Maintain consistent formatting

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

### Documentation
- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Guide](https://dart.dev/guides)
- [Material Design](https://material.io/design)

### Contact
- **Email**: support@pravha.com
- **Issues**: [GitHub Issues](https://github.com/your-org/pravha-mobile/issues)
- **Discussions**: [GitHub Discussions](https://github.com/your-org/pravha-mobile/discussions)

## 🏆 Acknowledgments

- **Flutter Team** for the amazing framework
- **Material Design** for the design system
- **Open Source Community** for various packages
- **Emergency Services** for real-world testing

## 📈 Roadmap

### Version 2.0
- [ ] Offline map support
- [ ] Advanced mesh networking
- [ ] Multi-language support
- [ ] Voice commands
- [ ] AI-powered predictions

### Version 2.1
- [ ] Wearable device support
- [ ] IoT sensor integration
- [ ] Advanced analytics
- [ ] Cloud synchronization
- [ ] Team collaboration features

---

**Built with ❤️🌟 for emergency response and disaster management**

*Pravha Mobile - Empowering communities through technology*
