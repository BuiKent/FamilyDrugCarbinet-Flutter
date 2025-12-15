class Profile {
  const Profile({
    required this.name,
    required this.email,
    this.bio,
    this.avatarUrl,
    this.avatarPath,
    this.gender,
    this.age,
    this.occupation,
  });

  final String name;
  final String email;
  final String? bio;
  final String? avatarUrl;
  final String? avatarPath;
  final String? gender;
  final String? age;
  final String? occupation;

  Profile copyWith({
    String? name,
    String? email,
    String? bio,
    String? avatarUrl,
    String? avatarPath,
    String? gender,
    String? age,
    String? occupation,
  }) {
    return Profile(
      name: name ?? this.name,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      avatarPath: avatarPath ?? this.avatarPath,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      occupation: occupation ?? this.occupation,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'avatarPath': avatarPath,
      'gender': gender,
      'age': age,
      'occupation': occupation,
    };
  }

  static Profile fromMap(Map<String, dynamic> json) {
    return Profile(
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      bio: json['bio'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      avatarPath: json['avatarPath'] as String?,
      gender: json['gender'] as String?,
      age: json['age'] as String?,
      occupation: json['occupation'] as String?,
    );
  }
}
