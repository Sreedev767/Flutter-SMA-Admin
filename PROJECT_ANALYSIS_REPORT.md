# DormIn Admin Portal — Project Analysis Report

**Generated:** 2026-10-27  
**Analyst:** Senior Flutter Architect (AI-assisted)  
**Codebase:** `e:\Flutter\Flutter-SMA-Admin-master`  
**App Name:** DormIn Admin Portal (`admin_app`)  
**Version:** 0.1.0+1 · Flutter 3 / Dart SDK ^3.12.2

---

## 1. Executive Summary

The project is a **property management admin portal** for a product called "DormIn" targeting hotels and hostels. It is built with a clean layered architecture (Domain → Infrastructure → Application → Presentation) applied consistently across 5 features. The networking, authentication, biometric security, and offline queue infrastructure is genuinely enterprise-grade.

**Current status: ~55% complete — foundational core is solid, but all dashboard features render mock/hardcoded data. No real API data flows into any screen beyond authentication itself.**

The app authenticates via real API (`https://dorm-api-7pob.onrender.com`), the dashboard UI/UX renders correctly, and the report + staff API wiring exists. However every KPI, traffic metric, and action item on the dashboard is a `const` placeholder. Three full features (Bookings, Food Orders, Housekeeping) are entirely absent from the codebase.

---

## 2. Architecture Overview

| Layer | Pattern | Assessment |
|---|---|---|
| State Management | Riverpod `StateNotifier` | Correct. All notifiers properly use `StateNotifier<T>` |
| Navigation | GoRouter + redirect guard | Solid. Auth status drives all redirects |
| Network | Dio + `AuthInterceptor` | Production-grade: proactive JWT refresh, 401-retry, 429-backoff |
| Functional Error Handling | `fpdart` Either/Right/Left | Used consistently at domain/infra boundaries |
| Offline Support | `PrioritizedOfflineRequestQueue` | Persisted, prioritized, idempotency-checked |
| Persistence | `FlutterSecureStorage` (tokens + workspace cache) | Encrypted; interfaces well-abstracted |
| Adaptive UI | `WidgetRegistry` + `ApplicationConfigurationFactory` | Role/property-aware layout factory |
| Design System | Custom tokens (radius, semantic colors, theme extensions) | Comprehensive; both light and dark themes |
| Testing | `mocktail` + 8 unit test files | Only auth-layer tested |

**Clean Architecture adherence: HIGH.** Each feature correctly separates domain entities, failures, repository interfaces, DTOs, repository implementations, datasources, notifiers, and pages. No business logic leaks into the presentation layer.

---

## 3. Implemented Functionality (Verified)

### 3.1 Authentication — Fully Implemented and Connected to Real API

| Capability | Status |
|---|---|
| Email/password login via `/api/Auth/login` | Real API |
| JWT access + refresh token storage (encrypted) | Done |
| Biometric enable/disable via `local_auth` | Done |
| Progressive biometric lockout (3 = 30s, 4 = 2min, 5 = permanent) | Done |
| Session expiry detection + redirect | Done |
| Forgot password > email check > reset password | Connected to real API |
| Maintenance mode (HTTP 503) | Done |
| Offline-aware sign-in lock | Done |
| 30-min inactivity session lock | Done |
| GoRouter redirect guard | Done |

### 3.2 Dashboard — UI Complete, All Data Hardcoded Mock

| Capability | Status |
|---|---|
| Adaptive role-aware layout (admin/staff/receptionist) | Done |
| KPI carousel (Revenue, Occupancy, ADR, RevPAR) | UI only — hardcoded values |
| Hero and grid quick actions | Done |
| Today's traffic (check-ins/check-outs) | UI only — hardcoded counts |
| Action-needed items | UI only — hardcoded data |
| Performance banner | UI only — hardcoded percentage |
| Attendance card (staff role, local state) | Done (not API-backed) |
| Floating bottom navigation | Done |
| Smooth snap scroll (iOS Wallet-style SliverPersistentHeader) | Done |
| flutter_animate animations | Done |

**No dashboard API datasource or repository exists.** `DashboardNotifier` injects no repository. All data is `const` inside `initDashboardData()`.

### 3.3 Report Feature — Architecture Complete, API Flows Untested

All 8 report pages are wired to real API endpoints via a shared generic `ReportNotifier<T>` + `GetReportUseCase` + `ExportReportUseCase` pattern. In-memory `ReportCache` is implemented. PDF export via `pdf`/`printing` packages is wired. Architecture is correct; end-to-end data flow against the live API has not been verified.

### 3.4 Staff Feature — Architecture + UI Complete, API Integration Untested

Staff directory, add/edit staff, permissions, salary, tasks, and attendance are all wired to real API endpoints via `StaffRemoteDataSource`. The `propertyId` falls back to hardcoded `15` when the user's `propertyId == 0`.

