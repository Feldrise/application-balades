import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/features/admin/design/management_field.dart';
import 'package:balade/features/navigation/public/choice_button.dart';
import 'package:balade/features/navigation/public/message.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'dart:convert';

import 'package:balade/core/api_error_message.dart';
import 'package:balade/core/constants.dart';
import 'package:balade/core/forms/duration_picker.dart';
import 'package:balade/core/map_location.dart';
import 'package:balade/core/widgets/error_snackbar.dart';
import 'package:balade/core/widgets/loading_overlay.dart';
import 'package:balade/core/widgets/searchable_dropdown.dart';
import 'package:balade/features/admin/rambles_management/managed_rambles.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/features/guides/providers/current_guide_provider.dart';
import 'package:balade/features/guides/dialogs/add_guide_dialog.dart';
import 'package:balade/features/guides/guides_service.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/guides/widgets/guide_small_card.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:balade/features/ramble/widget/ramble_form/widgets/pricing_list.dart';
import 'package:balade/features/ramble/widget/ramble_form/widgets/zone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:balade/core/forms/form_layout.dart';
import 'package:balade/core/forms/form_section.dart';
import 'package:balade/core/forms/form_large_field.dart';
import 'package:balade/core/forms/image_input.dart';
import 'package:balade/core/form_validator.dart';

class RambleForm extends ConsumerStatefulWidget {
  const RambleForm({super.key, this.initialRamble});

  final Ramble? initialRamble;

  @override
  ConsumerState<RambleForm> createState() => RambleFormState();
}

