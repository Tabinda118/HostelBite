import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/screens/splash/splash_screen.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/database/database_helper.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hostel_bite/repositories/menu_repository.dart';
import 'package:hostel_bite/repositories/order_repository.dart';
import 'package:hostel_bite/repositories/favorite_repository.dart';

import 'package:hostel_bite/blocs/menu_bloc/menu_bloc.dart';
import 'package:hostel_bite/blocs/order_bloc/order_bloc.dart';
import 'package:hostel_bite/blocs/favorite_bloc/favorite_bloc.dart';

import 'package:hostel_bite/blocs/cart_bloc/cart_bloc.dart';

import 'package:firebase_core/firebase_core.dart';

import 'package:hostel_bite/blocs/auth_bloc/auth_bloc.dart';
import 'package:hostel_bite/repositories/auth_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await DatabaseHelper.instance.database;

  runApp(const HostelBiteApp());
}


class HostelBiteApp extends StatelessWidget {
  const HostelBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => MenuBloc(
            menuRepository: MenuRepository(
              databaseHelper: DatabaseHelper.instance,
            ),
          ),
        ),

        BlocProvider(
          create: (context) => OrderBloc(
            orderRepository: OrderRepository(
              databaseHelper: DatabaseHelper.instance,
            ),
          ),
        ),

        BlocProvider(
          create: (context) => FavoriteBloc(
            favoriteRepository: FavoriteRepository(
              databaseHelper: DatabaseHelper.instance,
            ),
          ),
        ),

        BlocProvider(
          create: (context) => CartBloc(),
        ),

        BlocProvider(
          create: (context) => AuthBloc(
            authRepository: AuthRepository(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'HostelBite',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.cream,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.orange,
          ),
          fontFamily: GoogleFonts.poppins().fontFamily,
        ),
        home: const SplashScreen(),
        builder: (context, child) {
          return NotificationSnackBarListener(
            child: child ?? const SizedBox(),
          );
        },
      ),
    );
  }
}

class NotificationSnackBarListener extends StatefulWidget {
  final Widget child;

  const NotificationSnackBarListener({
    super.key,
    required this.child,
  });

  @override
  State<NotificationSnackBarListener> createState() =>
      _NotificationSnackBarListenerState();
}

class _NotificationSnackBarListenerState
    extends State<NotificationSnackBarListener> {

  StreamSubscription<User?>? authSubscription;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  notificationSubscription;

  bool isFirstSnapshot = true;

  @override
  void initState() {
    super.initState();

    authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((user) {
          notificationSubscription?.cancel();
          isFirstSnapshot = true;

          if (user == null) return;

          notificationSubscription = FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('notifications')
              .orderBy('createdAt', descending: true)
              .snapshots()
              .listen((snapshot) {

            // Purani notifications par SnackBar nahi dikhana
            if (isFirstSnapshot) {
              isFirstSnapshot = false;
              return;
            }

            for (final change in snapshot.docChanges) {
              if (change.type == DocumentChangeType.added) {
                final data = change.doc.data();

                if (data == null) continue;

                final message = data['message'] ?? 'New notification';

                if (!mounted) return;

                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(
                    content: Text(message),
                    duration: const Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.deepOrange,
                  ),
                );
              }
            }
          });
        });
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

