# FastAPI Starter Project

A modern FastAPI starter template with PostgreSQL, Redis, JWT authentication, and Docker support.

**Production Readiness Score: 72/100** ⭐⭐⭐⭐

## ✨ Key Features

- 🚀 **Modern Stack**: FastAPI, PostgreSQL, Redis, JWT
- 🏗️ **Clean Architecture**: Service layer pattern, dependency injection
- 🔒 **Security First**: JWT auth, password hashing, input validation
- 📝 **Standardized Responses**: Consistent JSON API format
- 🛡️ **Error Handling**: Global exception handlers
- 📊 **Structured Logging**: Production-ready with structlog
- 🔍 **Request Tracing**: Unique ID for every request
- 🏥 **Health Checks**: Liveness and readiness endpoints
- 🐳 **Docker Ready**: Complete containerization setup
- 🔧 **Developer Friendly**: Comprehensive Makefile with 60+ commands

## 🚀 Quick Start (One Command!)

```bash
make quick-start  # Installs deps, starts Docker, runs migrations
make run          # Start the application
```

Visit http://localhost:8000/docs for interactive API documentation.

## Tech Stack

- **Framework**: FastAPI (async)
- **Database**: PostgreSQL with SQLAlchemy 2.0
- **Cache/Queue**: Redis
- **Authentication**: JWT with OAuth2
- **Logging**: structlog (structured logging)
- **Testing**: pytest with coverage
- **Containerization**: Docker & docker-compose
- **Migrations**: Alembic
- **Package Manager**: uv (modern, fast)

## Project Structure

```
first_fastapi/
├── app/
│   ├── api/                 # API routes
│   │   ├── auth.py         # Authentication endpoints
│   │   ├── users.py        # User management endpoints
│   │   └── __init__.py
│   ├── core/               # Core configuration
│   │   ├── config.py       # Settings management
│   │   ├── database.py     # Database setup
│   │   ├── redis.py        # Redis client
│   │   ├── security.py     # JWT & password utilities
│   │   └── __init__.py
│   ├── models/             # Database models
│   │   ├── user.py
│   │   └── __init__.py
│   ├── schemas/            # Pydantic models
│   │   ├── user.py
│   │   └── __init__.py
│   ├── services/           # Business logic
│   │   ├── user_service.py
│   │   └── __init__.py
│   └── __init__.py
├── tests/                  # Test suite
│   ├── test_main.py
│   ├── test_users.py
│   └── __init__.py
├── alembic/               # Database migrations
│   ├── versions/
│   ├── env.py
│   └── script.py.mako
├── main.py                # Application entry point
├── pyproject.toml         # Dependencies and config
├── docker-compose.yml     # Docker development setup
├── Dockerfile            # Production container
├── alembic.ini           # Alembic configuration
├── .env.example          # Environment variables template
└── README.md
```

## Quick Start

### Prerequisites

- Python 3.11+
- Docker & Docker Compose
- Make (usually pre-installed on macOS/Linux)

### New Developer Setup (Recommended)

```bash
# Clone repository
git clone <repository-url>
cd first_fastapi

# One-command setup!
make quick-start

# Start application
make run
```

**That's it!** 🎉 Visit http://localhost:8000/docs

### Alternative: Manual Setup

<details>
<summary>Click to expand manual setup instructions</summary>

1. **Install dependencies**
   ```bash
   make install
   # or: uv sync
   ```

2. **Setup environment**
   ```bash
   make env-example
   # Edit .env with your settings
   make create-secret  # Generate SECRET_KEY
   ```

3. **Start Docker services**
   ```bash
   make docker-up
   ```

4. **Run migrations**
   ```bash
   make migrate-upgrade
   ```

5. **Run the application**
   ```bash
   make run
   ```
</details>

## 🔧 Using the Makefile

We provide a comprehensive Makefile with 60+ commands for common tasks:

```bash
make help  # See all available commands
```

### Common Commands

**Development**
```bash
make run              # Start app with hot reload
make docker-up        # Start all Docker services
make docker-logs      # View logs
make docker-down      # Stop all services
```

**Testing**
```bash
make test             # Run all tests
make coverage         # Run tests with coverage
make test-file FILE=tests/test_users.py  # Test specific file
```

**Database**
```bash
make migrate-create MSG="add new field"  # Create migration
make migrate-upgrade  # Apply migrations
make db-shell         # PostgreSQL shell
make seed             # Seed database with test data
make backup           # Backup database
```

**Code Quality**
```bash
make lint             # Run linting
make format           # Format code
make quality          # Run all checks
```

**Health Checks**
```bash
make health           # Basic health check
make health-ready     # Readiness check (with DB)
```

**Utilities**
```bash
make create-secret    # Generate SECRET_KEY
make clean            # Clean cache files
make ports            # Check port availability
```

