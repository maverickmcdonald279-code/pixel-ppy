# Force rebuild v3
FROM python:3.12-slim

# Unset proxy for the build phase so apt-get doesn't fail
ENV HTTP_PROXY=""
ENV HTTPS_PROXY=""

# Install Chromium and dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    chromium \
    chromium-driver \
    fonts-noto-cjk \
    fonts-noto-color-emoji \
    && rm -rf /var/lib/apt/lists/*

# Set Chrome env vars
ENV CHROME_BIN=/usr/bin/chromium
ENV CHROMEDRIVER_PATH=/usr/bin/chromedriver
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install Python deps first (better layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Add SOCKS5 support explicitly just in case requirements missed it
RUN pip install "python-telegram-bot[socks]"

# Copy source code
COPY . .

# Start the bot
CMD ["python", "main.py"]
