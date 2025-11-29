"""Database seeding script for development and testing"""
import sys
from pathlib import Path

# Add parent directory to path
sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from app.core.database import SessionLocal
from app.schemas.user import UserCreate
from app.services.user_service import UserService


def seed_users(db):
    """Seed sample users"""
    user_service = UserService(db)

    users = [
        {
            "email": "admin@example.com",
            "username": "admin",
            "password": "Admin123!",
            "is_active": True,
        },
        {
            "email": "user1@example.com",
            "username": "testuser1",
            "password": "Test123!",
            "is_active": True,
        },
        {
            "email": "user2@example.com",
            "username": "testuser2",
            "password": "Test123!",
            "is_active": True,
        },
        {
            "email": "inactive@example.com",
            "username": "inactive",
            "password": "Inactive123!",
            "is_active": False,
        },
    ]

    created_count = 0
    for user_data in users:
        # Check if user already exists
        if not user_service.get_user_by_email(user_data["email"]):
            user_create = UserCreate(**user_data)
            user_service.create_user(user_create)
            created_count += 1
            print(f"✓ Created user: {user_data['username']} ({user_data['email']})")
        else:
            print(f"- User already exists: {user_data['username']}")

    return created_count


def main():
    """Main seeding function"""
    print("🌱 Starting database seed...\n")

    db = SessionLocal()
    try:
        # Seed users
        print("Creating users...")
        user_count = seed_users(db)

        print(f"\n✅ Seeding complete!")
        print(f"   - Created {user_count} new users")

    except Exception as e:
        print(f"\n❌ Error during seeding: {str(e)}")
        db.rollback()
        sys.exit(1)
    finally:
        db.close()


if __name__ == "__main__":
    main()

