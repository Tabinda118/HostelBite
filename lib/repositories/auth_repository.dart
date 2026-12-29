import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _auth =FirebaseAuth.instance;

  // Register
  Future<User?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
    required String serviceArea,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credential.user!;

    await user.updateDisplayName(name);

    final userModel = UserModel(
      uid: user.uid,
      name: name,
      email: email,
      phone: phone,
      role: role,
      serviceArea: serviceArea,
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set(userModel.toMap());

    return user;
  }


//Login
Future<User?>login({
    required String email,
    required String password,
}) async{
  final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
  );
  return credential.user;
}

//Get User Role

  Future<String> getUserRole(String uid) async{
    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if(!document.exists){
      throw Exception('User profile not found');
    }
    return document.data()?['role']?? 'customer';
  }



// Forgot Password
Future<void>sendPasswordResetEmail(String email)async{
  await _auth.sendPasswordResetEmail(email: email);
}

//Logout
Future<void>logout()async{
  await _auth.signOut();
}

//Current User
User? get currentUser => _auth.currentUser;

//Auth State
Stream<User?>get authStateChanges => _auth.authStateChanges();
}