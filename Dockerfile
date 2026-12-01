FROM debian:trixie-slim

# ===========================================================================================================
# Install needed packages
# ===========================================================================================================
ENV DEBIAN_FRONTEND=noninteractive

# Install sudo and essential base tools
RUN apt-get update && apt-get install -y \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# ===========================================================================================================
# Copy resources
# ===========================================================================================================
COPY bin /usr/local/bin/solis-build
RUN chmod +x -R /usr/local/bin/solis-build

ENV PATH="/usr/local/bin/solis-build:${PATH}"

# Add to path
# ===========================================================================================================
# Create the group and user, and grant passwordless sudo
# ===========================================================================================================
ARG USERNAME=solis
RUN groupadd --gid 1000 $USERNAME \
    && useradd --uid 1000 --gid 1000 -m -s /bin/bash $USERNAME \
    && echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME


RUN mkdir /build && chown solis:solis /build

# ===========================================================================================================
# Configure container workspace
# ===========================================================================================================
USER $USERNAME
WORKDIR /src


ENTRYPOINT ["bash"]