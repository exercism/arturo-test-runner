FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd

WORKDIR /opt/test-runner

ADD https://github.com/arturo-lang/arturo/releases/download/v0.11.0/arturo-0.11.0-linux-amd64.zip arturo.zip

RUN apt-get update \
    # Install required build and runtime dependencies
    && apt-get install -y --no-install-recommends unzip jq \
    && unzip -d /usr/local/bin arturo.zip arturo \
    && arturo --package install unitt 4.0.0 \
    && arturo --package install artcism 1.0.0 \
    && chmod +x /root/.arturo/packages/cache/artcism/1.0.0/src/worker.sh \
    # Clean up
    && apt-get purge --auto-remove -y unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /usr/share/icons /usr/share/doc /usr/share/man

COPY bin/run.sh bin/run.sh
ENTRYPOINT ["/opt/test-runner/bin/run.sh"]
