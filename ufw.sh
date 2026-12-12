#!/bin/env bash

sudo ufw limit 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 3389/tcp
sudo ufw allow 53317/tcp
sudo ufw allow 53317/udp
sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw enable
