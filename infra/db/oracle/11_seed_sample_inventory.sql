-- Extra idempotent sample inventory + mock org users (run as INV after 10_seed_reference_data.sql).
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- Mock team (job titles live in full_name; app roles map to admin / operator / viewer).
INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'jpatel', 'jpatel@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'ADMIN' FETCH FIRST 1 ROW ONLY),
       'Priya Patel — Tech Lead'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'JPATEL');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'rwalsh', 'rwalsh@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'ADMIN' FETCH FIRST 1 ROW ONLY),
       'Ryan Walsh — Database Administrator'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'RWALSH');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'mstone', 'mstone@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'OPERATOR' FETCH FIRST 1 ROW ONLY),
       'Morgan Stone — Engineering Manager'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'MSTONE');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'bkumar', 'bkumar@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'OPERATOR' FETCH FIRST 1 ROW ONLY),
       'Binod Kumar — Software Developer'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'BKUMAR');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'lchen', 'lchen@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'OPERATOR' FETCH FIRST 1 ROW ONLY),
       'Lisa Chen — Software Developer'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'LCHEN');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'jortiz', 'jortiz@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'VIEWER' FETCH FIRST 1 ROW ONLY),
       'Juan Ortiz — QA Tester'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'JORTIZ');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'spark', 'spark@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'VIEWER' FETCH FIRST 1 ROW ONLY),
       'Soo-Jin Park — QA Tester'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'SPARK');

INSERT INTO inv_user (username, email, password_hash, role_id, full_name)
SELECT 'tngo', 'tngo@localhost', 'seed-not-a-real-password-hash',
       (SELECT role_id FROM role WHERE UPPER(name) = 'VIEWER' FETCH FIRST 1 ROW ONLY),
       'Thanh Nguyen — QA Tester'
FROM dual WHERE NOT EXISTS (SELECT 1 FROM inv_user WHERE UPPER(username) = 'TNGO');

