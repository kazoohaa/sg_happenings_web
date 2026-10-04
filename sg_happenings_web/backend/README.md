# SG Happenings Backend (FastAPI)

The API runs on **port 8000**. The Flutter app is configured to use `http://localhost:8000`.

## Run locally

```bash
cd python-api
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

- Health: http://localhost:8000/health  
- Docs: http://localhost:8000/docs  

## Run with Docker

```bash
cd python-api
docker build -t sg-happenings-api .
docker run -p 8000:8000 sg-happenings-api
```

## AWS

Deploy as Lambda (e.g. with Mangum) or run the container on ECS/Fargate. Add RDS and ElastiCache when you need a database or cache.
