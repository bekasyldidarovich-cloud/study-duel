class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final String photoUrl;
  final int streak;
  final int totalDuels;
  final int wins;

  AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl = '',
    this.streak = 0,
    this.totalDuels = 0,
    this.wins = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'photoURL': photoUrl,
      'streak': streak,
      'totalDuels': totalDuels,
      'wins': wins,
    };
  }
}
