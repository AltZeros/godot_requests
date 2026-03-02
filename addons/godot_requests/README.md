# Godot Requests

An **HTTP library inspired by Python's `requests`**, designed specifically for **Godot 4.x**.

This addon provides a simple, expressive, and powerful API for making HTTP requests (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`, etc.) with support for:

- Await / async (`await Request.rq_get(...)`)
- HTTP and network error handling
- Configurable timeouts
- Automatic retries with exponential backoff
- Global headers for auth tokens
- Query parameters
- Typed APIResponse
- Clean architecture (client / sender / utils)

---

## Features

| Feature | Description |
|---------|-------------|
| **Async/Await** | Native Godot 4 async support |
| **All HTTP Methods** | GET, POST, PUT, PATCH, DELETE, HEAD, OPTIONS |
| **Error Handling** | Distinguish network errors from HTTP errors |
| **Retry Logic** | Exponential backoff for failed requests |
| **Auth Tokens** | Global Authorization header management |
| **Typed Responses** | Fully typed `APIResponse` class |
| **Configurable** | Project Settings for timeout, retries, concurrency |

---

## Philosophy

This addon **doesn't just wrap HTTPRequest**.

The goal is to offer an experience similar to:

```python
requests.get(url, params={}, headers={}, timeout=10)
```

While respecting:

- Godot's async model
- Its node system (`HTTPRequest`)
- Typed GDScript (as much as Godot allows)

---

## Installation

1. Copy the `addons/godot_requests/` folder into your Godot project
2. Go to **Project → Project Settings → Plugins**
3. Enable **Godot Requests**

The `Request` autoload will be registered automatically.

---

## Quick Start

### GET Request

```gdscript
var res = await Request.rq_get(
    "https://jsonplaceholder.typicode.com/posts/1"
)

if res.success:
    print(res.body["title"])
else:
    print(res.error_msg)
```

### GET with Query Parameters

```gdscript
var res = await Request.rq_get(
    "https://api.example.com/search",
    {"q": "godot", "page": 1}
)
```

### POST Request (JSON)

```gdscript
var payload = {
    "email": email,
    "password": password
}

var res = await Request.rq_post(
    "https://api.example.com/login",
    payload
)

if res.success:
    Request.set_auth_token(res.body.token)
```

---

## Authentication

### Set Global Auth Token

```gdscript
Request.set_auth_token("abc123")
```

This automatically injects:

```
Authorization: Bearer abc123
```

into all future requests.

### Clear Auth Token

```gdscript
Request.clear_auth_token()
```

---

## Supported HTTP Verbs

The `Request` facade exposes:

| Method | Function |
|--------|----------|
| GET | `rq_get(url, params={}, headers={})` |
| POST | `rq_post(url, data={}, headers={})` |
| PUT | `rq_put(url, data={}, headers={})` |
| PATCH | `rq_patch(url, data={}, headers={})` |
| DELETE | `rq_delete(url, headers={})` |
| HEAD | `rq_head(url, headers={})` |
| OPTIONS | `rq_options(url, headers={})` |

All methods internally call `RequestClient.request()`.

---

## APIResponse

All requests return an `APIResponse`:

```gdscript
class APIResponse:
    var success: bool
    var code: int
    var body: Variant
    var error_msg: String

    func is_network_error() -> bool
```

### Example

```gdscript
if res.success:
    print(res.body)
elif res.is_network_error():
    print("No internet connection")
else:
    print(res.code, res.error_msg)
```

---

## Configuration

All settings are available in **Project → Project Settings → Godot Requests**:

| Setting | Type | Default | Description |
|---------|------|---------|-------------|
| `default_timeout` | float | `8.0` | Default timeout (seconds) |
| `backoff_base` | float | `0.4` | Base for exponential backoff |
| `max_concurrent` | int | `8` | Max concurrent requests |

Settings are read once when the addon initializes.

---

## Folder Structure

See [PROJECT_STRUCTURE.md](../STRUCTURE.md) for complete folder structure with descriptions.

### Quick Overview

```
addons/godot_requests/
├── src/
│   ├── autoload/   → request.gd (Facade)
│   ├── core/       → Client, Sender, Response
│   └── utils/      → Headers, URL, Errors
├── plugin.cfg
├── plugin.gd
├── README.md
└── LICENSE
```

---

## Examples

Example scenes demonstrating usage are available in:

- **examples/login_register/** - Login and register UI examples
- **examples/test/** - Basic test scenes

---

## Typing Notes (Godot 4.x)

- GDScript **does not allow**:

```gdscript
var res: APIResponse = null # ❌
```

This is a language limitation, not an addon issue.

Use:

```gdscript
var res = null
```

or initialize after creating the instance.

---

## License

MIT License - See [LICENSE](LICENSE)

---

## Inspiration

- Python `requests`
- Axios
- Fetch API

Designed for **serious projects** in Godot 4.x.

---

## Acknowledgments

The code in this addon was generated using **Gemini Pro** and **ChatGPT5** (AI assistance), based on an original concept and design by the project author.
