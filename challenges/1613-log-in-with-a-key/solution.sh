# Typed by hand, ssh-copy-id shop@web01 is enough. This answers its two questions without a person.
cat > ~/.ssh/answer.sh <<'EOF'
#!/bin/bash
echo tomato-boat-19
EOF
chmod 700 ~/.ssh/answer.sh
SSH_ASKPASS=~/.ssh/answer.sh SSH_ASKPASS_REQUIRE=force ssh-copy-id -o StrictHostKeyChecking=accept-new shop@web01
ssh shop@web01 whoami
