-- Clearance & Duty Travel Register (CDTR)
USE cdtr;

CREATE TABLE personnel (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  uid            VARCHAR(64)  NOT NULL UNIQUE,
  service_number VARCHAR(20)  NOT NULL UNIQUE,
  full_name      VARCHAR(120) NOT NULL,
  rank_title     VARCHAR(60)  NOT NULL,
  unit           VARCHAR(120) NOT NULL,
  nationality    CHAR(3)      NOT NULL,
  email          VARCHAR(120) NOT NULL,
  manager_uid    VARCHAR(64)  NULL,
  date_of_birth  DATE         NULL,
  passport_no    VARCHAR(20)  NULL
) ENGINE=InnoDB;

CREATE TABLE clearances (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  personnel_id  INT          NOT NULL,
  level         VARCHAR(30)  NOT NULL,
  granted_on    DATE         NOT NULL,
  expires_on    DATE         NOT NULL,
  status        VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE',
  vetting_ref   VARCHAR(30)  NOT NULL,
  notes         TEXT         NULL,
  updated_by    VARCHAR(64)  NULL,
  updated_at    DATETIME     NULL,
  FOREIGN KEY (personnel_id) REFERENCES personnel(id)
) ENGINE=InnoDB;

CREATE TABLE travel_notifications (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  ref               VARCHAR(20)  NOT NULL,
  personnel_id      INT          NOT NULL,
  destination_country VARCHAR(80) NOT NULL,
  destination_city  VARCHAR(80)  NOT NULL,
  depart_on         DATE         NOT NULL,
  return_on         DATE         NOT NULL,
  travel_type       VARCHAR(20)  NOT NULL,
  purpose           TEXT         NOT NULL,
  foreign_contacts  TEXT         NULL,
  attachment_name   VARCHAR(255) NULL,
  attachment_path   VARCHAR(500) NULL,
  status            VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
  submitted_at      DATETIME     NOT NULL,
  decided_by        VARCHAR(64)  NULL,
  decided_at        DATETIME     NULL,
  decision_comment  TEXT         NULL,
  FOREIGN KEY (personnel_id) REFERENCES personnel(id)
) ENGINE=InnoDB;

CREATE TABLE audit_log (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  actor   VARCHAR(64)  NOT NULL,
  action  VARCHAR(60)  NOT NULL,
  detail  VARCHAR(500) NULL,
  at      DATETIME     NOT NULL
) ENGINE=InnoDB;

