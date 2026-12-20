USE dormitory_maintenance;

-- List the four project tables.
SHOW TABLES;

-- Verify the completed repair and its location.
SELECT mr.request_id, b.building_name, r.room_number,
       mr.description, t.full_name AS technician,
       mr.status, mr.resolved_at
FROM maintenance_requests AS mr
JOIN rooms AS r ON r.room_id = mr.room_id
JOIN buildings AS b ON b.building_id = r.building_id
LEFT JOIN technicians AS t ON t.technician_id = mr.technician_id
WHERE mr.request_id = 1;

-- Verify the performance index.
SHOW INDEX FROM maintenance_requests
WHERE Key_name = 'idx_requests_room_status';