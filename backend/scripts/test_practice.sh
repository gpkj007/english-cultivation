#!/bin/bash
LOGIN=$(curl -sf http://localhost:8080/api/v1/auth/login -X POST -H "Content-Type: application/json" -d '{"phone":"13800138000","password":"test123456"}')
TOKEN=$(echo "$LOGIN" | python3 -c "import sys,json;print(json.load(sys.stdin)['token'])")
echo "Token OK: ${TOKEN:0:20}..."
echo "--- Start Practice ---"
curl -sf http://localhost:8080/api/v1/practice/start -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"character_id":"1","practice_type":1}'
echo ""
echo "--- Next Question ---"
SESSION_ID=$(curl -sf http://localhost:8080/api/v1/practice/start -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"character_id":"1","practice_type":1}' | python3 -c "import sys,json;print(json.load(sys.stdin)['session_id'])")
echo "Session: $SESSION_ID"
curl -sf "http://localhost:8080/api/v1/practice/$SESSION_ID/question?character_id=1" \
  -H "Authorization: Bearer $TOKEN"
echo ""
echo "--- Submit Answer ---"
curl -sf "http://localhost:8080/api/v1/practice/$SESSION_ID/answer" -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"character_id":"1","vocab_id":1,"choice_idx":0}'
echo ""
echo "--- Finish ---"
curl -sf "http://localhost:8080/api/v1/practice/$SESSION_ID/finish" -X POST \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"character_id":"1"}'
