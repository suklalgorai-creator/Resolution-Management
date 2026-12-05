# Resolution Assistant — Full App Roadmap (UI Batches + Post-MVP Phases)

**Date:** 2026-12-04  
**Status:** Living Product Roadmap (approved additions beyond MVP)

---

## 1. Completed Foundation & Stitch UI Batches
- **Core Domain & Persistence (Phases 1–5.5):** Offline-first Flutter + Riverpod + GoRouter + Drift/SQLite (`schemaVersion => 4`), Resolutions, Habits, Daily Accountability, Rollover & Historical Correction.
- **Batch 1 & 1.1:** Design Foundation (`Liquid Glass`, `#0B0F10` / `#F8F6F4`, `Manrope` + `Inter` bundled `.ttf` fonts).
- **Batch 2:** 5-Tab Primary Navigation (`Home`, `Goals`, `Today` default, `Progress`, `Profile`) & Home Dashboard.
- **Batch 3 & 3.1:** Today Dashboard & Task Execution / Historical Correction sheets.
- **Batch 4:** Goals (`Resolutions | Habits`), Goal Detail, Create/Edit Goal, and scoped Habit management.

---

## 2. Remaining Stitch UI Batches (Pre-Phase 6)
- **Batch 5:** Progress Analytics UI
- **Batch 6:** Profile & Settings UI
- **Batch 7:** Onboarding UI

---

## 3. Full App Post-MVP Phases

### Phase 6 — Notification, Alarm & Execution Suite
1. **In-App Alarm Engine (No External Alarm App Needed):**
   - Per-Goal / Per-Habit alert mode alongside `preferredTimeMinutes` (e.g., 5:00 / 6:00 / 7:00 AM): `Off` | `Gentle Reminder` | `Full Alarm`.
   - Native Android exact-time alarm (`AlarmManager`), full-screen wake-up ring UI, custom sound/vibration, **Snooze**, and direct **"Start Task"** / **"Dismiss"** actions.
   - Automatic lifecycle sync: pausing or archiving a Resolution/Habit cancels scheduled alarms; resuming reschedules them cleanly.
2. **Built-in Focus / Pomodoro Timer + Ambient Sounds:**
   - In-session countdown timer (`25 / 45 / 60 min` or custom) on task execution with optional ambient focus audio (rain, white noise).
3. **Smart Morning / Evening Routine Briefing:**
   - Clean **"Today's Plan"** card shown upon morning alarm dismissal (top priorities + expected duration).

### Phase 7 — Extended Habits, Security & Convenience
4. **Extended Habits Capabilities:**
   - Optional Habit-to-Resolution linking (`resolutionId`) and `Flexible Weekly` habits (`weeklyTargetCount`).
5. **Vacation / Sick-Day Mode (Streak Protection):**
   - Global 1-tap pause / grace-day mode to safely pause all active daily tasks and alarms during travel or illness.
6. **Android Home Screen Widgets:**
   - Glanceable Today's Tasks and 1-tap quick check-off widget on the Android home screen.
7. **Data Security & Portability:**
   - Local encrypted SQLite storage (`SQLCipher`) and personal history export (`JSON` / `CSV`).
8. **Resolution Historical Correction Policy (`P2-1`):**
   - Controlled historical correction support for resolutions.

### Phase 8 — Intelligence & Cloud Sync
9. **Quick Voice / Natural-Language Goal Setup:**
   - Parse phrases like *"Roz subah 6 baje 30 min running"* into a pre-filled Habit/Resolution + 6:00 AM Alarm.
10. **Weekly AI / Smart Review:**
    - Automated consistency trends, best time-of-day insights, and smart alarm-time adjustment suggestions (e.g., shifting repeatedly snoozed 6:00 AM alarms to 6:30 AM).
11. **Cloud Sync (Optional / Opt-in):**
    - Multi-device sync and backup (e.g., Supabase) preserving offline-first guarantees.
