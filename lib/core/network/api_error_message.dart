import 'package:easy_localization/easy_localization.dart';
import 'package:nursery_shared/nursery_shared.dart';

/// Maps an [ApiException]'s stable `code` to a localized message.
///
/// The contract is explicit that `message` is for logs and debugging and must
/// never reach a user (contract §"Error codes"), so this is the only place a
/// backend failure becomes something readable. An unmapped code falls back to a
/// generic message rather than leaking the raw one.
String apiErrorMessage(ApiException exception) {
  final key = _keys[exception.code];
  return (key ?? 'error_unexpected').tr();
}

const _keys = <String, String>{
  'VALIDATION_ERROR': 'error_validation',
  'INVALID_CREDENTIALS': 'error_invalid_credentials',
  'UNAUTHORIZED': 'error_unauthorized',
  // A guardian account is the only kind this app accepts; an admin signing in
  // here gets told so rather than a blank app.
  'FORBIDDEN': 'error_not_a_guardian',
  'EMAIL_ALREADY_EXISTS': 'error_email_already_exists',
  'GUARDIAN_NOT_FOUND': 'error_guardian_not_found',
  'KID_NOT_FOUND': 'error_kid_not_found',
  'NETWORK_ERROR': 'error_network',
  'SERVER_ERROR': 'error_server',
  // Client-side only: the two password fields disagree. Carried as an
  // ApiException so the screens have one error path, not two.
  'PASSWORD_MISMATCH': 'error_password_mismatch',
};
