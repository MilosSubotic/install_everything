#!/bin/bash
###############################################################################

sudo -E apt -y install git

./setup_git_stuff.sh

#FIXME This does not work over SSH?
sudo -E apt -y install libsecret-1-0 libsecret-1-dev
sudo make --directory=/usr/share/doc/git/contrib/credential/libsecret
git config --global credential.helper /usr/share/doc/git/contrib/credential/libsecret/git-credential-libsecret

#git config --global credential.helper cache

###############################################################################
