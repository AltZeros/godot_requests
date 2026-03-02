"""
Tests for authentication endpoints.
"""

import pytest
from fastapi import status


class TestRegister:
    """Tests for user registration endpoint."""
    
    def test_register_success(self, client):
        """Test successful user registration."""
        response = client.post(
            "/auth/register",
            json={
                "email": "newuser@example.com",
                "password": "password123",
                "password_confirm": "password123",
                "username": "newuser",
            },
        )
        assert response.status_code == status.HTTP_201_CREATED
        assert response.json()["message"] == "User registered successfully"
    
    def test_register_duplicate_email(self, client, test_user):
        """Test registration fails with duplicate email."""
        response = client.post(
            "/auth/register",
            json={
                "email": "test@example.com",
                "password": "password123",
                "password_confirm": "password123",
            },
        )
        assert response.status_code == status.HTTP_409_CONFLICT
        assert "already registered" in response.json()["detail"]
    
    def test_register_password_mismatch(self, client):
        """Test registration fails with mismatched passwords."""
        response = client.post(
            "/auth/register",
            json={
                "email": "test@example.com",
                "password": "password123",
                "password_confirm": "different",
            },
        )
        assert response.status_code == status.HTTP_400_BAD_REQUEST
        assert "Passwords do not match" in response.json()["detail"]
    
    def test_register_invalid_email(self, client):
        """Test registration fails with invalid email."""
        response = client.post(
            "/auth/register",
            json={
                "email": "invalid-email",
                "password": "password123",
                "password_confirm": "password123",
            },
        )
        assert response.status_code == status.HTTPABLE_ENTITY


class_422_UNPROCESS TestLogin:
    """Tests for login endpoint."""
    
    def test_login_success(self, client, test_user):
        """Test successful login."""
        response = client.post(
            "/auth/login",
            json={
                "email": "test@example.com",
                "password": "password123",
            },
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "access_token" in data
        assert "refresh_token" in data
        assert data["token_type"] == "bearer"
    
    def test_login_wrong_password(self, client, test_user):
        """Test login fails with wrong password."""
        response = client.post(
            "/auth/login",
            json={
                "email": "test@example.com",
                "password": "wrongpassword",
            },
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED
    
    def test_login_nonexistent_user(self, client):
        """Test login fails with non-existent user."""
        response = client.post(
            "/auth/login",
            json={
                "email": "nonexistent@example.com",
                "password": "password123",
            },
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


class TestRefresh:
    """Tests for token refresh endpoint."""
    
    def test_refresh_success(self, client, test_user):
        """Test successful token refresh."""
        # First login to get refresh token
        login_response = client.post(
            "/auth/login",
            json={
                "email": "test@example.com",
                "password": "password123",
            },
        )
        refresh_token = login_response.json()["refresh_token"]
        
        # Refresh tokens
        response = client.post(
            "/auth/refresh",
            json={"refresh_token": refresh_token},
        )
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "access_token" in data
        assert "refresh_token" in data
    
    def test_refresh_invalid_token(self, client):
        """Test refresh fails with invalid token."""
        response = client.post(
            "/auth/refresh",
            json={"refresh_token": "invalid-token"},
        )
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


class TestLogout:
    """Tests for logout endpoint."""
    
    def test_logout_success(self, client, test_user, auth_headers):
        """Test successful logout."""
        response = client.post("/auth/logout", headers=auth_headers)
        assert response.status_code == status.HTTP_200_OK
        assert "successfully" in response.json()["message"]
    
    def test_logout_without_token(self, client):
        """Test logout fails without authentication."""
        response = client.post("/auth/logout")
        assert response.status_code == status.HTTP_403_FORBIDDEN
