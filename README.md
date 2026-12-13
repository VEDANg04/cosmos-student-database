# COSMOS Student Database

A MySQL database for **COSMOS**, the official forum of the Computer Science and Engineering department at YCCE, Nagpur. It stores students, event registrations (solo and team), payment verification and student achievements.

COSMOS collected this information through separate Google Forms, one response sheet per event. The same student was typed in again for every event, team members were spread across repeated columns, and building reports meant copying data between sheets by hand. This project replaces those sheets with one normalized relational database.

> All data in this repository is fictional. No real student information is included.

## Database design

```mermaid
erDiagram
    COLLEGES ||--o{ PARTICIPANTS : has
    PARTICIPANTS ||--o{ REGISTRATIONS : "registers solo"
    PARTICIPANTS ||--o{ TEAM_MEMBERS : "plays in"
    PARTICIPANTS ||--o{ ACHIEVEMENTS : earns
    EVENTS ||--o{ TEAMS : has
    EVENTS ||--o{ REGISTRATIONS : receives
    TEAMS ||--|{ TEAM_MEMBERS : contains
    TEAMS ||--o| REGISTRATIONS : "registers as team"

    COLLEGES {
        int college_id PK
        varchar name
        varchar city
    }
    PARTICIPANTS {
        int participant_id PK
        varchar full_name
        varchar email UK
        char mobile_no UK
        int college_id FK
        char registration_no UK
        varchar branch
        tinyint year_of_study
        char section
        varchar roll_no
    }
    EVENTS {
        int event_id PK
        varchar event_name UK
        enum category
        enum event_type
        tinyint max_team_size
        decimal entry_fee
        date event_date
    }
    TEAMS {
        int team_id PK
        int event_id FK
        varchar team_name
        varchar city
    }
    TEAM_MEMBERS {
        int team_id PK, FK
        int participant_id PK, FK
        enum member_role
        varchar in_game_uid
    }
    REGISTRATIONS {
        int registration_id PK
        int event_id FK
        int participant_id FK
        int team_id FK
        timestamp registered_at
        varchar payment_proof_url
        enum payment_status
    }
    ACHIEVEMENTS {
        int achievement_id PK
        int participant_id FK
        varchar event_name
        enum result
        tinyint winner_rank
        varchar certificate_url
    }
```

### Design decisions

- **Each person is stored once.** In the sheets, a student who joined three events appeared three times. Here `participants` holds one row per person, and events refer to it by ID.
- **Team members are in their own table.** The team-event form had fixed columns for Player 2, Player 3, ... Player 5. The `team_members` table supports any team size, stores each player's role (leader, player, substitute) and in-game ID, and links to the same participant records.
- **One registrations table for solo and team events.** A `CHECK` constraint makes sure each registration belongs to exactly one participant *or* one team, never both or neither.
- **Rules are enforced by the database, not by hand.** Constraints reject invalid mobile numbers, a year of study outside 1-4, duplicate registrations for the same event, team sizes that don't match the event type, and a winner rank on a participation-only record.
- **Academic fields are optional.** Gaming tournaments also accept players from other colleges and cities, who don't have a YCCE registration number, branch or section.
- **Payment tracking.** Every paid registration stores the proof link and a status (`pending`, `verified`, `rejected`) so organizers can work through unverified payments.

## Files

| File | Contents |
|---|---|
| `schema.sql` | Creates the `cosmos_db` database: 7 tables, keys, constraints and indexes |
| `sample_data.sql` | Fictional colleges, students, events, teams, registrations and achievements |
| `queries.sql` | CRUD operations (including a transaction for team registration) and 6 reports |

## Reports included

1. Registrations, verified and pending payments, and fees collected per event
2. Payments waiting for verification, oldest first
3. YCCE winners grouped by year, for the department achievement report
4. Most active students (events joined and achievements)
5. Colleges sending the most participants
6. Teams that still have open slots

## How to run

Requires MySQL 8.0.16 or later (for `CHECK` constraints). Also tested on MariaDB 10.

```sh
mysql -u root -p < schema.sql
mysql -u root -p < sample_data.sql
mysql -u root -p --table < queries.sql
```

`schema.sql` drops and recreates `cosmos_db`, so the scripts can be run again from a clean state.

## SQL concepts used

Primary and foreign keys, composite keys, `UNIQUE` and `CHECK` constraints, `ENUM` types, `ON DELETE CASCADE`, indexes, inner and left joins, `UNION ALL`, `GROUP BY` with `HAVING`, conditional aggregation, correlated subqueries and transactions.

## Author

Vedang Kimmatkar, Co-Head, Database Team, COSMOS (YCCE)
