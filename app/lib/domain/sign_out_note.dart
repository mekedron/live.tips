import 'sign_in_method.dart';

/// "Sign out everywhere else" of one account that is not finished: the artist
/// has to choose a sign-in of their own first. It stays on the device until the
/// sign-out went through or the artist ends it, so that the app can come back to
/// it after a restart or a trip to Google's page.
class SignOutNote {
  const SignOutNote({
    this.marked = const [],
    this.added,
    this.keepAccount = false,
  });

  /// What the artist said is not theirs.
  final List<SignInMethod> marked;

  /// What the artist has just added themselves.
  final SignInMethod? added;

  /// The artist is about to delete ANOTHER account, to free its sign-in for this
  /// one. This one must not be deleted by mistake.
  final bool keepAccount;

  SignOutNote copyWith({SignInMethod? added, bool? keepAccount}) => SignOutNote(
        marked: marked,
        added: added ?? this.added,
        keepAccount: keepAccount ?? this.keepAccount,
      );

  Map<String, dynamic> toJson() => {
        'marked': [for (final method in marked) method.toJson()],
        if (added != null) 'added': added!.toJson(),
        if (keepAccount) 'keepAccount': true,
      };

  static SignOutNote fromJson(Map<String, dynamic> json) => SignOutNote(
        marked: [
          for (final method in json['marked'] as List? ?? const [])
            SignInMethod.fromJson(Map<String, dynamic>.from(method as Map)),
        ],
        added: json['added'] == null
            ? null
            : SignInMethod.fromJson(
                Map<String, dynamic>.from(json['added'] as Map)),
        keepAccount: json['keepAccount'] == true,
      );
}

/// This device has sent "Sign out everywhere else" for account [uid] and has no
/// answer yet. When its own session turns out to be over, that was why, and
/// [kept] is the way back in. It stays until then, or until the artist has signed
/// in again.
class SignOutPress {
  const SignOutPress({required this.uid, required this.kept});

  final String uid;
  final SignInMethod kept;

  Map<String, dynamic> toJson() => {'uid': uid, 'kept': kept.toJson()};

  static SignOutPress fromJson(Map<String, dynamic> json) => SignOutPress(
        uid: json['uid'] as String,
        kept: SignInMethod.fromJson(
            Map<String, dynamic>.from(json['kept'] as Map)),
      );
}
