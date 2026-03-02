"""
Pydantic schemas for User data validation and serialization.
"""

from datetime import datetime
from pydantic import BaseModel, EmailStr, Field


# --- User schemas ---

class UserBase(BaseModel):
    """Base user schema with common fields."""
    email: EmailStr
    username: str | None = None


class UserCreate(UserBase):
    """Schema for creating a new user."""
    password: str = Field(..., min_length=8, max_length=100)
    password_confirm: str = Field(..., min_length=8, max_length=100)
    
    class Config:
        from_attributes = True


class UserUpdate(BaseModel):
    """Schema for updating user profile."""
    username: str | None = None
    email: EmailStr | None = None


class UserResponse(UserBase):
    """Schema for user response (without sensitive data)."""
    id: int
    role: str
    is_active: bool
    created_at: datetime
    updated_at: datetime | None = None
    
    class Config:
        from_attributes = True


class UserInDB(UserResponse):
    """Schema for user in database (includes hashed password)."""
    hashed_password: str


# --- Token schemas ---

class Token(BaseModel):
    """Token response schema."""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class TokenPayload(BaseModel):
    """JWT token payload schema."""
    sub: str
    exp: int
    type: str


class TokenRefresh(BaseModel):
    """Schema for token refresh request."""
    refresh_token: str


# --- Auth schemas ---

class LoginRequest(BaseModel):
    """Schema for login request."""
    email: EmailStr
    password: str


class MessageResponse(BaseModel):
    """Generic message response."""
    message: str


class ErrorResponse(BaseModel):
    """Error response schema."""
    detail: str


class ChangePasswordRequest(BaseModel):
    """Schema for changing password."""
    current_password: str
    new_password: str = Field(..., min_length=8, max_length=100)


class RoleUpdateRequest(BaseModel):
    """Schema for updating user role (admin)."""
    role: str = Field(..., pattern="^(user|admin)$")


class UserListResponse(BaseModel):
    """Schema for user list response (paginated)."""
    users: list[UserResponse]
    total: int
    page: int
    per_page: int
