#!/bin/bash
set -e

echo "Setting up test environment..."
mkdir -p testdir
echo "my secret data" > testdir/data.txt

echo "Running vaultlock.sh..."
# Provide directory name and password twice
echo -e "testdir\nmypassword\nmypassword\n" | bash vaultlock.sh

echo "Verifying encrypted file exists..."
if [ ! -f "testdir.locked" ]; then
    echo "Error: testdir.locked not found!"
    exit 1
fi

echo "Verifying README exists..."
if [ ! -f "testdir_README.txt" ]; then
    echo "Error: testdir_README.txt not found!"
    exit 1
fi

echo "Verifying original directory is gone..."
if [ -d "testdir" ]; then
    echo "Error: Original directory was not removed!"
    exit 1
fi

echo "Testing decryption..."
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -salt \
     -in testdir.locked -out testdir.tar.gz -pass pass:mypassword

if [ ! -f "testdir.tar.gz" ]; then
    echo "Error: Decrypted tar.gz not found!"
    exit 1
fi

echo "Extracting tar.gz..."
tar -xzf testdir.tar.gz 2>/dev/null || true

if [ ! -f "testdir/data.txt" ]; then
    echo "Error: Extracted data not found!"
    exit 1
fi

if ! grep -q "my secret data" testdir/data.txt; then
    echo "Error: Decrypted data does not match original!"
    exit 1
fi

echo "Cleaning up..."
rm -rf testdir testdir.locked testdir.tar.gz testdir_README.txt

echo "✅ All tests passed successfully!"
