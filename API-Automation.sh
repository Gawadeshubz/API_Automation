#!/bin/bash

# GitHub API URL
API_URL="https://api.github.com"

# GitHub username and personal access token
USERNAME="$USERNAME"   # make sure you exported this or replace with your username
TOKEN="$TOKEN"         # make sure you exported this or replace with your token

# User and Repository information
REPO_OWNER="$1"
REPO_NAME="$2"

# Function to make a GET request to the GitHub API
function github_api_get {
    local endpoint="$1"
    local url="${API_URL}/${endpoint}"

    # Send a GET request to the GitHub API with token authentication
    curl -s -H "Authorization: token $TOKEN" \
         -H "Accept: application/vnd.github+json" \
         "$url"
}

# Function to list users with read access to the repository
function list_users_with_read_access {
    local endpoint="repos/${REPO_OWNER}/${REPO_NAME}/collaborators"

    # Fetch the list of collaborators on the repository
    response=$(github_api_get "$endpoint")

    # Check if the response is a JSON array
    if ! echo "$response" | jq -e 'type=="array"' >/dev/null; then
        echo "❌ Failed to fetch collaborators or no collaborators exist."
        echo "$response"
        return
    fi

    # Extract collaborators with read access
    collaborators=$(echo "$response" | jq -r '.[] | select(.permissions.pull==true) | .login')

    # Display the list of collaborators
    if [[ -z "$collaborators" ]]; then
        echo "No users with read access found for ${REPO_OWNER}/${REPO_NAME}."
    else
        echo "Users with read access to ${REPO_OWNER}/${REPO_NAME}:"
        echo "$collaborators"
    fi
}

# Main script
echo "Listing users with read access to ${REPO_OWNER}/${REPO_NAME}..."
list_users_with_read_access
