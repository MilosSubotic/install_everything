#!/bin/bash

wget https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb

sudo apt -y install ./chatgpt_amd64.deb
rm chatgpt_amd64.deb