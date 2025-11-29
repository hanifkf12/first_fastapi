from fastapi import APIRouter, Depends, status
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from sqlalchemy import text
from app.core.database import get_db
from app.schemas.response import success_response, error_response
from app.core.config import settings
import structlog

logger = structlog.get_logger()

health_router = APIRouter(prefix="/health", tags=["health"])


@health_router.get("/")
async def health_check():
    """
    Basic health check endpoint.
    Returns 200 if the service is running.
    """
    return success_response(
        message="Service is healthy",
        data={
            "status": "ok",
            "app_name": settings.app_name,
            "version": settings.version
        }
    )


@health_router.get("/ready")
async def readiness_check(db: Session = Depends(get_db)):
    """
    Readiness check endpoint.
    Checks if the service is ready to handle requests by verifying:
    - Database connectivity
    - Redis connectivity (if implemented)
    """
    checks = {
        "database": "unknown",
        "redis": "not_implemented"
    }

    # Database check
    try:
        db.execute(text("SELECT 1"))
        checks["database"] = "ok"
        logger.debug("Database health check passed")
    except Exception as e:
        checks["database"] = f"error: {str(e)}"
        logger.error("Database health check failed", error=str(e))

    # TODO: Add Redis check when Redis client is properly configured
    # try:
    #     from app.core.redis import redis_client
    #     redis_client.ping()
    #     checks["redis"] = "ok"
    # except Exception as e:
    #     checks["redis"] = f"error: {str(e)}"

    all_ok = all(
        v == "ok" or v == "not_implemented"
        for v in checks.values()
    )

    if all_ok:
        return success_response(
            message="Service is ready",
            data=checks
        )
    else:
        logger.warning("Readiness check failed", checks=checks)
        return JSONResponse(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            content=error_response(
                message="Service not ready",
                data=checks
            )
        )


@health_router.get("/live")
async def liveness_check():
    """
    Liveness check endpoint.
    Returns 200 if the application is alive and can handle requests.
    This is a simple check that doesn't verify dependencies.
    """
    return success_response(
        message="Service is alive",
        data={"status": "ok"}
    )

