export interface User {
  id: string
  email: string
  full_name: string
  role: string
}

export interface Project {
  id: string
  name: string
  description?: string
  created_at: string
  updated_at: string
}

export interface Measurement {
  id: string
  measurement_type: 'distance' | 'area'
  value_meters?: number
  value_area_m2?: number
  label?: string
  confidence: number
  created_at: string
}

export interface CalibrationParams {
  camera_height_m: number
  fov_horizontal_deg: number
  fov_vertical_deg: number
  image_width_px: number
  image_height_px: number
  scale_factor: number
}

export interface GpsPoint {
  lat: number
  lng: number
  timestamp: string
  altitude?: number
}

export interface Anomaly {
  id: string
  anomaly_type: string
  severity: 'baja' | 'media' | 'alta' | 'critica'
  description?: string
  detected_date: string
}
