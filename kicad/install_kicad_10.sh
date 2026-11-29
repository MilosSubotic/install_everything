#!/bin/bash
###############################################################################
# Check is this Ubuntu.

sudo add-apt-repository --yes ppa:kicad/kicad-10.0-releases
sudo apt -y update
sudo apt -y install --install-recommends kicad

###############################################################################
