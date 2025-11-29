from fastapi import Request, status
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError, HTTPException
from app.schemas.response import error_response
import structlog

logger = structlog.get_logger()


async def validation_exception_handler(request: Request, exc: RequestValidationError):
    """Handle validation errors and return standardized error response"""
    errors = []
    for error in exc.errors():
        errors.append({
            "loc": error.get("loc"),
            "msg": error.get("msg"),
            "type": error.get("type")
        })

    logger.warning(
        "Validation error",
        path=request.url.path,
        errors=errors
    )

    return JSONResponse(
        status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
        content=error_response(
            message="Validation error",
            data={"errors": errors}
        )
    )


async def http_exception_handler(request: Request, exc: HTTPException):
    """Handle HTTP exceptions and return standardized error response"""
    logger.warning(
        "HTTP exception",
        status_code=exc.status_code,
        path=request.url.path,
        detail=exc.detail
    )

    # Check if detail is already in our standardized format
    if isinstance(exc.detail, dict) and "status" in exc.detail:
        return JSONResponse(
            status_code=exc.status_code,
            content=exc.detail
        )

    return JSONResponse(
        status_code=exc.status_code,
        content=error_response(
            message=exc.detail if isinstance(exc.detail, str) else str(exc.detail),
            data=None
        )
    )


async def general_exception_handler(request: Request, exc: Exception):
    """Handle unexpected exceptions and return standardized error response"""
    logger.error(
        "Unhandled exception",
        exc_info=True,
        path=request.url.path,
        exception=str(exc)
    )

    return JSONResponse(
        status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
        content=error_response(
            message="Internal server error",
            data=None
        )
    )