class RambleFormState extends ConsumerState<RambleForm> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _meetingPointController = TextEditingController();
  final _meetingLocationController = TextEditingController();
  final _meetingLatitudeController = TextEditingController();
  final _meetingLongitudeController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  final _equipmentController = TextEditingController();
  final _prerequisitesController = TextEditingController();

  final List<(TextEditingController, TextEditingController)> _prices = [
    (TextEditingController(text: "Adulte"), TextEditingController()), // Default price entry
  ];

  ImageFile? _coverImage;
  String _selectedType = "decouverte"; // Default type
  DateTime? _selectedDate;
  String _selectedDifficulty = "facile"; // Default difficulty
  String? _selectedZone; // No zone beforehand: the guide must choose one
  Duration _selectedDuration = const Duration(hours: 2);

  final List<int> _selectedGuides = [];

  // Payment configuration
  bool _paymentEnabled = false;
  bool _paymentRequired = false;
  int? _paymentGuideId;
  List<Guide> _availablePaymentGuides = [];

  PublicationMode _publicationMode = PublicationMode.publishNow;
  DateTime? _scheduledPublishDate;

  @override
  void initState() {
    super.initState();

    _titleController.text = widget.initialRamble?.title ?? "";
    _descriptionController.text = widget.initialRamble?.description ?? "";
    _locationController.text = widget.initialRamble?.location ?? "";
    _meetingPointController.text = widget.initialRamble?.meetingPoint ?? "";
    if (widget.initialRamble?.meetingLatitude != null) {
      _meetingLatitudeController.text = widget.initialRamble!.meetingLatitude.toString();
    }
    if (widget.initialRamble?.meetingLongitude != null) {
      _meetingLongitudeController.text = widget.initialRamble!.meetingLongitude.toString();
    }
    _maxParticipantsController.text = widget.initialRamble?.maxParticipants.toString() ?? "";
    _equipmentController.text = widget.initialRamble?.equipmentNeeded ?? "";
    _prerequisitesController.text = widget.initialRamble?.prerequisites ?? "";

    _selectedType = widget.initialRamble?.type ?? "decouverte";
    _selectedDate = widget.initialRamble?.date;
    _selectedDifficulty = widget.initialRamble?.difficulty ?? "facile";
    // A duplicated balade comes with the zone of the original
    _selectedZone = rambleZoneLabels.containsKey(widget.initialRamble?.zone) ? widget.initialRamble!.zone : null;
    _selectedDuration = widget.initialRamble?.estimatedDuration ?? const Duration(hours: 2);

    _selectedGuides.addAll(widget.initialRamble?.guides.map((g) => g.id) ?? []);

    // Initialize payment fields
    _paymentEnabled = widget.initialRamble?.paymentEnabled ?? false;
    _paymentRequired = widget.initialRamble?.paymentRequired ?? false;
    _paymentGuideId = widget.initialRamble?.paymentGuideId;

    final initial = widget.initialRamble;
    if (initial != null) {
      if (initial.isDraft) {
        _publicationMode = PublicationMode.draft;
      } else if (initial.isScheduled) {
        _publicationMode = PublicationMode.scheduled;
        _scheduledPublishDate = initial.publishedAt;
      } else {
        _publicationMode = PublicationMode.publishNow;
      }
    }

    if ((widget.initialRamble?.prices ?? []).isNotEmpty) {
      _prices.clear();
      for (final price in widget.initialRamble!.prices) {
        _prices.add((TextEditingController(text: price.label), TextEditingController(text: price.amount.toString())));
      }
    }

    // Load available payment guides
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAvailablePaymentGuides();
    });
  }

  Future<void> _loadAvailablePaymentGuides() async {
    try {
      final authToken = ref.read(authenticationProvider)?.token;
      if (authToken == null) return;

      final permission = ref.read(permissionProvider);
      final currentGuide = ref.read(currentGuideProvider).guide;
      final isGuideOnly = permission?.isGuide() == true && permission?.isAdmin() != true;

      if (isGuideOnly && currentGuide != null) {
        if (currentGuide.paymentEnabled) {
          _availablePaymentGuides = [currentGuide];
          _paymentGuideId ??= currentGuide.id;
        } else {
          _availablePaymentGuides = [];
        }
      } else {
        final allGuides = await GuidesService.instance.fetchGuides('', authorization: authToken);
        _availablePaymentGuides = allGuides.where((guide) => guide.paymentEnabled == true).toList();
      }

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Error loading payment guides: $e');
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _meetingPointController.dispose();
    _meetingLocationController.dispose();
    _meetingLatitudeController.dispose();
    _meetingLongitudeController.dispose();
    _maxParticipantsController.dispose();
    _equipmentController.dispose();
    _prerequisitesController.dispose();

    for (final price in _prices) {
      price.$1.dispose();
      price.$2.dispose();
    }
    super.dispose();
  }

  // Duration picker is now a widget

  @override
  Widget build(BuildContext context) {
    final permission = ref.watch(permissionProvider);
    final isGuideOnly = permission?.isGuide() == true && permission?.isAdmin() != true;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: FormLayout(
          children: [
            // Image de couverture
            FormSection(
              title: 'Image de couverture',
              children: [
                FormLargeField(
                  child: ImageInput(
                    // networkImageUrl: widget.initialRamble?.coverImageUrl ?? '',
                    networkImageUrl: "$kBaseUrl/uploads/ramble/${widget.initialRamble?.id}/${widget.initialRamble?.coverImage}",
                    imageFile: _coverImage,
                    onChanged: (image) {
                      setState(() {
                        _coverImage = image;
                      });
                    },
                  ),
                ),
              ],
            ),
            if (!isGuideOnly) ...[
              FormSection(
                title: 'Guides',
                children: [
                  SearchableDropdown<Guide>(
                    label: "Rechercher un guide",
                    displayStringForOption: (guide) => '${guide.firstName} ${guide.lastName}',
                    onCreate: (name) async {
                      final int? newGuideID = await showDialog<int>(
                        context: context,
                        builder: (context) => const LoadingOverlay(child: AddGuideDialog()),
                      );

                      if (newGuideID != null) {
                        setState(() {
                          _selectedGuides.add(newGuideID);
                        });
                      }
                    },
                    optionsBuilder: (textEditingValue) async {
                      final List<Guide> guides = await GuidesService.instance.fetchGuides(
                        textEditingValue.text,
                        authorization: ref.read(authenticationProvider)?.token,
                      );

                      return guides.where((guide) => !_selectedGuides.contains(guide.id)).toList();
                    },
                    onSelected: (guide) {
                      if (guide != null && !_selectedGuides.contains(guide.id)) {
                        setState(() {
                          _selectedGuides.add(guide.id);
                        });
                      }
                    },
                    fakeOnCreate: (value) => Guide(0, firstName: "", lastName: "", email: "", isActive: true),
                    shouldResetOnTap: true,
                  ),
                  FormLargeField(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final guideId in _selectedGuides)
                          GuideSmallCard(
                            guideId: guideId,
                            onRemove: () {
                              setState(() {
                                _selectedGuides.remove(guideId);
                              });
                            },
                            onGuideEdited: () => setState(() {}),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],

            // Informations générales
            FormSection(
              title: 'Informations générales',
              children: [
                ManagementField(
                  label: 'Titre de la balade',
                  child: TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: 'Ex: Découverte des champignons d\'automne'),
                    validator: FormValidator.requiredValidator,
                  ),
                ),

                ManagementField(
                  label: 'Type de balade',
                  child: DropdownButtonFormField<String>(
                    style: Theme.of(context).textTheme.bodyLarge,
                    icon: const Icon(LucideIcons.chevronDown),
                    initialValue: _selectedType,
                    items: [
                      for (final type in rambleTypeLabels.keys)
                        DropdownMenuItem(
                          value: type,
                          child: Row(children: [Icon(rambleTypeIcons[type], size: 20), const SizedBox(width: 8), Text(rambleTypeLabels[type] ?? '')]),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedType = value;
                        });
                      }
                    },
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Description',
                    child: TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Décrivez le contenu de la balade, ce que les participants vont découvrir...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 4,
                      validator: FormValidator.requiredValidator,
                    ),
                  ),
                ),
              ],
            ),
            // Date et horaires
            FormSection(
              title: 'Date et horaires',
              children: [
                ManagementDateField(
                  label: 'Date et heure',
                  initialValue: _selectedDate,
                  onChanged: (date) {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                ),

                DurationPicker(
                  initialDuration: _selectedDuration,
                  onChanged: (duration) {
                    setState(() {
                      _selectedDuration = duration;
                    });
                  },
                ),
              ],
            ),
            // Lieu et logistique
            FormSection(
              title: 'Lieu et logistique',
              children: [
                FormLargeField(
                  child: ZoneField(initialValue: _selectedZone, onChanged: (zone) => setState(() => _selectedZone = zone)),
                ),

                ManagementField(
                  label: 'Lieu général',
                  child: TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: 'Ex: Forêt de Fontainebleau'),
                    validator: FormValidator.requiredValidator,
                  ),
                ),

                ManagementField(
                  label: 'Point de rendez-vous',
                  child: TextFormField(
                    controller: _meetingPointController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: 'Ex: Parking de la Croix du Grand Maître'),
                    validator: FormValidator.requiredValidator,
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Coller un lien Google Maps ou des coordonnées',
                    child: TextFormField(
                      controller: _meetingLocationController,
                      decoration: InputDecoration(
                        maintainHintSize: false,
                        hint: CleanBreaks(child: Text('https://maps.google.com/… ou 48.8566, 2.3522', style: Theme.of(context).inputDecorationTheme.hintStyle)),
                        helperText: _meetingLatitudeController.text.isNotEmpty && _meetingLongitudeController.text.isNotEmpty
                            ? 'Latitude et longitude renseignées ci-dessous'
                            : null,
                        prefixIcon: const Icon(LucideIcons.mapPin),
                      ),
                      keyboardType: TextInputType.url,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      onChanged: _readMeetingLocation,
                      validator: (value) => (value ?? '').trim().isEmpty || parseMapLocation(value!) != null ? null : 'Lien ou coordonnées non reconnus',
                    ),
                  ),
                ),

                ManagementField(
                  label: 'Latitude',
                  child: TextFormField(
                    controller: _meetingLatitudeController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: '48.8566'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    validator: _validateMeetingCoordinate,
                  ),
                ),

                ManagementField(
                  label: 'Longitude',
                  child: TextFormField(
                    controller: _meetingLongitudeController,
                    decoration: const InputDecoration(hintMaxLines: 8, maintainHintSize: false, hintText: '2.3522'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    validator: _validateMeetingCoordinate,
                  ),
                ),

                ManagementField(
                  label: 'Nombre maximum de participants',
                  child: TextFormField(
                    controller: _maxParticipantsController,
                    decoration: const InputDecoration(suffixText: 'personnes'),
                    keyboardType: TextInputType.number,
                    validator: (value) => FormValidator.intValidator(value, isRequired: true),
                  ),
                ),

                ManagementField(
                  label: 'Niveau de difficulté',
                  child: DropdownButtonFormField<String>(
                    style: Theme.of(context).textTheme.bodyLarge,
                    icon: const Icon(LucideIcons.chevronDown),
                    initialValue: _selectedDifficulty,
                    items: rambleDifficultyLabels.keys.map((difficulty) {
                      return DropdownMenuItem(
                        value: difficulty,
                        child: Row(children: [Text(rambleDifficultyLabels[difficulty] ?? '')]),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDifficulty = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            // Tarifs
            FormSection(
              title: 'Tarifs',
              children: [
                FormLargeField(
                  child: PricingList(
                    prices: _prices,
                    onChanged: (newPrices) {
                      setState(() {
                        _prices.clear();
                        _prices.addAll(newPrices);
                      });
                    },
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Équipements nécessaires et prérequis',
                    child: TextFormField(
                      controller: _equipmentController,
                      decoration: InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Ex: Chaussures de marche, bonne condition physique...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      maxLength: 300,
                    ),
                  ),
                ),

                FormLargeField(
                  child: ManagementField(
                    label: 'Conditions particulières',
                    child: TextFormField(
                      controller: _prerequisitesController,
                      decoration: InputDecoration(
                        hintMaxLines: 8,
                        maintainHintSize: false,
                        hintText: 'Ex: Annulation en cas de pluie, accès limité aux enfants...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      maxLength: 300,
                    ),
                  ),
                ),
              ],
            ),
            // Publication
            FormSection(
              title: 'Publication',
              children: [
                FormLargeField(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (mode, label) in [
                        (PublicationMode.publishNow, 'Publier maintenant'),
                        (PublicationMode.draft, 'Brouillon'),
                        (PublicationMode.scheduled, 'Planifier'),
                      ])
                        ChoiceButton(label: label, selected: _publicationMode == mode, onTap: () => setState(() => _publicationMode = mode)),
                    ],
                  ),
                ),
                if (_publicationMode == PublicationMode.scheduled) ...[
                  ManagementDateField(
                    label: 'Date de publication',
                    initialValue: _scheduledPublishDate,
                    onChanged: (date) {
                      setState(() {
                        _scheduledPublishDate = date;
                      });
                    },
                  ),
                ],
              ],
            ),
            // Configuration des paiements
            FormSection(
              title: 'Configuration des paiements',
              children: [
                FormLargeField(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Activer les paiements'),
                    subtitle: const Text('Permettre aux participants de payer en ligne'),
                    value: _paymentEnabled,
                    onChanged: (value) {
                      setState(() {
                        _paymentEnabled = value;
                        if (!value) {
                          _paymentRequired = false;
                          _paymentGuideId = null;
                        }
                      });
                    },
                  ),
                ),

                if (_paymentEnabled) ...[
                  FormLargeField(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Paiement obligatoire'),
                      subtitle: const Text('Rendre le paiement obligatoire pour finaliser l\'inscription'),
                      value: _paymentRequired,
                      onChanged: (value) {
                        setState(() {
                          _paymentRequired = value;
                        });
                      },
                    ),
                  ),

                  FormLargeField(
                    child: ManagementField(
                      label: 'Guide recevant les paiements',
                      child: DropdownButtonFormField<int>(
                        style: Theme.of(context).textTheme.bodyLarge,
                        icon: const Icon(LucideIcons.chevronDown),
                        isExpanded: true,
                        initialValue: _paymentGuideId,
                        decoration: InputDecoration(
                          helperText: 'Seuls les guides avec Stripe configuré apparaissent',
                          suffixIcon: IconButton(
                            icon: const Icon(LucideIcons.refreshCw),
                            tooltip: 'Actualiser la liste des guides',
                            onPressed: _loadAvailablePaymentGuides,
                          ),
                        ),
                        items: _availablePaymentGuides.map((guide) {
                          return DropdownMenuItem<int>(
                            value: guide.id,
                            child: Row(
                              children: [
                                Icon(LucideIcons.user, size: 20),
                                const SizedBox(width: 8),
                                Text('${guide.firstName} ${guide.lastName}'),
                                if (guide.paymentEnabled == true) ...[
                                  const SizedBox(width: 8),
                                  Icon(LucideIcons.badgeCheck, size: 16, color: Valeurs.couleurVert),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _paymentGuideId = value;
                          });
                        },
                        validator: _paymentEnabled ? (value) => value == null ? 'Veuillez sélectionner un guide pour les paiements' : null : null,
                      ),
                    ),
                  ),

                  if (_availablePaymentGuides.isEmpty)
                    FormLargeField(
                      child: const Message(
                        'Ajoutez d\'abord la configuration de paiement à un guide.',
                        title: 'Aucun guide ne peut recevoir de paiement',
                        kind: MessageKind.warning,
                      ),
                    ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Fills the latitude and the longitude from what was pasted, when it is a Google Maps link or coordinates.
  void _readMeetingLocation(String value) {
    final location = parseMapLocation(value);
    if (location == null) return;
    setState(() {
      _meetingLatitudeController.text = location.latitude.toString();
      _meetingLongitudeController.text = location.longitude.toString();
    });
  }

  String? _validateMeetingCoordinate(String? value) {
    final latText = _meetingLatitudeController.text.trim();
    final lngText = _meetingLongitudeController.text.trim();
    final hasLat = latText.isNotEmpty;
    final hasLng = lngText.isNotEmpty;

    if (!hasLat && !hasLng) return null;
    if (hasLat != hasLng) return 'Renseignez la latitude et la longitude';

    final parsed = double.tryParse(value ?? '');
    if (parsed == null) return 'Coordonnée invalide';
    return null;
  }

  Map<String, Object?> _buildPublicationPayload() {
    if (widget.initialRamble == null) {
      switch (_publicationMode) {
        case PublicationMode.publishNow:
          return {'published_at': DateTime.now().toUtc().toIso8601String()};
        case PublicationMode.draft:
          return {'is_draft': true};
        case PublicationMode.scheduled:
          return {'published_at': _scheduledPublishDate?.toUtc().toIso8601String()};
      }
    }

    switch (_publicationMode) {
      case PublicationMode.publishNow:
        return {'published_at': DateTime.now().toUtc().toIso8601String()};
      case PublicationMode.draft:
        return {'published_at': null};
      case PublicationMode.scheduled:
        return {'published_at': _scheduledPublishDate?.toUtc().toIso8601String()};
    }
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final permission = ref.read(permissionProvider);
    final isGuideOnly = permission?.isGuide() == true && permission?.isAdmin() != true;
    final isFunctionalGuide = ref.read(isFunctionalGuideProvider);

    if (widget.initialRamble == null && isGuideOnly && !isFunctionalGuide) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Votre compte n\'est pas lié à un profil guide.');
      }
      return;
    }

    // Additional validation for payment configuration
    if (_paymentEnabled && _paymentGuideId == null) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Veuillez sélectionner un guide pour recevoir les paiements');
      }
      return;
    }

    if (_publicationMode == PublicationMode.scheduled && _scheduledPublishDate == null) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Veuillez choisir une date de publication');
      }
      return;
    }

    try {
      LoadingOverlay.of(context).show();

      final Map<String, Object?> data = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'type': _selectedType,
        'date': _selectedDate?.toUtc().toIso8601String(),
        'location': _locationController.text,
        // Required by the API on every save, the edition included
        'zone': _selectedZone,
        'meeting_point': _meetingPointController.text,
        'meeting_latitude': double.tryParse(_meetingLatitudeController.text),
        'meeting_longitude': double.tryParse(_meetingLongitudeController.text),
        'max_participants': int.tryParse(_maxParticipantsController.text),
        'difficulty': _selectedDifficulty,
        'estimated_duration': _selectedDuration.toString().split('.').first,
        'equipment_needed': _equipmentController.text,
        'prerequisites': _prerequisitesController.text,
        if (_coverImage != null) 'cover_image_base64': base64Encode(_coverImage!.bytes),
        if (!isGuideOnly) 'guide_ids': _selectedGuides,
        'prices': [
          for (final price in _prices) {'label': price.$1.text, 'amount': double.tryParse(price.$2.text) ?? 0.0},
        ],
        'payment_enabled': _paymentEnabled,
        'payment_required': _paymentRequired,
        'payment_guide_id': _paymentGuideId,
        ..._buildPublicationPayload(),
      };

      if (widget.initialRamble != null) {
        // Update existing ramble
        await RamblesService.instance.updateRamble(widget.initialRamble!.id, data, authorization: ref.read(authenticationProvider)!.token);
      } else {
        // Create new ramble
        await RamblesService.instance.createRamble(data, authorization: ref.read(authenticationProvider)!.token);
      }

      if (mounted) {
        ref.invalidate(managedRamblesProvider);

        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ErrorSnackbar.show(context, 'Erreur lors de la sauvegarde : ${parseApiErrorMessage(e)}');
      }
    } finally {
      if (mounted) {
        LoadingOverlay.of(context).hide();
      }
    }
  }
}
