# Container Install Versions
ARG DevContainer_Variant=1-22-bookworm
ARG terraform_Version=1.11.3
ARG aws_cli_Version=2.25.5

FROM public.ecr.aws/aws-cli/aws-cli:${aws_cli_Version} as aws-cli
FROM public.ecr.aws/hashicorp/terraform:${terraform_Version} AS terraform
FROM mcr.microsoft.com/vscode/devcontainers/typescript-node:${DevContainer_Variant}

# Other Tool Versions
ARG aws_session_manager_plugin_Version=1.2.707.0
ARG USERNAME=node

# install terraform
COPY --from=terraform /bin/terraform /usr/bin/

# install aws-cli v2
COPY --from=aws-cli /usr/local/aws-cli/v2/current /usr/local

# Session Manager Pluginのインストール
RUN PLATFORM=$( \
    case $(uname -m) in \
      amd64|x86_64 ) echo "64bit";; \
      arm64|aarch64 ) echo "arm64";; \
    esac \
  ) && \
  curl -fsSL "https://s3.amazonaws.com/session-manager-downloads/plugin/${aws_session_manager_plugin_Version}/ubuntu_${PLATFORM}/session-manager-plugin.deb" -o "/tmp/session-manager-plugin.deb"; \
  dpkg -i /tmp/session-manager-plugin.deb && \
  rm /tmp/session-manager-plugin.deb

# install global package
RUN su ${USERNAME} -c "npm install -g tsx"

# Tab Completion for npm
RUN npm completion >> /etc/bash_completion.d/npm

# https://code.visualstudio.com/remote/advancedcontainers/persist-bash-history
RUN SNIPPET="export PROMPT_COMMAND='history -a' && export HISTFILE=/command_history/.bash_history" \
    && mkdir /command_history \
    && touch /command_history/.bash_history \
    && chown -R ${USERNAME} /command_history \
    && echo "$SNIPPET" >> "/home/${USERNAME}/.bashrc"

# yq インストール
RUN PLATFORM=$( \
    case $(uname -m) in \
      amd64|x86_64 ) echo "amd64";; \
      arm64|aarch64 ) echo "arm64";; \
    esac \
  ) && \
  VERSION=v4.44.6 && \
  wget https://github.com/mikefarah/yq/releases/download/${VERSION}/yq_linux_${PLATFORM} -O /usr/local/bin/yq &&\
  chmod +x /usr/local/bin/yq
