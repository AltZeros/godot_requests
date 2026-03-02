# Project Structure

Complete folder structure of the api_tests project with descriptions.

```
api_tests/
├── addons/                              # Godot plugins
│   └── godot_requests/                  # HTTP client addon for Godot 4.x
│       ├── src/
│       │   ├── autoload/                # Autoload scripts (singletons)
│       │   │   └── request.gd          # Public API (Facade)
│       │   ├── core/                   # Core functionality
│       │   │   ├── request_client.gd   # State, queue, retries
│       │   │   ├── request_sender.gd  # Real HTTPRequest wrapper
│       │   │   └── request_response.gd # Response wrapper class
│       │   └── utils/                  # Utility functions
│       │       ├── headers.gd          # Header utilities
│       │       ├── url.gd              # URL utilities
│       │       └── errors.gd           # Error definitions
│       ├── plugin.cfg                  # Plugin configuration
│       ├── plugin.gd                   # Plugin script
│       ├── README.md                   # Addon documentation
│       └── LICENSE                     # MIT License
│
├── examples/                           # Example scenes and scripts
│   ├── login_register/                 # Login/register UI examples
│   │   ├── env.gd                     # Environment config resource
│   │   ├── env.tres                   # Environment resource file
│   │   ├── login.gd                   # Login UI controller
│   │   ├── login.tscn                 # Login scene
│   │   ├── register.gd                # Register UI controller
│   │   ├── register.tscn              # Register scene
│   │   ├── main.tscn                  # Main container scene
│   │   ├── hello_user.gd              # User profile example
│   │   ├── hello_user.tscn            # User profile scene
│   │   └── login_register_buttons.gd # Shared button handlers
│   └── test/                          # Test scenes
│       ├── test.gd                    # Test controller
│       └── test.tscn                   # Test scene
│
├── python/                             # Python backend
│   └── login_register_service/         # FastAPI auth service
│       ├── main.py                     # Main launcher (START HERE)
│       ├── app/                        # Application module
│       │   ├── main.py                 # FastAPI entry point
│       │   ├── config.py               # Settings (Pydantic)
│       │   ├── database.py            # PostgreSQL connection
│       │   ├── models/                 # SQLAlchemy models
│       │   │   ├── __init__.py
│       │   │   └── user.py            # User, RevokedToken
│       │   ├── schemas/               # Pydantic schemas
│       │   │   ├── __init__.py
│       │   │   └── user.py            # User schemas
│       │   ├── routers/               # API route handlers
│       │   │   ├── __init__.py
│       │   │   ├── auth.py            # Auth endpoints
│       │   │   ├── users.py           # User endpoints
│       │   │   └── admin.py           # Admin endpoints
│       │   └── utils/                 # Utility modules
│       │       ├── __init__.py
│       │       ├── auth.py            # JWT, bcrypt utils
│       │       └── dependencies.py     # Auth dependencies
│       ├── tests/                     # Pytest tests
│       │   ├── __init__.py
│       │   ├── conftest.py            # Pytest fixtures
│       │   └── test_auth.py           # Auth tests
│       ├── requirements.txt           # Python dependencies
│       ├── .env.example              # Environment template
│       ├── README.md                  # Service documentation
│       └── LICENSE                    # MIT License
│
├── LICENSE                             # Root MIT License
└── README.md                           # Project overview
```

---

## Legend

| Symbol | Meaning |
|--------|----------|
| `/` | Directory (folder) |
| `.gd` | GDScript file (Godot) |
| `.tscn` | Godot scene file |
| `.tres` | Godot resource file |
| `.py` | Python file |
| `.cfg` | Configuration file |
| `.txt` | Text file |
| `.example` | Template file (copy as .env) |

---

## Quick Reference

### Getting Started

| File | Purpose |
|------|---------|
| `python/login_register_service/main.py` | **START HERE** - Main launcher |
| `python/login_register_service/.env.example` | Environment template |

### Key Files

| File | Purpose |
|------|---------|
| `addons/godot_requests/src/autoload/request.gd` | Main Request API |
| `python/login_register_service/app/main.py` | FastAPI entry point |
| `examples/login_register/login.gd` | Login example |
| `examples/login_register/register.gd` | Register example |

### Port Assignments

| Service | Port |
|---------|------|
| Godot Editor | 0.0.0.0 (editor) |
| Python Backend | 8000 |

---

*See also: [Root README](README.md), [Addon README](addons/godot_requests/README.md), [Backend README](python/login_register_service/README.md)*
