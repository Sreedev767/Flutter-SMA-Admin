import 'package:flutter/material.dart';
import '../radius/radius_tokens.dart';

/// Standard Component Shape Tokens.
abstract class AppShapes {
  static final RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: AppRadius.borderLg,
  );

  static final RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
    borderRadius: AppRadius.borderMd,
  );

  static final RoundedRectangleBorder pillShape = RoundedRectangleBorder(
    borderRadius: AppRadius.borderFull,
  );

  static final RoundedRectangleBorder dialogShape = RoundedRectangleBorder(
    borderRadius: AppRadius.borderXl,
  );

  static final RoundedRectangleBorder bottomSheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
  );
}
