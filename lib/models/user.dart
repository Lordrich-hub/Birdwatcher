class User {
  final String name;
  final String email;
  final String profileImage;

  User({
    required this.name,
    required this.email,
    required this.profileImage,
  });
}

// Sample user data
final sampleUser = User(
  name: 'Antonella Fafa',
  email: 'amogbosifafa@gmail.com',
  profileImage: 'assets/images/profile.jpg',
);
