-- =====================================================================
-- COSMOS Student Database (CSE Department Forum, YCCE)
-- Schema for MySQL 8.0+
--
-- Replaces the Google Form response sheets used for event registrations
-- and achievement records with one normalized relational database.
-- =====================================================================

DROP DATABASE IF EXISTS cosmos_db;
CREATE DATABASE cosmos_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cosmos_db;

-- ---------------------------------------------------------------------
-- Colleges: participants come from YCCE and from other colleges/cities
-- ---------------------------------------------------------------------
CREATE TABLE colleges (
    college_id   INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(150) NOT NULL,
    city         VARCHAR(80)  NOT NULL,
    CONSTRAINT uq_college UNIQUE (name, city)
);

-- ---------------------------------------------------------------------
-- Participants: one row per person, stored once and reused everywhere
-- Academic fields are optional because external participants
-- (e.g. gaming tournaments) do not always provide them.
-- ---------------------------------------------------------------------
CREATE TABLE participants (
    participant_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name        VARCHAR(100) NOT NULL,
    email            VARCHAR(120) UNIQUE,
    mobile_no        CHAR(10)     NOT NULL,
    college_id       INT          NOT NULL,
    registration_no  CHAR(8)      UNIQUE,          -- college registration number
    branch           VARCHAR(60),
    year_of_study    TINYINT,                      -- 1 to 4
    section          CHAR(1),
    roll_no          VARCHAR(10),                  -- e.g. A-42
    created_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_mobile UNIQUE (mobile_no),
    CONSTRAINT chk_mobile CHECK (mobile_no REGEXP '^[6-9][0-9]{9}$'),
    CONSTRAINT chk_year   CHECK (year_of_study BETWEEN 1 AND 4),
    CONSTRAINT fk_participant_college FOREIGN KEY (college_id)
        REFERENCES colleges (college_id)
);

-- ---------------------------------------------------------------------
-- Events organized by COSMOS (solo or team based)
-- ---------------------------------------------------------------------
CREATE TABLE events (
    event_id        INT AUTO_INCREMENT PRIMARY KEY,
    event_name      VARCHAR(120) NOT NULL UNIQUE,
    category        ENUM('technical', 'esports', 'cultural', 'workshop') NOT NULL,
    event_type      ENUM('solo', 'team') NOT NULL,
    max_team_size   TINYINT      NOT NULL DEFAULT 1,
    entry_fee       DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    event_date      DATE,
    CONSTRAINT chk_team_size CHECK (
        (event_type = 'solo' AND max_team_size = 1) OR
        (event_type = 'team' AND max_team_size BETWEEN 2 AND 10)
    )
);

-- ---------------------------------------------------------------------
-- Teams for team events (e.g. 4 players + 1 substitute)
-- ---------------------------------------------------------------------
CREATE TABLE teams (
    team_id     INT AUTO_INCREMENT PRIMARY KEY,
    event_id    INT          NOT NULL,
    team_name   VARCHAR(80)  NOT NULL,
    city        VARCHAR(80),
    CONSTRAINT uq_team_per_event UNIQUE (event_id, team_name),
    CONSTRAINT fk_team_event FOREIGN KEY (event_id)
        REFERENCES events (event_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- Team members (many-to-many between teams and participants)
-- ---------------------------------------------------------------------
CREATE TABLE team_members (
    team_id         INT NOT NULL,
    participant_id  INT NOT NULL,
    member_role     ENUM('leader', 'player', 'substitute') NOT NULL DEFAULT 'player',
    in_game_uid     VARCHAR(30),
    PRIMARY KEY (team_id, participant_id),
    CONSTRAINT fk_member_team FOREIGN KEY (team_id)
        REFERENCES teams (team_id) ON DELETE CASCADE,
    CONSTRAINT fk_member_participant FOREIGN KEY (participant_id)
        REFERENCES participants (participant_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- Registrations: exactly one of participant_id (solo) or team_id (team)
-- ---------------------------------------------------------------------
CREATE TABLE registrations (
    registration_id    INT AUTO_INCREMENT PRIMARY KEY,
    event_id           INT          NOT NULL,
    participant_id     INT,
    team_id            INT,
    registered_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_proof_url  VARCHAR(255),
    payment_status     ENUM('pending', 'verified', 'rejected') NOT NULL DEFAULT 'pending',
    CONSTRAINT chk_solo_or_team CHECK (
        (participant_id IS NOT NULL AND team_id IS NULL) OR
        (participant_id IS NULL AND team_id IS NOT NULL)
    ),
    CONSTRAINT uq_solo_registration UNIQUE (event_id, participant_id),
    CONSTRAINT uq_team_registration UNIQUE (event_id, team_id),
    CONSTRAINT fk_reg_event FOREIGN KEY (event_id)
        REFERENCES events (event_id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_participant FOREIGN KEY (participant_id)
        REFERENCES participants (participant_id) ON DELETE CASCADE,
    CONSTRAINT fk_reg_team FOREIGN KEY (team_id)
        REFERENCES teams (team_id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- Achievements submitted by students (winners and participants)
-- event_name is free text because achievements can come from
-- events outside COSMOS (other colleges, hackathons, etc.)
-- ---------------------------------------------------------------------
CREATE TABLE achievements (
    achievement_id   INT AUTO_INCREMENT PRIMARY KEY,
    participant_id   INT          NOT NULL,
    event_name       VARCHAR(150) NOT NULL,
    result           ENUM('winner', 'participant') NOT NULL,
    winner_rank      TINYINT,                      -- 1, 2, 3 ... only for winners
    certificate_url  VARCHAR(255),
    submitted_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_rank CHECK (
        (result = 'winner' AND winner_rank >= 1) OR
        (result = 'participant' AND winner_rank IS NULL)
    ),
    CONSTRAINT fk_achievement_participant FOREIGN KEY (participant_id)
        REFERENCES participants (participant_id) ON DELETE CASCADE
);

-- Indexes for the most common lookups
CREATE INDEX idx_participant_branch_year ON participants (branch, year_of_study);
CREATE INDEX idx_registration_status     ON registrations (payment_status);
CREATE INDEX idx_achievement_result      ON achievements (result, winner_rank);
