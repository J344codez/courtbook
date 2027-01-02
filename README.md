# CourtBook

Court booking for a small sports facility. Renters book court time online; the manager sees the schedule, bookings and revenue in one place.

> Status: Milestone 1 done (app runs and connects to PostgreSQL). Building the booking API next. Live demo link goes here once deployed.

## The problem

At a small sports complex, renters book courts by phone, text or walk-in. The schedule lives in a notebook or a spreadsheet, so double-bookings happen, renters can't see what's free, and the manager has no easy view of how busy each court is or what it earned this week.

## Who uses it

| User | Needs |
| --- | --- |
| Renter | See open slots for the week, book one, see and cancel their own bookings |
| Manager | See every booking by court and day, cancel any booking, see usage and revenue |

## MVP scope

In:
- One facility with 2 courts, open 7:00–23:00 (16 one-hour slots per court per day)
- Peak and evening pricing: $240/hour, or $200/hour for slots starting at 21:00 or later
- One-hour slots, booked on the hour
- Renter: sign up, log in, view the week, book, cancel own booking
- Manager: view all bookings, cancel any booking, weekly report (bookings and revenue per court, busiest hours)
- **No double-booking**: enforced by the database, not just the UI

Out (until the MVP is live):
- Online payments, email/SMS notifications, recurring bookings, waitlists, multiple facilities, mobile app

## Data model

```
Court        (id, name, active)
PricingRule  (id, start_hour, end_hour, rate_cents)     e.g. 7–21 → 24000, 21–23 → 20000
AppUser      (id, name, email, role [RENTER | MANAGER], created_at)
Booking      (id, court_id -> Court, user_id -> AppUser, start_time, end_time,
              status [BOOKED | CANCELLED], price_cents, created_at)
```

Booking rules:
1. `start_time` is on the hour and `end_time = start_time + 1 hour` (enforced by CHECK constraints).
2. The slot is inside opening hours (7:00–23:00) and not in the past (checked in the service layer).
3. Only one active booking per court per start time:
   `UNIQUE (court_id, start_time) WHERE status = 'BOOKED'` (a partial unique index in PostgreSQL).
   If two people book the same slot at the same moment, the database rejects the second insert, and the API returns `409 Conflict`.
4. The price comes from the pricing rule that covers the slot's start hour, and is saved as `price_cents` on the booking. Changing prices later never rewrites what past renters paid.

Times are stored as the facility's local time. The schema lives in Flyway migrations under `src/main/resources/db/migration`.

## API

| Method | Path | Who | What |
| --- | --- | --- | --- |
| POST | `/api/auth/register` | anyone | Create a renter account |
| POST | `/api/auth/login` | anyone | Log in |
| GET | `/api/courts` | anyone | List active courts |
| GET | `/api/availability?date=2026-12-01` | anyone | Open and taken slots per court for a day |
| POST | `/api/bookings` | renter | Book `{courtId, startTime}` → 201, or 409 if taken |
| GET | `/api/bookings/me` | renter | My upcoming bookings |
| DELETE | `/api/bookings/{id}` | owner or manager | Cancel (sets status to CANCELLED) |
| GET | `/api/admin/bookings?from=&to=` | manager | All bookings in a range |
| GET | `/api/admin/reports/weekly?week=2026-12-07` | manager | Bookings, revenue and usage % per court; busiest hours |

Errors return JSON: `{ "error": "SLOT_TAKEN", "message": "Court 2 is already booked at 18:00" }`.

## Tech stack

- **Backend:** Java, Spring Boot (Web, Data JPA, Validation), Flyway for database migrations
- **Database:** PostgreSQL
- **Frontend:** React
- **Tests:** JUnit 5, Spring Boot Test
- **CI:** GitHub Actions (run tests on every push)
- **Hosting:** free tier on a platform such as Render or Railway (decided at Milestone 4)

## Milestones

| # | Target | Ships |
| --- | --- | --- |
| 1 | Dec 29, done | This README; Spring Boot app starts and connects to PostgreSQL |
| 2 | Jan 10 | Courts and bookings API, double-booking blocked, unit tests for booking rules |
| 3 | Jan 24 | React week view, book and cancel, loading and error states |
| 4 | Feb 7 | Deployed, login, manager view and weekly report |
| 5 | Feb 14 | CI, screenshots, demo GIF |

## Running locally

Requirements: Java 21 and PostgreSQL.

1. Create the database:
   ```bash
   psql -U postgres -c "CREATE DATABASE courtbook;"
   ```
2. Set environment variables for the connection:
   ```bash
   DB_URL=jdbc:postgresql://localhost:5432/courtbook   # optional; this is the default
   DB_PASSWORD=your_postgres_password
   ```
3. Start the app:
   ```bash
   ./mvnw spring-boot:run        # macOS / Linux
   .\mvnw.cmd spring-boot:run     # Windows
   ```
4. The API runs at `http://localhost:8080`. Flyway creates the tables on startup.

## What I'd do next

_Filled in as the project grows: waitlist, recurring bookings, payments._