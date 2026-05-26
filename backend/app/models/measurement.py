import uuid
from datetime import datetime
from sqlalchemy import String, Float, ForeignKey, DateTime, func, JSON, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from app.core.database import Base

class Measurement(Base):
    __tablename__ = "measurements"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    project_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("projects.id", ondelete="CASCADE"))
    media_file_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("media_files.id"), nullable=True)
    measurement_type: Mapped[str] = mapped_column(String(50))  # distance | area
    value_meters: Mapped[float] = mapped_column(Float, nullable=True)
    value_area_m2: Mapped[float] = mapped_column(Float, nullable=True)
    label: Mapped[str] = mapped_column(String(255), nullable=True)
    confidence: Mapped[float] = mapped_column(Float, default=1.0)
    pixel_coords: Mapped[dict] = mapped_column(JSON, default=list)
    gps_location: Mapped[dict] = mapped_column(JSON, nullable=True)  # {lat, lng}
    depth_data: Mapped[dict] = mapped_column(JSON, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime, server_default=func.now())

    project = relationship("Project", back_populates="measurements")
    media_file = relationship("MediaFile", back_populates="measurements")