-- 22 catalog items (15 receive equipment rows below; 7 are consumables / spares only).
INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-LAP-14', 'Laptop Pro 14" (Gen 2)', 'Dev laptop, 32GB RAM, 1TB NVMe',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 4
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-LAP-14');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-LAP-16', 'Laptop Pro 16" (Gen 2)', 'Data modeling workstation class laptop',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 2
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-LAP-16');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-MON-34', 'Ultrawide Monitor 34"', 'WQHD curved panel for build monitors',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 6
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-MON-34');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-DOCK-UC', 'USB-C Universal Dock', 'Dual 4K, 90W laptop charging',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 8
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-DOCK-UC');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-SW-24G', '24-port Gigabit Switch', 'Managed L2 switch, fanless where noted on asset tag',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 1
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-SW-24G');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-SRV-2U', '2U Rack Application Server', 'Dual PSU, RAID controller, rails included',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 0
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-SRV-2U');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-WKS-H', 'Height-adjustable Workbench', 'Assembly floor bench with ESD mat',
       (SELECT category_id FROM category WHERE UPPER(name) = 'GENERAL' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 1
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-WKS-H');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-LBL-ZD', 'Industrial Label Printer', 'Zebra-class device for asset tags',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 2
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-LBL-ZD');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-SCN-WL', 'Wireless Barcode Scanner', 'Bluetooth cradle kit',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 5
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-SCN-WL');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-UPS-15', 'Rack UPS 1500VA', 'Line-interactive, SNMP card optional',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 1
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-UPS-15');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-FW-UTM', 'UTM Firewall Appliance', 'IPS + VPN concentrator for lab VLAN',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 1
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-FW-UTM');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-KBD-MX', 'Mechanical Keyboard (MX Brown)', 'Hot-swap TKL, PBT keycaps',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 10
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-KBD-MX');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-WAP-AX', 'Wi-Fi 6 Ceiling Access Point', 'PoE+, 4x4 MU-MIMO',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 4
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-WAP-AX');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-NAS-8B', '8-bay NAS Enclosure', 'Diskless chassis, lockable drive trays',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 1
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-NAS-8B');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-KVM-4P', '4-port KVM Switch', 'DisplayPort 1.4 + USB HID',
       (SELECT category_id FROM category WHERE UPPER(name) = 'IT HARDWARE' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 2
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-KVM-4P');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-PPR-A4', 'A4 Office Paper (500 sheets)', '92 brightness, FSC mix',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'BOX' FETCH FIRST 1 ROW ONLY), 40
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-PPR-A4');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-TNR-BK', 'Laser Toner Cartridge (Black)', 'High yield, fits floor copier M440',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 6
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-TNR-BK');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-TNR-CMY', 'Laser Toner Tri-color Pack', 'Cyan / Magenta / Yellow bundle',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 4
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-TNR-CMY');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-CBL-H2', 'HDMI 2.1 Cable 2m', '48Gbps certified',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 25
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-CBL-H2');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-CBL-C6', 'Cat6 Patch Cable 3m (Blue)', 'Snagless boot',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 50
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-CBL-C6');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-MRK-DZ', 'Dry-erase Markers (12-pack)', 'Low-odor, chisel tip',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 15
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-MRK-DZ');

INSERT INTO item (sku, name, description, category_id, unit_id, reorder_qty)
SELECT 'INV-2026-TPE-CLR', 'Clear Packing Tape 55m', 'Acrylic adhesive, quiet unwind',
       (SELECT category_id FROM category WHERE UPPER(name) = 'CONSUMABLES' FETCH FIRST 1 ROW ONLY),
       (SELECT unit_id FROM unit WHERE UPPER(name) = 'EACH' FETCH FIRST 1 ROW ONLY), 30
FROM dual WHERE NOT EXISTS (SELECT 1 FROM item WHERE sku = 'INV-2026-TPE-CLR');

-- 15 tracked assets (equipment.item_id is PK — one asset row per catalog item).
INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0001', 'LP14-G2', 'Northwind Computing', DATE '2025-04-12', DATE '2028-04-12', 'Building A / Desk 12',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'BKUMAR' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-LAP-14'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0002', 'LP16-G2', 'Northwind Computing', DATE '2025-04-18', DATE '2028-04-18', 'Building A / Desk 18',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'LCHEN' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-LAP-16'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0003', 'UW3440-C', 'Contoso Displays', DATE '2024-11-02', DATE '2027-11-02', 'Building B / MStone office',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'MSTONE' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-MON-34'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0004', 'UDOCK-90', 'Fabrikam Peripherals', DATE '2025-01-20', NULL, 'Building A / Hot desk 3',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'JPATEL' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-DOCK-UC'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0005', 'SW24G2-M', 'Tailspin Networks', DATE '2023-08-01', NULL, 'IDF-2 / Rack 4',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY), NULL
FROM item i WHERE i.sku = 'INV-2026-SW-24G'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0006', 'RS2U-7400', 'Adventure Works Systems', DATE '2024-02-14', DATE '2027-02-14', 'DC1 / Rack 07 U25-26',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'RWALSH' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-SRV-2U'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0007', 'WB-H72-ESD', 'Litware Industrial', DATE '2022-05-30', NULL, 'Warehouse / Bay 4',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY), NULL
FROM item i WHERE i.sku = 'INV-2026-WKS-H'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0008', 'ZD421t', 'Wide World Importers', DATE '2025-03-01', DATE '2028-03-01', 'Receiving / Cage',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN REPAIR' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'JORTIZ' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-LBL-ZD'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0009', 'DS3678-HD', 'Blue Yonder Devices', DATE '2024-09-09', DATE '2027-09-09', 'QA lab / Bench B',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'SPARK' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-SCN-WL'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0010', 'SMT1500RM2UC', 'Northwind Power', DATE '2021-12-01', NULL, 'DC1 / Rack 07 U40',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'RWALSH' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-UPS-15'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0011', 'FG-60F', 'Fabrikam Security', DATE '2024-06-15', DATE '2027-06-15', 'DC1 / Edge cabinet',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'JPATEL' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-FW-UTM'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0012', 'TKL-MXBR', 'Contoso Input', DATE '2025-02-02', NULL, 'Building A / Desk 22',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'TNGO' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-KBD-MX'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0013', 'U6-LR', 'Tailspin Wireless', DATE '2024-04-04', NULL, 'Building B / Ceiling tile C12',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY), NULL
FROM item i WHERE i.sku = 'INV-2026-WAP-AX'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0014', 'RS1221+', 'Synology-class OEM', DATE '2023-10-10', DATE '2026-10-10', 'DC1 / Storage shelf',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'IN STOCK' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'RWALSH' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-NAS-8B'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

INSERT INTO equipment (item_id, serial_no, model, manufacturer, purchase_date, warranty_exp, location, status_id, assigned_to)
SELECT i.item_id, 'INV-SN-2026-0015', 'CS1794', 'ATEN / distributor', DATE '2019-07-07', NULL, 'IDF-2 / Workbench',
       (SELECT status_id FROM equipment_status WHERE UPPER(name) = 'RETIRED' FETCH FIRST 1 ROW ONLY),
       (SELECT user_id FROM inv_user WHERE UPPER(username) = 'JPATEL' FETCH FIRST 1 ROW ONLY)
FROM item i WHERE i.sku = 'INV-2026-KVM-4P'
AND NOT EXISTS (SELECT 1 FROM equipment e WHERE e.item_id = i.item_id);

COMMIT;
