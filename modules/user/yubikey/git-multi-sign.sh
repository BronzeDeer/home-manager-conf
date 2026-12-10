# This allows the signing command to automatically pick the first plugged in yubikey
# This relies on the comment on the loaded identity in ssh-agent including a [SERIAL:XXXX] block,
# where XXXX is the serial number reported by the yubi key via ykman
# If multiple keys are plugged in, the first one is picked
# Note that the "key::" prefix is required since the sk keys do not start with "ssh-"
# The key detection can also fail if the identifier contains spaces, so we trim out anything after the third space
ssh-add -L | grep "\[SERIAL:$(ykman list -s | head -n1)\]" | sed 's/^/key::/'
