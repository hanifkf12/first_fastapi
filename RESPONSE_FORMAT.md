# Standardized JSON Response Format

All API endpoints now return responses in a standardized format for consistency.

## Response Structure

```json
{
  "status": "success | error",
  "message": "Human-readable message",
  "data": "Actual response data or null"
}
```

## Success Response Examples

### 1. Single Resource Created
```json
{
  "status": "success",
  "message": "User created successfully",
  "data": {
    "id": 1,
    "email": "user@example.com",
    "username": "johndoe",
    "is_active": true,
    "created_at": "2023-11-29T10:00:00Z",
    "updated_at": null
  }
}
```

### 2. List of Resources
```json
{
  "status": "success",
  "message": "Users retrieved successfully",
  "data": [
    {
      "id": 1,
      "email": "user1@example.com",
      "username": "user1",
      "is_active": true,
      "created_at": "2023-11-29T10:00:00Z",
      "updated_at": null
    },
    {
      "id": 2,
      "email": "user2@example.com",
      "username": "user2",
      "is_active": true,
      "created_at": "2023-11-29T10:05:00Z",
      "updated_at": null
    }
  ]
}
```

### 3. Authentication Success
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "bearer"
  }
}
```

### 4. Delete Success
```json
{
  "status": "success",
  "message": "User deleted successfully",
  "data": null
}
```

## Error Response Examples

### 1. Resource Not Found (404)
```json
{
  "status": "error",
  "message": "User not found",
  "data": null
}
```

### 2. Validation Error (400)
```json
{
  "status": "error",
  "message": "Email already registered",
  "data": null
}
```

### 3. Authentication Error (401)
```json
{
  "status": "error",
  "message": "Incorrect username or password",
  "data": null
}
```

### 4. Authorization Error (403)
```json
{
  "status": "error",
  "message": "Inactive user",
  "data": null
}
```

## API Endpoints with Standardized Responses

### Authentication Endpoints

#### POST /auth/token
Login and get access token
```bash
curl -X POST "http://localhost:8000/auth/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "username=johndoe&password=secret123"
```

Response:
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "bearer"
  }
}
```

#### GET /auth/me
Get current user info
```bash
curl -X GET "http://localhost:8000/auth/me" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

Response:
```json
{
  "status": "success",
  "message": "User info retrieved successfully",
  "data": {
    "username": "johndoe"
  }
}
```

### User Endpoints

#### POST /users/
Create a new user
```bash
curl -X POST "http://localhost:8000/users/" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "john@example.com",
    "username": "johndoe",
    "password": "secret123",
    "is_active": true
  }'
```

Response (201):
```json
{
  "status": "success",
  "message": "User created successfully",
  "data": {
    "id": 1,
    "email": "john@example.com",
    "username": "johndoe",
    "is_active": true,
    "created_at": "2023-11-29T10:00:00Z",
    "updated_at": null
  }
}
```

#### GET /users/
Get all users
```bash
curl -X GET "http://localhost:8000/users/?skip=0&limit=10"
```

Response:
```json
{
  "status": "success",
  "message": "Users retrieved successfully",
  "data": [...]
}
```

#### GET /users/{user_id}
Get user by ID
```bash
curl -X GET "http://localhost:8000/users/1"
```

Response:
```json
{
  "status": "success",
  "message": "User retrieved successfully",
  "data": {
    "id": 1,
    "email": "john@example.com",
    "username": "johndoe",
    "is_active": true,
    "created_at": "2023-11-29T10:00:00Z",
    "updated_at": null
  }
}
```

#### PUT /users/{user_id}
Update user
```bash
curl -X PUT "http://localhost:8000/users/1" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "newemail@example.com"
  }'
```

Response:
```json
{
  "status": "success",
  "message": "User updated successfully",
  "data": {
    "id": 1,
    "email": "newemail@example.com",
    "username": "johndoe",
    "is_active": true,
    "created_at": "2023-11-29T10:00:00Z",
    "updated_at": "2023-11-29T11:00:00Z"
  }
}
```

#### DELETE /users/{user_id}
Delete user
```bash
curl -X DELETE "http://localhost:8000/users/1"
```

Response:
```json
{
  "status": "success",
  "message": "User deleted successfully",
  "data": null
}
```

## Implementation Details

The standardized response is implemented using:

1. **Response Schema** (`app/schemas/response.py`):
   - `StandardResponse` - Generic Pydantic model for type safety
   - `ErrorResponse` - Dedicated error response model
   - `success_response()` - Helper function for success responses
   - `error_response()` - Helper function for error responses

2. **Usage in Endpoints**:
   ```python
   from app.schemas.response import success_response, error_response
   
   # Success case
   return success_response(
       message="User created successfully",
       data=user_data
   )
   
   # Error case
   raise HTTPException(
       status_code=status.HTTP_404_NOT_FOUND,
       detail=error_response("User not found")
   )
   ```

## Benefits

1. **Consistency**: All endpoints follow the same response structure
2. **Predictability**: Frontend developers always know what to expect
3. **Error Handling**: Standardized error messages make debugging easier
4. **Type Safety**: Using Pydantic models ensures type validation
5. **Documentation**: OpenAPI/Swagger docs are automatically generated

