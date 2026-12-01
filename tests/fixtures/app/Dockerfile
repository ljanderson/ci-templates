# Clean fixture: supported base image, patched packages, non-root user.
FROM alpine:3.22

RUN apk upgrade --no-cache \
    && adduser -D -H app

COPY --chown=app:app lookup.py /app/lookup.py

USER app
WORKDIR /app

HEALTHCHECK NONE
CMD ["cat", "/app/lookup.py"]
