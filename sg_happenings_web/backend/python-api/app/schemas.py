from pydantic import BaseModel


class LoginRequest(BaseModel):
    email: str
    password: str


class RegisterRequest(BaseModel):
    name: str
    email: str
    password: str
    role: str = "User"


class CategoryCreate(BaseModel):
    name: str
    description: str


class UserCreate(BaseModel):
    name: str
    email: str
    password: str
    role: str = "User"
