#!/bin/bash
# Fetch this agent's secret from the controller, then connect over WebSocket.
JNLP_URL="${JENKINS_URL}/computer/${JENKINS_AGENT_NAME}/jenkins-agent.jnlp"
until SECRET=$(curl -fsS -u "admin:${JENKINS_ADMIN_PASSWORD}" "$JNLP_URL" 2>/dev/null \
      | sed -n 's/.*<application-desc><argument>\([a-f0-9]*\)<\/argument>.*/\1/p') && [ -n "$SECRET" ]; do
  echo "Waiting for controller at ${JENKINS_URL} ..."
  sleep 5
done
echo "Secret received, connecting agent ${JENKINS_AGENT_NAME} to controller"
export JENKINS_SECRET="$SECRET"
exec /usr/local/bin/jenkins-agent
