"""
Motor de Fotogrametría Inversa — Tecvial Roadvision
Convierte píxeles en coordenadas métricas reales.
"""
import numpy as np
from typing import List, Tuple, Optional
from dataclasses import dataclass, field

@dataclass
class CalibrationParams:
    camera_height_m: float = 1.6
    fov_horizontal_deg: float = 120.0
    fov_vertical_deg: float = 90.0
    image_width_px: int = 1920
    image_height_px: int = 1080
    scale_factor: float = 1.0

    @property
    def focal_length_x(self) -> float:
        """Distancia focal en píxeles (eje X)"""
        return self.image_width_px / (2 * np.tan(np.radians(self.fov_horizontal_deg / 2)))

    @property
    def focal_length_y(self) -> float:
        """Distancia focal en píxeles (eje Y)"""
        return self.image_height_px / (2 * np.tan(np.radians(self.fov_vertical_deg / 2)))

    @property
    def principal_point(self) -> Tuple[float, float]:
        return (self.image_width_px / 2, self.image_height_px / 2)


@dataclass
class MeasurementResult:
    type: str
    value_meters: Optional[float] = None
    value_area_m2: Optional[float] = None
    confidence: float = 1.0
    depth_data: dict = field(default_factory=dict)


class MeasurementEngine:
    """
    Implementa fotogrametría inversa simplificada.
    
    Modelo matemático:
        θx = arctan((u - cx) / fx)
        θy = arctan((v - cy) / fy)
        X  = h * tan(θx) * scale_factor
        Y  = h * tan(θy) * scale_factor
        d  = sqrt((X2-X1)² + (Y2-Y1)²)
    """

    def __init__(self, calib: CalibrationParams):
        self.calib = calib

    def pixel_to_world(self, u: int, v: int, depth_z: float = 0.0) -> Tuple[float, float, float]:
        cx, cy = self.calib.principal_point
        theta_x = np.arctan((u - cx) / self.calib.focal_length_x)
        theta_y = np.arctan((v - cy) / self.calib.focal_length_y)
        X = self.calib.camera_height_m * np.tan(theta_x) * self.calib.scale_factor
        Y = self.calib.camera_height_m * np.tan(theta_y) * self.calib.scale_factor
        return X, Y, depth_z

    def measure_distance(self, p1: Tuple[int, int], p2: Tuple[int, int]) -> MeasurementResult:
        X1, Y1, _ = self.pixel_to_world(*p1)
        X2, Y2, _ = self.pixel_to_world(*p2)
        distance = float(np.sqrt((X2 - X1) ** 2 + (Y2 - Y1) ** 2))

        # Confianza: penaliza píxeles en bordes
        cx, cy = self.calib.principal_point
        max_r = np.sqrt(cx ** 2 + cy ** 2)
        r1 = np.sqrt((p1[0] - cx) ** 2 + (p1[1] - cy) ** 2)
        r2 = np.sqrt((p2[0] - cx) ** 2 + (p2[1] - cy) ** 2)
        confidence = float(1.0 - 0.2 * max(r1, r2) / max_r)

        return MeasurementResult(type="distance", value_meters=distance, confidence=confidence)

    def measure_area(self, pixels: List[Tuple[int, int]]) -> MeasurementResult:
        if len(pixels) < 3:
            raise ValueError("Se necesitan al menos 3 puntos para medir área")
        world = [self.pixel_to_world(u, v) for u, v in pixels]
        xs = [p[0] for p in world]
        ys = [p[1] for p in world]
        n = len(xs)
        area = abs(sum(xs[i] * ys[(i+1) % n] - xs[(i+1) % n] * ys[i] for i in range(n))) / 2
        return MeasurementResult(type="area", value_area_m2=float(area), confidence=0.9)

    def calibrate(self, p1: Tuple[int, int], p2: Tuple[int, int], real_distance_m: float) -> float:
        """Calcula factor de escala a partir de dos puntos con distancia conocida."""
        result = self.measure_distance(p1, p2)
        if result.value_meters and result.value_meters > 0:
            self.calib.scale_factor = real_distance_m / result.value_meters
        return self.calib.scale_factor