### 3.5 Account Feature — Partially Implemented

| Capability | Status |
|---|---|
| Fetch account info from API | Done |
| Display account and edit profile pages | Done (UI only — save not wired) |
| Theme switching (light/dark/system) | Working |
| Settings persistence across restarts | NOT DONE — in-memory only |
| Biometric toggle in Settings | NOT FUNCTIONAL — disconnected from `AuthNotifier` |

---

## 4. Bugs and Critical Problems

### BUG 1 (CRITICAL) — Refresh Token Stored as Copy of Access Token

**File:** `lib/features/authentication/infrastructure/repositories/auth_repository_impl.dart` lines 53–54

```dart
await secureStorage.saveAccessToken(loginResponse.accessToken);
await secureStorage.saveRefreshToken(loginResponse.accessToken); // BUG: same value
```

`LoginResponseDto` only maps `accessToken` from the API — there is no `refreshToken` field parsed from JSON. If the backend uses separate short-lived access tokens and long-lived refresh tokens, every cold start will attempt to refresh with an expired token, causing session expiry and forcing re-login each time.

---

### BUG 2 (CRITICAL) — Broken Route `/reports/financial` Causes Runtime Crash

**Files:**
- `lib/features/dashboard/presentation/pages/dashboard_page.dart` line 522
- `lib/features/dashboard/application/dashboard_notifier.dart` line 240

```dart
context.push('/reports/financial'); // Route not registered in app_router.dart
```

Tapping the "Financial Reports" action-needed item throws a GoRouter `GoException` at runtime. `/reports/financial` is not registered anywhere in `app_router.dart`.

---

### BUG 3 (HIGH) — Biometric Settings Toggle is Disconnected

**File:** `lib/features/account/application/settings_notifier.dart`

`SettingsNotifier.toggleBiometric()` only updates its own in-memory state. It never calls `AuthNotifier.enableBiometrics()` or `disableBiometrics()`. The toggle in the Settings page has zero real effect.

---

### BUG 4 (HIGH) — Settings Not Persisted

**File:** `lib/features/account/application/settings_notifier.dart`

All settings (theme, notifications, sound, location, USSD) are held in-memory in `SettingsNotifier`. There are no calls to `SharedPreferences` or `SecureStorage`. Every app restart resets everything to defaults.

---

### BUG 5 (HIGH) — `loginFormNotifierProvider` autoDispose Breaks Forgot Password Flow

**File:** `lib/features/authentication/application/login_form_notifier.dart`

The provider is `autoDispose`. When navigating `LoginPage -> ForgotPasswordPage`, if the login page is removed from the widget tree the provider disposes, recreates on `ForgotPasswordPage`, and loses any state (email typed on login page).

---

### ISSUE 6 (MEDIUM) — Dashboard Has No API Layer (Core Gap)

**File:** `lib/features/dashboard/application/dashboard_notifier.dart`

`DashboardNotifier` takes no repository. The sync pipeline stubs (`refreshProfileTask`, `refreshDashboardTask`, etc.) all return `() async => true`. The dashboard is non-functional as a real admin tool.

---

### ISSUE 7 (MEDIUM) — `fetchAccountInfo` Called Inside Provider Body (Anti-pattern)

**File:** `lib/features/account/application/account_notifier.dart` lines 64–74

Triggering an async `Future` inside a Riverpod `StateNotifierProvider` factory body is an anti-pattern that can cause `setState during build` errors and makes the provider untestable. The hardcoded fallback `userId = 3` is also a smell.

---

### ISSUE 8 (MEDIUM) — `AppLifecycleService` Created Inside Provider — Memory Leak

**File:** `lib/features/authentication/application/auth_notifier.dart` lines 386–387

A new `AppLifecycleService` is created every time `authNotifierProvider` rebuilds. It is not returned from the provider and cannot be disposed, likely leaving a permanently registered `WidgetsBindingObserver`.

---

### ISSUE 9 (MEDIUM) — `propertyId` Fallback Silently Masks Identity

**File:** `lib/features/report/application/providers/report_providers.dart` lines 54–61

Users with `propertyId == 0` silently receive data for hardcoded property `15`. No error is surfaced.

---

## 5. Missing Functionality

