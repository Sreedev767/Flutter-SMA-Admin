import '../entities/adaptive_enums.dart';
import '../entities/application_configuration.dart';
import '../entities/page_definition.dart';
import '../entities/section_definition.dart';
import '../entities/visibility_definition.dart';
import '../entities/workspace_context.dart';
import '../policies/permission_policy.dart';
import 'visibility_resolver.dart';

class ApplicationConfigurationFactory {
  final VisibilityResolver visibilityResolver;

  const ApplicationConfigurationFactory({required this.visibilityResolver});

  ApplicationConfiguration buildConfiguration(WorkspaceContext context) {
    final dashboardSections = _buildDashboardSections(context);

    final dashboardPage = PageDefinition(
      pageType: PageType.dashboard,
      title: 'Dashboard',
      sections: dashboardSections,
    );

    return ApplicationConfiguration(pages: {PageType.dashboard: dashboardPage});
  }

  List<SectionDefinition> _buildDashboardSections(WorkspaceContext context) {
    final allSections = <SectionDefinition>[];

    // 1. Primary Card Section (KPI Carousel for Admin/Manager/Owner/SuperAdmin, Attendance Card for Operational Staff)
    if (PermissionPolicy.isManagementRole(context.role) ||
        context.role == RoleType.accountant) {
      allSections.add(
        const SectionDefinition(
          sectionType: SectionType.kpiCarousel,
          widgetTypeKey: WidgetType.kpiCarouselWidget,
          title: 'KPI Metrics',
          priority: 1,
          visibility: VisibilityDefinition.alwaysVisible(),
        ),
      );
    } else {
      allSections.add(
        const SectionDefinition(
          sectionType: SectionType.attendanceCard,
          widgetTypeKey: WidgetType.attendanceCardWidget,
          title: 'Attendance Card',
          priority: 1,
          visibility: VisibilityDefinition.alwaysVisible(),
        ),
      );
    }

    // 2. Quick Actions Section
    allSections.add(
      const SectionDefinition(
        sectionType: SectionType.quickActions,
        widgetTypeKey: WidgetType.quickActionsGridWidget,
        title: 'Quick Actions',
        priority: 2,
        visibility: VisibilityDefinition.alwaysVisible(),
      ),
    );

    // 3. Action Needed Section (Management & Operational roles)
    const actionNeededVisibility = VisibilityDefinition(
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.staff,
        RoleType.owner,
        RoleType.superAdmin,
        RoleType.accountant,
        RoleType.housekeeping,
      ],
    );
    if (visibilityResolver.isVisible(actionNeededVisibility, context)) {
      allSections.add(
        const SectionDefinition(
          sectionType: SectionType.actionNeeded,
          widgetTypeKey: WidgetType.actionNeededSectionWidget,
          title: 'Action Needed',
          priority: 3,
          visibility: actionNeededVisibility,
        ),
      );
    }

    // 4. Today's Traffic Section (Check-ins / Check-outs)
    const trafficVisibility = VisibilityDefinition(
      allowedRoles: [
        RoleType.admin,
        RoleType.manager,
        RoleType.staff,
        RoleType.receptionist,
        RoleType.owner,
        RoleType.superAdmin,
      ],
    );
    if (visibilityResolver.isVisible(trafficVisibility, context)) {
      allSections.add(
        const SectionDefinition(
          sectionType: SectionType.todaysTraffic,
          widgetTypeKey: WidgetType.todaysTrafficSectionWidget,
          title: "Today's Traffic",
          priority: 4,
          visibility: trafficVisibility,
        ),
      );
    }

    allSections.sort((a, b) => a.priority.compareTo(b.priority));
    return allSections;
  }
}
