//AuthState ka kaam hai batana ke login kis stage par hai.
abstract class AuthState {}

class AuthInitial extends AuthState {} //AuthInitial --> Abhi login start nahi hua.

class AuthLoading extends AuthState {} //AuthLoadinf --> Login check ho raha hai.


class AuthSuccess extends AuthState { //AuthSuccess --> Login ho gaya..
  //Aur AuthSuccess mein user ka name, email aur role save hota hai.

  final String name;
  final String email;
  final String role;

  AuthSuccess({
    required this.name,
    required this.email,
    required this.role,
  });
}

class AuthError extends AuthState { //AuthError--> Login mein problem aa gayi.

  final String message;

  AuthError({
    required this.message,
  });
}