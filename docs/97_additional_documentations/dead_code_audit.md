# Dead code audit — nonna_app

**Audit date:** 2026-09-19 (second pass, post-remediation)  
**Cleanup completed:** 2026-09-19 (hygiene + realtime + deprecated theme API + Flutter Drive driver)  
**Scope:** `lib/`, `test/`, `integration_test/`  
**Out of scope:** Supabase SQL/edge functions, `discovery/` archive tree, sibling repos under `Git_Repos/`

---

## Executive summary

| Check | Result |
|--------|--------|
| `lib/` files (excl. `flutter_gen/`) | **206** |
| Unreachable from `main.dart` | **1** — `flutter_test_detect_io.dart` (conditional export; **keep**) |
| `TileFactory` vs tile widgets | **18 / 18** |
| `dart analyze` unused-import / unused-element warnings (lib + test + integration_test) | **0** |

**Re-run:** `python3 scripts/find_unreferenced_lib_dart.py`

---

## Completed cleanup (2026-09-19)

| Action | Details |
|--------|---------|
| Analyzer hygiene | Removed unused imports in 6 integration tests + 2 unit tests; removed unused `key` on `_EnhancedListTile` |
| `AppTheme.getLightTheme` | Removed deprecated alias (no callers) |
| `RealtimeService` | Removed `subscribeToActivityEvents` and `_handleDisconnection`; `SupabaseTables.activityEvents` kept (live DB table) |
| Flutter Drive | Deleted `test_driver/fd_integration_driver.dart`; updated `FLUTTER_DRIVE_E2E_SCENARIOS.md` to `flutter test` only |
| Mocks | Regenerated `mock_services.mocks.dart` via build_runner |

---

## Methodology

1. BFS from `lib/main.dart` ([`scripts/find_unreferenced_lib_dart.py`](../../scripts/find_unreferenced_lib_dart.py))
2. `dart analyze lib test integration_test`
3. Call-site grep for APIs with zero production callers

---

## Severity legend

| Code | Meaning |
|------|---------|
| **A** | Not reachable from `main.dart` in `lib/` |
| **B** | Deprecated API |
| **C** | Test / harness only |
| **D** | Stale docs |
| **M** | Reachable file with unused methods |

---

## `lib/` status

### Keep — conditional export

| Path | Note |
|------|------|
| [`flutter_test_detect_io.dart`](../../lib/core/themes/flutter_test_detect_io.dart) | Loaded via conditional `export` from `flutter_test_detect.dart` |

### Intentional legacy (not dead)

- `/login`, `/signup`, onboarding vs legacy auth routes
- `DeepLinkService` legacy URL formats
- `isOnboardingCompleted` in local storage (coordinator + route guards)

### Live checks

- **Tiles:** `tile_header` / `tile_icons` + 18 factory cases
- **DI / init:** `providers.dart`, `app_initialization_service.dart`

---

## Test & integration harness (validation pass 2026-09-19)

### Required — wired to scripts or checklists

| Asset | Why keep |
|-------|----------|
| `integration_test/fd_00`–`fd_05`, `fd_scenario_utils` | `scripts/qa_run_automation_gates.sh` |
| `onboarding_owner_flow_test` | QA gates + manual checklist §2 |
| `ops_device_signoff`, `onboarding_e2e_signoff`, `ops_supabase_test_support` | `scripts/ops_emulator_signoff.sh` (+ gates when `.env` has service role) |
| `qa_manual_section_01_test` | `full_emulator_manual_qa_checklist.md` §1; `qa_manual_section_01_watch.sh` |
| `test_helper.dart`, `helpers/onboarding_integration_helpers.dart` | Shared by integration tests |
| `test/` (~150 files) | `make test`, `make test-all` (`automated_tests/run_tests_and_update.py`) |
| `test/features/onboarding/integration/*` | Fast unit coverage for invite/deep-link helpers (duplicates removed from `onboarding_owner_flow_test`) |
| `supabase/tests/**`, `supabase/functions/*.test.ts` | DB RLS + edge functions (optional `supabase test db` / Deno) |
| `scripts/create_test_users.py` | Seeding, not a runner |

### Removed — redundant, orphan, or non-tests

| Category | Files |
|----------|--------|
| Integration aggregators / legacy smokes | `fd_app_test`, `app_test`, `*_integration_test.dart` (8), `verify_login_test` |
| Ad-hoc device tests (not in gates/checklists) | `third_party_connectivity_test`, `first_moment_chip_latency_test` |
| Placeholder unit suite | `test/project_initialization_test.dart` |
| Orphan unit tests (targets deleted `lib/`) | `signup_screen_test`, `edit_baby_profile_screen_test`, `invite_followers_screen_test`, `registry_screen_provider_test`, `registry_filter_bar_test`, `test/tiles/core/**` (4 files — `tile_config` / `tile_visibility` providers removed) |
| Shell wrappers superseded by Makefile | `run_tests.sh`, `run_all_tests.sh`, `automated_tests/run_tests.sh` |
| Committed artifacts | `flutter_test_results.txt`, `flutter_analyze_results.txt` |

### Overlap (intentional — do not delete)

| Tests | Note |
|-------|------|
| `onboarding_owner_flow` vs `onboarding_e2e_signoff` | Smoke (carousel) vs full owner/follower/co-owner with Supabase admin |
| `fd_00` login vs `test_helper.startAppAndLogin` | Same account; fd suite is structured E2E matrix |
| `ops_device_signoff` in both OPS script and QA gates | Same files when service role present |

### Not removed (reviewed)

| Asset | Note |
|-------|------|
| `automated_tests/` Python runners + markdown | Still used by `make test-all` / `test-quick` |
| `FLUTTER_DRIVE_E2E_SCENARIOS.md` | Scenario catalog for `fd_*` |
| `qa_emulator_preflight.sh` | Preflight only |

**Note:** `flutter test` may still report **runtime failures** in remaining widget tests (stale expectations vs current UI). Those are failing tests, not extra harness files — fix or delete per file after triage.

**CI:** GitHub Actions, pre-commit, Makefile `test-integration*` removed Sept 2026.

---

## Optional follow-up

1. Refresh stale docs (`Services_Review_Report.md`, onboarding plan file paths for removed modules).

---

## Prior bulk remediation (same day)

Removed ~66 unreachable `lib/` files and ~45 paired tests (orphan screens, unwired services, `CacheManager`, network endpoints scaffold, unused utils/widgets, dark theme APIs). See git history for file list.

---

## Appendix: unreachable list

```
core/themes/flutter_test_detect_io.dart   ← conditional export only
```
