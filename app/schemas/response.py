from typing import Generic, TypeVar, Optional, Any
from pydantic import BaseModel


DataT = TypeVar("DataT")


class StandardResponse(BaseModel, Generic[DataT]):
    """
    Standardized API response format

    Example:
        {
            "status": "success",
            "message": "User created successfully",
            "data": {...}
        }
    """
    status: str  # "success" or "error"
    message: str
    data: Optional[DataT] = None

    class Config:
        json_schema_extra = {
            "example": {
                "status": "success",
                "message": "Operation completed successfully",
                "data": {}
            }
        }


class ErrorResponse(BaseModel):
    """
    Standardized error response format

    Example:
        {
            "status": "error",
            "message": "User not found",
            "data": null
        }
    """
    status: str = "error"
    message: str
    data: Optional[Any] = None

    class Config:
        json_schema_extra = {
            "example": {
                "status": "error",
                "message": "Resource not found",
                "data": None
            }
        }


def success_response(message: str, data: Optional[Any] = None) -> dict:
    """Helper function to create success response"""
    return {
        "status": "success",
        "message": message,
        "data": data
    }


def error_response(message: str, data: Optional[Any] = None) -> dict:
    """Helper function to create error response"""
    return {
        "status": "error",
        "message": message,
        "data": data
    }