INSERT INTO personnel (uid, service_number, full_name, rank_title, unit, nationality, email, manager_uid, date_of_birth, passport_no) VALUES
('m.dekker',     'AJ-104417', 'Maarten Dekker',    'Major',              '4th Support Battalion',            'NLD', 'm.dekker@ajsa.int',     't.brandt',     '1981-03-14', 'NX4R71K29'),
('s.lindqvist',  'AJ-118203', 'Sofia Lindqvist',   'Captain',            '4th Support Battalion',            'SWE', 's.lindqvist@ajsa.int',  'm.dekker',     '1988-11-02', 'AA3381726'),
('j.kowalczyk',  'AJ-121956', 'Jan Kowalczyk',     'Sergeant',           '4th Support Battalion',            'POL', 'j.kowalczyk@ajsa.int',  'm.dekker',     '1990-06-21', 'EP7712045'),
('l.petersen',   'AJ-130772', 'Lars Petersen',     'Corporal',           '4th Support Battalion',            'DNK', 'l.petersen@ajsa.int',   'm.dekker',     '1996-01-30', '210448817'),
('t.brandt',     'AJ-098641', 'Tobias Brandt',     'Lieutenant Colonel', '2nd Signals Regiment',             'DEU', 't.brandt@ajsa.int',     NULL,           '1976-09-08', 'C4VK8T2P1'),
('a.moreau',     'AJ-127318', 'Anais Moreau',      'Lieutenant',         '2nd Signals Regiment',             'FRA', 'a.moreau@ajsa.int',     't.brandt',     '1993-04-17', '19FV20418'),
('g.papadakis',  'AJ-101265', 'Giorgos Papadakis', 'Major',              'Joint Movement Coordination Cell', 'GRC', 'g.papadakis@ajsa.int',  't.brandt',     '1980-12-05', 'AT5509812'),
('i.sousa',      'AJ-125590', 'Ines Sousa',        'Lieutenant',         'Joint Movement Coordination Cell', 'PRT', 'i.sousa@ajsa.int',      'g.papadakis',  '1992-07-26', 'CB448201'),
('c.ferrante',   'AJ-110834', 'Chiara Ferrante',   'Captain',            'HQ Security Office',               'ITA', 'c.ferrante@ajsa.int',   't.brandt',     '1985-02-11', 'YB6620917'),
('e.haugen',     'AJ-107129', 'Erik Haugen',       'Warrant Officer',    'HQ Security Office',               'NOR', 'e.haugen@ajsa.int',     'c.ferrante',   '1979-10-19', '31880476'),
('k.maes',       'AJ-C20418', 'Katrien Maes',      'Civilian',           'HQ Security Office',               'BEL', 'k.maes@ajsa.int',       'c.ferrante',   '1984-05-23', 'GB1107734'),
('h.vandenberg', 'AJ-102977', 'Hanne Van den Berg','Major',              'Logistics Directorate',            'BEL', 'h.vandenberg@ajsa.int', 't.brandt',     '1982-08-03', 'GA9902156'),
('r.novak',      'AJ-C21103', 'Radek Novak',       'Civilian',           'Logistics Directorate',            'CZE', 'r.novak@ajsa.int',      'h.vandenberg', '1987-03-29', '44710928'),
('p.ionescu',    'AJ-C19876', 'Petra Ionescu',     'Civilian',           'ICT Services',                     'ROU', 'p.ionescu@ajsa.int',    't.brandt',     '1989-12-12', '058177342');

INSERT INTO clearances (personnel_id, level, granted_on, expires_on, status, vetting_ref, notes, updated_by, updated_at) VALUES
(1,  'AJSA SECRET',       '2023-05-10', '2028-05-09', 'ACTIVE',    'VET-23-0412', 'Renewal completed without remarks.',                         'k.maes', '2023-05-10 09:14:00'),
(2,  'AJSA SECRET',       '2024-02-01', '2029-01-31', 'ACTIVE',    'VET-24-0077', NULL,                                                        'k.maes', '2024-02-01 11:02:00'),
(3,  'AJSA CONFIDENTIAL', '2022-09-15', '2027-09-14', 'ACTIVE',    'VET-22-0931', NULL,                                                        'k.maes', '2022-09-15 14:40:00'),
(4,  'AJSA RESTRICTED',   '2025-03-03', '2030-03-02', 'ACTIVE',    'VET-25-0198', 'Initial clearance on posting.',                              'k.maes', '2025-03-03 08:51:00'),
(5,  'AJSA SECRET',       '2021-11-20', '2026-11-19', 'EXPIRED',   'VET-21-1107', 'Renewal file opened 2026-10-02, awaiting national authority.', 'k.maes', '2026-11-20 00:05:00'),
(6,  'AJSA CONFIDENTIAL', '2024-06-12', '2029-06-11', 'ACTIVE',    'VET-24-0530', NULL,                                                        'k.maes', '2024-06-12 10:20:00'),
(7,  'AJSA SECRET',       '2023-01-09', '2028-01-08', 'ACTIVE',    'VET-23-0015', NULL,                                                        'k.maes', '2023-01-09 13:33:00'),
(8,  'AJSA CONFIDENTIAL', '2025-08-18', '2030-08-17', 'ACTIVE',    'VET-25-0744', NULL,                                                        'k.maes', '2025-08-18 09:00:00'),
(9,  'AJSA SECRET',       '2022-04-04', '2027-04-03', 'ACTIVE',    'VET-22-0301', NULL,                                                        'k.maes', '2022-04-04 15:12:00'),
(10, 'AJSA SECRET',       '2022-10-27', '2027-10-26', 'ACTIVE',    'VET-22-1049', NULL,                                                        'k.maes', '2022-10-27 10:45:00'),
(11, 'AJSA SECRET',       '2023-07-14', '2028-07-13', 'ACTIVE',    'VET-23-0688', NULL,                                                        'c.ferrante', '2023-07-14 16:02:00'),
(12, 'AJSA SECRET',       '2024-09-30', '2029-09-29', 'ACTIVE',    'VET-24-0902', NULL,                                                        'k.maes', '2024-09-30 12:18:00'),
(13, 'AJSA CONFIDENTIAL', '2023-12-01', '2028-11-30', 'SUSPENDED', 'VET-23-1203', 'Suspended pending review of unreported travel (ref INC-2026-0031).', 'c.ferrante', '2026-10-21 17:26:00'),
(14, 'AJSA CONFIDENTIAL', '2024-03-22', '2029-03-21', 'ACTIVE',    'VET-24-0266', NULL,                                                        'k.maes', '2024-03-22 09:37:00');

