# 🍽️ HostelBite – Home-Cooked Food Ordering App

**Discover homemade meals. Connect with local chefs. Enjoy food that feels like home.**

HostelBite is a Flutter-based food ordering application designed to connect hostel residents and office workers with local home chefs. It provides a convenient platform where customers can explore homemade meals, interact with home chefs, and manage their food orders through a user-friendly mobile experience.

The application offers dedicated experiences for **Customers** and **Home Chefs**, using Firebase for cloud data management, SQLite for offline storage, and a Node.js backend for secure ImageKit authentication.

---

## ✨ Key Features

### 🔐 Authentication & User Management
- Customer and Home Chef registration and login.
- Firebase Authentication integration.
- Role-based access and user experiences.
- Separate dashboards for Customers and Home Chefs.

### 🍱 Customer Features
- Browse available Home Chefs and their meals.
- Explore chef profiles and meal details.
- Search and sort available meals.
- Add and remove meals from favourites.
- Add meals to cart and manage quantities.
- View subtotal, delivery charges, and total amount.
- Add special instructions to orders.
- Save and manage delivery addresses.
- Place, track, and cancel orders.
- Receive in-app notifications about order updates.
- Cash on Delivery (COD) payment option.

### 👩‍🍳 Home Chef Features
- Manage chef profiles and availability.
- Add, edit, and delete meals.
- Manage meal availability.
- View incoming customer orders.
- Accept orders and update order statuses.
- Receive in-app notifications for new orders.

### 📶 Offline Functionality
- Cache menu data locally using SQLite.
- Save orders as Draft when offline.
- Monitor internet connectivity using `connectivity_plus`.
- Automatically check eligible draft orders when connectivity returns.
- Verify selected chef availability before synchronization.
- Synchronize eligible orders with Firebase Firestore.
- Retain drafts locally when the selected chef is unavailable.

### 🖼️ ImageKit Integration
- Separate Node.js and Express.js backend.
- Secure ImageKit authentication endpoint.
- Firebase ID token verification using Firebase Admin SDK.
- Role verification through Firestore user records.
- ImageKit authentication parameters provided only to authorized Home Chef users.
- Private credentials maintained through environment variables.

---

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile app framework |
| Dart | Programming language |
| Firebase Authentication | User registration and authentication |
| Cloud Firestore | Cloud database |
| SQLite | Local database and offline storage |
| BLoC (`flutter_bloc`) | State management |
| connectivity_plus | Internet connectivity monitoring |
| Node.js | Backend runtime |
| Express.js | Backend API framework |
| ImageKit | Image management and authentication |
| Firebase Admin SDK | Backend token verification and role validation |

---

## 🏗️ Application Architecture

HostelBite follows a feature-based project structure that separates the user interface, business logic, data models, and data management responsibilities.

### Main Components

- **Screens:** Customer, Home Chef, authentication, and profile interfaces.
- **BLoCs:** Manage application events, business logic, and states.
- **Models:** Define structured application data.
- **Repositories:** Handle data operations and communication with data sources.
- **Database:** Manages local SQLite storage.
- **Widgets:** Provide reusable UI components.
- **Services:** Handle application-level operations such as notifications.

### State Management – BLoC

The application uses the BLoC pattern through `flutter_bloc` to separate business logic from UI components.

Main BLoC components:

- `AuthBloc`
- `MenuBloc`
- `CartBloc`
- `OrderBloc`
- `FavoriteBloc`

This approach helps maintain organized application logic and predictable state management.

---

## 🗄️ Database & Data Management

### Firebase Cloud Firestore

Firestore handles cloud-based application data, including:

- User information and roles.
- Home Chef profiles.
- Meal information and availability.
- Customer orders.
- Order statuses.
- Saved addresses.
- In-app notifications.

Firebase Authentication manages user registration and login.

### SQLite

SQLite provides local data storage for:

- Cached menu data.
- Offline draft orders.

### Offline Order Synchronization Workflow

HostelBite supports offline order drafting to help customers retain orders when an internet connection is unavailable.

1. A customer places an order while offline.
2. The order is stored locally in SQLite with `Draft` status.
3. The application monitors connectivity using `connectivity_plus`.
4. When internet connectivity returns, eligible drafts are checked.
5. The application verifies the selected Home Chef's availability.
6. If the chef is available, the order is synchronized with Firestore.
7. If the chef is unavailable, the draft remains stored locally.

