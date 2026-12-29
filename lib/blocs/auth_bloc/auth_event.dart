//Ye base class hai. Authentication mein hone wale actions is class ko extend karenge.
//Event means user ne kya action perform kiya e-g loginrequested login button press kya
abstract class AuthEvent {}
//Login
class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  final String role;

  LoginRequested({
    required this.email,
    required this.password,
    required this.role,
  });
}

//Register
class RegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String phone;
  final String role;
  final String serviceArea;

  RegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
    this.serviceArea = '',
  });
}

//Logout
class LogoutRequested extends AuthEvent{}
