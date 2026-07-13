from sqlalchemy import Column, String, Numeric, Date, DateTime, ForeignKey, JSON
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from geoalchemy2 import Geometry
import uuid
from app.database import engine
from sqlalchemy.orm import declarative_base

Base = declarative_base()

class Farmer(Base):
    __tablename__ = "farmers"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    phone_number = Column(String(15), unique=True, nullable=False)
    full_name = Column(String(100))
    location = Column(Geometry(geometry_type='POINT', srid=4326))
    county = Column(String(50))
    primary_crop = Column(String(50))
    created_at = Column(DateTime(timezone=True), server_default=func.now())

class SoilReading(Base):
    __tablename__ = "soil_readings"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    farmer_id = Column(UUID(as_uuid=True), ForeignKey("farmers.id"))
    location = Column(Geometry(geometry_type='POINT', srid=4326), nullable=False)
    ph = Column(Numeric(4, 2))
    nitrogen = Column(Numeric(8, 2))
    phosphorus = Column(Numeric(8, 2))
    potassium = Column(Numeric(8, 2))
    data_source = Column(String(20), default="manual")
    reading_date = Column(Date, nullable=False)

class UssdSession(Base):
    __tablename__ = "ussd_sessions"
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    phone_number = Column(String(15), nullable=False)
    session_state = Column(String(50), default="start")
    session_data = Column(JSON)
    last_interaction = Column(DateTime(timezone=True), server_default=func.now())