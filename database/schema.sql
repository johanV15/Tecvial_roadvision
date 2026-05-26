-- Tecvial Roadvision — Schema SQL
-- Requiere PostgreSQL 15+ con extensión PostGIS

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;

-- ─── USERS ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email           VARCHAR(255) UNIQUE NOT NULL,
    hashed_password VARCHAR(255) NOT NULL,
    full_name       VARCHAR(255) NOT NULL,
    role            VARCHAR(50)  NOT NULL DEFAULT 'engineer',
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ─── PROJECTS ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS projects (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name        VARCHAR(255) NOT NULL,
    description TEXT,
    metadata    JSONB DEFAULT '{}',
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_projects_user_id ON projects(user_id);

-- ─── MEDIA FILES ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS media_files (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id  UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    file_type   VARCHAR(50) NOT NULL,  -- video_360 | image | gpx
    file_path   VARCHAR(500) NOT NULL,
    file_size   INTEGER,
    duration    FLOAT,
    metadata    JSONB DEFAULT '{}',
    created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_media_files_project_id ON media_files(project_id);

-- ─── GPS TRACKS ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS gps_tracks (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id      UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    media_file_id   UUID REFERENCES media_files(id),
    track_geometry  GEOMETRY(LINESTRING, 4326),
    points_count    INTEGER DEFAULT 0,
    metadata        JSONB DEFAULT '{}',
    created_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_gps_tracks_project_id ON gps_tracks(project_id);
CREATE INDEX idx_gps_tracks_geometry ON gps_tracks USING GIST(track_geometry);

-- ─── GPS POINTS ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS gps_points (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    track_id    UUID NOT NULL REFERENCES gps_tracks(id) ON DELETE CASCADE,
    location    GEOMETRY(POINT, 4326) NOT NULL,
    timestamp   TIMESTAMP NOT NULL,
    altitude    FLOAT,
    accuracy    FLOAT,
    speed       FLOAT
);
CREATE INDEX idx_gps_points_track_id ON gps_points(track_id);
CREATE INDEX idx_gps_points_location ON gps_points USING GIST(location);
CREATE INDEX idx_gps_points_timestamp ON gps_points(timestamp);

-- ─── MEASUREMENTS ────────────────────────────────────
CREATE TABLE IF NOT EXISTS measurements (
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id          UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    media_file_id       UUID REFERENCES media_files(id),
    measurement_type    VARCHAR(50) NOT NULL,  -- distance | area
    value_meters        FLOAT,
    value_area_m2       FLOAT,
    label               VARCHAR(255),
    confidence          FLOAT DEFAULT 1.0,
    pixel_coords        JSONB DEFAULT '[]',
    gps_location        GEOMETRY(POINT, 4326),
    depth_data          JSONB,
    metadata            JSONB DEFAULT '{}',
    created_at          TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_measurements_project_id ON measurements(project_id);
CREATE INDEX idx_measurements_gps_location ON measurements USING GIST(gps_location);

-- ─── ANOMALIES ───────────────────────────────────────
CREATE TABLE IF NOT EXISTS anomalies (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id      UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    anomaly_type    VARCHAR(100) NOT NULL,  -- hueco | grieta | rodadura | señalizacion
    location        GEOMETRY(POINT, 4326),
    severity        VARCHAR(50) DEFAULT 'media',  -- baja | media | alta | critica
    description     TEXT,
    detected_date   TIMESTAMP NOT NULL DEFAULT NOW(),
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_anomalies_project_id ON anomalies(project_id);
CREATE INDEX idx_anomalies_location ON anomalies USING GIST(location);

-- ─── ANOMALY_MEASUREMENTS ────────────────────────────
CREATE TABLE IF NOT EXISTS anomaly_measurements (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    anomaly_id      UUID NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE,
    measurement_id  UUID NOT NULL REFERENCES measurements(id) ON DELETE CASCADE,
    is_primary      BOOLEAN DEFAULT false,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE(anomaly_id, measurement_id)
);

-- ─── GIS LAYERS ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS gis_layers (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id  UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    layer_name  VARCHAR(255) NOT NULL,
    layer_type  VARCHAR(100) NOT NULL,  -- anomalies | gps_track | custom
    features    JSONB DEFAULT '{"type":"FeatureCollection","features":[]}',
    metadata    JSONB DEFAULT '{}',
    created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_gis_layers_project_id ON gis_layers(project_id);

-- ─── INSPECTIONS (Etapa 2) ───────────────────────────
CREATE TABLE IF NOT EXISTS inspections (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id      UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    anomaly_id      UUID NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE,
    inspection_date TIMESTAMP NOT NULL DEFAULT NOW(),
    area_m2         FLOAT,
    length_m        FLOAT,
    width_m         FLOAT,
    depth_m         FLOAT,
    severity        VARCHAR(50),
    photo_url       VARCHAR(500),
    notes           TEXT,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_inspections_anomaly_id ON inspections(anomaly_id);
CREATE INDEX idx_inspections_date ON inspections(inspection_date);

-- ─── DEGRADATION ANALYSIS (Etapa 2) ──────────────────
CREATE TABLE IF NOT EXISTS degradation_analysis (
    id                              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    anomaly_id                      UUID NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE,
    inspection_id_1                 UUID NOT NULL REFERENCES inspections(id),
    inspection_id_2                 UUID NOT NULL REFERENCES inspections(id),
    area_change_percent             FLOAT,
    time_days                       INTEGER,
    degradation_rate_per_month      FLOAT,
    confidence                      FLOAT DEFAULT 1.0,
    projection_intervention_months  INTEGER,
    created_at                      TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ─── PRIORITY INDEX (Etapa 2) ────────────────────────
CREATE TABLE IF NOT EXISTS priority_index (
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    anomaly_id          UUID UNIQUE NOT NULL REFERENCES anomalies(id) ON DELETE CASCADE,
    severity_score      FLOAT DEFAULT 0,
    degradation_score   FLOAT DEFAULT 0,
    traffic_score       FLOAT DEFAULT 0,
    overall_priority    FLOAT DEFAULT 0,
    priority_level      VARCHAR(50) DEFAULT 'baja',  -- baja | media | alta | critica
    intervention_status VARCHAR(50) DEFAULT 'pending',
    created_at          TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ─── REPORTS ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS reports (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    project_id      UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id),
    report_type     VARCHAR(100) NOT NULL,  -- pdf | geojson | kml | dxf
    title           VARCHAR(255) NOT NULL,
    file_path       VARCHAR(500),
    metadata        JSONB DEFAULT '{}',
    created_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_reports_project_id ON reports(project_id);
