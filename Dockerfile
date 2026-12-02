FROM python:3.11-slim

# LibreOffice turns the DOCX template into a PDF; fonts-liberation stands in for Times New Roman
RUN apt-get update \
    && apt-get install -y --no-install-recommends libreoffice-writer-nogui fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

# hosts such as Render set PORT themselves
CMD ["sh", "-c", "exec uvicorn cover_api_server:app --host 0.0.0.0 --port ${PORT:-8008}"]
