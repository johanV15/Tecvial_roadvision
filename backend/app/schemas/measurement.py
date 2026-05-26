from pydantic import BaseModel, Field
from typing import List, Optional, Tuple
import uuid

class PixelPoint(BaseModel):
    x: int
    y: int
    depth_confidence: float = 1.0

class CalibrationParams(BaseModel):
    camera_height_m: float = Field(default=1.6, gt=0)
    fov_horizontal_deg: float = Field(default=120.0, gt=0, le=360)
    fov_vertical_deg: float = Field(default=90.0, gt=0, le=180)
    image_width_px: int = Field(default=1920, gt=0)
    image_height_px: int = Field(default=1080, gt=0)
    scale_factor: float = Field(default=1.0, gt=0)

class MeasurementCreate(BaseModel):
    project_id: uuid.UUID
    media_file_id: Optional[uuid.UUID] = None
    measurement_type: str  # "distance" | "area"
    pixel_coords: List[PixelPoint]
    label: Optional[str] = None
    calibration: Optional[CalibrationParams] = None

class MeasurementOut(BaseModel):
    id: uuid.UUID
    measurement_type: str
    value_meters: Optional[float]
    value_area_m2: Optional[float]
    confidence: float
    label: Optional[str]

    model_config = {"from_attributes": True}
