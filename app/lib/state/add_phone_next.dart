import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether "Add a phone" opens as soon as the profile is saved: the artist was
/// there and had to sign in first. In memory only, for one save.
class AddPhoneNext extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool next) => state = next;
}

final addPhoneNextProvider =
    NotifierProvider<AddPhoneNext, bool>(AddPhoneNext.new);
