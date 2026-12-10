import 'package:flutter/material.dart';

export '../domain/display_labels.dart';

String journalDateTime(BuildContext context, DateTime time) {
  final local = time.toLocal();
  final date = MaterialLocalizations.of(context).formatShortDate(local);
  final clock = TimeOfDay.fromDateTime(local).format(context);
  return '$date at $clock';
}
