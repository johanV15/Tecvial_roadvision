import pytest
from app.services.measurement.engine import MeasurementEngine, CalibrationParams

@pytest.fixture
def engine():
    calib = CalibrationParams(
        camera_height_m=1.6,
        fov_horizontal_deg=120.0,
        image_width_px=1920,
        image_height_px=1080,
    )
    return MeasurementEngine(calib)

def test_focal_length(engine):
    assert engine.calib.focal_length_x > 0

def test_pixel_to_world_center(engine):
    # El píxel central debe mapearse a (0, 0)
    X, Y, _ = engine.pixel_to_world(960, 540)
    assert abs(X) < 0.01
    assert abs(Y) < 0.01

def test_measure_distance(engine):
    result = engine.measure_distance((400, 540), (800, 540))
    assert result.value_meters > 0
    assert 0 < result.confidence <= 1.0

def test_measure_area(engine):
    pixels = [(400, 400), (800, 400), (800, 700), (400, 700)]
    result = engine.measure_area(pixels)
    assert result.value_area_m2 > 0

def test_calibrate(engine):
    factor = engine.calibrate((400, 540), (800, 540), real_distance_m=2.0)
    assert factor > 0
