# Simplified Application

This is a simplified rebuild of the original application, demonstrating the core functionality that was deployed on AWS EC2.

## Overview

This simplified version showcases the key features and architecture of the production application, rebuilt from scratch for portfolio purposes.

## Features

- ✅ RESTful API endpoints
- ✅ Health check endpoint
- ✅ Error handling
- ✅ Logging
- ✅ Environment-based configuration
- ✅ Production-ready structure

## Technology Stack

Choose one of the following implementations:

### Option 1: Node.js/Express

```bash
cd simplified-app/nodejs
npm install
npm start
```

### Option 2: Python/Flask

```bash
cd simplified-app/python
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python app.py
```

### Option 3: Python/FastAPI

```bash
cd simplified-app/fastapi
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
uvicorn app:app --host 0.0.0.0 --port 8000
```

## Project Structure

```
simplified-app/
├── README.md
├── nodejs/              # Node.js implementation
│   ├── app.js
│   ├── package.json
│   └── routes/
├── python/              # Flask implementation
│   ├── app.py
│   ├── requirements.txt
│   └── routes/
└── fastapi/             # FastAPI implementation
    ├── app.py
    ├── requirements.txt
    └── routes/
```

## API Endpoints

### Health Check
```
GET /health
Response: { "status": "ok", "timestamp": "..." }
```

### Example Endpoints
```
GET /api/users
GET /api/users/:id
POST /api/users
PUT /api/users/:id
DELETE /api/users/:id
```

## Running Locally

1. **Install dependencies** (see specific implementation above)
2. **Set environment variables**:
   ```bash
   export APP_ENV=development
   export PORT=8000
   ```
3. **Start the application**:
   ```bash
   npm start  # Node.js
   # or
   python app.py  # Python
   ```
4. **Test the API**:
   ```bash
   curl http://localhost:8000/health
   ```

## Deployment Notes

This simplified version can be deployed to AWS EC2 using the deployment scripts in the parent directory. The application follows the same structure and patterns as the production version.

## Differences from Production

- Simplified database layer (can use SQLite for demo)
- Reduced feature set (core functionality only)
- No external service integrations
- Basic authentication (if needed)
- Simplified error handling

## Future Enhancements

- Add database integration (PostgreSQL/MySQL)
- Implement authentication/authorization
- Add unit and integration tests
- Set up CI/CD pipeline
- Add API documentation (Swagger/OpenAPI)

