# Login Register Service

FastAPI + PostgreSQL micro-service for user authentication with JWT tokens.

## Features

- **User Registration** - Create new accounts with email and password
- **Login/Logout** - JWT-based authentication with access and refresh tokens
- **Profile Management** - Update username, email, and password
- **Admin Panel** - List users, update roles
- **OpenAPI Documentation** - Auto-generated docs at `/docs`

## Tech Stack

- **FastAPI** - Modern Python web framework
- **PostgreSQL** - Database
- **SQLAlchemy** - ORM
- **Pydantic** - Data validation
- **JWT** - Token-based auth
- **Bcrypt** - Password hashing

## Requirements

- **PostgreSQL** database (required)
- Python 3.9+

## Quick Start

### 1. Run with Command-Line Arguments

Pass credentials as arguments (defaults used if not specified):

```bash
cd python/login_register_service

# Run with default settings
python main.py

# Custom database credentials
python main.py --host localhost --user postgres --password yourpassword

# Custom host and port
python main.py --host 192.168.1.100 --port 5433

# Show configuration info
python main.py --info

# Setup database only
python main.py --setup
```

### Available Arguments

| Argument | Description | Default |
|----------|-------------|---------|
| `--host` | Database host | localhost |
| `--port` | Database port | 5432 |
| `--name` | Database name | login_register |
| `--user` | Database user | postgres |
| `--password` | Database password | postgres |
| `--secret-key` | JWT secret key | auto-generated |
| `--server-host` | Server host | 0.0.0.0 |
| `--server-port` | Server port | 8000 |
| `--no-reload` | Disable auto-reload | False |

### Manual Setup (Alternative)

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # Linux/Mac
# or
.\venv\Scripts\activate  # Windows

# Install dependencies
pip install -r requirements.txt

# Run with uvicorn
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## API Endpoints

### Authentication

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/auth/register` | Register new user |
| POST | `/auth/login` | Login, returns tokens |
| POST | `/auth/refresh` | Refresh access token |
| POST | `/auth/logout` | Logout (revoke token) |

### Users (Authenticated)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/users/me` | Get current user profile |
| PUT | `/users/me` | Update profile |
| PUT | `/users/me/password` | Change password |
| DELETE | `/users/me` | Delete account |

### Admin (Admin only)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/admin/users` | List all users |
| GET | `/admin/users/{id}` | Get user by ID |
| PUT | `/admin/users/{id}/role` | Update user role |

## Documentation

Access interactive API docs:

- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **OpenAPI JSON**: http://localhost:8000/openapi.json

## Testing

```bash
# Run tests
pytest

# Run with coverage
pytest --cov=app
```

## Folder Structure

See [PROJECT_STRUCTURE.md](../../STRUCTURE.md) for complete folder structure with descriptions.

### Quick Overview

```
python/login_register_service/
├── main.py            # Main launcher
├── app/
│   ├── main.py        # FastAPI entry point
│   ├── config.py      # Settings
│   ├── database.py    # DB connection
│   ├── models/        # User models
│   ├── schemas/       # Pydantic schemas
│   ├── routers/       # Auth, Users, Admin endpoints
│   └── utils/         # JWT, password utils
├── tests/             # Pytest tests
├── requirements.txt
└── README.md
```

## License

MIT
