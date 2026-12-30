import 'app_account.dart';

/// A Google or Apple account that is linked to a live.tips account.
class SignInMethod {
  const SignInMethod({required this.kind, required this.id, this.email});

  final AccountKind kind;

  /// What Google or Apple call it. Never shown.
  final String id;
  final String? email;

  /// Whether Apple made this address up, so that the artist does not know it.
  bool get emailHidden {
    final address = email?.toLowerCase() ?? '';
    return address.endsWith('@privaterelay.appleid.com') ||
        address.endsWith('@private.icloud.com');
  }

  /// The address, when the artist can recognize it.
  String? get knownEmail =>
      emailHidden || (email ?? '').trim().isEmpty ? null : email;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'id': id,
        if (email != null) 'email': email,
      };

  static SignInMethod fromJson(Map<String, dynamic> json) => SignInMethod(
        kind: AccountKind.values.byName(json['kind'] as String),
        id: json['id'] as String,
        email: json['email'] as String?,
      );

  /// The email may change at Google. The account is the same.
  @override
  bool operator ==(Object other) =>
      other is SignInMethod && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'SignInMethod(${kind.name})';
}

/// The accounts that open the live.tips account, by kind and id, or null when
/// the artist has never chosen them: then every linked one does.
typedef KeptMethods = Map<AccountKind, String>;

extension KeptMethodsX on KeptMethods? {
  /// Whether [method], which is linked, opens the account.
  bool opens(SignInMethod method) =>
      this == null || this![method.kind] == method.id;
}
