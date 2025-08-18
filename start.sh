#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Starting Taska application ===${NC}"

# Check for required directories
if [ ! -d "backend" ] || [ ! -d "frontend" ]; then
    echo "Error: backend or frontend directories not found."
    echo "Make sure you are running the script from the project root directory."
    exit 1
fi

# Start backend
echo -e "${BLUE}Starting backend...${NC}"
cd backend
# Check for virtual environment
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi
# Activate virtual environment
source venv/bin/activate
# Install dependencies
echo "Installing backend dependencies..."
pip install -r requirements.txt
# Start server in background
echo "Starting FastAPI server..."
uvicorn main:app --reload > backend.log 2>&1 &
BACKEND_PID=$!
echo "Backend started with PID: $BACKEND_PID"

# Return to root directory
cd ..

# Start frontend
echo -e "${BLUE}Starting frontend...${NC}"
cd frontend
# Install dependencies
npm audit fix --force
echo "Installing frontend dependencies..."
npm install
# Start development server
echo "Starting Vue.js server..."
npm run dev > frontend.log 2>&1 &
FRONTEND_PID=$!
echo "Frontend started with PID: $FRONTEND_PID"

# Return to root directory
cd ..

# Save process PIDs to file for later termination
echo "$BACKEND_PID" > .backend_pid
echo "$FRONTEND_PID" > .frontend_pid

echo -e "${GREEN}=== Taska application started ===${NC}"
echo -e "Backend available at: ${BLUE}http://localhost:8000${NC}"
echo -e "Frontend available at: ${BLUE}http://localhost:5173${NC}"
echo -e "Backend logs: ${BLUE}backend.log${NC}"
echo -e "Frontend logs: ${BLUE}frontend.log${NC}"
echo -e "${GREEN}To stop the application, run: ./stop.sh${NC}"

# Create script to stop the application
cat > stop.sh << 'EOL'
#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${RED}=== Stopping Taska application ===${NC}"

# Stop backend
if [ -f .backend_pid ]; then
    BACKEND_PID=$(cat .backend_pid)
    echo "Stopping backend (PID: $BACKEND_PID)..."
    kill $BACKEND_PID 2>/dev/null || echo "Backend process already stopped"
    rm .backend_pid
else
    echo ".backend_pid file not found"
fi

# Stop frontend
if [ -f .frontend_pid ]; then
    FRONTEND_PID=$(cat .frontend_pid)
    echo "Stopping frontend (PID: $FRONTEND_PID)..."
    kill $FRONTEND_PID 2>/dev/null || echo "Frontend process already stopped"
    rm .frontend_pid
else
    echo ".frontend_pid file not found"
fi

echo -e "${GREEN}=== Taska application stopped ===${NC}"
EOL

# Make stop script executable
chmod +x stop.sh
