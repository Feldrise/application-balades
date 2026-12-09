import 'package:balade/features/gift_vouchers/email_input.dart';
import 'package:balade/features/newsletter/newsletter_service.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The subscription to the newsletter that announces the balades: [title], [detail], an email field and
/// « M'inscrire », then the email to confirm from the mailbox, or why the API refused it. In a cream card, or bare in
/// white on the shadow green of the footer when [dark].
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
    if (_isSending || !_formKey.currentState!.validate()) return;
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
    final ink = dark ? Charte.surface : Charte.ink;
    final soft = dark ? Charte.surface.withValues(alpha: 0.8) : Charte.muted;
    final accent = dark ? Charte.yellow : Charte.shadowGreen;

    Widget line(IconData icon, String message, Color color, {TextStyle? style}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(message, style: (style ?? text.bodyMedium)?.copyWith(color: color)),
        ),
      ],
    );

    final field = TextFormField(
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      decoration: InputDecoration(
        labelText: 'Email pour la newsletter',
        filled: true,
        fillColor: Charte.surface,
        errorStyle: dark ? const TextStyle(color: Charte.yellow) : null,
      ),
      validator: (value) => emailInputError(value),
      onFieldSubmitted: (_) => _subscribe(),
    );
    // Shadow green, white on the footer: the yellow is kept to book, offer and pay
    final button = FilledButton.icon(
      style: dark
          ? FilledButton.styleFrom(backgroundColor: Charte.surface, foregroundColor: Charte.shadowGreen, minimumSize: const Size(0, 56))
          : FilledButton.styleFrom(minimumSize: const Size(0, 56)),
      onPressed: _isSending ? null : _subscribe,
      icon: _isSending ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.mail_outline),
      label: const Text('M\'inscrire'),
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(Icons.mark_email_unread_outlined, widget.title, ink, style: text.titleLarge),
        const SizedBox(height: 8),
        Text(widget.detail, style: text.bodyMedium?.copyWith(color: soft)),
        const SizedBox(height: 16),
        if (_subscribed)
          line(Icons.check_circle_outline, 'Vérifiez votre boîte mail pour confirmer votre inscription', accent, style: text.titleMedium)
        else
          Form(
            key: _formKey,
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 440
                  ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [field, const SizedBox(height: 12), button])
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: field),
                        const SizedBox(width: 12),
                        button,
                      ],
                    ),
            ),
          ),
        if (_error != null && !_subscribed) ...[const SizedBox(height: 12), line(Icons.info_outline, _error!, dark ? Charte.yellow : Charte.darkRed)],
      ],
    );

    if (dark) return content;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Charte.cream, borderRadius: BorderRadius.circular(20)),
      child: content,
    );
  }
}
