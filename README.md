# SG Happenings

SG Happenings is a web-based administration portal for managing events and related content for the SG Happenings service in Singapore. Built with Flutter, it gives authorized team members one place to maintain event listings, review submissions, organize categories, manage accounts, and oversee event posters.

## What You Can Manage

- **Monitor activity:** The dashboard summarizes event and category totals, along with pending event and poster approvals, and links directly to the relevant work queues.
- **Manage event listings:** Browse and search events, inspect details such as descriptions, venues, schedules, capacity, and status, and create or update listings.
- **Review event submissions:** Process pending applications. Approving an application creates a published event; rejecting one requires an administrative reason. Review history is available for later reference.
- **Organize the service:** Maintain event categories and manage the user accounts that can access the administration portal.
- **Manage event posters:** Review pending poster approvals, maintain poster content, consult poster history, and upload event media such as images and videos.

## Project Status

This repository contains the Flutter web client and its FastAPI backend. The client is configured to use the API at `http://localhost:8000` during local development. Event, category, user, review, and poster data are provided through the backend, so the API must be running for these workflows to load and save data.

## Technology

- Flutter and Dart for the web client
- FastAPI and Python for the backend API

## Run Locally

Install the Flutter SDK and Python, then start the backend in one terminal:

```bash
cd sg_happenings_web/backend/python-api
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --reload --port 8000
```

In a second terminal, start the Flutter web app:

```bash
cd sg_happenings_web
flutter pub get
flutter run -d chrome
```

The backend health check is available at `http://localhost:8000/health`, and its interactive API documentation is at `http://localhost:8000/docs`. For Docker instructions, see [the backend README](sg_happenings_web/backend/README.md).