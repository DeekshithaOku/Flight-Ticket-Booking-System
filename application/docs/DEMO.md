# Presentation walkthrough

1. Start Postgres.app and the PHP server as described in README.md.
2. Booking system → Flights: search EWR to JFK.
3. Passengers: add a passenger with a new ID, then update their contact information.
4. Bookings: create a ticket with a new ID and unused seat, change that seat, then delete that new ticket. These changes save. Seeded tickets with payment/change history cannot be deleted.
5. Database details → Tables: view Flight, Ticket, and Aircraft_Model. Explain keys and the model/manufacturer normalization.
6. Available operations, Queries, Constraints: use the reference lists to explain implemented functionality and database rules. These pages do not run demonstrations.

Know the flow: browser form → PHP → PDO → PostgreSQL → HTML results. Booking forms validate submitted values and use prepared statements; forms have session CSRF tokens. SQL files retain the database definitions. Use a SQL client for additional live query demonstrations requested by the instructor.
