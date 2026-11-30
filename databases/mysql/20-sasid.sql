-- Site Access & Security Incident Desk (SASID)
USE sasid;

CREATE TABLE sites (
  id       INT AUTO_INCREMENT PRIMARY KEY,
  code     VARCHAR(12)  NOT NULL UNIQUE,
  name     VARCHAR(120) NOT NULL,
  location VARCHAR(120) NOT NULL,
  guardroom_ext VARCHAR(10) NULL,
  active   TINYINT(1)   NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE visitor_requests (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  ref             VARCHAR(20)  NOT NULL,
  requester_uid   VARCHAR(64)  NOT NULL,
  requester_name  VARCHAR(120) NOT NULL,
  visitor_name    VARCHAR(120) NOT NULL,
  visitor_org     VARCHAR(160) NOT NULL,
  visitor_nationality VARCHAR(60) NOT NULL,
  id_document_no  VARCHAR(40)  NOT NULL,
  site_id         INT          NOT NULL,
  visit_from      DATE         NOT NULL,
  visit_to        DATE         NOT NULL,
  purpose         TEXT         NOT NULL,
  areas           VARCHAR(255) NULL,
  escort_required TINYINT(1)   NOT NULL DEFAULT 1,
  host_name       VARCHAR(120) NOT NULL,
  status          VARCHAR(20)  NOT NULL DEFAULT 'PENDING',
  decided_by      VARCHAR(64)  NULL,
  decided_at      DATETIME     NULL,
  decision_note   TEXT         NULL,
  created_at      DATETIME     NOT NULL
) ENGINE=InnoDB;

CREATE TABLE incidents (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  ref           VARCHAR(20)  NOT NULL,
  reporter_uid  VARCHAR(64)  NOT NULL,
  reporter_name VARCHAR(120) NOT NULL,
  category      VARCHAR(40)  NOT NULL,
  site_id       INT          NOT NULL,
  occurred_at   DATETIME     NOT NULL,
  summary       VARCHAR(200) NOT NULL,
  description   TEXT         NOT NULL,
  attachment    VARCHAR(255) NULL,
  severity      VARCHAR(10)  NOT NULL DEFAULT 'LOW',
  status        VARCHAR(20)  NOT NULL DEFAULT 'OPEN',
  assigned_to   VARCHAR(64)  NULL,
  created_at    DATETIME     NOT NULL
) ENGINE=InnoDB;

CREATE TABLE incident_comments (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  incident_id INT          NOT NULL,
  author_uid  VARCHAR(64)  NOT NULL,
  author_name VARCHAR(120) NOT NULL,
  body        TEXT         NOT NULL,
  created_at  DATETIME     NOT NULL
) ENGINE=InnoDB;

CREATE TABLE documents (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  ref         VARCHAR(20)  NOT NULL,
  title       VARCHAR(200) NOT NULL,
  marking     VARCHAR(30)  NOT NULL,
  owner_unit  VARCHAR(120) NOT NULL,
  filename    VARCHAR(255) NOT NULL,
  uploaded_by VARCHAR(64)  NOT NULL,
  created_at  DATETIME     NOT NULL
) ENGINE=InnoDB;

INSERT INTO sites (code, name, location, guardroom_ext) VALUES
('HQ-A',   'AJSA Headquarters, Building A',        'Kastelveld Campus',        '4100'),
('HQ-C',   'AJSA Headquarters, Building C (ICT)',  'Kastelveld Campus',        '4100'),
('DEP-N',  'Northern Supply Depot',                'Holmvik',                  '5210'),
('DEP-S',  'Southern Transit Depot',               'Porto Calda',              '5630'),
('SIG-2',  '2nd Signals Regiment Compound',        'Ridderbos Barracks',       '6042');

INSERT INTO visitor_requests (ref, requester_uid, requester_name, visitor_name, visitor_org, visitor_nationality, id_document_no, site_id, visit_from, visit_to, purpose, areas, escort_required, host_name, status, decided_by, decided_at, decision_note, created_at) VALUES
('VP-2026-1401', 's.lindqvist',  'Sofia Lindqvist',   'Henrik Aalto',      'Nordkraft Fuel Systems Oy',   'Finnish',    'FP2218034',  3, '2026-11-12', '2026-11-12', 'Annual inspection of bulk fuel installation.',           'Fuel farm, pump house',           1, 'Sofia Lindqvist',  'APPROVED', 'e.haugen',   '2026-11-05 09:12:00', 'Escort at all times. No photography.', '2026-11-03 13:40:00'),
('VP-2026-1407', 'a.moreau',     'Anais Moreau',      'Daniel Roche',      'Telsat Europe SA',            'French',     '18AB40217',  5, '2026-11-17', '2026-11-19', 'Antenna alignment and acceptance tests.',                'Antenna field, workshop 2',       1, 'Anais Moreau',     'APPROVED', 'c.ferrante', '2026-11-10 15:02:00', NULL,                                   '2026-11-07 10:05:00'),
('VP-2026-1412', 'p.ionescu',    'Petra Ionescu',     'Marta Wisniewska',  'Corvid Networks Sp. z o.o.',  'Polish',     'ZS4410982',  2, '2026-11-24', '2026-11-25', 'Replacement of core switch line cards.',                 'Server room C-014',               1, 'Petra Ionescu',    'APPROVED', 'e.haugen',   '2026-11-18 08:30:00', 'Vendor laptop to be scanned at guardroom.', '2026-11-14 16:21:00'),
('VP-2026-1418', 'i.sousa',      'Ines Sousa',        'Capt. Oskar Lindahl','Host Nation Movement Control','Swedish',    'MIL-SE-70412',1, '2026-12-02', '2026-12-02', 'Convoy routing coordination meeting, NORTHERN LANTERN 26.','Conference room A-210',          0, 'Giorgos Papadakis','APPROVED', 'c.ferrante', '2026-11-22 11:44:00', NULL,                                   '2026-11-20 09:58:00'),
('VP-2026-1423', 'r.novak',      'Radek Novak',       'Tomas Havel',       'Bohemia Ration Supply a.s.',  'Czech',      '39820117',   4, '2026-12-04', '2026-12-04', 'Contract review and cold store walk-through.',           'Cold store 1, admin block',       1, 'Radek Novak',      'PENDING',  NULL,         NULL,                  NULL,                                   '2026-11-25 14:12:00'),
('VP-2026-1424', 'j.kowalczyk',  'Jan Kowalczyk',     'Piotr Zielinski',   'Private visitor',             'Polish',     'ABC 771204', 3, '2026-12-06', '2026-12-06', 'Family member attending unit open day.',                 'Parade square, canteen',          1, 'Jan Kowalczyk',    'PENDING',  NULL,         NULL,                  NULL,                                   '2026-11-26 08:47:00'),
('VP-2026-1427', 'a.moreau',     'Anais Moreau',      'Li Wen',            'Orbita Components Ltd',       'Singaporean','K7720431B',  5, '2026-12-09', '2026-12-10', 'Demonstration of replacement modem units.',              'Workshop 2',                      1, 'Tobias Brandt',    'DENIED',   'c.ferrante', '2026-11-27 16:10:00', 'Vendor not on approved supplier list. Resubmit with procurement reference.', '2026-11-26 17:30:00'),
('VP-2026-1430', 'm.dekker',     'Maarten Dekker',    'Col. Astrid Nyberg','Exercise Control Staff',      'Norwegian',  'MIL-NO-22871',1, '2026-12-11', '2026-12-12', 'Exercise planning conference.',                          'Conference room A-210, mess',     0, 'Maarten Dekker',   'PENDING',  NULL,         NULL,                  NULL,                                   '2026-11-27 10:15:00');

INSERT INTO incidents (ref, reporter_uid, reporter_name, category, site_id, occurred_at, summary, description, attachment, severity, status, assigned_to, created_at) VALUES
('INC-2026-0027', 'l.petersen',  'Lars Petersen',    'LOST_PASS',          3, '2026-10-06 07:30:00', 'Site pass lost during off-base travel', 'Pass 3-0417 not found on return from weekend leave. Last seen Friday evening in personal vehicle.', NULL, 'MEDIUM', 'CLOSED', 'e.haugen', '2026-10-06 08:02:00'),
('INC-2026-0029', 's.lindqvist', 'Sofia Lindqvist',  'UNESCORTED_VISITOR', 3, '2026-10-14 13:20:00', 'Contractor found unescorted near fuel farm', 'Contractor from civil works crew was found walking between the canteen and fuel farm gate without escort. Stated his escort had been called away. Returned to guardroom.', NULL, 'MEDIUM', 'CLOSED', 'e.haugen', '2026-10-14 14:05:00'),
('INC-2026-0031', 'h.vandenberg','Hanne Van den Berg','UNREPORTED_TRAVEL',  1, '2026-10-07 09:00:00', 'Foreign travel not notified in advance', 'Staff member notified private travel abroad only after return. Referred under SI-12 para 9.', NULL, 'HIGH', 'UNDER_REVIEW', 'c.ferrante', '2026-10-09 10:40:00'),
('INC-2026-0034', 'a.moreau',    'Anais Moreau',     'DOOR_ALARM',         5, '2026-11-02 22:41:00', 'Workshop 2 door alarm, out of hours', 'Alarm triggered on workshop 2 rear door at 22:41. Duty NCO attended, door found closed but not latched. Nothing reported missing.', NULL, 'LOW', 'CLOSED', 'e.haugen', '2026-11-03 07:55:00'),
('INC-2026-0036', 'p.ionescu',   'Petra Ionescu',    'REMOVABLE_MEDIA',    2, '2026-11-13 11:05:00', 'Unlabelled USB stick found in server room', 'Unlabelled 32 GB USB stick found on top of rack C-014/07 during switch maintenance. Bagged and handed to guardroom, not connected to any system.', NULL, 'MEDIUM', 'OPEN', 'c.ferrante', '2026-11-13 11:32:00'),
('INC-2026-0038', 'r.novak',     'Radek Novak',      'DOCUMENT_HANDLING',  4, '2026-11-19 16:10:00', 'Marked document left on shared printer', 'Convoy schedule marked AJSA RESTRICTED left on the admin block printer for approximately two hours.', NULL, 'LOW', 'OPEN', NULL, '2026-11-19 16:48:00'),
('INC-2026-0039', 'j.kowalczyk', 'Jan Kowalczyk',    'TAILGATING',         3, '2026-11-24 06:52:00', 'Vehicle followed through gate without pass check', 'Second vehicle followed a supply truck through the north gate before the barrier lowered. Driver was a known staff member, pass checked afterwards.', NULL, 'LOW', 'OPEN', NULL, '2026-11-24 07:20:00');

INSERT INTO incident_comments (incident_id, author_uid, author_name, body, created_at) VALUES
(1, 'e.haugen',   'Erik Haugen',     'Pass 3-0417 cancelled in the access control system at 08:15. Replacement issued.', '2026-10-06 08:20:00'),
(2, 'e.haugen',   'Erik Haugen',     'Spoke with works supervisor. Escort ratio for the crew raised to 1:3 for the rest of the contract.', '2026-10-15 09:10:00'),
(3, 'c.ferrante', 'Chiara Ferrante', 'Clearance suspended pending interview. Vetting ref VET-23-1203.', '2026-10-21 17:30:00'),
(3, 'k.maes',     'Katrien Maes',    'National authority informed 2026-10-22.', '2026-10-22 09:45:00'),
(5, 'c.ferrante', 'Chiara Ferrante', 'Stick sent to ICT Services for imaging on the standalone workstation.', '2026-11-13 15:00:00');

INSERT INTO documents (ref, title, marking, owner_unit, filename, uploaded_by, created_at) VALUES
('SI-07',     'Security Instruction 07: Acceptable Use of Agency ICT',        'AJSA UNMARKED',   'HQ Security Office', 'SI-07_acceptable_use.txt',        'c.ferrante', '2025-02-03 10:00:00'),
('SI-12',     'Security Instruction 12: Notification of Foreign Travel',      'AJSA UNMARKED',   'HQ Security Office', 'SI-12_foreign_travel.txt',        'c.ferrante', '2025-02-03 10:05:00'),
('SOP-SEC-014','Visitor Escort Procedure',                                    'AJSA RESTRICTED', 'HQ Security Office', 'SOP-SEC-014_visitor_escort.txt',  'e.haugen',   '2025-06-17 14:20:00'),
('SOP-SEC-021','Guardroom Key and Pass Register Procedure',                   'AJSA RESTRICTED', 'HQ Security Office', 'SOP-SEC-021_key_register.txt',    'e.haugen',   '2025-09-01 09:30:00'),
('SEC-RPT-26Q3','Quarterly Security Incident Summary, Q3 2026',               'AJSA RESTRICTED', 'HQ Security Office', 'SEC-RPT-26Q3_incident_summary.txt','c.ferrante', '2026-10-12 16:45:00');
