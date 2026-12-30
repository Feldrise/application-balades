import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_service.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The subscription to the newsletter that announces the balades: [title], [detail], an email field and
/// « M'inscrire », then the email to confirm from the mailbox, or why the API refused it. In a white block, or bare in
/// white on the green of the footer when [dark].
class NewsletterSignup extends ConsumerStatefulWidget {
  const NewsletterSignup({
    super.key,
    this.title = 'Recevez la newsletter qui annonce les balades',
    this.detail = 'Les nouvelles balades dès leur publication. Désinscription en un clic.',
    this.dark = false,
  });

  final String title;
  final String detail;
  final bool dark;

  @override
  ConsumerState<NewsletterSignup> createState() => _NewsletterSignupState();
}

class _NewsletterSignupState extends ConsumerState<NewsletterSignup> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  bool _isSending = false;
  bool _subscribed = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    if (_isSending || !validateOrFocus(_formKey)) return;
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      await ref.read(newsletterServiceProvider).subscribe(_email.text.trim());
      if (mounted) setState(() => _subscribed = true);
    } on NewsletterException catch (e) {
      if (mounted) setState(() => _error = newsletterErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dark = widget.dark;
    final ink = dark ? Valeurs.couleurSurface : Valeurs.couleurEncre;

    /// What happened, read out: with its icon alone on the green, where a white block would weigh too much.
    Widget told(String message, MessageKind kind) => dark
        ? Semantics(
            liveRegion: true,
            container: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(kind.icon, color: ink),
                const SizedBox(width: Valeurs.espace8),
                Expanded(
                  child: Text(message, style: text.titleMedium?.copyWith(color: ink)),
                ),
              ],
            ),
          )
        : Message(message, kind: kind);

    final field = LabelledField(
      label: 'Email pour la newsletter',
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      validator: (value) => emailInputError(value),
      onSubmitted: (_) => _subscribe(),
      labelColor: ink,
      errorColor: dark ? Valeurs.couleurSurface : Valeurs.couleurErreur,
    );
    // White, like every action beside the main one: the yellow is kept for what the page waits for
    final button = FocusRing(
      borderRadius: BorderRadius.circular(Valeurs.coinBouton),
      color: ink,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
        onPressed: _isSending ? null : _subscribe,
        child: const Text('M\'inscrire'),
      ),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          headingLevel: 2,
          child: CleanBreaks(
            child: Text(widget.title, style: text.headlineMedium?.copyWith(color: ink)),
          ),
        ),
        const SizedBox(height: Valeurs.espace8),
        Text(widget.detail, style: text.bodyMedium?.copyWith(color: ink)),
        const SizedBox(height: Valeurs.espace16),
        if (_subscribed)
          told('Vérifiez votre boîte mail pour confirmer votre inscription', MessageKind.done)
        else
          Form(
            key: _formKey,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // The room the button takes beside the field grows with the text
                final scale = MediaQuery.textScalerOf(context).scale(1);
                if (constraints.maxWidth < 300 * scale) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field,
                      const SizedBox(height: Valeurs.espace12),
                      button,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: field),
                    const SizedBox(width: Valeurs.espace12),
                    // On the line of the field, under its name
                    Padding(
                      padding: EdgeInsets.only(
                        top: Valeurs.espace4 + MediaQuery.textScalerOf(context).scale(text.titleMedium!.fontSize!) * text.titleMedium!.height!,
                      ),
                      child: button,
                    ),
                  ],
                );
              },
            ),
          ),
        if (_error != null && !_subscribed) ...[const SizedBox(height: Valeurs.espace12), told(_error!, MessageKind.error)],
      ],
    );

    return dark ? content : PublicBlock(child: content);
  }
}
