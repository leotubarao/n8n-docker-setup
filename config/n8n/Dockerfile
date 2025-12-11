FROM n8nio/n8n:latest

USER root

# Copy and install permissions fix script
COPY fix-permissions.sh /docker-init.d/fix-permissions.sh
RUN chmod +x /docker-init.d/fix-permissions.sh

# Modify the entrypoint to run the script first
RUN sed -i '1a /docker-init.d/fix-permissions.sh' /docker-entrypoint.sh

USER node

WORKDIR /home/node
