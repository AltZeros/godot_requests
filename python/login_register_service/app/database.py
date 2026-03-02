"""
Database connection and session management.
"""

import psycopg2
from sqlalchemy import create_engine, text
from sqlalchemy.exc import OperationalError
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

from app.config import get_settings


settings = get_settings()

# Create engine
engine = create_engine(
    settings.database_url,
    pool_pre_ping=True,
    pool_size=5,
    max_overflow=10,
)

# Session factory
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base class for models
Base = declarative_base()


def create_database_if_not_exists():
    """Create the database if it doesn't exist."""
    try:
        # Try to connect to the database
        with engine.connect() as conn:
            pass
    except OperationalError:
        # Database doesn't exist, create it using psycopg2 directly
        conn = psycopg2.connect(
            host=settings.database_host,
            port=settings.database_port,
            user=settings.database_user,
            password=settings.database_password,
            database="postgres",
        )
        conn.autocommit = True
        cursor = conn.cursor()
        cursor.execute(f'CREATE DATABASE "{settings.database_name}"')
        cursor.close()
        conn.close()


def get_db():
    """Dependency for getting database session."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def init_db():
    """Initialize database tables."""
    Base.metadata.create_all(bind=engine)