INSERT INTO travel_notifications (ref, personnel_id, destination_country, destination_city, depart_on, return_on, travel_type, purpose, foreign_contacts, status, submitted_at, decided_by, decided_at, decision_comment) VALUES
('TN-2026-0188', 2,  'Japan',        'Osaka',     '2026-08-04', '2026-08-19', 'PRIVATE', 'Family holiday.',                                             NULL,                                              'APPROVED', '2026-07-01 10:12:00', 'm.dekker',    '2026-07-02 08:40:00', 'Approved. Defensive travel brief attended 2026-07-10.'),
('TN-2026-0203', 3,  'Turkey',       'Antalya',   '2026-09-12', '2026-09-20', 'PRIVATE', 'Leave.',                                                      NULL,                                              'APPROVED', '2026-08-20 14:03:00', 'm.dekker',    '2026-08-21 09:15:00', NULL),
('TN-2026-0219', 6,  'Singapore',    'Singapore', '2026-10-05', '2026-10-11', 'DUTY',    'Attendance at commercial satellite communications conference.', 'Vendor representatives, list held by 2 SIG REGT.', 'APPROVED', '2026-09-08 09:30:00', 't.brandt',    '2026-09-09 16:22:00', 'Approved subject to pre-travel briefing.'),
('TN-2026-0231', 8,  'Brazil',       'Recife',    '2026-12-20', '2027-01-04', 'PRIVATE', 'Visiting relatives over the holiday period.',                 'Extended family, non-official.',                  'PENDING',  '2026-11-18 11:47:00', NULL,          NULL,                  NULL),
('TN-2026-0234', 4,  'Thailand',     'Phuket',    '2026-12-27', '2027-01-08', 'PRIVATE', 'Leave.',                                                      NULL,                                              'PENDING',  '2026-11-21 08:05:00', NULL,          NULL,                  NULL),
('TN-2026-0236', 13, 'Serbia',       'Belgrade',  '2026-10-02', '2026-10-06', 'PRIVATE', 'Weekend trip.',                                               NULL,                                              'REJECTED', '2026-10-08 09:00:00', 'h.vandenberg', '2026-10-09 10:31:00', 'Submitted after return. Referred to HQ Security Office.'),
('TN-2026-0240', 1,  'United States','Norfolk',   '2027-01-18', '2027-01-23', 'DUTY',    'Logistics planning conference for Exercise NORTHERN LANTERN 27.', NULL,                                           'PENDING',  '2026-11-25 15:20:00', NULL,          NULL,                  NULL);

INSERT INTO audit_log (actor, action, detail, at) VALUES
('k.maes',     'CLEARANCE_UPDATE', 'personnel=5 status=EXPIRED',                    '2026-11-20 00:05:00'),
('c.ferrante', 'CLEARANCE_UPDATE', 'personnel=13 status=SUSPENDED',                 '2026-10-21 17:26:00'),
('m.dekker',   'TRAVEL_DECISION',  'ref=TN-2026-0203 decision=APPROVED',            '2026-08-21 09:15:00');
