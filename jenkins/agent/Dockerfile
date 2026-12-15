FROM jenkins/inbound-agent:latest-jdk17

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv python3-pip git curl \
    && rm -rf /var/lib/apt/lists/*
COPY start-agent.sh /usr/local/bin/start-agent.sh
RUN chmod +x /usr/local/bin/start-agent.sh
USER jenkins

ENTRYPOINT ["/usr/local/bin/start-agent.sh"]
