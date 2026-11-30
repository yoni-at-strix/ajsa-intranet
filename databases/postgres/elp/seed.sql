INSERT INTO exercises (code, name, description, host_area, start_date, end_date, requests_close, status) VALUES
('NL26', 'Exercise NORTHERN LANTERN 26', 'Annual cold-weather sustainment exercise. Deployment of support battalions and signals detachments to the northern training area, resupply by road convoy from the Northern Supply Depot.', 'Holmvik Training Area', '2026-12-08', '2026-12-19', '2026-11-27', 'ACTIVE'),
('SQ27', 'Exercise STEADY QUAY 27',      'Port reception and onward movement drill at the Southern Transit Depot. Tests unloading, staging and convoy dispatch for a brigade-sized force.', 'Porto Calda', '2027-02-15', '2027-02-26', '2027-02-01', 'PLANNING'),
('NL25', 'Exercise NORTHERN LANTERN 25', 'Previous iteration of the cold-weather sustainment exercise.', 'Holmvik Training Area', '2025-12-01', '2025-12-12', '2025-11-17', 'CLOSED');

INSERT INTO requests (ref, exercise_id, requester_username, requester_name, unit, category, item, quantity, unit_of_measure, delivery_location, required_by, priority, justification, status, clearance_level, created_at, updated_at) VALUES
('LR-NL26-0001', 1, 's.lindqvist', 'Sofia Lindqvist', '4th Support Battalion',            'FUEL',      'Diesel F-54',                    42000, 'litres',  'Forward Fuel Point ALPHA, map ref HT 4127', '2026-12-08', 'ROUTINE',  'Initial fill for battalion vehicle fleet and generators.',          'DISPATCHED', 'AJSA SECRET',       '2026-11-10 09:12:00+01', '2026-11-24 14:05:00+01'),
('LR-NL26-0002', 1, 's.lindqvist', 'Sofia Lindqvist', '4th Support Battalion',            'RATIONS',   'Operational ration packs, 24h',   3600, 'packs',   'Battalion field kitchen, Camp Holm',         '2026-12-07', 'ROUTINE',  '300 personnel for 12 days.',                                        'APPROVED',   'AJSA SECRET',       '2026-11-10 09:20:00+01', '2026-11-18 10:41:00+01'),
('LR-NL26-0003', 1, 'j.kowalczyk', 'Jan Kowalczyk',   '4th Support Battalion',            'TRANSPORT', 'Low-loader transport, tracked recovery vehicle', 2, 'vehicles', 'Northern Supply Depot to Camp Holm', '2026-12-05', 'PRIORITY', 'Recovery vehicles cannot self-deploy on public roads.',             'APPROVED',   'AJSA CONFIDENTIAL', '2026-11-12 13:48:00+01', '2026-11-19 08:30:00+01'),
('LR-NL26-0004', 1, 'a.moreau',    'Anais Moreau',    '2nd Signals Regiment',             'FUEL',      'Petrol F-67 for generators',      1800, 'litres',  'Signals site RIDGE, map ref HT 3961',       '2026-12-08', 'ROUTINE',  'Relay site generators, 12 days continuous running.',                'SUBMITTED',  'AJSA CONFIDENTIAL', '2026-11-20 16:02:00+01', '2026-11-20 16:02:00+01'),
('LR-NL26-0005', 1, 'a.moreau',    'Anais Moreau',    '2nd Signals Regiment',             'TRANSPORT', 'Container lift, 20ft ISO shelter',   3, 'containers', 'Ridderbos Barracks to signals site RIDGE', '2026-12-04', 'PRIORITY', 'Communications shelters must be on site before main body arrives.', 'DISPATCHED', 'AJSA CONFIDENTIAL', '2026-11-13 11:15:00+01', '2026-11-26 07:50:00+01'),
('LR-NL26-0006', 1, 'i.sousa',     'Ines Sousa',      'Joint Movement Coordination Cell', 'RATIONS',   'Bottled water, 1.5 l',            4800, 'bottles', 'Convoy support centre, Holmvik',             '2026-12-06', 'ROUTINE',  'Convoy support centre stock for transiting drivers.',               'SUBMITTED',  'AJSA CONFIDENTIAL', '2026-11-24 10:33:00+01', '2026-11-24 10:33:00+01'),
('LR-NL26-0007', 1, 'l.petersen',  'Lars Petersen',   '4th Support Battalion',            'FUEL',      'Kerosene for tent heaters',       2400, 'litres',  'Camp Holm, heater store',                    '2026-12-07', 'ROUTINE',  'Forecast temperatures below minus ten.',                            'REJECTED',   'AJSA RESTRICTED',   '2026-11-17 08:22:00+01', '2026-11-18 15:10:00+01'),
('LR-SQ27-0001', 2, 'i.sousa',     'Ines Sousa',      'Joint Movement Coordination Cell', 'TRANSPORT', 'Coach transport, port to staging area', 6, 'coaches', 'Porto Calda quay 4 to staging area SOUTH', '2027-02-15', 'ROUTINE', 'Onward movement of 280 dismounted personnel.',                       'SUBMITTED',  'AJSA CONFIDENTIAL', '2026-11-26 14:40:00+01', '2026-11-26 14:40:00+01');

