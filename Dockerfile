#################################################################################################### 
## Builder
#################################################################################################### 
FROM --platform=$BUILDPLATFORM python:3.13-slim AS builder

# Create non-root user
RUN adduser \
    --disabled-password \
    --gecos "" \
    --home "/nonexistent" \
    --shell "/sbin/nologin" \
    --no-create-home \
    --uid "1000" \
    "ryobi"

WORKDIR /app

# Install uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# Copy project files
COPY pyproject.toml uv.lock README.md ./
COPY src ./src

# Sync dependencies
RUN uv sync --frozen

# Create empty /data dir for next stage
RUN mkdir -p /data

#################################################################################################### 
## Final image
#################################################################################################### 
FROM python:3.13-slim

# Import user from builder
COPY --from=builder /etc/passwd /etc/passwd
COPY --from=builder /etc/group /etc/group

WORKDIR /app

# Copy uv and application from builder
COPY --from=builder /usr/local/bin/uv /usr/local/bin/uv
COPY --from=builder --chown=ryobi:ryobi /app /app

# Copy and set ownership of data directory
COPY --from=builder --chown=ryobi:ryobi /data /data

# Switch to non-root user
USER ryobi:ryobi

# Set environment variables
ENV \
    PATH=/app:/usr/local/bin:$PATH \
    XDG_CACHE_HOME=/data

# Declare volume
VOLUME /data

# Run the application
CMD ["uv", "run", "ryobi-gdo-2-mqtt"]
