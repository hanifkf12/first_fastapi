from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.schemas.user import UserCreate, UserRead, UserUpdate
from app.schemas.response import success_response, error_response
from app.services.user_service import UserService

user_router = APIRouter(prefix="/users", tags=["users"])


@user_router.post("/", status_code=status.HTTP_201_CREATED)
def create_user(user: UserCreate, db: Session = Depends(get_db)):
    user_service = UserService(db)
    
    if user_service.get_user_by_email(user.email):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=error_response("Email already registered")
        )
    
    if user_service.get_user_by_username(user.username):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=error_response("Username already taken")
        )
    
    created_user = user_service.create_user(user)
    return success_response(
        message="User created successfully",
        data=UserRead.model_validate(created_user).model_dump()
    )


@user_router.get("/")
def read_users(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    user_service = UserService(db)
    users = user_service.get_users(skip=skip, limit=limit)
    return success_response(
        message="Users retrieved successfully",
        data=[UserRead.model_validate(user).model_dump() for user in users]
    )


@user_router.get("/{user_id}")
def read_user(user_id: int, db: Session = Depends(get_db)):
    user_service = UserService(db)
    db_user = user_service.get_user(user_id)
    if db_user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=error_response("User not found")
        )
    return success_response(
        message="User retrieved successfully",
        data=UserRead.model_validate(db_user).model_dump()
    )


@user_router.put("/{user_id}")
def update_user(user_id: int, user: UserUpdate, db: Session = Depends(get_db)):
    user_service = UserService(db)
    db_user = user_service.update_user(user_id, user)
    if db_user is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=error_response("User not found")
        )
    return success_response(
        message="User updated successfully",
        data=UserRead.model_validate(db_user).model_dump()
    )


@user_router.delete("/{user_id}")
def delete_user(user_id: int, db: Session = Depends(get_db)):
    user_service = UserService(db)
    if not user_service.delete_user(user_id):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=error_response("User not found")
        )
    return success_response(
        message="User deleted successfully",
        data=None
    )
