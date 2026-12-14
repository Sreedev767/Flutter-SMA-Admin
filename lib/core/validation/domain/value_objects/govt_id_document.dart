import 'dart:typed_data';

import '../validation_rule.dart';
import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class GovtIdDocument extends ValueObject<String?> {
  static const int maxFileSizeBytes = MaxFileSizeRule.defaultMaxBytes;
  static const List<String> supportedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];

  const GovtIdDocument._(super.value, super.result);

  factory GovtIdDocument(
    String? filePath, {
    bool isRequired = true,
    int? fileSizeInBytes,
    Uint8List? fileBytes,
    bool requireExistingFile = false,
  }) {
    final rules = <ValidationRule<String?>>[];
    if (isRequired) {
      rules.add(
        const RequiredRule<String?>(
          defaultMessage: 'Government ID proof document is required.',
        ),
      );
    }
    rules.add(
      const AllowedFileTypesRule(
        allowedExtensions: supportedExtensions,
        defaultMessage: 'Invalid file format. Allowed: JPG, JPEG, PNG, PDF',
      ),
    );
    rules.add(
      MaxFileSizeRule(
        maxBytes: maxFileSizeBytes,
        fileSizeInBytes: fileSizeInBytes,
        fileBytes: fileBytes,
        requireExistingFile: requireExistingFile,
        defaultMessage: 'File size exceeds the 5 MB maximum limit.',
      ),
    );

    final validator = CompositeValidator<String?>(rules);
    final result = validator.validate(filePath);
    return GovtIdDocument._(filePath, result);
  }
}
