#!/usr/bin/env bash

set -eux

User=$(whoami)

sudo chown -R $User node_modules
sudo chown -R $User dist
sudo chown -R $User ~/.npm

npm ci

# コンテナ内での準備状況確認スクリプト
sudo ln -s /workspace/tools/training/check_setup_progress.sh /usr/local/bin/check_setup_progress.sh
