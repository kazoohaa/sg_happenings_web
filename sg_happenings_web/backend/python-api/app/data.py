"""In-memory mock data. Replace with database when ready."""

# Users: any password works for demo. Use jason@gmail.com / password123 to login.
USERS = [
    {"id": "ID-01", "name": "Jason Castro", "email": "jason@gmail.com", "role": "Admin", "created_on": "13 July", "status": "Active", "password_hash": ""},
    {"id": "ID-02", "name": "John Cena", "email": "cenaaaa@gmail.com", "role": "Event Poster", "created_on": "13 July", "status": "Active", "password_hash": ""},
    {"id": "ID-03", "name": "Selena", "email": "kyle123@outlook.com", "role": "User", "created_on": "13 July", "status": "Active", "password_hash": ""},
    {"id": "ID-04", "name": "Sam", "email": "sam@gmail.com", "role": "Event Poster", "created_on": "13 February", "status": "Active", "password_hash": "123"},
]

CATEGORIES = [
    {"id": "ID-01", "name": "Promotions", "description": "For deals or promotions", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-02", "name": "Cultural", "description": "For cultural events (e.g. hari ...", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-03", "name": "Sports", "description": "For recreational sport events", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-04", "name": "Pop-up", "description": "For pop-up booth events", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-05", "name": "Performances", "description": "For performances like conce...", "created_by": "Jason Castro", "created_on": "15 July"},
]

EVENTS = [
    {"id": "ID-01", "name": "Promotions", "description": "Test test test", "category": "Promotions", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-02", "name": "Takashimaya", "description": "Test test test", "category": "Cultural", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-03", "name": "Rachel", "description": "Test test test", "category": "Sports", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-04", "name": "Tiffany Wong", "description": "Test test test", "category": "Pop-up", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-05", "name": "Raj", "description": "Test test test", "category": "Performances", "created_by": "Jason Castro", "created_on": "15 July"},
]

NOTIFICATIONS = [
    {"id": "ID-01", "title": "Promotions", "description": "Test test test", "type": "Update", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-02", "title": "Takashimaya", "description": "Test test test", "type": "Cultural", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-03", "title": "Rachel", "description": "Test test test", "type": "Sports", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-04", "title": "Tiffany Wong", "description": "Test test test", "type": "Pop-up", "created_by": "Jason Castro", "created_on": "13 July"},
    {"id": "ID-05", "title": "Raj", "description": "Test test test", "type": "Performances", "created_by": "Jason Castro", "created_on": "15 July"},
]
