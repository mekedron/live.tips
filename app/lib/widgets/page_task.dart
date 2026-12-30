import 'package:flutter/material.dart';

/// The one thing that the buttons of a page do at a time. A second tap can come
/// before a button shows that the first one is being worked on, and even after
/// the page has closed: it would then close the page below.
class PageTask {
  bool _running = false;

  Future<void> run(BuildContext context, Future<void> Function() work) async {
    if (_running || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    _running = true;
    try {
      await work();
    } finally {
      _running = false;
    }
  }
}
