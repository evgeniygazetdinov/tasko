# Taska Backend

Backend for the task management web application "Taska", developed using FastAPI.

## Installation

1. Create a virtual environment:
```
python -m venv venv
source venv/bin/activate # On Windows: venv\Scripts\activate
```

2. Install dependencies:
```
pip install -r requirements.txt
```

## Startup

```
uvicorn main:app --reload
```

The server will be available at: http://localhost:8000

## API Documentation

After starting the server, the API documentation will be available at:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

