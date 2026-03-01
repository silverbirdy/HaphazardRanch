#!/bin/bash
# Ranch Legends 로컬 서버
# 브라우저에서 http://localhost:8787/docs/animals-viewer.html 열기
echo "Starting server at http://localhost:8787"
echo "Open: http://localhost:8787/docs/animals-viewer.html"
cd "$(dirname "$0")"
python3 -m http.server 8787
