import 'package:material_ui/material_ui.dart';

import '../core/theme/app_tokens.dart';
import 'app_button.dart';

/// A compact toolbar for screens that already have a heading in the body.
AppBar appearanceAppBar(
  BuildContext context, {
  required String tooltip,
  required VoidCallback onPressed,
}) => AppBar(
  toolbarHeight: AppSize.touch,
  actions: [
    AppIconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Theme.of(context).brightness == Brightness.dark
          ? Icons.dark_mode_outlined
          : Icons.light_mode_outlined,
    ),
  ],
);
