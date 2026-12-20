CREATE DATABASE IF NOT EXISTS dormitory_maintenance
    CHARACTER SET utf8mb4;

USE dormitory_maintenance;

SELECT DATABASE() AS current_database;

USE dormitory_maintenance;
CREATE TABLE buildings (
    building_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    building_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE rooms (
    room_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    building_id INT UNSIGNED NOT NULL,
    room_number VARCHAR(12) NOT NULL,
    UNIQUE (building_id, room_number),
    FOREIGN KEY (building_id) REFERENCES buildings (building_id)
) ENGINE = InnoDB;

CREATE TABLE technicians (
    technician_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(80) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE maintenance_requests (
    request_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    room_id INT UNSIGNED NOT NULL,
    technician_id INT UNSIGNED NULL,
    description VARCHAR(500) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Open',
    reported_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL,
    FOREIGN KEY (room_id) REFERENCES rooms (room_id),
    FOREIGN KEY (technician_id) REFERENCES technicians (technician_id),
    CONSTRAINT chk_request_status
        CHECK (status IN ('Open', 'In Progress', 'Resolved')),
    CONSTRAINT chk_request_resolution
        CHECK (
            (status = 'Resolved' AND resolved_at IS NOT NULL
                AND resolved_at >= reported_at)
            OR (status IN ('Open', 'In Progress') AND resolved_at IS NULL)
        )
) ENGINE = InnoDB;
SHOW TABLES;

USE dormitory_maintenance;

INSERT INTO buildings (building_name)
VALUES ('Building A'), ('Building B');

INSERT INTO rooms (building_id, room_number)
SELECT building_id, '204'
FROM buildings
WHERE building_name = 'Building A';

INSERT INTO technicians (full_name, specialty)
VALUES ('Alex Chen', 'Electrical'),
       ('Sam Rivera', 'Plumbing');

INSERT INTO maintenance_requests (room_id, description)
SELECT r.room_id, 'Broken ceiling light'
FROM rooms AS r
JOIN buildings AS b ON b.building_id = r.building_id
WHERE b.building_name = 'Building A' AND r.room_number = '204';

SELECT mr.request_id, b.building_name, r.room_number,
       mr.description, mr.status, mr.technician_id
FROM maintenance_requests AS mr
JOIN rooms AS r ON r.room_id = mr.room_id
JOIN buildings AS b ON b.building_id = r.building_id
WHERE mr.request_id = LAST_INSERT_ID();

USE dormitory_maintenance;

UPDATE maintenance_requests
SET technician_id = (
        SELECT technician_id
        FROM technicians
        WHERE full_name = 'Alex Chen'
          AND specialty = 'Electrical'
    ),
    status = 'In Progress'
WHERE request_id = 1
  AND status = 'Open';

SELECT mr.request_id, mr.description, t.full_name AS technician,
       mr.status, mr.resolved_at
FROM maintenance_requests AS mr
LEFT JOIN technicians AS t ON t.technician_id = mr.technician_id
WHERE mr.request_id = 1;
USE dormitory_maintenance;

UPDATE maintenance_requests
SET status = 'Resolved',
    resolved_at = CURRENT_TIMESTAMP
WHERE request_id = 1
  AND status = 'In Progress';

-- Confirm that the completed repair is still in the database.
SELECT request_id, description, status, resolved_at
FROM maintenance_requests
WHERE request_id = 1;

-- Check whether this repair still appears among unfinished requests.
SELECT request_id, description, status
FROM maintenance_requests
WHERE request_id = 1
  AND status IN ('Open', 'In Progress');
  
USE dormitory_maintenance;
INSERT INTO maintenance_requests
    (room_id, technician_id, description, status, reported_at, resolved_at)
WITH RECURSIVE numbers (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 1000
)
SELECT r.room_id,
       CASE WHEN n <= 10 THEN NULL ELSE t.technician_id END,
       CONCAT('Performance sample ', n),
       CASE WHEN n <= 10 THEN 'Open' ELSE 'Resolved' END,
       '2026-09-01 09:00:00',
       CASE WHEN n <= 10 THEN NULL ELSE '2026-09-02 10:00:00' END
FROM rooms AS r
JOIN buildings AS b ON b.building_id = r.building_id
CROSS JOIN numbers
CROSS JOIN technicians AS t
WHERE b.building_name = 'Building A'
  AND r.room_number = '204'
  AND t.full_name = 'Alex Chen'
  AND t.specialty = 'Electrical';

SELECT status, COUNT(*) AS sample_requests
FROM maintenance_requests
WHERE description LIKE 'Performance sample %'
GROUP BY status;  

USE dormitory_maintenance;

SET @room_204_id = (
    SELECT r.room_id
    FROM rooms AS r
    JOIN buildings AS b ON b.building_id = r.building_id
    WHERE b.building_name = 'Building A'
      AND r.room_number = '204'
);

EXPLAIN
SELECT request_id, description, status
FROM maintenance_requests
WHERE room_id = @room_204_id
  AND status IN ('Open', 'In Progress');
  
USE dormitory_maintenance;

CREATE INDEX idx_requests_room_status
    ON maintenance_requests (room_id, status);

SET @room_204_id = (
    SELECT r.room_id
    FROM rooms AS r
    JOIN buildings AS b ON b.building_id = r.building_id
    WHERE b.building_name = 'Building A'
      AND r.room_number = '204'
);

EXPLAIN
SELECT request_id, description, status
FROM maintenance_requests
WHERE room_id = @room_204_id
  AND status IN ('Open', 'In Progress');