---

## 🔔 In-App Notification System

HostelBite includes an in-app notification system for important order activities.

- Customers receive notifications when their orders are accepted.
- Home Chefs receive notifications about new customer orders.
- Notifications are managed through the application's notification service and Firestore.

**Note:** The current implementation provides in-app notifications. Firebase Cloud Messaging for background or closed-app push notifications is not included.

---

## 🖼️ ImageKit Backend Integration

The project includes a separate backend inside the `imagekit_backend` directory.

### Backend Responsibilities

- Verify Firebase ID tokens using Firebase Admin SDK.
- Retrieve authenticated user information from Firestore.
- Validate that the authenticated user's role is `chef`.
- Generate ImageKit authentication parameters for authorized users.
- Return the ImageKit public key and authentication details.

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Backend server status |
| GET | `/imagekit-auth` | Generate ImageKit authentication parameters for authorized Home Chefs |

### Backend Technologies

- Node.js
- Express.js
- `@imagekit/nodejs`
- Firebase Admin SDK

### Environment Configuration

The backend requires the following environment variables:

```env
IMAGEKIT_PRIVATE_KEY=your_private_key
IMAGEKIT_PUBLIC_KEY=your_public_key
```

Firebase Admin service account credentials must also be configured securely on the backend.

Never expose private credentials in the Flutter application or commit them to GitHub.

---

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
│   │   ├── auth_bloc/
│   │   ├── cart_bloc/
│   │   ├── favorite_bloc/
│   │   ├── menu_bloc/
│   │   └── order_bloc/
│   │
│   ├── database/
│   ├── models/
│   ├── repositories/
│   ├── screens/
│   │   ├── auth/
│   │   ├── chef/
│   │   ├── customer/
│   │   ├── profile/
│   │   └── splash/
│   │
│   ├── services/
│   ├── utils/
│   ├── widgets/
│   └── main.dart
│
├── test/
├── pubspec.yaml
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

Make sure you have the following installed:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Git
- Node.js and npm
- A configured Firebase project
- An ImageKit account

### 1. Clone the Repository

```bash
git clone https://github.com/t/HostelBite.git
```

### 2. Navigate to the Project

```bash
cd HostelBite
```

### 3. Install Flutter Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

- Create or configure a Firebase project.
- Enable Firebase Authentication.
- Configure Cloud Firestore.
- Add the required Firebase Android configuration.
- Configure appropriate Firestore security rules.

### 5. Configure the ImageKit Backend

Navigate to the backend directory:

```bash
cd imagekit_backend
```

Install dependencies:

```bash
npm install
```

Configure the required ImageKit environment variables and Firebase Admin service account credentials locally.

Start the backend:

```bash
node server.js
```

Keep the backend running while testing features that require ImageKit authentication.

### 6. Run the Flutter Application

Return to the Flutter project root:

```bash
cd ..
```

Run the application:

```bash
flutter run
```

---

## 🔐 Security Considerations

- Never commit `.env` files or private API keys.
- Never upload Firebase service account credentials.
- Keep ImageKit private credentials on the backend.
- Verify Firebase ID tokens on protected backend endpoints.
- Validate user roles before providing privileged operations.
- Configure appropriate Firestore security rules.
- Do not expose sensitive credentials inside the Flutter client.

---

## ⚠️ Current Limitations

The following features are not included in the current implementation:

- Online payment gateway integration (JazzCash, Easypaisa, debit/credit cards).
- Map-based location and distance calculation.
- Firebase Cloud Messaging for background push notifications.
- Customer selection between delivery and pickup.

**Payment Method:** Cash on Delivery (COD).


---

## 👩‍💻 Developer

Developed as an internship Flutter mobile application project, focusing on:

- Flutter application development.
- Firebase Authentication and Cloud Firestore integration.
- BLoC-based state management.
- Offline data storage and synchronization.
- Node.js and Express.js backend development.
- Secure ImageKit integration.
- Customer and Home Chef workflows.

---

⭐ **If you find HostelBite interesting, feel free to explore the repository and its implementation!**
