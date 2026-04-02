from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.routers import auth, events, categories, users, event_posters, dashboard, event_applications

app = FastAPI(title="SG Happenings API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(events.router)
app.include_router(categories.router)
app.include_router(users.router)
app.include_router(event_posters.router)
app.include_router(dashboard.router)
app.include_router(event_applications.router)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/")
def root():
    return {"message": "API is up", "docs": "/docs", "health": "/health"}
