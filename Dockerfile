
FROM python:3.12-slim

# Prevent Python from creating unnecessary files
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install application dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application source
COPY app/ .

# Create a non-root user
RUN useradd --create-home --uid 10001 appuser

# Use a non-root user
USER appuser

# Application port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=3)" || exit 1

# Application start command
ARG GIT_SHA=unknown
ENV GIT_SHA=${GIT_SHA}

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]

