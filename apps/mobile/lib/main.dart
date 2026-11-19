import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'composition_root.dart';

void main() {
  runApp(
    ProviderScope(overrides: appProviderOverrides, child: const DocAgentsApp()),
  );
}
