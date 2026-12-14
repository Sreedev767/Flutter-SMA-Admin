import 'dart:typed_data';

import '../../domain/validation_result.dart';
import '../../domain/validation_rule.dart';

class RequiredRule<T> implements ValidationRule<T> {
  final String defaultMessage;
  final String messageKey;

  const RequiredRule({
    this.defaultMessage = 'This field is required.',
    this.messageKey = 'validation.required',
  });

  @override
  ValidationResult<T> validate(T value) {
    if (value == null) {
      return ValidationResult.failure(
        ValidationError(messageKey: messageKey, defaultMessage: defaultMessage),
      );
    }
    if (value is String && value.trim().isEmpty) {
      return ValidationResult.failure(
        ValidationError(messageKey: messageKey, defaultMessage: defaultMessage),
      );
    }
    return ValidationResult.success(value);
  }
}

class RegexRule implements ValidationRule<String> {
  final RegExp regex;
  final String defaultMessage;
  final String messageKey;

  const RegexRule({
    required this.regex,
    required this.defaultMessage,
    this.messageKey = 'validation.regex',
  });

  @override
  ValidationResult<String> validate(String value) {
    if (!regex.hasMatch(value.trim())) {
      return ValidationResult.failure(
        ValidationError(messageKey: messageKey, defaultMessage: defaultMessage),
      );
    }
    return ValidationResult.success(value);
  }
}

class MinLengthRule implements ValidationRule<String> {
  final int minLength;
  final String defaultMessage;
  final String messageKey;

  const MinLengthRule({
    required this.minLength,
    String? defaultMessage,
    this.messageKey = 'validation.min_length',
  }) : defaultMessage =
           defaultMessage ?? 'Must be at least $minLength characters.';

  @override
  ValidationResult<String> validate(String value) {
    if (value.trim().length < minLength) {
      return ValidationResult.failure(
        ValidationError(
          messageKey: messageKey,
          defaultMessage: defaultMessage,
          params: {'minLength': minLength},
        ),
      );
    }
    return ValidationResult.success(value);
  }
}

class MaxLengthRule implements ValidationRule<String> {
  final int maxLength;
  final String defaultMessage;
  final String messageKey;

  const MaxLengthRule({
    required this.maxLength,
    String? defaultMessage,
    this.messageKey = 'validation.max_length',
  }) : defaultMessage =
           defaultMessage ?? 'Must be no more than $maxLength characters.';

  @override
  ValidationResult<String> validate(String value) {
    if (value.trim().length > maxLength) {
      return ValidationResult.failure(
        ValidationError(
          messageKey: messageKey,
          defaultMessage: defaultMessage,
          params: {'maxLength': maxLength},
        ),
      );
    }
    return ValidationResult.success(value);
  }
}

class NumericRangeRule implements ValidationRule<double> {
  final double min;
  final double max;
  final String defaultMessage;
  final String messageKey;

  const NumericRangeRule({
    required this.min,
    required this.max,
    String? defaultMessage,
    this.messageKey = 'validation.numeric_range',
  }) : defaultMessage =
           defaultMessage ?? 'Value must be between $min and $max.';

  @override
  ValidationResult<double> validate(double value) {
    if (!value.isFinite || value < min || value > max) {
      return ValidationResult.failure(
        ValidationError(
          messageKey: messageKey,
          defaultMessage: defaultMessage,
          params: {'min': min, 'max': max},
        ),
      );
    }
    return ValidationResult.success(value);
  }
}

class AllowedFileTypesRule implements ValidationRule<String?> {
  final List<String> allowedExtensions;
  final String defaultMessage;

  const AllowedFileTypesRule({
    required this.allowedExtensions,
    String? defaultMessage,
  }) : defaultMessage =
           defaultMessage ??
           'Invalid file format. Allowed formats: JPG, JPEG, PNG, PDF';

  @override
  ValidationResult<String?> validate(String? filePath) {
    if (filePath == null || filePath.trim().isEmpty) {
      return ValidationResult.success(filePath);
    }
    final fileName = filePath.trim().split('/').last.split('\\').last;
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex <= 0 || dotIndex == fileName.length - 1) {
      return ValidationResult.failure(
        ValidationError(
          messageKey: 'validation.file_type',
          defaultMessage: defaultMessage,
          params: {'allowed': allowedExtensions.join(', ')},
        ),
      );
    }
    final ext = fileName.substring(dotIndex + 1).toLowerCase();
    if (!allowedExtensions.map((e) => e.toLowerCase()).contains(ext)) {
      return ValidationResult.failure(
        ValidationError(
          messageKey: 'validation.file_type',
          defaultMessage: defaultMessage,
          params: {'allowed': allowedExtensions.join(', ')},
        ),
      );
    }
    return ValidationResult.success(filePath);
  }
}

class MaxFileSizeRule implements ValidationRule<String?> {
  static const int defaultMaxBytes = 5 * 1024 * 1024; // 5 MB

  final int maxBytes;
  final int? fileSizeInBytes;
  final Uint8List? fileBytes;
  final bool requireExistingFile;
  final String defaultMessage;

  const MaxFileSizeRule({
    this.maxBytes = defaultMaxBytes,
    this.fileSizeInBytes,
    this.fileBytes,
    this.requireExistingFile = false,
    String? defaultMessage,
  }) : defaultMessage =
           defaultMessage ?? 'File size exceeds the 5 MB maximum limit.';

  @override
  ValidationResult<String?> validate(String? filePath) {
    if (filePath == null || filePath.trim().isEmpty) {
      return ValidationResult.success(filePath);
    }

    final int? resolvedBytes = fileSizeInBytes ?? fileBytes?.length;
    if (resolvedBytes == null) {
      if (requireExistingFile) {
        return ValidationResult.failure(
          const ValidationError(
            messageKey: 'validation.file_not_found',
            defaultMessage:
                'Selected file could not be read. Please re-attach the document.',
          ),
        );
      }
    } else if (resolvedBytes <= 0 && requireExistingFile) {
      return ValidationResult.failure(
        const ValidationError(
          messageKey: 'validation.file_empty',
          defaultMessage: 'Selected file is empty. Please choose another file.',
        ),
      );
    }

    if (resolvedBytes != null && resolvedBytes > maxBytes) {
      return ValidationResult.failure(
        ValidationError(
          messageKey: 'validation.file_size',
          defaultMessage: defaultMessage,
          params: {'maxBytes': maxBytes, 'actualBytes': resolvedBytes},
        ),
      );
    }

    return ValidationResult.success(filePath);
  }
}
