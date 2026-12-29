# 🍽️ HostelBite – Home-Cooked Food Ordering App

**HostelBite** is a Flutter-based food ordering application that connects hostel residents and office workers with nearby home chefs. It provides a convenient platform to explore homemade meals, manage food orders, and connect with local food providers.

The application focuses on making homemade food more accessible through a simple and user-friendly experience.

## ✨ Features

### 👤 Authentication
- Customer and Home Chef registration and login.
- Firebase Authentication.
- Role-based user experience.

### 🍱 Customer Features
- Browse available home chefs and their meals.
- View chef profiles and meal details.
- Search and sort meals.
- Add meals to favourites.
- Add meals to cart and manage quantities.
- Review order totals and add special notes.
- Place and track food orders.
- Cancel orders.
- View in-app notifications.

### 👩‍🍳 Home Chef Features
- Manage chef profile.
- Add, edit, and delete meals.
- Manage meal availability.
- View incoming customer orders.
- Accept orders and update order status.
- Control chef availability.

### 📱 Offline Support
- Cache meal data locally using SQLite.
- Save orders as drafts when offline.
- Automatically sync eligible draft orders when internet connectivity returns and the chef is available.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| SQLite | Local data storage |
| BLoC | State management |
| connectivity_plus | Internet connectivity monitoring |
| ImageKit | Image management integration |
| Node.js | Backend development |
| Express.js | Backend API |

## 📂 Project Structure

```text
hostel_bite/
│
├── android/
├── assets/
│   └── images/
│
├── imagekit_backend/
│   ├── server.js
│   ├── package.json
│   └── package-lock.json
│
├── lib/
│   ├── blocs/
│   ├── database/
│   ├── models/
│   ├── repositories/
│   ├── screens/
│   │   ├── auth/
│   │   ├── chef/
│   │   ├── customer/
│   │   ├── profile/
│   │   └── splash/
│   ├── utils/
│   ├── widgets/
│   └── main.dart
│
├── test/
├── pubspec.yaml
└── README.md
```

## 🚀 Getting Started

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Git
- Firebase project configuration

### 1. Clone the Repository

```bash
git clone https://github.com/t/HostelBite.git
```

### 2. Navigate to the Project

```bash
cd HostelBite
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Configure your own Firebase project and add the required Android Firebase configuration.

Do not upload private service account credentials or secret keys to GitHub.

### 5. Run the Application

```bash
flutter run
```

## 🔐 Security Notes

- Keep `.env` files and private service account credentials out of version control.
- Configure Firebase Authentication and Firestore security rules for your Firebase project.
- Store backend secrets securely in environment variables.

## 📌 Project Information

**Project Name:** HostelBite  
**Platform:** Flutter (Android)  
**Category:** Food Ordering / Home-Cooked Meals  
**State Management:** BLoC  
**Database:** Firebase Cloud Firestore and SQLite

## 👩‍💻 Developer

Developed as a Flutter mobile application project to connect customers with local home chefs and simplify homemade food ordering.

---

⭐ If you find this project interesting, feel free to explore the repository!
