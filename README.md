# Dormitory Maintenance Database

This MySQL project tracks dormitory maintenance requests from the
initial report through technician assignment and resolution.

## Project file

- [`dormitory_maintenance.sql`](dormitory_maintenance.sql) contains the
database setup, fictional sample data, and demonstration queries.
- [`verify_database.sql`](verify_database.sql) checks the table list, the completed repair,
  and the performance index.

## How to run

Open the SQL script in MySQL Workbench and run the sections in order
on a fresh project database.

The demonstration follows a broken ceiling light in Building A, Room 204,
through three statuses: Open, In Progress, and Resolved.

## Performance test

The script compares the same unfinished-requests query before and after
adding an index on `room_id` and `status`. MySQL's estimated rows examined
decreased from 1,001 to 11.

## Group Information

**Group number:** 2

**Group members**
- Hiba Tenbih     StudentId: 202453080011
- Hasna Imili     StudentId: 202453080004