📖 **See [MAKEFILE_GUIDE.md](MAKEFILE_GUIDE.md) for detailed documentation**

## API Documentation

Once running, visit:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **Health Check**: http://localhost:8000/health

## API Endpoints

All endpoints return standardized JSON responses:
```json
{
  "status": "success",
  "message": "Operation completed",
  "data": {...}
}
```

### Health Check
- `GET /health` - Basic health status
- `GET /health/ready` - Readiness check (includes DB)
- `GET /health/live` - Liveness check

### Authentication
- `POST /auth/token` - Login (returns JWT token)
- `GET /auth/me` - Get current user info (requires token)

### Users
- `POST /users/` - Create new user
- `GET /users/` - List users (with pagination)
- `GET /users/{id}` - Get user by ID
- `PUT /users/{id}` - Update user
- `DELETE /users/{id}` - Delete user

📖 **See [RESPONSE_FORMAT.md](RESPONSE_FORMAT.md) for API response examples**
## Environment Variables

Generate secure credentials:
```bash
make create-secret  # Generate SECRET_KEY
```

Key environment variables (see `.env.example`):

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | Required |
| `REDIS_URL` | Redis connection string | `redis://localhost:6379/0` |
| `SECRET_KEY` | JWT secret key (min 32 chars) | Required |
| `ALGORITHM` | JWT algorithm | `HS256` |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | Token expiration (1-1440) | `30` |
| `APP_NAME` | Application name | `FastAPI Starter` |
| `DEBUG` | Debug mode | `True` |
| `ALLOWED_ORIGINS` | CORS allowed origins | `[]` |

## Development Workflow

### Adding a New Feature
```bash
# 1. Create feature branch
git checkout -b feature/new-endpoint

# 2. Modify models
# Edit app/models/...

# 3. Create and apply migration
make migrate-create MSG="add new feature"
make migrate-upgrade

# 4. Write code and tests
# Edit app/api/..., tests/...

# 5. Run tests and quality checks
make test
make quality

# 6. Fix any issues
make lint-fix
make format

# 7. Final check before commit
make prod-check
```

### Database Workflow
```bash
# Backup before changes
make backup

# Create migration
make migrate-create MSG="add email verification"

# Review migration in alembic/versions/

# Apply migration
make migrate-upgrade

# If something goes wrong
make migrate-downgrade  # Rollback
# or
make restore FILE=backups/backup_XXXXXX.sql
```

### Testing Workflow
```bash
# Run all tests
make test

# Run with coverage
make coverage

# Test specific file
make test-file FILE=tests/test_users.py

# Watch mode (auto-run on changes)
make test-watch
```

## 📚 Documentation

- **[MAKEFILE_GUIDE.md](MAKEFILE_GUIDE.md)** - Complete Makefile documentation
- **[PROJECT_ANALYSIS.md](PROJECT_ANALYSIS.md)** - Project assessment and recommendations
- **[PRODUCTION_READINESS.md](PRODUCTION_READINESS.md)** - Production checklist
- **[RESPONSE_FORMAT.md](RESPONSE_FORMAT.md)** - API response examples
- **[IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)** - What's implemented

## 🚀 Production Readiness

**Current Score: 72/100** ⭐⭐⭐⭐

### ✅ Production Ready Features
- Clean architecture with service layer
- JWT authentication & password hashing
- Standardized JSON responses
- Global exception handling
- Structured logging with request tracing
- Health checks (liveness & readiness)
- Input validation & sanitization
- Docker containerization
- Database migrations

### ⚠️ Recommended Before Production
```bash
# 1. Run pre-production checks
make prod-check

# 2. Review deployment checklist
make deploy-check

# 3. Build production image
make build
```

**See [PRODUCTION_READINESS.md](PRODUCTION_READINESS.md) for detailed checklist**

### Production Deployment Checklist
- [ ] Generate secure `SECRET_KEY` (`make create-secret`)
- [ ] Set `DEBUG=False` in production
- [ ] Configure proper `ALLOWED_ORIGINS`
- [ ] Use strong database credentials
- [ ] Enable Redis persistence
- [ ] Set up HTTPS/SSL
- [ ] Configure monitoring & alerting
- [ ] Set up automated backups
- [ ] Implement rate limiting
- [ ] Review security headers

## 🛠️ Troubleshooting

### Port already in use
```bash
make ports  # Check which ports are in use
```

### Database connection errors
```bash
make docker-ps      # Check if services are running
make docker-logs    # View logs
make docker-restart # Restart services
```

### Tests failing
```bash
make clean          # Clean cache
make test-vv        # Verbose output
```

### Import errors
```bash
make clean          # Clean Python cache
make install        # Reinstall dependencies
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes following the development workflow
4. Run quality checks (`make quality && make test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

Built with modern Python best practices:
- FastAPI for the amazing framework
- SQLAlchemy for robust ORM
- structlog for structured logging
- uv for fast package management

