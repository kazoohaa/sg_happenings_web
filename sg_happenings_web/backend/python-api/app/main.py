from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.routers import auth, events, categories, users, event_posters, dashboard, event_applications, uploads, event_poster
from app.upload_paths import UPLOAD_EVENT_MEDIA_DIR

app = FastAPI(title="SG Happenings API")

UPLOAD_EVENT_MEDIA_DIR.mkdir(parents=True, exist_ok=True)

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
app.include_router(event_poster.router)
app.include_router(uploads.router)

app.mount(
    "/static/event_media",
    StaticFiles(directory=str(UPLOAD_EVENT_MEDIA_DIR)),
    name="event_media_static",
)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/")
def root():
    return {"message": "API is up", "docs": "/docs", "health": "/health"}
