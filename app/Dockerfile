# Friday App image.
#
# Build from the repository root, so the build context includes both the
# app code and requirements.txt:
#
#   docker build -f app/Dockerfile -t friday-app .
#
# APP_VERSION is a build argument so each image can carry the version it
# was built from. It defaults to 1.0.0 when no argument is given:
#
#   docker build -f app/Dockerfile --build-arg APP_VERSION=1.0.1 -t friday-app:1.0.1 .
#
# The container serves the app with gunicorn on port 5000. The health
# check uses Python's own urllib, because this slim image has no curl.

FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/ ./app/

ARG APP_VERSION=1.0.0
ENV APP_VERSION=${APP_VERSION}

# Build identifier, passed by the pipeline as --build-arg GIT_SHA=<sha>.
# Defaults to "dev" for local builds. The homepage and /health show it,
# so you can always tell which commit an image was built from.
ARG GIT_SHA=dev
ENV GIT_SHA=${GIT_SHA}

EXPOSE 5000

HEALTHCHECK --interval=5s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')"

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "app.app:app"]
