FROM node:22-bookworm AS actual
WORKDIR /app
RUN npm install --no-audit --no-fund @actual-app/api@latest

FROM python:3.12-slim-bookworm
ENV PYTHONUNBUFFERED=1 TZ=America/New_York
WORKDIR /app
COPY --from=actual /usr/local/bin/node /usr/local/bin/node
COPY --from=actual /app/node_modules /app/node_modules
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py match_receipts.py actual_pull.mjs ./
VOLUME /data
EXPOSE 8080
CMD ["gunicorn", "-w", "1", "--threads", "4", "-b", "0.0.0.0:8080", "app:app"]
