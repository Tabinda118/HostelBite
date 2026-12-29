
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/auth_repository.dart';

import 'auth_event.dart';
import 'auth_state.dart';

import 'package:firebase_auth/firebase_auth.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState>{
  final AuthRepository authRepository;


  String getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Invalid email or password.';

        case 'email-already-in-use':
          return 'This email is already registered.';

        case 'weak-password':
          return 'Please choose a stronger password.';

        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';

        case 'network-request-failed':
          return 'Please check your internet connection.';

        default:
          return 'Authentication failed. Please try again.';
      }
    }

    if (error.toString().contains('Please select the correct account type.')) {
      return 'Please select the correct account type.';
    }

    return 'Something went wrong. Please try again.';
  }

  //AuthBloc() yeh AuthBloc ka constructor hai
  AuthBloc({required this.authRepository}): super(AuthInitial()){
    //super(AuthInitial--> BLoC ko batata hai ke starting state AuthInitial hogi.

    // Login logic
    // Login logic
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());

      try {
        final user = await authRepository.login(
          email: event.email,
          password: event.password,
        );

        final role = await authRepository.getUserRole(user!.uid);

        final selectedRole = event.role.toLowerCase() == 'home chef' ||
            event.role.toLowerCase() == 'chef'
            ? 'chef'
            : 'customer';

        if (role != selectedRole) {
          await authRepository.logout();
          throw Exception('Please select the correct account type.');
        }

        emit(AuthSuccess(
          name: user.displayName ?? '',
          email: user.email ?? '',
          role: role,
        ));
      } catch (e) {
        emit(AuthError(message: getErrorMessage(e)));
      }
    });

    // Register logic
    on<RegisterRequested>((event,emit) async{
      emit(AuthLoading());

      try {
        final user = await authRepository.register(
          name: event.name,
          email: event.email,
          password: event.password,
          phone: event.phone,
          role: event.role,
          serviceArea: event.serviceArea,
        );

        emit(AuthSuccess(
          name: user?.displayName ?? event.name,
          email: user?.email ?? event.email,
          role: event.role,
        ));
      } catch (e) {
        emit(AuthError(message: getErrorMessage(e)));
      }
    });

    // Logout logic
    on<LogoutRequested>((event,emit) async{
      emit(AuthLoading());

      try {
        await authRepository.logout();
        emit(AuthInitial());
      } catch (e) {
        emit(AuthError(message: getErrorMessage(e)));
      }
    });
  }
}
