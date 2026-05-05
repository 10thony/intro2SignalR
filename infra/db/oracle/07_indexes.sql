-- Non-unique supporting indexes (PK/UK already create indexes where needed).
SET DEFINE OFF

CREATE INDEX idx_item_category ON item (category_id);
CREATE INDEX idx_equipment_status ON equipment (status_id);
CREATE INDEX idx_equipment_assigned ON equipment (assigned_to);
CREATE INDEX idx_equipment_log_eq ON equipment_log (equipment_id);
CREATE INDEX idx_activity_user ON activity_log (user_id);
CREATE INDEX idx_activity_entity ON activity_log (entity_type, entity_id);
CREATE INDEX idx_activity_created ON activity_log (created_at);
