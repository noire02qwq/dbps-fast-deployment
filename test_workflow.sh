#!/bin/bash
# Test script to verify the entire DBPs workflow

echo "========================================="
echo "DBPs Workflow System Test"
echo "========================================="
echo ""

# Check backend
echo "1. Checking backend..."
if curl -s http://localhost:5555/health > /dev/null 2>&1; then
    echo "   ✅ Backend is running at http://localhost:5555"
else
    echo "   ❌ Backend is NOT running"
    echo "   Run: cd /home/amoris/dbps/data-analysis-on-DBPs && python backend_server.py --port 5555 &"
    exit 1
fi

# Check frontend
echo ""
echo "2. Checking frontend..."
if curl -s http://localhost:5173 > /dev/null 2>&1; then
    echo "   ✅ Frontend dev server is running at http://localhost:5173"
else
    echo "   ⚠️  Frontend dev server is NOT running"
    echo "   Run: cd /home/amoris/dbps/timeseries-frontend && npx electron-vite dev"
fi

# Check CORS
echo ""
echo "3. Checking CORS configuration..."
CORS=$(curl -s -I -X OPTIONS "http://localhost:5555/api/v1/jobs/test/loss-history" \
    -H "Origin: http://localhost:5173" 2>/dev/null | grep -i "Access-Control-Allow-Origin")
if echo "$CORS" | grep -q "localhost:5173"; then
    echo "   ✅ CORS is configured correctly"
else
    echo "   ❌ CORS might have issues"
fi

# Test loss-history API
echo ""
echo "4. Testing loss-history API..."
RESPONSE=$(curl -s http://localhost:5555/api/v1/jobs/test-job-id/loss-history)
SUCCESS=$(echo $RESPONSE | python3 -c "import sys,json; d=json.load(sys.stdin); print('true' if d.get('success')==False else 'false')")
if [ "$SUCCESS" = "true" ]; then
    echo "   ✅ loss-history API returns proper error for unknown job"
else
    echo "   ❌ loss-history API might have issues"
fi

# Test test-comparison API
echo ""
echo "5. Testing test-comparison API..."
RESPONSE=$(curl -s http://localhost:5555/api/v1/jobs/test-job-id/test-comparison)
SUCCESS=$(echo $RESPONSE | python3 -c "import sys,json; d=json.load(sys.stdin); print('true' if d.get('success')==False else 'false')")
if [ "$SUCCESS" = "true" ]; then
    echo "   ✅ test-comparison API returns proper error for unknown job"
else
    echo "   ❌ test-comparison API might have issues"
fi

echo ""
echo "========================================="
echo "Test Complete!"
echo "========================================="
echo ""
echo "To use the system:"
echo "1. Open http://localhost:5173 in your browser"
echo "2. Go to Data tab → Upload data → Split"
echo "3. Go to Model tab → Select model → Click 'Start Training'"
echo "4. You should see a blue notification in the bottom-right"
echo "5. You should be automatically switched to Training tab"
echo "6. Click the 'Refresh' button to load the loss curve"
echo "7. After training completes, click 'View Results'"
echo "8. Click 'Run Test on Test Set'"
echo "9. After test completes, charts will appear"
echo "10. Click 'Refresh Charts' to reload the charts"
echo ""
echo "If you see issues, open DevTools (F12) and check the Console tab"
