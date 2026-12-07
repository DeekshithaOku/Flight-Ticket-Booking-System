# Application implementation

The application uses PHP, PDO, HTML/CSS, and PostgreSQL, with the normalized project database. Aircraft_Model stores the model/manufacturer relationship and Aircraft.Model references it.

Booking system supports flight searches, passenger registration/contact updates, ticket creation, seat changes, and ticket deletion. Successful changes commit. Invalid changes roll back; database constraints enforce integrity. Referenced tickets cannot be deleted while payment/change records remain.

Database details provides an interactive table viewer and reference lists of available operations, the four original Phase II English questions with SQL, and implemented constraints. The lists do not execute test changes or query demonstrations.

The final report must still include normalization, corrected earlier components, and required execution screenshots. The ten-query report requirement needs the four original queries plus six additional queries; candidate statements are in sql/additional_report_queries.sql for review and execution.

This is a local course application without authentication or real payment processing.
