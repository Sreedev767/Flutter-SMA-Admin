enum BiometricTypeInfo {
  fingerprint,
  face,
  iris,
  weak,
  unknown,
}

enum BiometricAvailability {
  available,
  notEnrolled,
  unsupported,
  temporaryLockout,
  permanentLockout,
  disabled,
}
