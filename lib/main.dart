import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bootstrap.dart';
import 'core/providers/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final bootstrap = await AppBootstrap.initialize();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(bootstrap.database),
        moduleRegistryProvider.overrideWithValue(bootstrap.registry),
        notificationGatewayProvider.overrideWithValue(bootstrap.gateway),
      ],
      child: HubDeApoioApp(initialOnboardingDone: bootstrap.onboardingDone),
    ),
  );
}
