import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/stripe/stripe_connector.dart';
import '../../domain/stripe_connection.dart';
import '../../l10n/app_localizations.dart';
import '../../state/new_flow.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../cards/cards_screen.dart';
import 'stripe_connected_view.dart';
import 'stripe_key_form.dart';
import 'stripe_widgets.dart';

/// Create a key, paste it, see it work. Pops with true once the key is saved.
/// The new flow has its own page for that, except for the key of a lost device
/// ([oldKeyTail]).
Future<bool> openStripeSteps(
  BuildContext context, {
  bool paste = false,
  String? oldKeyTail,
}) async {
  final newFlow =
      ProviderScope.containerOf(context, listen: false).read(newFlowProvider);
  if (newFlow && oldKeyTail == null) return openCards(context, paste: paste);
  return await Navigator.of(context).push(
        MaterialPageRoute<bool>(
          builder: (_) =>
              StripeStepsScreen(paste: paste, oldKeyTail: oldKeyTail),
        ),
      ) ??
      false;
}

class StripeStepsScreen extends StatelessWidget {
  const StripeStepsScreen({
    super.key,
    this.paste = false,
    this.oldKeyTail,
  });

  /// Starts at the second step.
  final bool paste;

  /// The key of a lost device, which is then the one to delete.
  final String? oldKeyTail;

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('onboarding.connect.title'),
        child: _StripeStepsPage(paste: paste, oldKeyTail: oldKeyTail),
      );
}

class _StripeStepsPage extends ConsumerStatefulWidget {
  const _StripeStepsPage({required this.paste, required this.oldKeyTail});

  final bool paste;
  final String? oldKeyTail;

  @override
  ConsumerState<_StripeStepsPage> createState() => _StripeStepsScreenState();
}

class _StripeStepsScreenState extends ConsumerState<_StripeStepsPage> {
  late int _step = widget.paste ? 2 : 1;
  StripeConnected? _connected;
  late final StripeKeyController _keys;

  @override
  void initState() {
    super.initState();
    _keys = ref.read(stripeKeyProvider.notifier)..keyPageOpened();
  }

  @override
  void dispose() {
    _keys.keyPageClosed();
    super.dispose();
  }

  void _onConnected(StripeConnectResult result, String key) {
    final tail = stripeKeyTail(key);
    final old = widget.oldKeyTail ?? result.oldKeyTail;
    setState(() {
      _connected = StripeConnected(
        newKey: tail,
        oldTail: old == tail ? null : old,
        hadTipLink: result.hadTipLink,
        changedAccount: result.changedAccount,
        oldKeyLive: result.oldKeyLive,
      );
      _step = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final webhook = ref.watch(artistKindProvider) != ArtistKind.guest;
    final connected = _connected;
    return PopScope(
      // Whoever opened the steps wants to know, also after the back arrow.
      canPop: connected == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) Navigator.of(context).pop(true);
      },
      child: Scaffold(
        appBar: AppBar(
          title: _Title(s.t('onboarding.connect.title')),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: LtPill(
                  label: s.t('stripe.steps.step', {'n': '$_step'}),
                  soft: false,
                ),
              ),
            ),
          ],
        ),
        body: StripePage(
          children: [
            LtProgressSegments(total: 3, filled: _step),
            const SizedBox(height: 16),
            if (connected != null)
              StripeConnectedView(
                connected: connected,
                onDone: () => Navigator.of(context).pop(true),
              )
            else if (_step == 1) ...[
              StripeCreateKeyCard(
                lastStep: s.t('stripe.create.line3'),
                webhook: webhook,
                prominent: true,
                onOpened: () => setState(() => _step = 2),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => setState(() => _step = 2),
                child: Text(s.t('stripe.create.have')),
              ),
            ] else
              StripeKeyForm(
                title: s.t('stripe.paste.title'),
                buttonLabel: s.t('settings.stripe_key.verify_connect'),
                onConnected: _onConnected,
                onCreate: () => setState(() => _step = 1),
              ),
          ],
        ),
      ),
    );
  }
}

/// The page's title beside the step pill, on two smaller lines where a language
/// needs them.
class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final style = DefaultTextStyle.of(context).style;
          final line = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout(maxWidth: box.maxWidth);
          final fits = !line.didExceedMaxLines;
          line.dispose();
          return Text(
            text,
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
            style: fits ? null : const TextStyle(fontSize: 15, height: 1.2),
          );
        },
      );
}
