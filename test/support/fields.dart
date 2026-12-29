import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The field of a public form named [label], above it.
Finder fieldNamed(String label) => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is LabelledField && widget.label == label, description: 'field « $label »'),
  matching: find.byType(TextFormField),
);
