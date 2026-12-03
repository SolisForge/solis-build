FROM debian:trixie-slim

# ===========================================================================================================
# Install needed packages
# ===========================================================================================================
ENV DEBIAN_FRONTEND=noninteractive

# Install essential base tools
RUN apt-get update && apt-get install -y \
    sudo \
    cmake \
    python3 \
    python3-colorama \
    ninja-build \
    && bash -c "$(wget -O - https://apt.llvm.org/llvm.sh)"

# ===========================================================================================================
# Create the group and user, and grant passwordless sudo
# ===========================================================================================================
ARG USERNAME=solis
RUN groupadd --gid 1000 $USERNAME \
    && useradd --uid 1000 --gid 1000 -m -s /bin/bash $USERNAME \
    && echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Directories
ARG SRC_DIR=/data/src
ENV SRC_DIR=$SRC_DIR
ARG BUILD_DIR=/data/build
ENV BUILD_DIR=$BUILD_DIR
ARG INSTALL_DIR=/data/install
ENV INSTALL_DIR=$INSTALL_DIR

ENV LD_LIBRARY_PATH="${INSTALL_DIR}/lib${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
ENV PYTHONPATH="${INSTALL_DIR}/python${PYTHONPATH:+:${PYTHONPATH}}"

RUN mkdir -p ${BUILD_DIR} && chown $USERNAME:$USERNAME ${BUILD_DIR}
RUN mkdir -p ${INSTALL_DIR} && chown $USERNAME:$USERNAME ${INSTALL_DIR}

# ===========================================================================================================
# Copy resources
# ===========================================================================================================
COPY b_scripts/bin /usr/local/bin/solis-build/solis
COPY b_scripts/share /usr/share/solis
COPY b_scripts/solis/ /usr/lib/python3/dist-packages/solis

RUN chmod +x -R /usr/local/bin/solis-build

# Add to path
ENV PATH="/usr/local/bin/solis-build:${PATH}"

# ===========================================================================================================
# Configure container workspace
# ===========================================================================================================
USER $USERNAME
WORKDIR $SRC_DIR

ENV CMAKE_GENERATOR=Ninja

ENTRYPOINT ["bash"]