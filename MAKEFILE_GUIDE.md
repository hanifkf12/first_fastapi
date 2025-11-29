# Makefile Usage Guide

This document provides detailed information about using the Makefile commands for the FastAPI project.

## Table of Contents

- [Quick Start](#quick-start)
- [Development Commands](#development-commands)
- [Docker Commands](#docker-commands)
- [Database Management](#database-management)
- [Testing](#testing)
- [Code Quality](#code-quality)
- [Health Checks](#health-checks)
- [Utilities](#utilities)

---

## Quick Start

### For New Developers

```bash
# One command to rule them all
make quick-start
```

This will:
1. Install dependencies
2. Check environment setup
3. Start Docker services (PostgreSQL, Redis)
4. Apply database migrations

Then run:
```bash
make run        # Start the application
```

### Full Development Setup

```bash
make dev-setup  # Includes everything + database seeding
```

---

## Development Commands

### Installation

```bash
make install        # Install production dependencies
make install-dev    # Install with dev dependencies
make setup          # Initial project setup
```

### Running the Application

```bash
make run            # Development mode with hot reload
make run-prod       # Production mode (4 workers)
make run-gunicorn   # Run with Gunicorn (production)
```

**Access the application:**
- API: http://localhost:8000
- Swagger Docs: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

---

## Docker Commands

### Basic Operations

```bash
make docker-up       # Start all services (app, db, redis)
make docker-down     # Stop all services
make docker-restart  # Restart all services
make docker-ps       # List running containers
```

### Logs and Debugging

```bash
make docker-logs     # View all logs (follow mode)
make docker-logs-app # View application logs only
```

### Maintenance

```bash
make docker-rebuild  # Rebuild images from scratch
make docker-clean    # Remove containers, volumes, and images
```

**Example workflow:**
```bash
# Start services
make docker-up

# Check if running
make docker-ps

# View logs
make docker-logs-app

# Stop when done
make docker-down
```

---

## Database Management

### Migrations

```bash
# Create a new migration
make migrate-create MSG="add user table"

# Apply all migrations
make migrate-upgrade

# Rollback last migration
make migrate-downgrade

# View migration history
make migrate-history

# View current migration
make migrate-current
```

**Migration workflow:**
```bash
# 1. Modify your models in app/models/
# 2. Create migration
make migrate-create MSG="add email verification"

# 3. Review the generated migration in alembic/versions/
# 4. Apply migration
make migrate-upgrade
```

### Database Access

```bash
make db-shell        # PostgreSQL shell (Docker)
make db-shell-local  # PostgreSQL shell (local)
make redis-shell     # Redis CLI
```

**Example SQL commands:**
```bash
make db-shell
# Now in PostgreSQL:
# \dt              # List tables
# \d users         # Describe users table
# SELECT * FROM users;
```

### Database Utilities

```bash
make seed            # Seed database with test data
make backup          # Create database backup
make restore FILE=backups/backup_20231129_120000.sql
make db-reset        # ⚠️ Reset database (destroys all data)
```

**Backup workflow:**
```bash
# Create backup
make backup
# Output: backups/backup_20231129_120000.sql

# Restore from backup
make restore FILE=backups/backup_20231129_120000.sql
```

---

## Testing

### Running Tests

```bash
make test            # Run all tests
make test-v          # Verbose output
make test-vv         # Very verbose output
make test-watch      # Watch mode (re-run on changes)
```

### Specific Tests

```bash
# Test specific file
make test-file FILE=tests/test_users.py

# Test with marker
make test-mark MARK=slow
```

### Coverage

```bash
make coverage        # Generate coverage report
make coverage-open   # Generate and open in browser
```

**Coverage report locations:**
- Terminal: Displays missing lines
- HTML: `htmlcov/index.html`

**Example:**
```bash
make coverage
# Check coverage percentage
# Open detailed report
make coverage-open
```

---

## Code Quality

### Linting

```bash
make lint            # Check code style
make lint-fix        # Auto-fix issues
```

### Formatting

```bash
make format          # Format code with ruff
make format-check    # Check if code is formatted
```

### Type Checking

```bash
make type-check      # Run mypy type checker
```

### All Quality Checks

```bash
make quality         # Run lint + format-check + type-check
```

**Pre-commit workflow:**
```bash
# Before committing code
make quality
make test

# If issues found
make lint-fix
make format
```

---

## Health Checks

### Application Health

```bash
make health          # Basic health check
make health-ready    # Readiness check (includes DB)
make health-live     # Liveness check
make api-info        # Get API information
```

**Example output:**
```bash
$ make health
{
  "status": "success",
  "message": "Service is healthy",
  "data": {
    "status": "ok",
    "app_name": "FastAPI Starter",
    "version": "0.1.0"
  }
}
```

**Use cases:**
- `health`: Quick check if app is running
- `health-ready`: Check if app can handle requests (DB connected)
- `health-live`: Kubernetes liveness probe
- `api-info`: Get version and available endpoints

---

## Utilities

### Environment Management

```bash
make check-env       # Verify .env file exists
make env-example     # Create .env from template
make create-secret   # Generate secure SECRET_KEY
```

**Setting up environment:**
```bash
# 1. Create .env from template
make env-example

# 2. Generate secret key
make create-secret
# Output: 3a7bd3e2f1c9d8b4a5e6f7890abcdef1234567890abcdef1234567890abcdef

# 3. Edit .env and paste the secret key
nano .env
```

### Development Tools

```bash
make shell           # Python shell with app context
make logs            # View application logs
make ps              # Show running processes
make ports           # Check if ports are available
```

**Python shell usage:**
```bash
make shell
# Now in Python shell with database session:
>>> db.query(User).all()
>>> user = User(email="test@example.com", ...)
>>> db.add(user)
>>> db.commit()
```

### Cleanup

```bash
make clean           # Clean Python cache files
make clean-all       # Clean everything (including Docker)
```

**When to clean:**
- After switching branches
- Before deployment
- When having import issues
- To free up disk space

---

## Production Commands

### Pre-Deployment

```bash
make prod-check      # Run all pre-production checks
make deploy-check    # Show deployment checklist
```

### Building

```bash
make build           # Build production Docker image
```

**Production deployment workflow:**
```bash
# 1. Run all checks
make prod-check

# 2. Review checklist
make deploy-check

# 3. Build production image
make build

# 4. Deploy (platform-specific)
# docker push first-fastapi:latest
# kubectl apply -f k8s/
```

---

## Common Workflows

### Daily Development

```bash
# Morning routine
make docker-up       # Start services
make run            # Start app
# Code, code, code...
make test           # Run tests
make docker-down    # End of day
```

### Adding a New Feature

```bash
# 1. Create feature branch
git checkout -b feature/new-endpoint

# 2. Modify models
# Edit app/models/...

# 3. Create migration
make migrate-create MSG="add new feature table"

# 4. Apply migration
make migrate-upgrade

# 5. Write code
# Edit app/api/...

# 6. Write tests
# Edit tests/...

# 7. Run tests
make test

# 8. Check quality
make quality

# 9. Fix issues
make lint-fix
make format

# 10. Final check
make prod-check
```

### Debugging Issues

```bash
# Check if services are running
make docker-ps

# View logs
make docker-logs-app

# Check health
make health-ready

# Connect to database
make db-shell

# Check running processes
make ps

# Check ports
make ports
```

### Database Changes

```bash
# 1. Backup current database
make backup

# 2. Modify models
# Edit app/models/user.py

# 3. Create migration
make migrate-create MSG="add email verification"

# 4. Review migration file
# Check alembic/versions/xxxx_add_email_verification.py

# 5. Apply migration
make migrate-upgrade

# If something goes wrong:
make migrate-downgrade  # Rollback
# OR
make restore FILE=backups/backup_20231129_120000.sql
```

---

## Troubleshooting

### Port Already in Use

```bash
# Check what's using ports
make ports

# Kill process if needed
lsof -ti:8000 | xargs kill -9  # Kill process on port 8000
```

### Database Connection Error

```bash
# Check if database is running
make docker-ps

# Restart database
make docker-restart

# Check database logs
make docker-logs
```

### Migration Issues

```bash
# Check current migration
make migrate-current

# View migration history
make migrate-history

# Rollback if needed
make migrate-downgrade

# Reset database (⚠️ destroys data)
make db-reset
```

### Tests Failing

```bash
# Run with verbose output
make test-vv

# Run specific test
make test-file FILE=tests/test_users.py

# Clean cache and retry
make clean
make test
```

### Import Errors

```bash
# Clean Python cache
make clean

# Reinstall dependencies
make install

# Check if in correct directory
pwd
```

---

## Tips and Best Practices

### 1. Use Tab Completion

Type `make` and press Tab twice to see all available commands.

### 2. Check Help Anytime

```bash
make help  # See all commands with descriptions
```

### 3. Environment Variables

Always check `.env` file first when things don't work:
```bash
make check-env
```

### 4. Run Tests Before Committing

```bash
make quality && make test
```

### 5. Keep Docker Clean

Periodically clean up:
```bash
make docker-clean  # Remove unused containers/volumes
make clean         # Remove Python cache
```

### 6. Backup Before Risky Operations

```bash
make backup  # Before db-reset or major migrations
```

### 7. Monitor Logs During Development

Keep a terminal open with:
```bash
make docker-logs-app
```

### 8. Use Seeded Data

Don't manually create test users:
```bash
make seed  # Creates admin, test users, etc.
```

---

## Environment-Specific Commands

### Development

```bash
make dev-setup       # Full dev environment
make run             # Hot reload enabled
make test-watch      # Auto-run tests
make docker-logs     # Verbose logging
```

### Production

```bash
make prod-check      # Pre-deployment checks
make run-prod        # Multiple workers
make build           # Production image
make health-ready    # Health monitoring
```

---

## Keyboard Shortcuts

When running long-running commands:

- **Ctrl+C**: Stop the current command
- **Ctrl+Z**: Suspend (use `fg` to resume)
- **Ctrl+D**: Exit shell/REPL

---

## Getting Help

1. **Start here**: `make help`
2. **Check logs**: `make docker-logs-app`
3. **Test health**: `make health-ready`
4. **Read docs**: This file!
5. **Check issues**: GitHub issues

---

## Quick Reference Card

| Task | Command |
|------|---------|
| Start everything | `make quick-start` |
| Run app | `make run` |
| Run tests | `make test` |
| Check code | `make quality` |
| View docs | http://localhost:8000/docs |
| Database shell | `make db-shell` |
| View logs | `make docker-logs-app` |
| Stop everything | `make docker-down` |
| Clean up | `make clean-all` |
| Get help | `make help` |

---

## Contributing

When adding new Makefile targets:

1. Add appropriate section (`##@`)
2. Add help text (`## Description`)
3. Use color codes for output
4. Add error checking
5. Update this documentation

**Example:**
```makefile
##@ My Section

my-command: ## Description of my command
	@echo "$(BLUE)Doing something...$(NC)"
	# Command logic here
	@echo "$(GREEN)✓ Done$(NC)"
```

---

## Support

For issues or questions:
- Check `make help`
- Read this guide
- Check application logs
- Review README.md
- Open an issue on GitHub

---

**Last Updated**: November 29, 2025
**Version**: 1.0.0

