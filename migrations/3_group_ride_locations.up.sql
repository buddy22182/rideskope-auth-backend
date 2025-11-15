-- Group ride member locations table (for real-time tracking during rides)
CREATE TABLE IF NOT EXISTS group_ride_member_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_ride_id UUID NOT NULL REFERENCES group_rides(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    timestamp TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE(group_ride_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_group_ride_member_locations_ride ON group_ride_member_locations(group_ride_id);
CREATE INDEX IF NOT EXISTS idx_group_ride_member_locations_user ON group_ride_member_locations(user_id);
CREATE INDEX IF NOT EXISTS idx_group_ride_member_locations_timestamp ON group_ride_member_locations(timestamp DESC);

