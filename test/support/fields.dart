import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The field of a public form named [label], above it.
Finder fieldNamed(String label) => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is LabelledField && widget.label == label, description: 'field « $label »'),
  matching: find.byType(TextFormField),
);

/// The field of the Espace guide named [label], above it: its input, or the whole field when it is of another [type].
Finder managementField(String label, {Type type = TextField}) => find.descendant(
  of: find.byWidgetPredicate((widget) => widget is ManagementField && widget.label == label, description: 'management field « $label »'),
  matching: find.byType(type),
);
