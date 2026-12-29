import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'dart:convert';

import 'package:balade/features/admin/design/design.dart';
import 'package:balade/core/api_error_message.dart';
import 'package:balade/core/phone_utils.dart';
import 'package:balade/core/widgets/error_snackbar.dart';
import 'package:balade/core/widgets/loading_overlay.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/guides/guides_service.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:balade/core/forms/form_layout.dart';
import 'package:balade/core/forms/form_section.dart';
import 'package:balade/core/forms/form_large_field.dart';
import 'package:balade/core/forms/image_input.dart';
import 'package:balade/core/forms/image_input_round.dart';
import 'package:balade/core/form_validator.dart';

class GuideForm extends ConsumerStatefulWidget {
  const GuideForm({super.key, this.initialGuide, this.selfEditMode = false, this.onSaved});

  final Guide? initialGuide;
  final bool selfEditMode;
  final VoidCallback? onSaved;

  @override
  ConsumerState<GuideForm> createState() => GuideFormState();
}

class GuideFormState extends ConsumerState<GuideForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.FR, nsn: ''), // Default empty phone number
  );
  final _bioController = TextEditingController();
  final _experienceController = TextEditingController();
  final _specialtiesController = TextEditingController();
  final _languagesController = TextEditingController();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactPhoneController = PhoneController(
    initialValue: PhoneNumber(isoCode: IsoCode.FR, nsn: ''), // Default empty emergency contact phone
  );

  ImageFile? _avatarImage;
  String _selectedCertificationLevel = "debutant"; // Default certification level
  bool _isActive = true;

  @override
  void initState() {
    super.initState();

    _firstNameController.text = widget.initialGuide?.firstName ?? "";
    _lastNameController.text = widget.initialGuide?.lastName ?? "";
    _emailController.text = widget.initialGuide?.email ?? "";
    if (widget.initialGuide?.phone != null && widget.initialGuide!.phone!.isNotEmpty) {
      final parsed = parseStoredPhone(widget.initialGuide!.phone!);
      if (parsed != null) _phoneController.value = parsed;
    }
    _bioController.text = widget.initialGuide?.bio ?? "";
    _experienceController.text = widget.initialGuide?.experience ?? "";
    _specialtiesController.text = widget.initialGuide?.specialties ?? "";
    _languagesController.text = widget.initialGuide?.languages ?? "";
    _emergencyContactNameController.text = widget.initialGuide?.emergencyContactName ?? "";
    // _emergencyContactPhoneController.value = PhoneNumber.parse(widget.initialGuide?.emergencyContactPhone ?? "");

    _selectedCertificationLevel = widget.initialGuide?.certificationLevel ?? "debutant";
    _isActive = widget.initialGuide?.isActive ?? true;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _experienceController.dispose();
    _specialtiesController.dispose();
    _languagesController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: FormLayout(
          children: [
            // Photo de profil
            FormSection(
              title: 'Photo de profil',
              children: [
                FormLargeField(
                  child: Center(
                    child: ImageInputRound(
                      networkImageUrl: widget.initialGuide?.avatar ?? '',
                      imageFile: _avatarImage,
                      onChanged: (image) {
                        setState(() {
                          _avatarImage = image;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            // Informations personnelles
            FormSection(
              title: 'Informations personnelles',
              children: [
                ManagementField(
                  label: 'Prénom',
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: 'Ex: Jean'),
                    validator: FormValidator.requiredValidator,
                  ),
                ),

                ManagementField(
                  label: 'Nom',
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: 'Ex: Dupont'),
                    validator: FormValidator.requiredValidator,
                  ),
                ),

                ManagementField(
                  label: 'Adresse e-mail',
                  child: TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      maintainHintSize: false,
                      hint: CleanBreaks(child: Text('jean.dupont@email.com', style: Theme.of(context).inputDecorationTheme.hintStyle)),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => FormValidator.emailValidator(value, isRequired: true),
                  ),
                ),

                ManagementField(
                  label: 'Téléphone',
                  child: PhoneFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: '06 12 34 56 78'),
                    validator: (value) => FormValidator.phoneValidator(value, isRequired: false),
                  ),
                ),
                if (!widget.selfEditMode)
                  SwitchListTile(
                    title: const Text('Guide actif'),
                    subtitle: const Text('Le guide peut être assigné à des balades'),
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),
              ],
            ),
            // Compétences et certification
            FormSection(
              title: 'Compétences et certification',
              children: [
                ManagementField(
                  label: 'Niveau de certification',
                  child: DropdownButtonFormField<String>(
                    style: Theme.of(context).textTheme.bodyLarge,
                    icon: const Icon(LucideIcons.chevronDown),
                    initialValue: _selectedCertificationLevel,
                    items: [
                      for (final level in kCertificationLevelLabels.keys)
                        DropdownMenuItem(
                          value: level,
                          child: Row(
                            children: [Icon(kCertificationLevelIcons[level], size: 20), const SizedBox(width: 8), Text(kCertificationLevelLabels[level] ?? '')],
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCertificationLevel = value;
                        });
                      }
                    },
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Spécialités',
                    child: TextFormField(
                      controller: _specialtiesController,
                      decoration: const InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Ex: Botanique, Ornithologie, Mycologie...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Langues parlées',
                    child: TextFormField(
                      controller: _languagesController,
                      decoration: const InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Ex: Français, Anglais, Espagnol...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Expérience professionnelle',
                    child: TextFormField(
                      controller: _experienceController,
                      decoration: const InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Décrivez votre parcours et vos expériences en tant que guide nature...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 4,
                    ),
                  ),
                ),
              ],
            ),
            // Présentation
            FormSection(
              title: 'Présentation',
              children: [
                FormLargeField(
                  child: ManagementField(
                    label: 'Biographie',
                    child: TextFormField(
                      controller: _bioController,
                      decoration: const InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Présentez-vous aux futurs participants de vos balades...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 6,
                    ),
                  ),
                ),
              ],
            ),
            // Contact d'urgence
            FormSection(
              title: 'Contact d\'urgence',
              children: [
                ManagementField(
                  label: 'Nom du contact d\'urgence',
                  child: TextFormField(
                    controller: _emergencyContactNameController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: 'Ex: Marie Dupont'),
                  ),
                ),

                ManagementField(
                  label: 'Téléphone du contact d\'urgence',
                  child: PhoneFormField(
                    controller: _emergencyContactPhoneController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: '06 12 34 56 78'),
                    validator: (value) => FormValidator.phoneValidator(value, isRequired: false),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      LoadingOverlay.of(context).show();

      final Map<String, Object?> data = {
        'first_name': _firstNameController.text,
        'last_name': _lastNameController.text,
        'email': _emailController.text,
        'phone': phoneToApiValue(_phoneController.value),
        'bio': _bioController.text,
        'experience': _experienceController.text,
        'specialties': _specialtiesController.text,
        'languages': _languagesController.text,
        'certification_level': _selectedCertificationLevel,
        if (_avatarImage != null) 'avatar_base64': base64Encode(_avatarImage!.bytes),
        'emergency_contact_name': _emergencyContactNameController.text,
        'emergency_contact_phone': phoneToApiValue(_emergencyContactPhoneController.value),
        if (!widget.selfEditMode) 'is_active': _isActive,
      };

      if (widget.selfEditMode) {
        await GuidesService.instance.updateMyGuide(data, authorization: ref.read(authenticationProvider)!.token);
        if (mounted) {
          widget.onSaved?.call();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil mis à jour avec succès')));
        }
      } else if (widget.initialGuide != null) {
        await GuidesService.instance.updateGuide(widget.initialGuide!.id, data, authorization: ref.read(authenticationProvider)!.token);

        if (mounted) {
          Navigator.of(context).pop(widget.initialGuide!.id);
        }
      } else {
        final int guideId = await GuidesService.instance.createGuide(data, authorization: ref.read(authenticationProvider)!.token);

        if (mounted) {
          // Close the dialog and return the new guide ID
          Navigator.of(context).pop(guideId);
        }
      }
    } catch (e) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Erreur lors de la sauvegarde du guide : ${parseApiErrorMessage(e)}');
      }
      return;
    } finally {
      if (mounted) {
        LoadingOverlay.of(context).hide();
      }
    }
  }
}
