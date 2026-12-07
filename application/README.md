# CS331 Section 101 — Group 20 application

PHP + PostgreSQL application using the normalized project database.

## Update your working installation

Stop the previous PHP server with Control+C. Extract this ZIP into a new folder and open that folder in Terminal. Copy config.local.php from the previous folder if you created one. Keep Postgres.app running.

    php -S localhost:8001 -t public

Open http://localhost:8001. If that port is occupied, stop the older server or choose another port. Do not rerun setup for an existing database. No database migration is required.

## First installation only

Requires PHP with pdo_pgsql and a running PostgreSQL server. Default connection: localhost:5432, database cs331_group20_phase3, current macOS username, blank password. If needed copy config.example.php to config.local.php and adjust it.

    php tools/setup.php
    php -S localhost:8001 -t public

Setup refuses to overwrite existing tables.

## Interface

Booking system:
- Flights: search by route.
- Passengers: add a passenger and update contact information.
- Bookings: create tickets, change seats, delete unreferenced tickets, and filter by passenger.
Successful booking-system writes are committed. Invalid changes roll back.

Database details:
- Tables: interactive live viewer for all 11 normalized tables.
- Available operations: a reference list of supported booking-system actions.
- Queries: a reference list of the four Phase II English questions and their SQL, with no execution controls or live results.
- Constraints: a reference list explaining the implemented schema and trigger rules, with no test controls.

The temporary-record operation demonstrations and deliberate constraint tests have been removed. Database constraints remain installed and continue to protect booking-system changes.

## Report handoff

The final report and normalization analysis remain separate deliverables. Phase III asks for at least ten English/SQL queries in the report. The four original queries are in app/reports.php; six supplementary queries are in sql/additional_report_queries.sql for the report author to review, execute, and capture. Listing SQL in Database details does not replace required execution screenshots.

## Verification

    php tests/integration.php

This performs 15 read-only checks: four saved queries and all 11 tables.
