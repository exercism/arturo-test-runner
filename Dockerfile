FROM debian:trixie-slim@sha256:f6b08b09a05725f9431502d3b5714f5c4576e82c1a84fa1debe0c24a7e0c3ec4

WORKDIR /opt/test-runner

COPY requirements.txt requirements.txt

ADD https://arturo-lang.io/files/arturo-0.11.0-linux-amd64.zip arturo.zip

RUN apt-get update \
    # Install required build and runtime dependencies
    && apt-get install -y --no-install-recommends \
    unzip \
    python3 \
    python3-pip \
    ca-certificates \
    && unzip -d /usr/local/bin arturo.zip arturo \
    && arturo --package install unitt 3.0.0 \
    # Temporary compatibility fix for unitt 3.x symbol overrides 
    && sed -i 's@^import \./{runner/details}!$@import.force ./{runner/details}!@' \
        /root/.arturo/packages/cache/unitt/3.0.0/src/script.art \
    && python3 -m pip install --break-system-packages --no-cache-dir -r requirements.txt \
    # Clean up
    && apt-get purge --auto-remove -y ca-certificates unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /usr/share/icons /usr/share/doc /usr/share/man

COPY bin/run.sh bin/run.sh
COPY parser parser
ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
