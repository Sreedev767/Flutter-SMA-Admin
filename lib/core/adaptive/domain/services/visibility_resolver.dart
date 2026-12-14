import '../entities/visibility_definition.dart';
import '../entities/workspace_context.dart';
import '../policies/permission_policy.dart';

class VisibilityResolver {
  final PermissionPolicy permissionPolicy;

  const VisibilityResolver({
    this.permissionPolicy = const PermissionPolicy(),
  });

  bool isVisible(VisibilityDefinition definition, WorkspaceContext context) {
    return permissionPolicy.isComponentVisible(definition, context);
  }
}
