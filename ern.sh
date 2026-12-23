#!/bin/bash
# Creates a new Express + React project: <name>/client and <name>/server

# Stop at the first failure, so later steps never run in the wrong folder
set -euo pipefail

for tool in npm npx; do
  if ! command -v "$tool" >/dev/null; then
    echo "Error: $tool was not found. Install Node.js first: https://nodejs.org" >&2
    exit 1
  fi
done

# Get repo name
read -r -p "Enter repository name: " repo_name

if [[ ! "$repo_name" =~ ^[A-Za-z0-9_][A-Za-z0-9._-]*$ ]]; then
  echo "Error: use only letters, numbers, dots, dashes and underscores, with no spaces." >&2
  exit 1
fi
if [[ -e "$repo_name" ]]; then
  echo "Error: '$repo_name' already exists here. Choose another name." >&2
  exit 1
fi

# Create folder for the repo
mkdir "./$repo_name"
cd "./$repo_name"

# Create client folder and initialize React app
npx create-react-app client
(
  cd ./client
  npm install axios react-router-dom
)

# Create server folder and subdirectories
mkdir server
cd ./server
mkdir models middleware controllers routes

# Add server.js file
touch server.js

# Install dependencies
npm init -y
npm install express

echo "Done. Your project is in $repo_name, with client and server folders."
