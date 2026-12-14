# DormIn Flutter Application — Complete Working, User Flows, Page Positions & API Contract Documentation

> **Workspace:** `Flutter-SMA-Admin-master` (Flutter 3.44.8 / Dart 3.12.2)  
> **Live API Base URL:** `https://dorm-api-7pob.onrender.com` (ASP.NET Core `Dorm-Api` + SQL Server)  
> **Document Scope:** Ground-truth architectural map of every active route (37 routes), screen layout, bottom sheet/popup, role/permission guard, Riverpod state pipeline, and all ~95+ live HTTP / SQL Stored Procedure contracts currently running in the app.

---

## 1. High-Level System Architecture

DormIn is a **single unified Flutter codebase** (Mobile + Web) supporting **Owner/Admin**, **Staff**, and **Occupant** roles with **property-archetype adaptation** (`Hostel`, `PG / Co-Living`, `Hotel`, `Tourist Stay`).

```mermaid
flowchart TD
    UI["Presentation Layer (Pages + iOS G2 Bottom Sheets + 3D Property Views)"]
    SHELL["Persistent Shell (_AdminPersistentShell: Mobile 4-Tab Bar / Desktop 244px Sidebar)"]
    STATE["Riverpod State Layer (StateNotifiers + FutureProviders scoped to activePropertyIdProvider)"]
    REPO["Repository Layer (Merging, Caching, Offline Queue Routing, Validation)"]
    DS["Remote Data Sources (Envelope Builder + SpResultParser Error Guard)"]
    NET["Dio Network Pipeline (IdempotencyInterceptor -> AuthInterceptor -> JWT Refresh)"]
    OFF["Offline Queue (PrioritizedOfflineRequestQueue: Attendance, Housekeeping, Expenses ONLY)"]
    API["Dorm-Api (.NET Core on Render: PropertyAccessFilter + PayloadIdentitySanitizer + RBAC)"]
    DB["SQL Server (Legacy App_* Stored Procedures + v1 Unified Platform Tables)"]

    UI --> SHELL
    UI --> STATE
    STATE --> REPO
    REPO --> DS
    REPO --> OFF
    OFF --> NET
    DS --> NET
    NET --> API
    API --> DB
```

