class User {
  String username;
  String password;
  String? name;
  String? nim;
  String? photoPath;

  User({
    required this.username,
    required this.password,
    this.name,
    this.nim,
    this.photoPath,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
        'name': name,
        'nim': nim,
        'photoPath': photoPath,
      };

  factory User.fromJson(Map<String, dynamic> j) => User(
        username: j['username'],
        password: j['password'],
        name: j['name'],
        nim: j['nim'],
        photoPath: j['photoPath'],
      );
}
