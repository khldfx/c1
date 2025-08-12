# Build frontend
FROM node:20-alpine AS ui
WORKDIR /ui
COPY ui/package.json /ui/package.json
RUN npm install --no-audit --no-fund
COPY ui/ /ui/
RUN npm run build

# Build backend
FROM python:3.11-slim
ENV PYTHONUNBUFFERED=1     PORT=8000
WORKDIR /app
COPY app/ /app/
COPY --from=ui /ui/dist /app/static
RUN pip install --no-cache-dir -r /app/requirements.txt
EXPOSE 8000
# Bind to $PORT if Railway sets it; fallback to 8000
CMD python - <<'PY'
import os, sys, subprocess
port = os.getenv('PORT','8000')
cmd = ['uvicorn','app:app','--host','0.0.0.0','--port',str(port)]
sys.exit(subprocess.call(cmd))
PY