INSERT INTO request_events (request_id, actor, event, note, at) VALUES
(1, 's.lindqvist',  'SUBMITTED',  NULL,                                                              '2026-11-10 09:12:00+01'),
(1, 'r.novak',      'APPROVED',   'Allocated from Northern Supply Depot bulk stock.',               '2026-11-14 11:30:00+01'),
(1, 'r.novak',      'DISPATCHED', 'Convoy CV-NL26-011, three tankers.',                             '2026-11-24 14:05:00+01'),
(2, 's.lindqvist',  'SUBMITTED',  NULL,                                                              '2026-11-10 09:20:00+01'),
(2, 'h.vandenberg', 'APPROVED',   'Contract call-off raised with ration supplier.',                 '2026-11-18 10:41:00+01'),
(3, 'j.kowalczyk',  'SUBMITTED',  NULL,                                                              '2026-11-12 13:48:00+01'),
(3, 'r.novak',      'APPROVED',   'Host nation movement credit requested.',                         '2026-11-19 08:30:00+01'),
(4, 'a.moreau',     'SUBMITTED',  NULL,                                                              '2026-11-20 16:02:00+01'),
(5, 'a.moreau',     'SUBMITTED',  NULL,                                                              '2026-11-13 11:15:00+01'),
(5, 'h.vandenberg', 'APPROVED',   NULL,                                                              '2026-11-17 09:05:00+01'),
(5, 'r.novak',      'DISPATCHED', 'Convoy CV-NL26-009.',                                            '2026-11-26 07:50:00+01'),
(6, 'i.sousa',      'SUBMITTED',  NULL,                                                              '2026-11-24 10:33:00+01'),
(7, 'l.petersen',   'SUBMITTED',  NULL,                                                              '2026-11-17 08:22:00+01'),
(7, 'r.novak',      'REJECTED',   'Duplicate of battalion consolidated heating fuel request. Resubmit through S4.', '2026-11-18 15:10:00+01'),
(8, 'i.sousa',      'SUBMITTED',  NULL,                                                              '2026-11-26 14:40:00+01');

INSERT INTO shipments (request_id, convoy_ref, carrier, origin, destination, route_note, vehicle_count, departs_at, eta, status) VALUES
(1, 'CV-NL26-011', 'Agency transport squadron',   'Northern Supply Depot, Holmvik', 'Forward Fuel Point ALPHA', 'Route AMBER via Stordal bridge. Night move, police escort from depot gate to county border.', 3, '2026-12-06 22:00:00+01', '2026-12-07 03:30:00+01', 'PLANNED'),
(5, 'CV-NL26-009', 'Nordfrakt Logistics AS',      'Ridderbos Barracks',             'Signals site RIDGE',       'Route BLUE. Final 4 km on forestry track, max axle load 8 t.',                                   3, '2026-12-03 06:00:00+01', '2026-12-04 15:00:00+01', 'PLANNED');
