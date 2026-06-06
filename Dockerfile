FROM python:3.7-slim-bullseye

# libvlc + plugins for the RTSP recorder (python-vlc bindings in helpers/recorder.py)
RUN apt-get update && apt-get install -y --no-install-recommends \
        vlc-plugin-base libvlc-dev vlc-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .

# uid 1000 so it lines up with rootless `--userns=keep-id` (host uid 1000);
# also gives VLC a non-root user (it refuses to run as root).
RUN useradd -m -u 1000 arlo && chown -R arlo /app
USER arlo

CMD ["python", "server.py"]
