import 'package:balade/core/form_validator.dart';
import 'package:balade/core/motion.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/authentication_service.dart';
import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/authentication/landing.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The only login screen: email, then the 6-digit code sent by email. The « Nouveau compte » form
/// only shows when the API does not know the email.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.email, this.redirection});

  /// Prefills the email, e.g. the contact email of a reservation.
  final String? email;

  /// Where to go once connected; without it, the landing depends on the role (see [landingAfterLogin]).
  final String? redirection;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

enum _Step { email, newAccount, code }

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _errorKey = GlobalKey();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  _Step _step = _Step.email;
  bool _isLoading = false;
  String? _error;

  /// When the code last sent stops working: the API gives it 5 minutes.
  DateTime? _codeExpiresAt;

  String get _email => _emailController.text.trim();

  @override
  void initState() {
    super.initState();
    if (widget.email != null) _emailController.text = widget.email!;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await action();
    } finally {
      _update(() => _isLoading = false);
    }
  }

  /// Updates the screen after a request, unless the user has left it meanwhile; an error shown is brought into view.
  void _update(VoidCallback change) {
    if (!mounted) return;
    setState(change);
    if (_error != null) bringIntoView(_errorKey, alignment: 0.2);
  }

  /// Sends the code straight away to a known email, asks for the new account otherwise.
  Future<void> _submitEmail() async {
    if (!validateOrFocus(_formKey)) return;
    await _run(() async {
      try {
        final exists = await AuthenticationService.instance.checkEmailExists(_email);
        if (!mounted) return;
        if (!exists) {
          setState(() => _step = _Step.newAccount);
          return;
        }
        await _sendCode();
      } catch (_) {
        _update(() => _error = 'Impossible d\'envoyer le code. Vérifiez l\'email et réessayez.');
      }
    });
  }

  Future<void> _submitNewAccount() async {
    if (!validateOrFocus(_formKey)) return;
    await _run(() async {
      try {
        await _sendCode();
      } catch (_) {
        _update(() => _error = 'Impossible de créer le compte. Vérifiez les informations et réessayez.');
      }
    });
  }

  Future<void> _resendCode() => _run(() async {
    try {
      await _sendCode();
      if (mounted) _codeController.clear();
    } catch (_) {
      _update(() => _error = 'Impossible de renvoyer le code. Réessayez dans un instant.');
    }
  });

  Future<void> _sendCode() async {
    String? optional(TextEditingController controller) => controller.text.trim().isEmpty ? null : controller.text.trim();
    final isNew = _step == _Step.newAccount;
    await AuthenticationService.instance.authenticate(
      _email,
      firstName: isNew ? optional(_firstNameController) : null,
      lastName: isNew ? optional(_lastNameController) : null,
      phone: isNew ? optional(_phoneController) : null,
    );
    _update(() {
      _step = _Step.code;
      _codeExpiresAt = DateTime.now().add(const Duration(minutes: 5));
    });
  }

  Future<void> _verifyCode() async {
    if (!validateOrFocus(_formKey)) return;
    await _run(() async {
      try {
        final result = await AuthenticationService.instance.verifyAuthentication(_email, _codeController.text.trim());
        if (result.user == null || result.token == null) throw Exception('Réponse invalide du serveur');
        final user = AuthedUser(user: result.user!, token: result.token!);
        await ref.read(authenticationProvider.notifier).login(user);
        if (mounted) context.go(landingAfterLogin(user.user, redirection: widget.redirection));
      } on PlatformException catch (e) {
        final expired = '${e.details}'.contains('expired');
        _update(
          () => _error = expired
              ? 'Ce code a expiré. Demandez un nouveau code avec « Renvoyer le code ».'
              : 'Ce code est incorrect. Vérifiez le code reçu par email, ou demandez-en un nouveau.',
        );
      } catch (_) {
        _update(() => _error = 'La connexion a échoué. Réessayez dans un instant.');
      }
    });
  }

  void _changeEmail() => setState(() {
    _step = _Step.email;
    _error = null;
    _codeExpiresAt = null;
    _codeController.clear();
  });

  @override
  Widget build(BuildContext context) {
    return PublicPage(
      title: 'Connexion',
      children: [
        SizedBox(height: PublicLayout.top(context)),
        PublicGrid(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: PublicBlock(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PageHeading(title: 'Connexion'),
                      const SizedBox(height: Valeurs.espace8),
                      Text(switch (_step) {
                        _Step.email => 'Saisissez votre email, nous vous envoyons un code de connexion.',
                        _Step.newAccount => 'Première visite : quelques informations pour créer votre compte.',
                        _Step.code => 'Saisissez le code reçu par email.',
                      }, style: Theme.of(context).textTheme.bodyLarge),
                      _gap,
                      if (_error != null) ...[Message(_error!, key: _errorKey, kind: MessageKind.error), _gap],
                      ...switch (_step) {
                        _Step.email => _emailStep(),
                        _Step.newAccount => _newAccountStep(context),
                        _Step.code => _codeStep(context),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static const _gap = SizedBox(height: Valeurs.espace16);

  /// The only thing to do here, so in yellow; it says what is going on once touched.
  Widget _button(String label, Future<void> Function() onPressed) =>
      CallToActionButton(label: _isLoading ? 'Un instant…' : label, expand: true, onPressed: _isLoading ? null : onPressed);

  List<Widget> _emailStep() => [
    LabelledField(
      label: 'Adresse email',
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      validator: (value) => (value ?? '').trim().isEmpty ? 'Saisissez votre adresse email' : FormValidator.emailValidator(value!.trim()),
      onSubmitted: (_) => _submitEmail(),
    ),
    _gap,
    _button('Recevoir le code', _submitEmail),
  ];

  List<Widget> _newAccountStep(BuildContext context) => [
    const SectionHeading(title: 'Nouveau compte'),
    const SizedBox(height: Valeurs.espace8),
    Text('Aucun compte n\'existe pour $_email. Présentez-vous pour le créer.', style: Theme.of(context).textTheme.bodyLarge),
    _gap,
    LabelledField(
      label: 'Prénom',
      controller: _firstNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.givenName],
      validator: (value) => (value ?? '').trim().isEmpty ? 'Le prénom est requis' : null,
    ),
    _gap,
    LabelledField(
      label: 'Nom (facultatif)',
      controller: _lastNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.familyName],
    ),
    _gap,
    LabelledField(
      label: 'Téléphone (facultatif)',
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
    ),
    _gap,
    _button('Créer le compte et recevoir le code', _submitNewAccount),
    const SizedBox(height: Valeurs.espace8),
    UnderlinedLink(label: 'Changer d\'email', onTap: _isLoading ? null : _changeEmail, acts: true),
  ];

  List<Widget> _codeStep(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final expiresAt = _codeExpiresAt;
    return [
      Text('Un code à 6 chiffres a été envoyé à $_email.', style: text.bodyLarge),
      if (expiresAt != null) Text('Le code expire à ${TimeOfDay.fromDateTime(expiresAt).format(context)}.', style: text.bodySmall),
      _gap,
      LabelledField(
        label: 'Code à 6 chiffres',
        controller: _codeController,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.oneTimeCode],
        maxLength: 6,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) => (value ?? '').trim().length != 6 ? 'Le code contient 6 chiffres' : null,
        onSubmitted: (_) => _verifyCode(),
      ),
      _gap,
      _button('Se connecter', _verifyCode),
      const SizedBox(height: Valeurs.espace8),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: Valeurs.espace24,
        children: [
          UnderlinedLink(label: 'Changer d\'email', onTap: _isLoading ? null : _changeEmail, acts: true),
          UnderlinedLink(label: 'Renvoyer le code', onTap: _isLoading ? null : _resendCode, acts: true),
        ],
      ),
    ];
  }
}
