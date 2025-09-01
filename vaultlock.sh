#!/bin/bash

# Prompt for directory name
read -p "Enter the name of the directory to lock: " DIR_NAME

# Search for the directory
TARGET_DIR=$(find . -type d -name "$DIR_NAME" | head -n 1)

if [ -z "$TARGET_DIR" ]; then
  echo "Directory '$DIR_NAME' not found."
  exit 1
fi

# Confirm encryption
echo "Found: $TARGET_DIR"
read -s -p "Enter passphrase to encrypt: " PASSPHRASE
echo
read -s -p "Confirm passphrase: " CONFIRM
echo

if [ "$PASSPHRASE" != "$CONFIRM" ]; then
  echo "Passphrases do not match."
  exit 1
fi

# Create archive
ARCHIVE_NAME="${DIR_NAME}.tar.gz"
tar -czf "$ARCHIVE_NAME" -C "$(dirname "$TARGET_DIR")" "$(basename "$TARGET_DIR")"

# Encrypt archive
ENCRYPTED_NAME="${DIR_NAME}.locked"
openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt \
  -in "$ARCHIVE_NAME" -out "$ENCRYPTED_NAME" -pass pass:"$PASSPHRASE"

# Clean up original directory and archive
rm -rf "$TARGET_DIR" "$ARCHIVE_NAME"

# Generate README
cat <<EOF > "${DIR_NAME}_README.txt"
🔐 Encrypted Vault: $ENCRYPTED_NAME

This vault was encrypted using AES-256-CBC with PBKDF2 and a custom passphrase.

To unlock:
1. Run the following command:
   openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -salt \\
     -in $ENCRYPTED_NAME -out ${ARCHIVE_NAME} -pass pass:[your_passphrase]

2. Extract the archive:
   tar -xzf ${ARCHIVE_NAME}

📄 Metadata:
- Original directory: $DIR_NAME
- Encryption method: AES-256-CBC
- Iterations: 200000
- Salt: embedded in encrypted file
- IV: auto-generated and embedded

⚠️ Keep your passphrase safe. Without it, the vault cannot be decrypted.
EOF

echo "✅ Vault locked and README generated."
