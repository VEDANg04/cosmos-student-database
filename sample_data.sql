-- =====================================================================
-- Sample data (all names, numbers and links are fictional)
-- =====================================================================
USE cosmos_db;

INSERT INTO colleges (name, city) VALUES
    ('Yeshwantrao Chavan College of Engineering', 'Nagpur'),
    ('Example Institute of Technology',           'Nagpur'),
    ('Sample College of Engineering',             'Wardha'),
    ('Demo University',                           'Amravati');

INSERT INTO participants
    (full_name, email, mobile_no, college_id, registration_no, branch, year_of_study, section, roll_no)
VALUES
    ('Aarav Sharma',   'aarav.sharma@example.com',   '9000000001', 1, '22010001', 'CSE', 3, 'A', 'A-12'),
    ('Diya Patil',     'diya.patil@example.com',     '9000000002', 1, '22010002', 'CSE', 3, 'B', 'B-07'),
    ('Kabir Deshmukh', 'kabir.deshmukh@example.com', '9000000003', 1, '23010003', 'CSE', 2, 'A', 'A-31'),
    ('Ananya Rao',     'ananya.rao@example.com',     '9000000004', 1, '21010004', 'CSE', 4, 'C', 'C-19'),
    ('Rohan Kulkarni', 'rohan.k@example.com',        '9000000005', 1, '22010005', 'IT',  3, 'A', 'A-44'),
    ('Ishaan Joshi',   NULL,                         '9000000006', 2, NULL, NULL, NULL, NULL, NULL),
    ('Meera Nair',     NULL,                         '9000000007', 3, NULL, NULL, NULL, NULL, NULL),
    ('Arjun Verma',    NULL,                         '9000000008', 2, NULL, NULL, NULL, NULL, NULL),
    ('Sneha Gupta',    NULL,                         '9000000009', 4, NULL, NULL, NULL, NULL, NULL),
    ('Vivaan Mehta',   NULL,                         '9000000010', 2, NULL, NULL, NULL, NULL, NULL),
    ('Tanvi Bhosale',  'tanvi.b@example.com',        '9000000011', 1, '23010011', 'CSE', 2, 'B', 'B-22'),
    ('Yash Thakur',    NULL,                         '9000000012', 3, NULL, NULL, NULL, NULL, NULL);

INSERT INTO events (event_name, category, event_type, max_team_size, entry_fee, event_date) VALUES
    ('FIFA 23 PS5 Showdown',          'esports',   'solo', 1, 100.00, '2026-02-14'),
    ('Battle Royale Squad Tournament','esports',   'team', 5, 400.00, '2026-02-15'),
    ('Code Sprint',                   'technical', 'solo', 1,   0.00, '2026-03-05');

-- Solo registrations
INSERT INTO registrations (event_id, participant_id, payment_proof_url, payment_status) VALUES
    (1, 6,  'https://drive.example.com/proof/fifa-001', 'verified'),
    (1, 7,  'https://drive.example.com/proof/fifa-002', 'verified'),
    (1, 2,  'https://drive.example.com/proof/fifa-003', 'pending'),
    (3, 1,  NULL, 'verified'),
    (3, 3,  NULL, 'verified'),
    (3, 11, NULL, 'verified');

-- Team event: two squads
INSERT INTO teams (event_id, team_name, city) VALUES
    (2, 'Night Owls', 'Nagpur'),
    (2, 'Code Red',   'Wardha');

INSERT INTO team_members (team_id, participant_id, member_role, in_game_uid) VALUES
    (1, 8,  'leader',     '5100000001'),
    (1, 10, 'player',     '5100000002'),
    (1, 5,  'player',     '5100000003'),
    (1, 4,  'player',     '5100000004'),
    (2, 12, 'leader',     '5100000011'),
    (2, 9,  'player',     '5100000012'),
    (2, 7,  'player',     '5100000013'),
    (2, 3,  'player',     '5100000014'),
    (2, 1,  'substitute', '5100000015');

INSERT INTO registrations (event_id, team_id, payment_proof_url, payment_status) VALUES
    (2, 1, 'https://drive.example.com/proof/squad-001', 'verified'),
    (2, 2, 'https://drive.example.com/proof/squad-002', 'pending');

-- Achievements submitted by students
INSERT INTO achievements (participant_id, event_name, result, winner_rank, certificate_url) VALUES
    (1,  'Code Sprint',                   'winner',      1,    'https://drive.example.com/cert/aarav-sharma'),
    (3,  'Code Sprint',                   'winner',      2,    'https://drive.example.com/cert/kabir-deshmukh'),
    (11, 'Code Sprint',                   'participant', NULL, 'https://drive.example.com/cert/tanvi-bhosale'),
    (2,  'Inter-college Hackathon',       'participant', NULL, 'https://drive.example.com/cert/diya-patil'),
    (4,  'Inter-college Hackathon',       'winner',      3,    'https://drive.example.com/cert/ananya-rao'),
    (5,  'Battle Royale Squad Tournament','winner',      1,    'https://drive.example.com/cert/rohan-kulkarni');
