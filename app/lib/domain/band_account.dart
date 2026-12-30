import 'dart:math';

/// One local band/act profile. Everything that makes a band a band — its
/// Stripe key, tip jar, relay jar, settings, history — lives in storage
/// slots namespaced by [id]; this record only names and orders them.
class BandAccount {
  const BandAccount({
    required this.id,
    required this.name,
    required this.createdAtMs,
    this.country,
    this.currency,
    this.thankYouMessage,
  });

  /// Stable storage namespace, `acc_<epoch base36><random>`. Never reused.
  final String id;

  /// The band's label in the switcher. Kept in sync with the jars' own
  /// display names on rename/create; empty until the band is named.
  final String name;

  final int createdAtMs;

  /// Where the artist gets paid, 'FI'. It decides which ways to get tipped are
  /// offered. Null for a profile that was never asked.
  final String? country;

  /// What the artist chose for this profile, also before there is a tip link or
  /// a tip page to hold it. Null for a profile that never stored one.
  final String? currency;
  final String? thankYouMessage;

  static String newId() {
    final now = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final rand = Random().nextInt(0x7fffffff).toRadixString(36);
    return 'acc_$now$rand';
  }

  BandAccount copyWith({
    String? name,
    String? country,
    String? currency,
    String? thankYouMessage,
  }) =>
      BandAccount(
        id: id,
        name: name ?? this.name,
        createdAtMs: createdAtMs,
        country: country ?? this.country,
        currency: currency ?? this.currency,
        thankYouMessage: thankYouMessage ?? this.thankYouMessage,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAtMs': createdAtMs,
        'country': ?country,
        'currency': ?currency,
        'thankYouMessage': ?thankYouMessage,
      };

  factory BandAccount.fromJson(Map<String, dynamic> json) => BandAccount(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        createdAtMs: (json['createdAtMs'] as num?)?.toInt() ?? 0,
        country: json['country'] as String?,
        currency: json['currency'] as String?,
        thankYouMessage: json['thankYouMessage'] as String?,
      );
}

/// The device's list of bands plus which one is active. Invariant (kept by
/// the notifier and the boot migration): [activeId] always names an existing
/// account — or '' when the list is empty. Empty is a REAL state, not a
/// corruption: removing the last local profile leaves it that way on
/// purpose, and everything that boots over it must keep it empty rather
/// than mint a band back (see AppStateNotifier.removeAccount).
class AccountsRegistry {
  const AccountsRegistry({required this.accounts, required this.activeId});

  /// Creation order — the switcher lists them in this order.
  final List<BandAccount> accounts;
  final String activeId;

  BandAccount get active => accounts.firstWhere(
        (a) => a.id == activeId,
        orElse: () => accounts.first,
      );

  bool contains(String id) => accounts.any((a) => a.id == id);

  AccountsRegistry withActive(String id) =>
      AccountsRegistry(accounts: accounts, activeId: id);

  AccountsRegistry withAccount(BandAccount account) => AccountsRegistry(
        accounts: [...accounts, account],
        activeId: activeId,
      );

  AccountsRegistry withoutAccount(String id) {
    final remaining = [
      for (final a in accounts)
        if (a.id != id) a,
    ];
    return AccountsRegistry(
      accounts: remaining,
      // An emptied registry names no active band — a stale id here would
      // read, to anything that trusts it, as a band that still exists.
      activeId: remaining.isEmpty ? '' : activeId,
    );
  }

  /// Without band [id]. When it was the active one, the first of the others is.
  AccountsRegistry withoutBand(String id) {
    final rest = withoutAccount(id);
    return rest.contains(rest.activeId) || rest.accounts.isEmpty
        ? rest
        : rest.withActive(rest.accounts.first.id);
  }

  AccountsRegistry withRenamed(String id, String name,
          {String? country, String? currency, String? thankYouMessage}) =>
      AccountsRegistry(
        accounts: [
          for (final a in accounts)
            if (a.id == id)
              a.copyWith(
                  name: name,
                  country: country,
                  currency: currency,
                  thankYouMessage: thankYouMessage)
            else
              a,
        ],
        activeId: activeId,
      );

  Map<String, dynamic> toJson() => {
        'activeId': activeId,
        'accounts': [for (final a in accounts) a.toJson()],
      };

  factory AccountsRegistry.fromJson(Map<String, dynamic> json) {
    final accounts = [
      if (json['accounts'] is List)
        for (final a in json['accounts'] as List)
          if (a is Map) BandAccount.fromJson(Map<String, dynamic>.from(a)),
    ];
    return AccountsRegistry(
      accounts: accounts,
      activeId: json['activeId'] as String? ??
          (accounts.isEmpty ? '' : accounts.first.id),
    );
  }
}
