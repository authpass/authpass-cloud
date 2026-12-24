import 'package:openapi_base/openapi_base.dart';

/// Thrown by endpoints when the user may see a resource, but must not do what
/// was requested. Results in a 403 response status.
class ForbiddenException(@override final String message)
    extends OpenApiResponseException {
  @override
  int get status => 403;
}
