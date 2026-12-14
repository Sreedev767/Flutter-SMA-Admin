import 'package:flutter/material.dart';

class AppFormFieldBinder<T> extends FormField<T> {
  final Widget Function(FormFieldState<T> state) builderWidget;

  AppFormFieldBinder({
    super.key,
    required T initialValue,
    required FormFieldValidator<T> validator,
    required this.builderWidget,
    super.onSaved,
    super.enabled = true,
    super.autovalidateMode = AutovalidateMode.disabled,
  }) : super(
          initialValue: initialValue,
          validator: validator,
          builder: (FormFieldState<T> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                builderWidget(state),
                if (state.hasError) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      state.errorText!,
                      style: TextStyle(
                        color: Theme.of(state.context).colorScheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        );
}