| Feature | Gap | Priority |
|---|---|---|
| Bookings | No feature folder, domain, pages, or registered routes | Critical |
| Food Orders | No feature folder. Route `/food-orders` referenced but unregistered | Critical |
| Dashboard real API | No `DashboardRepository`; all data is `const` | Critical |
| Housekeeping | Route `/housekeeping` referenced but unregistered | High |
| Maintenance Tickets | Route `/tickets` referenced but unregistered | High |
| Profile edit save | `EditProfilePage` UI exists but save-to-API not wired | High |
| Settings persistence | Lost on every restart | High |
| Biometric toggle wiring | Settings toggle disconnected from AuthNotifier | High |
| Inventory | Route `/inventory` referenced but unregistered | Medium |
| Notifications | Feature entirely absent | Medium |
| Subscription enforcement | `subscriptionStatus`/`subscriptionExpiry` never checked in router | Medium |
| Widget and integration tests | Directories exist but appear empty | Medium |
| Global error handler | No `FlutterError.onError` in `main.dart` | Medium |
| Login OR section | "OR" divider rendered with nothing below it | Low |

---

## 6. Prioritised Development Roadmap

### Phase 1 — Bug Fixes (~1–2 days)

| # | Task | Files |
|---|---|---|
| P1-1 | Fix `/reports/financial` broken route | `dashboard_page.dart` L522, `dashboard_notifier.dart` L240 |
| P1-2 | Verify refresh token from API; fix DTO + `saveRefreshToken()` | `login_response_dto.dart`, `auth_repository_impl.dart` L54 |
| P1-3 | Connect biometric Settings toggle to `AuthNotifier` | `settings_notifier.dart` |
| P1-4 | Persist settings via SharedPreferences | `settings_notifier.dart` |
| P1-5 | Fix `AppLifecycleService` memory leak | `auth_notifier.dart` L386–387 |
| P1-6 | Move `fetchAccountInfo` out of provider body | `account_notifier.dart` |

### Phase 2 — Core Missing API (~1–2 weeks)

| # | Task |
|---|---|
| P2-1 | Dashboard real API: create `IDashboardRemoteDataSource`, `DashboardRepository`, wire KPI/traffic/actions |
| P2-2 | Profile edit save: implement `updateProfile` in `AccountRepository` |
| P2-3 | Bookings feature: full domain + infrastructure + application + presentation |
| P2-4 | Notification bell: route to a notifications list or bottom sheet |

### Phase 3 — Feature Completion (~2–4 weeks)

| # | Task |
|---|---|
| P3-1 | Food Orders feature |
| P3-2 | Housekeeping feature |
| P3-3 | Maintenance Tickets feature |
| P3-4 | Inventory feature |
| P3-5 | Subscription expiry enforcement in GoRouter redirect |

### Phase 4 — Production Quality

| # | Task |
|---|---|
| P4-1 | Widget tests for auth pages |
| P4-2 | Widget and integration tests for dashboard |
| P4-3 | Global error handler in `main.dart` |
| P4-4 | End-to-end PDF export test |
| P4-5 | Complete Login "OR" section with biometric sign-in button |

---

## 7. Exact First Task

### Fix the Broken `/reports/financial` Route Crash

**Why first:** This is a crash-level bug visible to every authenticated user on the dashboard's main screen. It requires zero API work and takes under 10 minutes.

**Affected files:**
- `lib/features/dashboard/presentation/pages/dashboard_page.dart` — line 522
- `lib/features/dashboard/application/dashboard_notifier.dart` — line 240

**Change:**

In `dashboard_page.dart` `_handleActionNeeded()`:
```dart
// BEFORE:
context.push('/reports/financial');
// AFTER:
context.push('/reports');
```

In `dashboard_notifier.dart` `actionNeededItems` (Financial Reports item):
```dart
// BEFORE:
routeName: '/reports/financial',
// AFTER:
routeName: '/reports',
```

**Verification:**
1. Run the app and log in.
2. Scroll to "Action Needed" on the dashboard.
3. Tap "Financial Reports".
4. Verify navigation to `/reports` (Report Hub) without an exception.
5. Press back and confirm return to dashboard.

---

## 8. Investigation Limitations

- **API contract not tested directly.** The live backend was not called during analysis. All endpoint path assumptions are inferred from datasource code.
- **No compile or static analysis run.** `flutter analyze` was not executed. Additional compile errors may exist in uninspected widget subtrees.
- **Asset files not verified.** Referenced `AssetConstants` paths were not checked against physical files in the `assets/` directory.
- **Platform configs not inspected.** Android/iOS manifest entries for `local_auth` and `flutter_secure_storage` were not verified.
- **Report data rendering not end-to-end tested.** Report pages are wired but their rendering with live API data is unconfirmed.

---

## 9. Top 3 Findings

| Rank | Finding | Severity |
|---|---|---|
| 1 | **Refresh token stored as a copy of the access token** — will break silent re-auth on cold start if the backend uses separate token types | Critical |
| 2 | **`/reports/financial` route does not exist** — runtime crash for all users tapping "Financial Reports" on the dashboard | Critical |
| 3 | **Dashboard is 100% hardcoded mock data** — no API integration exists for KPIs, traffic, or action items, making the dashboard non-functional as a real admin tool | Core Gap |

