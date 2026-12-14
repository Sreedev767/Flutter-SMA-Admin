import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';
import '../tokens/design_typography.dart';

/// Canonical DormIn Text Field (`DS-01`, `BUG-33`).
///
/// Replaces `IosG2TextField`, legacy `AppTextField`, raw `CupertinoTextField`,
/// and `AppSearchBar` with:
/// - WCAG AA Light & Pure OLED Dark surfaces (fixes `DS-01` white-on-white)
/// - Inline validation (`validator` / `errorText`) and `maxLength` enforcement
/// - Working reactive clear button (`×`) wired to a controller listener +
///   `setState` so clearing text actually appears/disappears (fixes `BUG-33`)
/// - Optional password visibility toggle and >= 48dp interactive hit targets.
class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool showObscureToggle;
  final bool showClearButton;
  final bool showCharacterCounter;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final AutovalidateMode? autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCleared;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final String? semanticsLabel;

  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.showObscureToggle = false,
    this.showClearButton = false,
    this.showCharacterCounter = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.autovalidateMode,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.onTap,
    this.validator,
    this.semanticsLabel,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _internalController;
  late bool _obscured;
  bool _hasText = false;
  int _charCount = 0;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    _syncTextMeta();
    _effectiveController.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _handleControllerChanged,
      );
      if (widget.controller == null) {
        _internalController ??= TextEditingController();
      } else {
        _internalController?.dispose();
        _internalController = null;
      }
      _effectiveController.addListener(_handleControllerChanged);
      _syncTextMeta();
    }
    if (oldWidget.obscureText != widget.obscureText &&
        !widget.showObscureToggle) {
      _obscured = widget.obscureText;
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _syncTextMeta() {
    final text = _effectiveController.text;
    _hasText = text.isNotEmpty;
    _charCount = text.length;
  }

  void _handleControllerChanged() {
    final text = _effectiveController.text;
    final nextHasText = text.isNotEmpty;
    final nextCount = text.length;
    if (nextHasText != _hasText ||
        (widget.showCharacterCounter && nextCount != _charCount)) {
      setState(() {
        _hasText = nextHasText;
        _charCount = nextCount;
      });
    }
  }

  void _clearText() {
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final radius = DesignRadii.tileBorderRadius;

    final canShowClear =
        widget.showClearButton &&
        _hasText &&
        widget.enabled &&
        !widget.readOnly;
    final canShowObscure =
        widget.showObscureToggle && widget.obscureText && widget.enabled;

    Widget? resolvedSuffix = widget.suffixIcon;
    if (canShowClear || canShowObscure) {
      resolvedSuffix = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canShowClear)
            Semantics(
              button: true,
              label: 'Clear ${widget.label ?? widget.hintText ?? 'text'}',
              child: IconButton(
                key: const Key('app_text_field_clear_btn'),
                tooltip: 'Clear',
                constraints: const BoxConstraints(
                  minWidth: DesignSpacing.minTouchTarget,
                  minHeight: DesignSpacing.minTouchTarget,
                ),
                onPressed: _clearText,
                icon: Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 18,
                  color: c.textTertiary,
                ),
              ),
            ),
          if (canShowObscure)
            Semantics(
              button: true,
              label: _obscured ? 'Show password' : 'Hide password',
              child: IconButton(
                key: const Key('app_text_field_obscure_btn'),
                tooltip: _obscured ? 'Show' : 'Hide',
                constraints: const BoxConstraints(
                  minWidth: DesignSpacing.minTouchTarget,
                  minHeight: DesignSpacing.minTouchTarget,
                ),
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  _obscured ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
                  size: 18,
                  color: c.textSecondary,
                ),
              ),
            ),
          if (widget.suffixIcon != null) widget.suffixIcon!,
        ],
      );
    }

    return Semantics(
      textField: true,
      label: widget.semanticsLabel ?? widget.label ?? widget.hintText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null && widget.label!.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(
                left: 2,
                bottom: DesignSpacing.s4,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelCompact.copyWith(color: c.textSecondary),
                    ),
                  ),
                  if (widget.showCharacterCounter &&
                      widget.maxLength != null) ...[
                    const SizedBox(width: DesignSpacing.s8),
                    Text(
                      '$_charCount/${widget.maxLength}',
                      style: t.caption.copyWith(color: c.textTertiary).tabular,
                    ),
                  ],
                ],
              ),
            ),
          ],
          TextFormField(
            controller: _effectiveController,
            focusNode: widget.focusNode,
            obscureText: _obscured,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autovalidateMode: widget.autovalidateMode,
            inputFormatters: [
              ...?widget.inputFormatters,
              if (widget.maxLength != null)
                LengthLimitingTextInputFormatter(widget.maxLength),
            ],
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            onTap: widget.onTap,
            validator: widget.validator,
            style: t.bodyLarge.copyWith(
              color: widget.enabled ? c.textPrimary : c.textDisabled,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              helperText: widget.helperText,
              helperMaxLines: 2,
              helperStyle: t.caption.copyWith(color: c.textTertiary),
              errorText: widget.errorText,
              errorMaxLines: 2,
              errorStyle: t.caption.copyWith(color: c.danger.foreground),
              hintStyle: t.body.copyWith(color: c.textTertiary),
              filled: true,
              fillColor: widget.enabled
                  ? c.surfaceSecondary
                  : c.interactiveDisabledBg,
              constraints: const BoxConstraints(
                minHeight: DesignSpacing.minTouchTarget,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s16,
                vertical: DesignSpacing.s12,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      size: 19,
                      color: widget.enabled ? c.textSecondary : c.textDisabled,
                    )
                  : null,
              suffixIcon: resolvedSuffix,
              border: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: c.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: c.border, width: 1),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: c.divider, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: c.brandPrimary, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: c.danger.accent, width: 1.2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: radius,
                borderSide: BorderSide(color: c.danger.accent, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
