import 'package:material_ui/material_ui.dart';

import 'app_button.dart';

enum AppFieldKind { text, password, search }

/// A single-line form field. Search and password own their trailing action.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.kind = AppFieldKind.text,
    this.controller,
    this.focusNode,
    this.enabled = true,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
  }) : assert(suffixIcon == null || kind == AppFieldKind.text);

  final String label;
  final AppFieldKind kind;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool enabled;
  final String? helperText, errorText;
  final Widget? prefixIcon, suffixIcon;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _visible = false;
  TextEditingController? _searchController;
  FocusNode? _searchFocus;

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled ||
        oldWidget.kind != widget.kind ||
        oldWidget.controller != widget.controller) {
      _visible = false;
    }
  }

  @override
  void dispose() {
    _searchController?.dispose();
    _searchFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final password = widget.kind == AppFieldKind.password;
    final search = widget.kind == AppFieldKind.search;
    final controller =
        widget.controller ??
        (search ? _searchController ??= TextEditingController() : null);
    final focus =
        widget.focusNode ?? (search ? _searchFocus ??= FocusNode() : null);
    Widget? suffix = widget.suffixIcon;
    if (password) {
      suffix = AppIconButton(
        tooltip: _visible ? 'Hide password' : 'Show password',
        icon: _visible
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
        onPressed: widget.enabled
            ? () => setState(() => _visible = !_visible)
            : null,
      );
    } else if (search) {
      suffix = ValueListenableBuilder(
        valueListenable: controller!,
        builder: (context, value, _) {
          if (value.text.isEmpty || !widget.enabled) {
            return const SizedBox.shrink();
          }
          return AppIconButton(
            tooltip: 'Clear search',
            icon: Icons.close_rounded,
            onPressed: () {
              controller.clear();
              focus!.requestFocus();
              widget.onChanged?.call('');
            },
          );
        },
      );
    }

    return TextFormField(
      controller: controller,
      focusNode: focus,
      enabled: widget.enabled,
      validator: widget.validator,
      forceErrorText: widget.errorText,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      keyboardType:
          widget.keyboardType ??
          (password ? TextInputType.visiblePassword : null),
      textInputAction:
          widget.textInputAction ?? (search ? TextInputAction.search : null),
      autofillHints: widget.autofillHints,
      obscureText: password && !_visible,
      autocorrect: !password,
      enableSuggestions: !password,
      enableIMEPersonalizedLearning: !password,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        helperMaxLines: 3,
        prefixIcon:
            widget.prefixIcon ?? (search ? const Icon(Icons.search) : null),
        suffixIcon: suffix,
      ),
    );
  }
}
