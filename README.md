# 🍽️ HostelBite – Home-Cooked Food Ordering App

**HostelBite** is a Flutter-based food ordering application that connects hostel residents and office workers with local home chefs. It provides a convenient platform to discover homemade meals, manage food orders, and connect with home-based food providers.

The application supports separate Customer and Home Chef experiences, cloud-based data management, and offline order drafting.

## ✨ Key Features

### 👤 Authentication
- Customer and Home Chef registration and login.
- Firebase Authentication.
- Role-based access and user experience.

### 🍱 Customer Features
- Browse available Home Chefs and their meals.
- View chef profiles and meal details.
- Search and sort meals.
- Add meals to favourites.
- Add meals to cart and manage quantities.
- View order totals and add special instructions.
- Place, track, and cancel orders.
- Receive in-app order notifications.

### 👩‍🍳 Home Chef Features
- Manage chef profile and availability.
- Add, edit, and delete meals.
- Manage meal availability.
- View incoming customer orders.
- Accept orders and update order status.

### 📶 Offline Support
- Cache menu data locally using SQLite.
- Save orders as Draft when offline.
- Monitor connectivity using `connectivity_plus`.
- Synchronize eligible draft orders when internet connectivity returns and the selected chef is available.
- Keep drafts locally when the chef is unavailable.

### 🖼️ ImageKit Backend Integration
- Node.js and Express.js backend for ImageKit authentication.
- Firebase ID token verification using Firebase Admin SDK.
- Role verification through the Firestore user record.
- ImageKit authentication parameters are provided only to authenticated Home Chef users.
- Private ImageKit credentials are maintained through environment variables.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| SQLite | Local database and offline support |
| BLoC (`flutter_bloc`) | State management |
| connectivity_plus | Internet connectivity monitoring |
| Node.js | Backend runtime |
| Express.js | Backend API |
| ImageKit | Image management and authentication |
| Firebase Admin SDK | Backend authentication and role verification |

## 🏗️ Application Architecture

HostelBite follows a feature-based structure with separation of UI, business logic, data models, and repositories.

- **Screens:** Application user interfaces.
- **BLoCs:** Handle application events and states.
- **Models:** Represent application data.
- **Repositories:** Manage data operations between the application and data sources.
- **Database:** Handles local SQLite storage.
- **Widgets:** Reusable UI components.

### State Management

The application uses the BLoC pattern through `flutter_bloc`.

The main BLoC components include:

- AuthBloc
- MenuBloc
- CartBloc
- OrderBloc
- FavoriteBloc

This structure helps separate business logic from the user interface and manage application states.

## 🗄️ Database & Data Management

### Firebase Cloud Firestore
Used for cloud-based application data, including:
- User information and roles.
- Home Chef profiles.
- Meal information.
- Customer orders and order status.

Firebase Authentication manages user registration and login.

### SQLite
Used for local data storage, including:
- Cached menu data.
- Offline draft orders.

### Offline Order Workflow

1. Customer places an order while offline.
2. The order is stored locally with Draft status.
3. The application monitors internet connectivity.
4. When the connection returns, eligible drafts are checked.
5. The selected chef's availability is verified.
6. If the chef is available, the order is synchronized with Firestore.
7. If the chef is unavailable, the draft remains stored locally.

## 🖼️ ImageKit Backend

The project includes a separate Node.js and Express.js backend in the `imagekit_backend` directory.

### Backend Responsibilities

- Verify Firebase ID tokens using Firebase Admin SDK.
- Retrieve the authenticated user's record from Firestore.
- Check that the user's role is `chef`.
- Generate ImageKit authentication parameters for authorized users.
- Return the ImageKit public key and authentication details.

### API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Backend server status |
| GET | `/imagekit-auth` | Authenticated ImageKit authorization for Home Chefs |

### Backend Technologies
- Node.js
- Express.js
- `@imagekit/nodejs`
- Firebase Admin SDK

### Environment Variables

The backend uses the following environment variables:

```env
IMAGEKIT_PRIVATE_KEY=your_private_key
IMAGEKIT_PUBLIC_KEY=your_public_key
```

Private credentials and Firebase service account files must not be uploaded to GitHub.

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

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Git
- A Firebase project

### 1. Clone the Repository

```bash
git clone https://github.com/t/HostelBite.git
```

### 2. Open the Project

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
- Add the required Firebase Android configuration to your project.
- Configure appropriate Firestore security rules.

### 5. Configure the ImageKit Backend

Navigate to the backend directory:

```bash
cd imagekit_backend
npm install
```

Configure the required ImageKit environment variables and Firebase Admin service account credentials locally.

Start the backend:

```bash
node server.js
```

### 6. Run the Flutter Application

Return to the project root and run:

```bash
flutter run
```

## 🔐 Security Notes

- Do not commit `.env` files or private API keys.
- Do not upload Firebase service account credentials.
- Keep ImageKit private credentials on the backend.
- Use Firebase Authentication and appropriate Firestore security rules.
- Keep sensitive configuration files out of version control.

## ⚠️ Current Limitations

The following features are not included in the current implementation:

- Online payment gateway integration.
- Map-based location and distance calculation.
- Firebase Cloud Messaging push notifications when the application is closed.
- Customer selection between delivery and pickup.

## 📌 Project Information

| Detail | Information |
|---|---|
| Project Name | HostelBite |
| Project Type | Home-Cooked Food Ordering & Tiffin Service Platform |
| Platform | Android |
| Development Framework | Flutter |
| Programming Language | Dart |
| State Management | BLoC |
| Cloud Database | Firebase Cloud Firestore |
| Local Database | SQLite |
| Backend | Node.js & Express.js |

## 👩‍💻 Developer

Developed as an internship Flutter mobile application project, focusing on home-cooked food ordering, Home Chef management, Firebase integration, and offline functionality.


---

⭐ If you find this project interesting, feel free to explore the repository!
