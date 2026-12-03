# BASELINE IMAGE - deliberately insecure for the "before" measurement:
#  - old, full base image with many known vulnerabilities
#  - old Flask version
#  - runs as root
# A hardened Dockerfile is added in phase P3 for the "after" measurement.
FROM python:3.8
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
EXPOSE 8080
CMD ["python", "app.py"]
