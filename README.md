# Godot Requests + Login Register Service

A complete full-stack solution for Godot 4.x games with a REST API backend.

## Overview

This project consists of two complementary components:

### 1. Godot Requests Addon

An HTTP client library for **Godot 4.x** inspired by Python's `requests` library.

**Features:**
- Simple, expressive API for HTTP requests (GET, POST, PUT, PATCH, DELETE, HEAD, OPTIONS)
- Async/await support (`await Request.rq_get(...)`)
- HTTP and network error handling
- Configurable timeouts
- Automatic retries with exponential backoff
- Global headers for auth tokens
- Typed APIResponse
- Clean architecture (client / sender / utils)

**Documentation:** See [addons/godot_requests/README.md](addons/godot_requests/README.md)

---

### 2. Login Register Service (Python)

A **FastAPI + PostgreSQL** micro-service for user authentication with JWT tokens.

**Features:**
- User registration and login/logout
- JWT-based authentication (access and refresh tokens)
- Profile management (update username, email, password)
- Admin panel (list users, update roles)
- Auto-generated OpenAPI documentation
- Password hashing with bcrypt

**Requirements:**
- **PostgreSQL** database (required)
- Python 3.9+

**Documentation:** See [python/login_register_service/README.md](python/login_register_service/README.md)

---

## Quick Start

### Run the Backend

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
| `--server-port` | Server port | 8000 |

### Use in Godot

1. Copy `addons/godot_requests/` to your Godot project
2. Enable the plugin in **Project → Project Settings → Plugins**
3. Use the `Request` autoload:

```gdscript
var response = await Request.rq_post(
    "http://localhost:8000/auth/login",
    {"email": email, "password": password}
)

if response.success:
    Request.set_auth_token(response.body["access_token"])
```

See example scenes in `examples/login_register/` for complete examples.

---

## Project Structure

See [STRUCTURE.md](STRUCTURE.md) for complete folder structure with descriptions.

### Quick Overview

```
api_tests/
├── addons/godot_requests/      # Godot HTTP client addon
├── examples/                   # Example scenes
│   ├── login_register/         # Login/register UI examples
│   └── test/                  # Test scenes
└── python/
    └── login_register_service/  # FastAPI + PostgreSQL backend
        ├── main.py             # Main launcher
        └── app/                # FastAPI application
```

---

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
| PUT | `/admin/users/{id}/role` | Update user role |

---

## License

MIT License - See [LICENSE](LICENSE)

---

## Resources

- **Project Structure:** [STRUCTURE.md](STRUCTURE.md)
- **Godot Requests Docs:** [addons/godot_requests/README.md](addons/godot_requests/README.md)
- **API Documentation:** http://localhost:8000/docs (when backend is running)
