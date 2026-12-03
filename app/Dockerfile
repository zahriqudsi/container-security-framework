# HARDENED IMAGE - phase P3 (the "after" measurement)
#  - small, current base image (slim) -> fewer packages, fewer CVEs
#  - current, pinned Flask/Werkzeug
#  - runs as an unprivileged user (UID 10001), not root
#  - no pip cache, no .pyc files
FROM python:3.13-slim
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
 && useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin appuser
COPY app.py .
USER 10001
EXPOSE 8080
CMD ["python", "app.py"]
