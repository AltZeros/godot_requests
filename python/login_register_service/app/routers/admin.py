"""
Admin router: user management endpoints.
"""

from typing import Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import func

from app.database import get_db
from app.models.user import User
from app.schemas.user import (
    UserResponse,
    UserListResponse,
    RoleUpdateRequest,
    MessageResponse,
    ErrorResponse,
)
from app.utils.dependencies import get_current_user, require_admin


router = APIRouter(prefix="/admin", tags=["Admin"])


@router.get(
    "/users",
    response_model=UserListResponse,
    summary="List all users",
    description="Returns a paginated list of all users (admin only).",
)
def list_users(
    page: int = Query(1, ge=1, description="Page number"),
    per_page: int = Query(10, ge=1, le=100, description="Items per page"),
    current_user: User = Depends(require_admin),
    db: Session = Depends(get_db)
) -> UserListResponse:
    """
    List all users with pagination (admin only).
    """
    # Count total users
    total = db.query(func.count(User.id)).scalar()
    
    # Calculate offset
    offset = (page - 1) * per_page
    
    # Get users
    users = (
        db.query(User)
        .order_by(User.created_at.desc())
        .offset(offset)
        .limit(per_page)
        .all()
    )
    
    return UserListResponse(
        users=[UserResponse.model_validate(u) for u in users],
        total=total,
        page=page,
        per_page=per_page,
    )


@router.put(
    "/users/{user_id}/role",
    response_model=UserResponse,
    responses={
        404: {"model": ErrorResponse, "description": "User not found"},
    },
    summary="Update user role",
    description="Changes a user's role (admin only).",
)
def update_user_role(
    user_id: int,
    role_data: RoleUpdateRequest,
    current_user: User = Depends(require_admin),
    db: Session = Depends(get_db)
) -> UserResponse:
    """
    Update a user's role.
    
    Can set role to 'user' or 'admin'.
    """
    # Find user
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found",
        )
    
    # Prevent demoting yourself
    if user.id == current_user.id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot change your own role",
        )
    
    # Update role
    user.role = role_data.role
    db.commit()
    db.refresh(user)
    
    return UserResponse.model_validate(user)


@router.get(
    "/users/{user_id}",
    response_model=UserResponse,
    responses={
        404: {"model": ErrorResponse, "description": "User not found"},
    },
    summary="Get user by ID",
    description="Returns a specific user's profile (admin only).",
)
def get_user_by_id(
    user_id: int,
    current_user: User = Depends(require_admin),
    db: Session = Depends(get_db)
) -> UserResponse:
    """
    Get a specific user's profile by ID (admin only).
    """
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found",
        )
    
    return UserResponse.model_validate(user)
