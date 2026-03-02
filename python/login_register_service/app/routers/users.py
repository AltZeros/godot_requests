"""
User router: profile management endpoints.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.schemas.user import (
    UserResponse,
    UserUpdate,
    ChangePasswordRequest,
    MessageResponse,
    ErrorResponse,
)
from app.utils.auth import hash_password, verify_password
from app.utils.dependencies import get_current_user


router = APIRouter(prefix="/users", tags=["Users"])


@router.get(
    "/me",
    response_model=UserResponse,
    summary="Get current user",
    description="Returns the currently authenticated user's profile.",
)
def get_me(current_user: User = Depends(get_current_user)) -> UserResponse:
    """
    Get the current authenticated user's profile.
    
    Returns user data without sensitive information.
    """
    return UserResponse.model_validate(current_user)


@router.put(
    "/me",
    response_model=UserResponse,
    responses={
        409: {"model": ErrorResponse, "description": "Email or username already exists"},
    },
    summary="Update user profile",
    description="Updates the current user's profile (username and/or email).",
)
def update_profile(
    update_data: UserUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> UserResponse:
    """
    Update the current user's profile.
    
    Can update username and/or email. Both must be unique.
    """
    # Check email uniqueness if provided
    if update_data.email and update_data.email != current_user.email:
        existing = db.query(User).filter(User.email == update_data.email).first()
        if existing:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Email already in use",
            )
        current_user.email = update_data.email
    
    # Check username uniqueness if provided
    if update_data.username and update_data.username != current_user.username:
        existing = (
            db.query(User)
            .filter(User.username == update_data.username)
            .first()
        )
        if existing:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Username already taken",
            )
        current_user.username = update_data.username
    
    db.commit()
    db.refresh(current_user)
    
    return UserResponse.model_validate(current_user)


@router.put(
    "/me/password",
    response_model=MessageResponse,
    responses={
        400: {"model": ErrorResponse, "description": "Current password is wrong"},
    },
    summary="Change password",
    description="Changes the current user's password.",
)
def change_password(
    password_data: ChangePasswordRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> MessageResponse:
    """
    Change the current user's password.
    
    Requires current password for security.
    """
    # Verify current password
    if not verify_password(password_data.current_password, current_user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Current password is incorrect",
        )
    
    # Hash and update new password
    current_user.hashed_password = hash_password(password_data.new_password)
    db.commit()
    
    return MessageResponse(message="Password changed successfully")


@router.delete(
    "/me",
    response_model=MessageResponse,
    summary="Delete account",
    description="Permanently deletes the current user's account.",
)
def delete_account(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
) -> MessageResponse:
    """
    Delete the current user's account.
    
    This action is permanent and cannot be undone.
    """
    db.delete(current_user)
    db.commit()
    
    return MessageResponse(message="Account deleted successfully")
