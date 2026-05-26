"""
Módulo de estimación de profundidad usando DepthAnything.
"""
import numpy as np
from typing import Tuple, Optional
from PIL import Image

class DepthEstimator:
    def __init__(self, model_name: str = "LiheYoung/depth-anything-large-hf", device: str = "cpu"):
        self.model_name = model_name
        self.device = device
        self._pipe = None

    def _load_model(self):
        if self._pipe is None:
            from transformers import pipeline
            self._pipe = pipeline(task="depth-estimation", model=self.model_name, device=self.device)

    def estimate(self, image_path: str) -> np.ndarray:
        """Retorna mapa de profundidad normalizado [0, 1]."""
        self._load_model()
        image = Image.open(image_path).convert("RGB")
        result = self._pipe(image)
        depth = np.array(result["depth"], dtype=np.float32)
        d_min, d_max = depth.min(), depth.max()
        if d_max > d_min:
            depth = (depth - d_min) / (d_max - d_min)
        return depth

    def get_depth_at(self, depth_map: np.ndarray, u: int, v: int) -> Optional[float]:
        h, w = depth_map.shape
        if 0 <= v < h and 0 <= u < w:
            return float(depth_map[v, u])
        return None
