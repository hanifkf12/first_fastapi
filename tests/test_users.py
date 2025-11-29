import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.core.database import get_db, Base
from main import app

# Test database
SQLALCHEMY_DATABASE_URL = "sqlite:///./test.db"
engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False})
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def override_get_db():
    try:
        db = TestingSessionLocal()
        yield db
    finally:
        db.close()


app.dependency_overrides[get_db] = override_get_db


@pytest.fixture(scope="module")
def setup_database():
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)


client = TestClient(app)


def test_create_user(setup_database):
    user_data = {
        "email": "test@example.com",
        "username": "testuser",
        "password": "testpassword123",
        "is_active": True
    }
    response = client.post("/users/", json=user_data)
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == user_data["email"]
    assert data["username"] == user_data["username"]
    assert "id" in data
    assert "hashed_password" not in data


def test_get_users(setup_database):
    # Create a user first
    user_data = {
        "email": "test2@example.com",
        "username": "testuser2",
        "password": "testpassword123",
        "is_active": True
    }
    client.post("/users/", json=user_data)
    
    response = client.get("/users/")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
    assert len(data) >= 1


def test_get_user(setup_database):
    # Create a user first
    user_data = {
        "email": "test3@example.com",
        "username": "testuser3",
        "password": "testpassword123",
        "is_active": True
    }
    create_response = client.post("/users/", json=user_data)
    user_id = create_response.json()["id"]
    
    response = client.get(f"/users/{user_id}")
    assert response.status_code == 200
    data = response.json()
    assert data["email"] == user_data["email"]
    assert data["username"] == user_data["username"]


def test_create_duplicate_email(setup_database):
    user_data = {
        "email": "duplicate@example.com",
        "username": "uniqueuser1",
        "password": "testpassword123",
        "is_active": True
    }
    # Create first user
    client.post("/users/", json=user_data)
    
    # Try to create second user with same email
    user_data2 = {
        "email": "duplicate@example.com",
        "username": "uniqueuser2",
        "password": "testpassword123",
        "is_active": True
    }
    response = client.post("/users/", json=user_data2)
    assert response.status_code == 400
