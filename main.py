from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.exceptions import RequestValidationError
from app.core.config import settings
from app.core.logging import logger
from app.core.exceptions import (
    validation_exception_handler,
    http_exception_handler,
    general_exception_handler
)
from app.middleware import RequestIDMiddleware
from app.api import auth_router, user_router, health_router
from app.schemas.response import success_response

app = FastAPI(
    title=settings.app_name,
    version=settings.version,
    debug=settings.debug,
    docs_url="/docs" if settings.debug else None,
    redoc_url="/redoc" if settings.debug else None,
)

# Add exception handlers
app.add_exception_handler(RequestValidationError, validation_exception_handler)
app.add_exception_handler(HTTPException, http_exception_handler)
app.add_exception_handler(Exception, general_exception_handler)

# Add middleware (order matters - last added is first executed)
# Request ID middleware should be first to track all requests
app.add_middleware(RequestIDMiddleware)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=[str(origin) for origin in settings.allowed_origins],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Log startup
logger.info(
    "Application starting",
    app_name=settings.app_name,
    version=settings.version,
    debug=settings.debug
)

# Include routers
app.include_router(health_router)  # Health checks
app.include_router(auth_router)    # Authentication
app.include_router(user_router)    # User management


@app.get("/")
async def root():
    """Root endpoint with API information"""
    return success_response(
        message="Welcome to FastAPI Starter",
        data={
            "app_name": settings.app_name,
            "version": settings.version,
            "docs_url": "/docs" if settings.debug else "disabled",
            "health_check": "/health"
        }
    )


@app.get("/hello/{name}")
async def say_hello(name: str):
    """Simple hello endpoint for testing"""
    logger.info("Hello endpoint called", name=name)
    return success_response(
        message=f"Hello {name}",
        data={"greeting": f"Hello {name}!"}
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
