FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1 TZ=America/New_York
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends nodejs npm \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN npm install --no-audit --no-fund @actual-app/api@latest
COPY app.py match_receipts.py actual_pull.mjs ./
VOLUME /data
EXPOSE 8080
CMD ["gunicorn", "-w", "1", "--threads", "4", "-b", "0.0.0.0:8080", "app:app"]
