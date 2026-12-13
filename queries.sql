-- =====================================================================
-- CRUD operations and reports
-- =====================================================================
USE cosmos_db;

-- =========================== CREATE ==================================

-- Add a new student
INSERT INTO participants
    (full_name, email, mobile_no, college_id, registration_no, branch, year_of_study, section, roll_no)
VALUES
    ('Nikhil Pawar', 'nikhil.pawar@example.com', '9000000013', 1, '24010013', 'CSE', 1, 'A', 'A-05');

-- Register an existing participant for a solo event
INSERT INTO registrations (event_id, participant_id, payment_proof_url)
VALUES (1, 13, 'https://drive.example.com/proof/fifa-004');

-- Register a team in one transaction: either everything is saved or nothing is
START TRANSACTION;
    INSERT INTO teams (event_id, team_name, city) VALUES (2, 'Pixel Pirates', 'Nagpur');
    SET @team_id = LAST_INSERT_ID();
    INSERT INTO team_members (team_id, participant_id, member_role, in_game_uid) VALUES
        (@team_id, 11, 'leader', '5100000021'),
        (@team_id, 13, 'player', '5100000022'),
        (@team_id, 2,  'player', '5100000023'),
        (@team_id, 6,  'player', '5100000024');
    INSERT INTO registrations (event_id, team_id, payment_proof_url)
    VALUES (2, @team_id, 'https://drive.example.com/proof/squad-003');
COMMIT;

-- Record an achievement
INSERT INTO achievements (participant_id, event_name, result, winner_rank, certificate_url)
VALUES (13, 'FIFA 23 PS5 Showdown', 'participant', NULL, 'https://drive.example.com/cert/nikhil-pawar');

-- ============================ READ ===================================

-- Find a student by roll number and section
SELECT participant_id, full_name, branch, year_of_study, section, roll_no
FROM participants
WHERE roll_no = 'A-12' AND year_of_study = 3;

-- All participants of an event (solo and team members together)
SELECT e.event_name, p.full_name, c.name AS college, 'solo' AS entry
FROM registrations r
JOIN events e       ON e.event_id = r.event_id
JOIN participants p ON p.participant_id = r.participant_id
JOIN colleges c     ON c.college_id = p.college_id
WHERE e.event_name = 'FIFA 23 PS5 Showdown'
UNION ALL
SELECT e.event_name, p.full_name, c.name, CONCAT('team: ', t.team_name)
FROM registrations r
JOIN events e        ON e.event_id = r.event_id
JOIN teams t         ON t.team_id = r.team_id
JOIN team_members tm ON tm.team_id = t.team_id
JOIN participants p  ON p.participant_id = tm.participant_id
JOIN colleges c      ON c.college_id = p.college_id
WHERE e.event_name = 'FIFA 23 PS5 Showdown';

-- Team roster with leader first
SELECT t.team_name, p.full_name, tm.member_role, tm.in_game_uid
FROM teams t
JOIN team_members tm ON tm.team_id = t.team_id
JOIN participants p  ON p.participant_id = tm.participant_id
WHERE t.team_name = 'Night Owls'
ORDER BY FIELD(tm.member_role, 'leader', 'player', 'substitute'), p.full_name;

-- =========================== UPDATE ==================================

-- Verify a payment after checking the screenshot
UPDATE registrations
SET payment_status = 'verified'
WHERE registration_id = 3;

-- Promote all students by one year at the start of a new academic year
UPDATE participants
SET year_of_study = year_of_study + 1
WHERE college_id = 1 AND year_of_study < 4;

-- Correct a student's contact details
UPDATE participants
SET mobile_no = '9000000099', email = 'diya.p@example.com'
WHERE participant_id = 2;

-- =========================== DELETE ==================================

-- Cancel a solo registration
DELETE FROM registrations
WHERE event_id = 1 AND participant_id = 13;

-- Remove rejected registrations older than 30 days
DELETE FROM registrations
WHERE payment_status = 'rejected'
  AND registered_at < NOW() - INTERVAL 30 DAY;

-- =========================== REPORTS =================================

-- 1. Registrations and collected fees per event (verified payments only)
SELECT e.event_name,
       e.event_type,
       COUNT(r.registration_id)                                  AS total_registrations,
       SUM(r.payment_status = 'verified')                        AS verified,
       SUM(r.payment_status = 'pending')                         AS pending,
       SUM(CASE WHEN r.payment_status = 'verified' THEN e.entry_fee ELSE 0 END) AS fees_collected
FROM events e
LEFT JOIN registrations r ON r.event_id = e.event_id
GROUP BY e.event_id, e.event_name, e.event_type
ORDER BY total_registrations DESC;

-- 2. Payments waiting for verification, oldest first
SELECT r.registration_id,
       e.event_name,
       COALESCE(p.full_name, t.team_name) AS registered_as,
       r.registered_at,
       r.payment_proof_url
FROM registrations r
JOIN events e            ON e.event_id = r.event_id
LEFT JOIN participants p ON p.participant_id = r.participant_id
LEFT JOIN teams t        ON t.team_id = r.team_id
WHERE r.payment_status = 'pending'
ORDER BY r.registered_at;

-- 3. Winners from YCCE grouped by year, for the department's achievement report
SELECT p.year_of_study,
       p.full_name,
       a.event_name,
       a.winner_rank
FROM achievements a
JOIN participants p ON p.participant_id = a.participant_id
WHERE a.result = 'winner' AND p.college_id = 1
ORDER BY p.year_of_study, a.winner_rank;

-- 4. Most active students (events joined solo or in a team, plus achievements)
SELECT p.full_name,
       (SELECT COUNT(*) FROM registrations r WHERE r.participant_id = p.participant_id)
     + (SELECT COUNT(*) FROM team_members tm WHERE tm.participant_id = p.participant_id) AS events_joined,
       (SELECT COUNT(*) FROM achievements a  WHERE a.participant_id = p.participant_id) AS achievements
FROM participants p
ORDER BY events_joined DESC, achievements DESC
LIMIT 5;

-- 5. Colleges sending the most participants (counting each person once)
SELECT c.name, c.city, COUNT(DISTINCT p.participant_id) AS participants
FROM colleges c
JOIN participants p ON p.college_id = c.college_id
GROUP BY c.college_id, c.name, c.city
HAVING participants > 0
ORDER BY participants DESC;

-- 6. Teams that are not full yet (fewer members than the event allows)
SELECT t.team_name, e.event_name, COUNT(tm.participant_id) AS members, e.max_team_size
FROM teams t
JOIN events e ON e.event_id = t.event_id
LEFT JOIN team_members tm ON tm.team_id = t.team_id
GROUP BY t.team_id, t.team_name, e.event_name, e.max_team_size
HAVING members < e.max_team_size;