### Core Global Mechanisms
1. **Property Scoping (`activePropertyIdProvider`)**: Every operational module (`Dashboard`, `Rooms`, `Bookings`, `Residents`, `Finance`, `Operations`, `Reports`, `Staff`, `Subscription`) automatically scopes API calls to the currently selected property ID. Switching properties in the Top Header or `/properties` cascades a live reload across all active providers.
2. **RBAC & Permission Engine (`permissionsProvider` + `PermissionGate`)**:
   - On login / property change, calls `GET /api/Auth/me/permissions?propertyId={id}`.
   - **Owners / Admins** have full access to operational menus and owner analytics.
   - **Staff** visibility is strictly filtered by `menuPermissions` (`canView`, `canCreate`/`canAdd`, `canEdit`, `canDelete`) AND hard subscription plan delegation ceilings (`lockedCapabilities`).
   - Route-level enforcement also runs inside `GoRouter.redirect` ([app_router.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/core/router/app_router.dart#L491-L607)).
3. **Token Lifecycle & Auto-Refresh (`AuthInterceptor`)**:
   - Access JWT (~15 min lifetime) is checked proactively via `JwtDecoderUtil.isExpiringSoon(token)` before every request.
   - Concurrent 401/expiring requests coalesce behind a single `_refreshCompleter` calling `POST /api/Auth/refresh`.
   - HTTP `503` routes automatically to `/maintenance`; HTTP `429` backs off 1.5s and retries once; unrecoverable `401` signs out to `/login`.
4. **Idempotency & Offline Safety**:
   - `IdempotencyInterceptor` attaches a UUID `Idempotency-Key` header to 19 sensitive write endpoints (Bookings, Payments, Reversals, Attendance, Salary, Cleaning Tasks).
   - `PrioritizedOfflineRequestQueue` queues **only** non-ACID operational writes (`Staff Attendance`, `Cleaning Tasks`, `Expenses`) when offline and replays them with original `Idempotency-Key`.
   - **ACID mutations** (`InsertBooking`, `BookingCheckin`, `CheckoutBooking`, `InsertBed`, `UpdateBed`) are strictly **online-only** and blocked when offline to prevent double-booking.
5. **Stored Procedure Error Validation (`SpResultParser`)**:
   - Legacy `.NET` endpoints return HTTP `200 OK` even when a SQL SP fails with `[{"rowNo": 0, "result": "ERROR|..."}]`.
   - [sp_result_parser.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/core/network/sp_result_parser.dart) inspects every mutation response across Rooms, Beds, AdminConfig, Properties, Bookings, Residents, Finance, Staff, and Account, throwing clean `FormatException` messages instead of silently succeeding.
6. **Multi-Archetype Adaptation (`PropertySubType` / `PropertyType`)**:
   - `Hostel` & `PG`: Bed-level occupancy (`Rooms & Beds`), auto-creates beds `B1..Bn` on room creation, monthly billing + security deposits, Residents & Leave management.
   - `Hotel`: Whole-room availability (`Rooms & Availability`), nightly tariff, room service & housekeeping focus.
   - `Stay` (Glamping/Villa/Cabin): Unit-level (`Stays & Units`), nightly/package rates.
   - Each archetype renders its own **pure-Flutter 60fps interactive 360° 3D architectural model** ([property_models.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/core/render3d/property_models.dart)) + isometric thumbnail (`Property3DThumb`).

---

## 2. Navigation Architecture & Exact Page Positions

### 2.1 Responsive Shell Layout (Mobile vs. Desktop Web)

Controlled by [floating_bottom_nav.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart) at breakpoint **`840 px`**:

| Viewport | Navigation Chrome | Primary Destinations | Secondary / Workspace Links | Account Access |
| :--- | :--- | :--- | :--- | :--- |
| **Mobile / Narrow** (`width < 840px`) | **Solid 4-Tab Bottom Bar** (`60px` height) | `0: Home` (`/dashboard`)<br>`1: Rooms` (`/rooms`)<br>`2: Bookings` (`/bookings`)<br>`3: Ops` (`/operations`) | Reached via Home Quick Actions, Ops shortcut chips, or Account menu | **Top-Left Header on Home** (Isometric Thumb + Property Name + `Admin` taps → `/account`). *Account tab intentionally removed from bottom bar.* |
| **Desktop Web / Wide** (`width >= 840px`) | **Persistent Left Sidebar** (`244px` width) | **NAVIGATION section:**<br>• `Home` (`/dashboard`)<br>• `Rooms` (`/rooms`)<br>• `Bookings` (`/bookings`)<br>• `Ops` (`/operations`) | **WORKSPACE section:**<br>• `Residents` (`/residents`)<br>• `Finance & Rent` (`/finance`)<br>• `Properties` (`/properties`, Owner only) | **Clickable Bottom Sidebar Card** (Isometric Thumb + Property Name + Role → `/account`) **AND** Top-Left Header on Home |

### 2.2 Visual Sitemap — How Every Page Connects Today

```mermaid
flowchart LR
    subgraph PreAuth["Pre-Auth & Standalone Routes (No Shell)"]
        SPLASH["/splash"]
        ONB["/onboarding"]
        LOGIN["/login"]
        FORGOT["/forgot-password"]
        RESET["/reset-password"]
        MAINT["/maintenance"]
        OCC["/occupant (Occupant Self-Service Portal)"]
    end

    subgraph PrimaryTabs["Persistent Admin Shell — 4 Primary Tabs"]
        HOME["Tab 0: /dashboard (Home)"]
        ROOMS["Tab 1: /rooms (Visual Bed Map)"]
        BOOKINGS["Tab 2: /bookings (Bookings Hub)"]
        OPS["Tab 3: /operations (Operations Hub)"]
    end

    subgraph AccountHub["Account & Admin Hub (Top Header / Sidebar Bottom)"]
        ACC["/account"]
        EDITP["/edit-profile"]
        SETT["/settings"]
        PROPS["/properties"]
        STAFF["/staff (Directory)"]
    end

    subgraph FinanceReports["Finance & Embedded Reports"]
        FIN["/finance (Unified Finance Hub)"]
        R1["/reports/revenue"]
        R2["/reports/payment-logs"]
        R3["/reports/misc-expenses"]
        R4["/reports/outstanding-advance"]
        R5["/reports/active-bookings"]
        R6["/reports/checkin-checkout"]
        R7["/reports/occupants"]
        R8["/reports/security-deposit"]
    end

    subgraph SubScreens["Drill-Down Sub-Pages"]
        ROOMD["/rooms/:roomId"]
        CHECKIN["/bookings/check-in"]
        BOOKD["/bookings/:bookingId"]
        RES["/residents"]
        PORT["/operations/portfolio"]
        PAY["/operations/payouts"]
        AI["/operations/ai-insights"]
        NOTIF["/notifications"]
        STF_SUB["/staff/add, details, attendance, permissions, salary, tasks"]
    end

    SPLASH --> LOGIN
    SPLASH --> ONB
    SPLASH --> HOME
    SPLASH --> OCC
    LOGIN --> FORGOT --> RESET
    LOGIN --> HOME
    LOGIN --> OCC

    HOME -->|"Top-Left Identity"| ACC
    HOME -->|"Quick Actions"| BOOKINGS
    HOME -->|"Quick Actions"| OPS
    HOME -->|"Quick Actions"| FIN
    HOME -->|"Quick Actions"| RES
    HOME -->|"Switch Property -> Manage"| PROPS

    ROOMS -->|"Tap Room"| ROOMD
    ROOMS -->|"Vacant Bed -> Check-In"| BOOKINGS
    ROOMS -->|"Occupied Bed -> Collect Rent"| FIN

    BOOKINGS -->|"New Check-In / Deep Link"| CHECKIN
    BOOKINGS -->|"Tap Booking"| BOOKD

    OPS -->|"Header Bell"| NOTIF
    OPS -->|"Chips"| FIN
    OPS -->|"Chips (Owner)"| PAY
    OPS -->|"Chips"| AI

    FIN -->|"Reports Segment"| R1
    FIN --> R2
    FIN --> R3
    FIN --> R4
    FIN --> R5
    FIN --> R6
    FIN --> R7
    FIN --> R8

    ACC --> EDITP
    ACC --> SETT
    ACC --> STAFF --> STF_SUB
    ACC --> PORT
    ACC --> PROPS
    ACC --> PAY
    ACC --> FIN
    ACC --> RES
    ACC --> OPS
    ACC --> AI
    ACC --> OCC
    ACC --> NOTIF
```

---

### 2.3 Master Route & Page Position Table (All 37 Routes in `app_router.dart`)

#### A. Pre-Auth & Standalone Routes (Outside `_AdminPersistentShell`)
| Route | Page Class | File | Entry Points | Guard / Redirect |
| :--- | :--- | :--- | :--- | :--- |
| `/` | Redirect | [app_router.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/core/router/app_router.dart#L146-L149) | App entry | Redirects immediately to `/splash` |
| `/splash` | `SplashPage` | [splash_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/authentication/presentation/pages/splash_page.dart) | Initial launch | Checks storage, connectivity, JWT → `/dashboard`, `/occupant`, `/onboarding`, or `/login` |
| `/onboarding` | `OnboardingPage` | [onboarding_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/authentication/presentation/pages/onboarding_page.dart) | First launch | Redirects to `/dashboard` if already authenticated |
| `/login` | `LoginPage` | [login_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/authentication/presentation/pages/login_page.dart) | Unauthenticated / expired / logout | Supports email/password + Biometrics + Forgot Password |
| `/forgot-password` | `ForgotPasswordPage` | [forgot_password_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/authentication/presentation/pages/forgot_password_page.dart) | Login screen | Sends OTP via `/api/Auth/request-password-reset-otp` → `/reset-password` |
| `/reset-password` | `ResetPasswordPage` | [reset_password_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/authentication/presentation/pages/reset_password_page.dart) | Forgot Password (`extra: email`) | Submits OTP + new password to `/api/Auth/reset-password` |
| `/maintenance` | `MaintenancePage` | [maintenance_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/authentication/presentation/pages/maintenance_page.dart) | HTTP 503 interceptor | Triggered when `AuthStatus.maintenance` |
| `/occupant` | `OccupantPwaPortalPage` | [occupant_pwa_portal_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/occupant_portal/presentation/pages/occupant_pwa_portal_page.dart) | Occupant login redirect, QR deep-link `?property=ID`, or Account preview | Bypassed by admin guard (`isOccupantPortal` returns `null`). Has own 4-tab bar: `Explore`, `My Stay`, `Support`, `Alerts` |

#### B. Shell Tab 0 — Home & Properties
| Route | Page Class | File | Reached From | Modals / Bottom Sheets Inside |
| :--- | :--- | :--- | :--- | :--- |
| `/dashboard` | `DashboardPage` | [dashboard_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/dashboard/presentation/pages/dashboard_page.dart) | Bottom Tab 0 (`Home`) / Web Sidebar `Home` | • **Switch Property Sheet** (90% height)<br>• **Property Setup Hub Sheet** (90% height: Floors / Categories / Manage)<br>• **Hands-Free Voice Sheet** (STT intent routing)<br>• **Live Property Alerts Sheet** |
| `/properties` | `PropertiesPage` | [properties_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/properties/presentation/pages/properties_page.dart) | Web Sidebar `Properties`, Switch Property Sheet (`Manage Properties`), Home empty-state CTA, Account menu | • **Add / Edit Property Sheet** (90% height, isometric thumbnails for Hostel/PG/Hotel/Stay, GSTIN, house rules, notice period) |

#### C. Shell Tab 1 — Rooms & Bed Inventory
| Route | Page Class | File | Reached From | Modals / Bottom Sheets Inside |
| :--- | :--- | :--- | :--- | :--- |
| `/rooms` | `VisualBedMapPage` | [visual_bed_map_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/rooms/presentation/pages/visual_bed_map_page.dart) | Bottom Tab 1 (`Rooms`), Web Sidebar `Rooms`, Home KPI tap, Property Setup Sheet | • **Subscription Plan Comparison Sheet** (90% height — live plan quotas & next upgrade plan)<br>• **Add / Edit Room Sheet** (90% height — inline Floor & Room Type creation, occupancy, deposit, AC, attached bath)<br>• **1-Tap Bed Action Sheet** (Vacant → Check-In; Occupied → Collect Rent / Check-Out / Details; Maintenance → Mark Available; Edit / Archive)<br>• **Add / Edit Bed Sheet**<br>• **Archive Confirm Dialog** |
| `/rooms/:roomId` | `RoomDetailsPage` | [room_details_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/rooms/presentation/pages/room_details_page.dart) | Room card tap / Bed Action Sheet (`View Room Details`) | • **Add Room Photo Sheet** (Camera/Gallery, 5 MB & JPEG/PNG/WebP guard)<br>• **Edit Room Sheet**, **Bed Action Sheet**, **Add/Edit Bed Sheet**, **Archive Room/Bed Dialog** |

#### D. Shell Tab 2 — Bookings & Residents
| Route | Page Class | File | Reached From | Modals / Bottom Sheets Inside |
| :--- | :--- | :--- | :--- | :--- |
| `/bookings` | `BookingsPage` | [bookings_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/bookings/presentation/pages/bookings_page.dart) | Bottom Tab 2 (`Bookings`), Web Sidebar `Bookings`, Home Quick Action (`New Booking` → `?action=new`), Bed Action Sheet (`?roomId=&bedId=&action=checkout`) | • **Checkout Settlement Sheet** (Security deposit vs dues/electricity/damages)<br>• **Extend Stay Sheet** (Live availability check + confirm)<br>• **Bed Conflict Dialog** (on HTTP 409 `BED_ALREADY_OCCUPIED`)<br>• **Add Booking Payment / Cancel Dialogs** |
| `/bookings/check-in` | `CheckInWizardPage` | [check_in_wizard_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/bookings/presentation/pages/check_in_wizard_page.dart) | Bookings `+ New Check-In` button or deep-links from `/rooms` / Home | 3-Step Check-In Wizard (Room/Bed & Dates → Guest Info & DPDP Consent + KYC upload → Tariff/Deposit/Advance Summary & PDF Receipt) |
| `/bookings/:bookingId` | `BookingDetailsPage` | [booking_details_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/bookings/presentation/pages/booking_details_page.dart) | Booking card tap | Full Bill / Invoice preview, Signed KYC viewer (120s TTL), QR Session regenerate, Add Payment, Extend Stay, Checkout Settlement, PDF export |
| `/calendar` | Redirect | [app_router.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/core/router/app_router.dart#L283-L287) | Legacy deep-link | Redirects cleanly to `/bookings` |
| `/residents` | `ResidentsHubPage` | [residents_hub_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/residents/presentation/pages/residents_hub_page.dart) | Web Sidebar `Residents`, Home Quick Action `Residents`, Account menu | • **Admit Resident Sheet** (Room/Bed selection + KYC file)<br>• **Leave Management Sheet** (Create leave / Mark return)<br>• **Record Monthly Rent Payment Sheet**<br>• **WhatsApp / Fee Reminder & Checkout Dialogs** |

#### E. Shell Tab 3 — Operations, Finance & Reports
| Route | Page Class | File | Reached From | Guard / Notes |
| :--- | :--- | :--- | :--- | :--- |
| `/operations` | `OperationsHubPage` | [operations_hub_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/operations/presentation/pages/operations_hub_page.dart) | Bottom Tab 3 (`Ops`), Web Sidebar `Ops`, Home Quick Action (`Housekeeping` → `?tab=housekeeping`), Account menu | 4 Internal Tabs: `Housekeeping`, `Maintenance`, `Kitchen`, `Tax` + Deterministic Voice Command Bar + Top Shortcut Chips (`Finance & Ledger`, `Owner Payouts`, `Premium AI Copilot`) + Bell (`→ /notifications`) |
| `/operations/portfolio` | `MasterPortfolioPage` | [master_portfolio_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/operations/presentation/pages/master_portfolio_page.dart) | Account menu (`Master portfolio overview`) | Multi-property consolidated KPI view across all owner branches |
| `/operations/payouts` | `OwnerPayoutsPage` | [owner_payouts_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/operations/presentation/pages/owner_payouts_page.dart) | Ops chip (`Owner Payouts`), Account menu | **Strictly Owner-only** (`!livePerms.isOwner` redirects to `/dashboard`). Razorpay Route linked bank account, split settlements & refunds |
| `/operations/ai-insights` | `PremiumAiHubPage` | [premium_ai_hub_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/operations/presentation/pages/premium_ai_hub_page.dart) | Ops chip (`Premium AI Copilot`), Account menu | Premium tier analytics: smart room allocation, occupant churn risk, pending operational insights |
| `/notifications` | `PriorityNotificationsPage` | [priority_notifications_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/operations/presentation/pages/priority_notifications_page.dart) | Ops header Bell icon, Account menu | Priority notification feed, Mark Read, Read All, Broadcast |
| `/finance` | `FinanceDashboardPage` → `UnifiedFinanceHubPage` | [unified_finance_hub_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/finance/presentation/pages/unified_finance_hub_page.dart) | Web Sidebar `Finance & Rent`, Home Quick Action `Collect Rent`, Ops chip `Finance & Ledger`, Account menu | Requires Owner or `assets.payments` / `reports` permission. **4 Internal Segments:** `Overview` (P&L + Chart + Immutable Ledger), `Rent & Dues`, `Expenses` (+ Offline Queue), `Reports` (links to all 8 reports). Modals: `Add Expense Sheet`, `Payment Detail & Credit-Note Reversal Sheet` |
| `/reports` | Redirect | [app_router.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/core/router/app_router.dart#L376-L379) | Legacy deep-link | Redirects to `/finance` |
| `/reports/revenue` | `RevenueReportPage` | [revenue_report_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/financial/revenue_report_page.dart) | Finance `Reports` segment | Financial report (`DateRangePickerBottomSheet` + Export) |
| `/reports/payment-logs` | `PaymentLogsPage` | [payment_logs_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/financial/payment_logs_page.dart) | Finance `Reports` segment | Financial ledger audit trail |
| `/reports/misc-expenses` | `MiscExpensesPage` | [misc_expenses_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/financial/misc_expenses_page.dart) | Finance `Reports` segment | Expense breakdown by date range |
| `/reports/outstanding-advance` | `OutstandingAdvancePage` | [outstanding_advance_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/financial/outstanding_advance_page.dart) | Finance `Reports` segment | Unpaid/pending advances & balances |
| `/reports/active-bookings` | `ActiveBookingsReportPage` | [active_bookings_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/operational/active_bookings_page.dart) | Finance `Reports` segment | Currently checked-in / active stays |
| `/reports/checkin-checkout` | `DailyCheckinCheckoutPage` | [daily_checkin_checkout_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/operational/daily_checkin_checkout_page.dart) | Finance `Reports` segment | Daily arrivals & departures log |
| `/reports/occupants` | `OccupantsReportPage` | [occupants_report_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/guest/occupants_report_page.dart) | Finance `Reports` segment | Guest/resident roster report |
| `/reports/security-deposit` | `SecurityDepositReportPage` | [security_deposit_report_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/report/presentation/guest/security_deposit_report_page.dart) | Finance `Reports` segment | Held vs refunded deposits |

#### F. Account, Settings & Staff Management (Tab Index 4 — Opened from Top Header / Web Sidebar Bottom)
| Route | Page Class | File | Reached From | Guard / Notes |
| :--- | :--- | :--- | :--- | :--- |
| `/account` | `AccountPage` | [account_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/account/presentation/pages/account_page.dart) | Home Top-Left Identity Tap / Web Sidebar Bottom Profile Card | Profile card, Active Property & Verified Plan Card (taps → **Subscription Plan Comparison 90% Sheet**), Workspace & Team menu, Notification/Dark Mode toggles, Legal dialogs, Sign Out |
| `/edit-profile` | `EditProfilePage` | [edit_profile_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/account/presentation/pages/edit_profile_page.dart) | Account profile card / `Personal information` | Slide-in transition; updates `FullName`, `Email`, `Mobile` via `/api/AdminConfig/UpdateUserProfile` |
| `/settings` | `SettingsPage` | [settings_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/account/presentation/pages/settings_page.dart) | Account `General settings` | Biometrics toggle, theme mode, inactivity timeout, notification prefs |
| `/staff` | `StaffDirectoryPage` | [staff_directory_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_directory_page.dart) | Account `Staff directory & permissions` (Owner only) | Guarded by `PermissionPolicy.canAccessStaffDirectory` |
| `/staff/add` | `StaffFormPage` | [staff_form_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_form_page.dart) | Staff Directory `+ Add` or Details `Edit` (`extra: StaffMember?`) | Multipart Govt ID proof upload |
| `/staff/details` | `StaffDetailsPage` | [staff_details_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_details_page.dart) | Staff card tap (`extra: StaffMember`) | Profile header, `Add Salary` CTA, 4 navigation rows (`Attendance`, `Permissions`, `Salary`, `Tasks`) |
| `/staff/attendance` | `StaffAttendancePage` | [staff_attendance_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_attendance_page.dart) | Staff Details (`extra: StaffMember`) | Mark daily present/absent (offline-queue enabled) + monthly log |
| `/staff/permissions` | `StaffPermissionsPage` | [staff_permissions_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_permissions_page.dart) | Staff Details (`extra: StaffMember`) | Per-menu CRUD matrix; enforces Premium Plan ceiling on sensitive delegation |
| `/staff/salary` | `StaffSalaryPage` | [staff_salary_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_salary_page.dart) | Staff Details (`extra: StaffMember`) | Monthly salary payment history & `AddStaffSalary` |
| `/staff/tasks` | `StaffTasksPage` | [staff_tasks_page.dart](file:///c:/Users/sreed/Desktop/EB%20-%20DOCS/DORMIN%20bundle/Flutter/Flutter-SMA-Admin-master/lib/features/staff/presentation/pages/staff_tasks_page.dart) | Staff Details (`extra: StaffMember`) | Assigned room cleaning tasks, workload, complete/cancel actions |

---

## 3. Core End-to-End User Flows

### 3.1 Startup, Auth & Session Refresh Flow

```mermaid
sequenceDiagram
    participant App as Flutter App (/splash)
    participant Store as SecureCredentialStorage
    participant Auth as AuthInterceptor / Dio
    participant API as Dorm-Api (/api/Auth/*)
    participant Perms as permissionsProvider

    App->>Store: Read AccessToken & RefreshToken
    alt No valid tokens
        App->>App: Redirect to /login (or /onboarding if first run)
        App->>API: POST /api/Auth/login { email, password }
        API-->>App: 200 { accessToken, refreshToken, user }
        App->>Store: Persist tokens & user identity
    else AccessToken expiring soon or expired
        Auth->>API: POST /api/Auth/refresh { refreshToken }
        API-->>Auth: 200 { newAccessToken, newRefreshToken }
        Auth->>Store: Rotate stored tokens
    end
    App->>Perms: GET /api/Auth/me/permissions
    Perms-->>App: accessibleProperties[], menuPermissions[], subscription{}, lockedCapabilities[]
    alt user.role == "Occupant"
        App->>App: GoRouter redirect -> /occupant
    else Owner / Admin / Staff
        App->>App: Auto-select defaultPropertyId -> /dashboard
    end
```

### 3.2 Home Dashboard Anatomy (`/dashboard` — Top to Bottom)
1. **Top Header (`DashboardTopHeader`)**:
   - **Left:** Isometric `Property3DThumb` + Property Name + Role (`Admin`/`Staff`) → taps open **`/account`**.
   - **Right:** `Switch` button (shown if >1 property → opens 90% Switch Property Sheet), Dark Navy **Voice Mic** button (→ Voice Command Sheet), **Bell + Count** button (→ Live Alerts Sheet).
2. **Hero Split Band**:
   - **Left Half:** Pure editorial KPIs — **Net Collection** (`monthlyRevenue` + `net cash` → taps `/finance`), **Occupied %** (`occupied/totalBeds` → taps `/rooms`), **Expenses** (`totalExpenses` + `pendingTasks` → taps `/finance`).
   - **Right Half:** Live **360° Interactive Rotating 3D Building** (auto-orbiting + drag-to-orbit; tapping opens the 90% **Property Setup Hub Sheet**).
   - **Inline Footer:** Archetype label + room count + `Floors & Setup` button (opens 90% **Property Setup Hub Sheet** wired to `SetFloor` & `InsertRoomType`).
3. **4-Card Quick Actions Grid (`PriorityQuickActionsGrid`)** *(4 cols on desktop, 2x2 on mobile, each wrapped in `PermissionGate`)*:
   - Card 1 (Crimson Hero): **New Booking** → `/bookings?action=new`
   - Card 2: **Housekeeping** → `/operations?tab=housekeeping`
   - Card 3: **Collect Rent** → `/finance`
   - Card 4: **Residents** → `/residents`
4. **Hands-Free Voice Dock** → opens deterministic STT command sheet.
5. **Today's Activity Feed** → check-ins, check-outs, alerts preview.
6. **Bookings & Occupancy Pulse** → quick snapshot + `See All` → `/bookings`.
7. **Secondary Analytics Section** → Revenue Trends, Occupancy Breakdown, Guest Analytics (permission-gated).

### 3.3 Rooms, Beds & Subscription Quota Flow (`/rooms`)

```mermaid
flowchart TD
    OPEN["User opens /rooms (VisualBedMapPage)"]
    LOAD["Single deduplicated batch: GetRooms + GetBeds + ListFloors + ListRoomType + ListBedTypes + ListRoomPrices + ListFeeTypes"]
    SUB["Parallel Subscription Check: GetPropertySubscriptionDetails + ListSubscriptionPlans + GetSubscriptionPlanFeatures"]
    BANNER["Render SubscriptionQuotaBanner (Active Plan, Used/Max Rooms & Beds, Next Plan Hint)"]
    TAPADD["User taps '+ Add Room'"]
    CAPCHECK{"At Room Limit? (liveRooms >= maxRooms)"}
    UPGRADE["Open 90% Subscription Plan Comparison Sheet (Exact Current vs Next Tier Rooms/Beds/Pricing)"]
    EDITOR["Open 90% Add Room Sheet (Room#, Tariff, Occupancy, Deposit, AC, Attached Bath, Floor*, Room Type*)"]
    INLINE{"Missing Floor or Room Type?"}
    QUICK["Inline 1-Tap Save Floor (SetFloor) / Add Room Type (InsertRoomType)"]
    VAL["Server ValidateSubscriptionFeature (MAX_ROOMS) + POST /api/Room/InsertRoom"]
    SP["SpResultParser checks rowNo & ERROR| -> SQL auto-creates Beds B1..Bn for Hostel/PG"]
    RELOAD["Fast reload: GetRooms + GetBeds ONLY (reuses cached lookups) + refresh Subscription snapshot"]

    OPEN --> LOAD
    OPEN --> SUB
    SUB --> BANNER
    BANNER -->|"Tap 'Plans >'"| UPGRADE
    OPEN --> TAPADD --> CAPCHECK
    CAPCHECK -->|"Yes"| UPGRADE
    CAPCHECK -->|"No"| EDITOR
    EDITOR --> INLINE
    INLINE -->|"Yes"| QUICK --> EDITOR
    INLINE -->|"No"| VAL --> SP --> RELOAD
```

### 3.4 Booking, Check-In, KYC & Checkout Settlement Flow (`/bookings`)
1. **Trigger:** Tapping a Vacant Bed in `/rooms` (`→ /bookings?roomId=X&bedId=Y`), Home `New Booking` (`→ /bookings?action=new`), or `+ New Check-In` inside `/bookings` opens `/bookings/check-in`.
2. **Step 1 (Stay & Unit):** Select Room, Bed, Check-in Date, Expected Check-out Date, Billing Type (`Monthly` / `Daily`), Rent, Security Deposit, Advance Paid.
3. **Step 2 (Tenant & KYC):** Enter Full Name, Phone, Email, Emergency Contact, optional 12-digit Aadhaar (masked as `XXXX-XXXX-1234`), DPDP consent, and optional KYC file (<= 5 MB, JPEG/PNG/WebP/PDF).
4. **Step 3 (Submit — ACID Online-Only):**
   - `POST /api/Booking/InsertBooking` (with `Idempotency-Key`, `items: [{roomId, bedId, price}]`, and `occupant: {...}`).
   - If HTTP `409 BED_ALREADY_OCCUPIED` → shows conflict dialog and reloads room board immediately.
   - If `immediateCheckIn` → calls `POST /api/Booking/BookingCheckin`.
   - If KYC document attached → uploads multipart `POST /api/Occupant/InsertOccupant`.
   - Generates downloadable/shareable branded **Check-In Receipt PDF**.
5. **Active Stay Actions (`/bookings/:bookingId`):**
   - **Collect Payment:** `POST /api/Booking/AddBookingPayment`.
   - **Extend Stay:** `POST /api/Booking/BookingExtensionCheck` → `POST /api/Booking/BookingExtensionConfirm`.
   - **View Private KYC:** `GET /api/Media/SignedKycUrl` (returns 120s short-lived signed URL; returns 403 `KYC_ACCESS_DENIED` if unauthorized).
   - **Check-Out & Deposit Settlement (`CheckoutSettlementSheet`):** Calculates `Refundable = Deposit - (PendingRent + Electricity + Damages)` → `POST /api/Booking/CheckoutBooking` (or `BookingEmergencyCheckout`) → generates **Settlement Statement PDF**.

### 3.5 Unified Finance & Immutable Ledger Flow (`/finance`)
1. **Overview Segment:** Loads `ListPaymentSummary`, `ListMonthlyProfitLoss`, `ListPaymentCategorySummary`, `ListPayment`. If Staff lacks `FINANCE_FULL_PNL` (HTTP 403), isolates the P&L lock banner while still showing transactions & pending dues!
2. **Immutable Accounting Rule:** Payments are **NEVER deleted**. Settled entries can only be reversed via **Credit Note** (`POST /api/Payment/ReversePayment` with `Idempotency-Key` & reason). Double-reversal returns HTTP `409 PAYMENT_ALREADY_REVERSED`.
3. **Rent & Dues Segment:** Lists pending/overdue tenants (`ListPendingPayments`), supports 1-tap WhatsApp reminder formatting and Mark Paid (`AddPayment` with `paymentType: 'Revenue'`, `category: 'RoomRent'`).
4. **Expenses Segment (Offline-Resilient):** Logs operational expenses (`EB/Electricity`, `Water`, `Groceries/Mess`, `Staff Salary`, `Repairs/Maintenance`, `Misc`). If offline or network times out, queues into `PrioritizedOfflineRequestQueue` with persistent `Idempotency-Key` and auto-replays on reconnect!
5. **Reports Segment:** Embeds direct launch cards for all **8 Reports** (`/reports/revenue`, `payment-logs`, `misc-expenses`, `outstanding-advance`, `active-bookings`, `checkin-checkout`, `occupants`, `security-deposit`).

---

## 4. Complete API & SQL Stored Procedure Contract Reference

### 4.1 Request Envelope Standards
| Format | Used By | Body Structure |
| :--- | :--- | :--- |
| **Format A — Legacy SP Envelope** | Most `/api/Room/*`, `/api/Bed/*`, `/api/AdminConfig/*`, `/api/Property/InsertProperty`, `/api/Booking/*`, `/api/Payment/*`, `/api/Report/*`, `/api/Staff/*`, `/api/Subscription/*`, `/api/Dashboard/*`, `/api/Admin/*` | `{"BusinessUnit": "DormIn", "Parameter": "<JSON-encoded inner object>"}` <br>*(Note: SQL Server `OPENJSON` paths inside `Parameter` are **case-sensitive**!)* |
| **Format B — Direct JSON REST** | `/api/Auth/*`, `PUT /api/Property/UpdateProperty`, `POST /api/Payment/ReversePayment`, `POST /api/Booking/RegenerateSessionId`, `/api/Operations/*`, `/api/Maintenance/*`, `/api/PriorityNotifications/*`, `/api/v1/*` | Direct camelCase JSON object (no `Parameter` wrapper) |
| **Format C — Multipart FormData** | `/api/Media/UploadRoomImage`, `/api/Occupant/InsertOccupant`, `/api/Occupant/UpdateOccupant`, `/api/Staff/InsertStaff`, `/api/Staff/UpdateStaff` | `multipart/form-data` with text fields + binary file (`<= 5 MB`) |

### 4.2 Response Envelope Standard
- **Legacy SP Responses:** ASP.NET Core returns `List<ResultEntity>`:
  - Read success: `[{"rowNo": 1, "result": "[{...json rows...}]"}]` (unwrapped by `RoomsRemoteDataSource.extractMapList`).
  - Write success: `[{"rowNo": 1, "result": "Room Created Successfully|RoomId=42"}]`.
  - Write error (still HTTP 200!): `[{"rowNo": 0, "result": "ERROR|Missing required fields (...)"}]` → caught by `SpResultParser.assertMutationSuccess()`.
- **Backend Identity Sanitization (`PayloadIdentitySanitizer`):** On the server, `createdBy`, `updatedBy`, `modifiedBy`, `adminId`, and self-scoped `userId` keys present in JSON payloads are automatically stamped with the verified JWT `UserId`.

---

### 4.3 Complete Endpoint Catalog (Grouped by Module)

#### 1. Authentication & RBAC (`auth_remote_data_source.dart`, `permissions_repository.dart`)
| Method | Endpoint | Format | Key Request Fields | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/Auth/login` | Direct JSON | `email`, `password` | Authenticate user, issue JWT + Refresh Token |
| `POST` | `/api/Auth/refresh` | Direct JSON | `refreshToken` | Rotate 15-min Access JWT silently |
| `POST` | `/api/Auth/logout` | Direct JSON | `refreshToken` | Revoke session token |
| `POST` | `/api/Auth/request-password-reset-otp` | Direct JSON | `email` | Trigger password reset OTP |
| `POST` | `/api/Auth/reset-password` | Direct JSON | `email`, `otp`, `newPassword` | Reset password with OTP |
| `POST` | `/api/Auth/CheckEmailExist` | SP Envelope | `email` | Verify email registration |
| `GET` | `/api/Auth/me/permissions` | Query | `?propertyId={id}` | Returns `accessibleProperties`, `menuPermissions`, `subscription` (Map features), `lockedCapabilities` |

#### 2. Subscriptions & Plan Quotas (`property_subscription_provider.dart`)
| Method | Endpoint | Format | Key Request Fields | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/Subscription/GetPropertySubscriptionDetails` | SP Envelope | `propertyId` | Full active subscription, expiry status, embedded `PlanFeatures` & `CurrentUsage` |
| `POST` | `/api/Subscription/GetActivePropertySubscription` | SP Envelope | `propertyId` | Fallback active plan summary |
| `POST` | `/api/Subscription/ListSubscriptionPlans` | SP Envelope | `{}` | All platform plans (`PlanId`, `PlanName`, `MonthlyCost`, `YearlyCost`, `MaxBeds`, `MaxStaff`) |
| `POST` | `/api/Subscription/GetSubscriptionPlanFeatures` | SP Envelope | `planId` | Per-plan `FeatureCode` limits (`MAX_ROOMS`, `MAX_BEDS`, `MAX_STAFFS`, etc.) |
| `POST` | `/api/Subscription/ValidateSubscriptionFeature` | SP Envelope | `propertyId`, `featureCode`, `requestedUsage` | Server-side quota validation before Room/Bed creation |

#### 3. Dashboard (`dashboard_remote_data_source.dart`)
| Method | Endpoint | Format | Key Request Fields | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/Dashboard/GetDashboardOverview` | SP Envelope | `propertyId` | Monthly revenue, expenses, occupancy %, total/occupied beds & rooms |
| `POST` | `/api/Dashboard/GetDashboardRevenueTrends` | SP Envelope | `propertyId`, `period` (`6M`) | Monthly income/expense trend series |
| `POST` | `/api/Dashboard/GetDashboardOccupancyAnalytics` | SP Envelope | `propertyId` | Occupancy breakdown by room type |
| `POST` | `/api/Dashboard/GetDashboardGuestAnalytics` | SP Envelope | `propertyId` | Guest/resident demographic & stay analytics |
| `POST` | `/api/Dashboard/GetDashboardOperations` | SP Envelope | `propertyId` | Today's check-ins, check-outs, activity feed, upcoming bookings |
| `POST` | `/api/Dashboard/GetDashboardAlerts` | SP Envelope | `propertyId` | Live overdue/urgent property alert items |

#### 4. Properties (`properties_remote_data_source.dart`)
| Method | Endpoint | Format | Key Request Fields | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/Property/GetProperties` | SP Envelope | `propertyId` (optional) | List accessible properties |
| `GET` | `/api/Property/GetPropertyTypes` | Query/SP fallback | — | Archetype master list (`Hostel`, `PG`, `Hotel`, `Stay`) |
| `POST` | `/api/Property/InsertProperty` | SP Envelope | `propertyName`, `propertyTypeId`, `address`, `city`, `state`, `contactNumber`, `email`, `createdBy` | Create property + seed default `FeeTypes` (`Daily`, `Monthly`, `Hourly`) |
| `PUT` | `/api/Property/UpdateProperty` | Direct JSON | `propertyId`, `propertyName`, `propertyTypeId`, `address`, `city`, `state`, `contactNumber`, `email`, `gstin`, `houseRules`, `defaultNoticePeriodDays` | Update property profile & compliance info |

#### 5. Rooms, Beds, AdminConfig & Room Media (`rooms_remote_data_source.dart`)
| Method | Endpoint | Format | Exact SQL `OPENJSON` Keys | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/Room/GetRooms` | SP Envelope | `propertyId` | List rooms + nested beds + `TotalPrice` (requires valid `FloorId` & `RoomTypeId`!) |
| `POST` | `/api/Room/GetAvailableRooms` | SP Envelope | `propertyId` | Available rooms for booking |
| `POST` | `/api/Room/GetRoomDetails` | SP Envelope | `propertyId`, `roomId` | Single room detail |
| `POST` | `/api/Room/InsertRoom` | SP Envelope | `propertyId`, `roomNumber`, `floor` *(FloorId string)*, `roomType` *(RoomTypeId int)*, `occupancy`, `isAc`, `isAttachedBathroom`, `isAvailable`, `securityDeposit`, `createdBy`, `RoomPrice[]` | Create room, write `RoomPricing`, auto-create `B1..Bn` beds (Hostel/PG), increment `MAX_ROOMS` usage |
| `POST` | `/api/Room/UpdateRoom` | SP Envelope | `roomId`, `propertyId`, `roomNumber`, `floor`, `roomType`, `occupancy`, `isAc`, `isAttachedBathroom`, `isAvailable`, `fees`, `securityDeposit`, `RoomPrice[]` | Update room & adjust beds if occupancy changes |
| `POST` | `/api/Room/DeleteRoom` | SP Envelope | `propertyId`, `roomId` | Soft-archive room |
| `POST` | `/api/Room/GetRoomCleaningHistory` | SP Envelope | `propertyId`, `roomId` | Room housekeeping logs |
| `POST` | `/api/Bed/GetBeds` | SP Envelope | `propertyId`, `roomId` (opt) | Flat beds list with active occupant info |
| `POST` | `/api/Bed/InsertBed` | SP Envelope | `propertyId`, `roomId`, `bedNumber`, `isActive` | Add bed to room |
| `POST` | `/api/Bed/UpdateBed` | SP Envelope | `propertyId`, `bedId`, `roomId`, `bedNumber`, `isAvailable` | Edit bed / toggle maintenance |
| `POST` | `/api/Bed/DeleteBed` | SP Envelope | `propertyId`, `bedId` | Soft-archive bed |
| `POST` | `/api/AdminConfig/ListFloors` | SP Envelope | `propertyId` | Floors master list |
| `POST` | `/api/AdminConfig/SetFloor` | SP Envelope | `propertyId`, `userId`, `floors: [{floorName, isActive}]` | Replace floors *(guarded if property already has rooms!)* |
| `POST` | `/api/AdminConfig/ListRoomType` | SP Envelope | `propertyId` | Room types master list |
| `POST` | `/api/AdminConfig/InsertRoomType` | SP Envelope | `propertyId`, `roomType`, `isActive`, `createdBy` | Create room category |
| `POST` | `/api/AdminConfig/ListBedTypes` | SP Envelope | `propertyId` | Bed types master list |
| `POST` | `/api/AdminConfig/ListRoomPrices` | SP Envelope | `propertyId` | Room tariff table |
| `POST` | `/api/AdminConfig/ListFeeTypes` | SP Envelope | `propertyId` | Fee types (`Monthly`, `Daily`, `Hourly`) for `RoomPrice` |
| `POST` | `/api/Media/ListRoomImages` | SP Envelope | `propertyId`, `roomId` | List room photos |
| `POST` | `/api/Media/UploadRoomImage` | Multipart | `roomId`, `File` (`<=5MB`, JPG/PNG/WebP) | Upload room photo |
| `POST` | `/api/Media/DeleteRoomImages` | SP Envelope | `roomId`, `fileNames[]` | Delete room photo(s) |

#### 6. Bookings & Signed KYC (`bookings_remote_data_source.dart`)
| Method | Endpoint | Format | Idempotency | Exact Key Request Fields |
| :--- | :--- | :--- | :---: | :--- |
| `POST` | `/api/Booking/ListBookings` | SP Envelope | — | `propertyId`, `page`, `pageSize` |
| `POST` | `/api/Booking/GetBookingDetails` | SP Envelope | — | `propertyId`, `bookingId` |
| `POST` | `/api/Booking/InsertBooking` | SP Envelope | ✅ | `propertyId`, `checkInDate` (`YYYY-MM-DD`), `checkOutDate`, `bookingType`, `paymentStatus`, `advancePaid`, `securityDeposit`, `bookedBy`, `contactPhone`, `contactEmail`, `bookingMode`, `items: [{roomId, bedId, price}]`, `occupant: {fullName, mobile, ...}` |
| `POST` | `/api/Booking/ConfirmBooking` | SP Envelope | ✅ | `propertyId`, `bookingId` |
| `POST` | `/api/Booking/BookingCheckin` | SP Envelope | ✅ | `propertyId`, `bookingId`, `roomId`, `bedId`, `checkInDateTime` |
| `POST` | `/api/Booking/CheckoutBooking` | SP Envelope | ✅ | `propertyId`, `bookingId`, `bedId`, `checkoutDate`, `balanceAmountPaid`, `paymentMode`, `paymentStatus`, `refundSecurityDeposit`, `remarks` |
| `POST` | `/api/Booking/BookingEmergencyCheckout` | SP Envelope | ✅ | Same as Checkout + `isEmergency`, `reason` |
| `POST` | `/api/Booking/CancelBooking` | SP Envelope | ✅ | `propertyId`, `bookingId`, `reason` |
| `POST` | `/api/Booking/BookingExtensionCheck` | SP Envelope | — | `propertyId`, `bookingId`, `newCheckOutDate` |
| `POST` | `/api/Booking/BookingExtensionConfirm` | SP Envelope | ✅ | `propertyId`, `bookingId`, `newCheckOutDate`, `extendedDate`, `monthlyRent`, `remarks` |
| `POST` | `/api/Booking/AddBookingPayment` | SP Envelope | ✅ | `propertyId`, `bookingId`, `amount`, `paymentMode`, `paymentStatus`, `paidOn`, `transactionRef`, `remarks` |
| `POST` | `/api/Booking/GetBookingFullBill` | SP Envelope | — | `propertyId`, `bookingId` |
| `POST` | `/api/Booking/BookingInvoice` | SP Envelope | — | `propertyId`, `bookingId` |
| `POST` | `/api/Booking/RegenerateSessionId` | Direct JSON | — | `propertyId`, `bookingId`, `roomId`, `pageCode` |
| `GET` | `/api/Media/SignedKycUrl` | Query | — | `?publicId=...&propertyId=...` (120s signed URL) |

#### 7. Residents / Occupants & SMS (`residents_remote_data_source.dart`)
| Method | Endpoint | Format | Key Request Fields / Purpose |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/Occupant/GetOccupants` | SP Envelope | `propertyId` — Active & historical residents |
| `POST` | `/api/Occupant/GetActiveLeaves` | SP Envelope | `propertyId` — Residents currently on leave |
| `POST` | `/api/Occupant/InsertOccupant` | Multipart | `bookingId`, `propertyId`, `roomId`, `bedId`, `occupants[0].*` + optional KYC file |
| `POST` | `/api/Occupant/UpdateOccupant` | Multipart | Update resident profile / replacement KYC doc |
| `POST` | `/api/Occupant/CheckoutOccupant` | SP Envelope | `propertyId`, `occupantId`, `checkoutDate` |
| `POST` | `/api/Occupant/CreateLeaveRequest` | SP Envelope | `propertyId`, `occupantId`, `fromDate`, `toDate`, `reason` |
| `POST` | `/api/Occupant/MarkLeaveReturn` | SP Envelope | `propertyId`, `leaveId` / `occupantId` |
| `POST` | `/api/Occupant/SendFeeReminder` | SP Envelope | `propertyId`, `occupantId` |
| `POST` | `/api/SMS/SendWhatsAppMessageToOccupant` | SP Envelope | `propertyId`, `occupantId`, `mobile`, `message` |
| `POST` | `/api/Occupant/MarkFeeAsPaid` | SP Envelope | `propertyId`, `occupantId`, `amount`, `paymentMode` |
| `DELETE` | `/api/Occupant/DeleteOccupant/{occupantId}` | Path | Soft-delete occupant |

#### 8. Finance, Immutable Ledger & Reports (`finance_remote_data_source.dart`, `report_remote_data_source.dart`)
| Method | Endpoint | Format | Exact SQL `OPENJSON` Keys / Purpose |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/Payment/AddPayment` | SP Envelope + Idemp. | `propertyId`, `paymentType` (`Revenue`/`Expense`), `category` (`RoomRent` or expense cat), `amount`, `paymentDate`, `paymentMode`, `referenceNo`, `description`, `bookingId`, `createdBy` |
| `POST` | `/api/Payment/ReversePayment` | Direct JSON + Idemp. | `paymentId`, `propertyId`, `reason`, `referenceNo` (Credit-note reversal; `DeletePayment` is NEVER called) |
| `POST` | `/api/Payment/ListPayment` | SP Envelope | `propertyId`, `type`, `category`, `searchText`, `pageNumber`, `pageSize` |
| `POST` | `/api/Payment/ListPaymentSummary` | SP Envelope | `propertyId`, `startDate`, `endDate` *(Gated by `FINANCE_FULL_PNL`)* |
| `POST` | `/api/Payment/ListPaymentCategorySummary` | SP Envelope | `propertyId`, `startDate`, `endDate` *(Gated by `FINANCE_FULL_PNL`)* |
| `POST` | `/api/Payment/ListMonthlyProfitLoss` | SP Envelope | `propertyId`, `months` *(Gated by `FINANCE_FULL_PNL`)* |
| `POST` | `/api/Payment/GetPaymentDetails` | SP Envelope | `propertyId`, `paymentId` |
| `POST` | `/api/Payment/GetPaymentLogs` | SP Envelope | `propertyId`, `pageNumber`, `pageSize` *(Gated by `AUDIT_LOGS_VIEW`)* |
| `POST` | `/api/Payment/ListPendingPayments` | SP Envelope | `propertyId` |
| `POST` | `/api/Payment/GetFeeHistory` | SP Envelope | `propertyId`, `bookingId` |
| `POST` | `/api/Report/GetPaymentLogs`, `GetMiscExpenses`, `GetRevenue`, `GetOutstandingAdvance`, `GetActiveBookings`, `GetDailyCheckinCheckout`, `GetOccupantsReport`, `GetSecurityDepositReport` | SP Envelope | `propertyId` + report-specific filters (`startDate`, `endDate`, `roomId`, `bookingId`, `isCheckedOut`, `isSDRefund`) |

#### 9. Operations, Portfolio, Payouts, AI & Notifications (`operations_repository.dart`)
| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `GET` | `/api/Operations/MasterDashboard` | Multi-property portfolio rollup |
| `GET` / `PUT` | `/api/Operations/Housekeeping`, `/api/Operations/Housekeeping/{roomId}` | Room housekeeping status board & turnover updates |
| `GET` / `POST` / `PUT` | `/api/Maintenance/List`, `/api/Maintenance/Create`, `/api/Maintenance/UpdateStatus` | Maintenance ticket workflow |
| `GET` | `/api/Operations/KitchenReport` | Attendance-driven daily meal headcount forecast |
| `POST` | `/api/v1/Operations/MealCheckOff` | Record occupant meal opt-out |
| `GET` / `PUT` | `/api/Operations/TaxConfig`, `GET /api/Operations/AnnualTaxReport` | GST / tax slab configuration & annual summary |
| `GET` / `POST` | `/api/v1/Operations/PricingRules` | Seasonal / dynamic pricing rules |
| `GET` / `PUT` | `/api/v1/Operations/RoomService`, `/api/v1/Operations/RoomService/{requestId}` | Hotel/Stay room service queue |
| `GET` / `POST` | `/api/v1/SplitPayments/LinkedAccount`, `GET .../Settlements`, `POST .../Refund` | Owner Razorpay Route bank linkage, split payouts & refunds |
| `GET` | `/api/v1/PremiumIntelligence/Overview` | AI Copilot allocation, churn risk & task intelligence |
| `GET` / `POST` | `/api/PriorityNotifications/Feed`, `/{id}/Read`, `/ReadAll`, `/Broadcast` | Priority alerts center |
| `GET` / `POST` | `/api/v1/DigiLocker/Status/{userId}`, `/api/v1/DigiLocker/Callback` | Zero-PII DigiLocker KYC verification status |

#### 10. Staff & Account (`staff_remote_data_source.dart`, `account_remote_data_source.dart`)
| Method | Endpoint | Format | Exact Key Notes |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/Staff/GetStaff` | SP Envelope | `propertyId`, `staffId` |
| `POST` | `/api/Staff/InsertStaff` / `UpdateStaff` | Multipart | Staff fields + optional `govtIdFile` |
| `POST` | `/api/Staff/InsertStaffAttendance` | SP Envelope + Idemp. | **`StaffId`**, **`IsPresent`** *(exact PascalCase required by `App_InsertStaffAttendance`!)* |
| `POST` | `/api/Staff/ListAttendance`, `CheckTodaysAttandance` | SP Envelope | Attendance history & today check |
| `POST` | `/api/Staff/ListStaffSalary`, `AddStaffSalary` | SP Envelope + Idemp. | `staffId`, `propertyId`, `amount`, `month`, `year`, `category: 'StaffSalary'`, `paymentType: 'Expense'` |
| `POST` | `/api/Staff/ListStaffPermissions`, `StaffPermissionsSave`, `GetStaffMenuPermissions` | SP Envelope | Staff CRUD matrix (server enforces Premium ceiling) |
| `POST` | `/api/Staff/ListStaffTasks`, `ListStaffWorkLoad`, `AssignCleaningTask`, `CancelCleaningTask`, `CompleteCleaningTask` | SP Envelope + Idemp. | Housekeeping assignment & completion |
| `POST` | `/api/Admin/GetProfile` | SP Envelope | `userId` (self-scoped) |
| `POST` | `/api/AdminConfig/UpdateUserProfile` | SP Envelope | `userId`, `fullName`, `email`, `mobile`, `username` |

#### 11. Occupant Self-Service Portal (`/occupant`)
| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `GET` | `/api/v1/Occupant/properties` | Browse available properties (or QR-scanned property) |
| `GET` | `/api/v1/Occupant/stays/lookup?query=...` | Look up active stay by booking code or mobile |
| `POST` | `/api/v1/Occupant/bookings` | Submit self-service booking request |
| `POST` | `/api/v1/Occupant/stays/{bookingId}/digilocker` | Complete DigiLocker KYC verification |
| `POST` | `/api/v1/Occupant/stays/{bookingId}/pay` | Online rent payment via split settlement |
| `POST` | `/api/v1/Occupant/stays/{bookingId}/checkout-notice` | Submit vacate / checkout notice |
| `POST` | `/api/v1/Occupant/tickets` | Raise maintenance / support ticket |

---

## 5. UX & Page-Placement Analysis (For Planning Your Ideal User Flow)

Below is an objective breakdown of **current UX friction points & duplicate entry points** so you can decide exactly which pages to keep, merge, or move:

| # | Current Situation | Why It Matters for Your User Flow | Suggested Improvement Option |
| :--- | :--- | :--- | :--- |
| **1** | **Account (`/account`) currently holds 13 navigation rows** (mixing personal profile/settings with Finance, Residents, Operations, AI Copilot, Occupant Portal, Notifications, Staff, Properties, Payouts, Portfolio) | Owners have to hunt inside "Account" to find daily operational pages like Staff, Properties, or Portfolio. | Keep `/account` strictly for **Profile, Subscription Plan, Settings, Staff & Properties, Legal, Sign Out**; keep **Finance, Residents, Operations, AI Copilot** in primary navigation / Home / Ops. |
| **2** | **Mobile 4-Tab Bar (`Home`, `Rooms`, `Bookings`, `Ops`) has no direct `Finance` tab** | Rent collection & expense logging are daily high-frequency owner tasks — on mobile, Finance is 1 tap from Home (`Collect Rent`) or 2 taps via `Ops → Finance & Ledger`. | Either keep the clean 4-tab bar with `Finance` prominent on Home + Ops, **OR** consider a **5-Tab Mobile Bar**: `Home · Rooms · Bookings · Finance · Ops` (with Account remaining on Top-Left Header!). |
| **3** | **Two overlapping check-in flows for Hostel/PG (`/bookings/check-in` vs `/residents` Admit Sheet)** | Both admit a resident onto a Room + Bed, which can confuse owners/staff about which screen to use first. | Make **`Bookings` (`/bookings`)** the single source of truth for **Reservations & Check-In**, and position **`Residents` (`/residents`)** clearly as the **Active Tenant Roster** (Leaves, Monthly Rent Reminders, KYC Vault, Vacate). |
| **4** | **Account's lower `"Subscription plan"` row (line 485)** still opens a simple info dialog, while the top **Property & Plan Card (line 264)** opens the full live 90% Plan Comparison Sheet | Minor inconsistency inside `/account`. | Wire that lower row to open the exact same `showSubscriptionPlanComparisonSheet(...)`. |
| **5** | **5 Legacy / Unused Screen Files in Repo** (`bookings_placeholder_page.dart`, `calendar_placeholder_page.dart`, `rooms_placeholder_page.dart`, `portfolio_overview_page.dart`, `report_hub_page.dart`) | Not routed anymore (`app_router.dart` uses real screens & embeds reports inside `/finance`), so they only add codebase noise. | Safe to clean up whenever you finalize your screen map. |
| **6** | **Web Sidebar `WORKSPACE` tiles (`Residents`, `Finance & Rent`, `Properties`)** always render `isSelected: false` | Active highlight dot doesn't move onto `Residents` / `Finance` / `Properties` when viewing those pages on desktop web. | Pass `matchedLocation` to `_WebNavigationSidebar` so the active highlight moves accurately to every sidebar item. |
