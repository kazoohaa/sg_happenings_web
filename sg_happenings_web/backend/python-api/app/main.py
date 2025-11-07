# app/main.py
from fastapi import FastAPI

app = FastAPI(title="SG Happenings API")

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/")
def root():
    return {"message": "API is up", "docs": "/docs", "health": "/health"}