#!/bin/bash

# Prerequisites: az login and selecting a subscription.
# Command: bootstrap_identity.sh <github org> <github repo>
# e.g. bootstrap_identity.sh ajpotts01 az-104-labs

# Set up subscription(s)
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)
GITHUB_ORG=$1
GITHUB_REPO=$2

# Service principal
APP_ID=$(az ad app create \
    --display-name "gh-actions-${GITHUB_REPO}" \
    --query appId -o tsv)

az ad sp create --id "$APP_ID"

# Contributor rights
az role assignment create \
    --assignee "$APP_ID" \
    --role "Contributor" \
    --scope "/subscriptions/$SUBSCRIPTION_ID"

# Federated creds
az ad app federated-credential create \
    --id "$APP_ID" \
    --parameters "{
        \"name\":\"github-main\",
        \"issuer\": \"https://token.actions.githubusercontent.com\",
        \"subject\": \"repo: ${GITHUB_ORG}/${GITHUB_REPO}:ref:refs/heads/main\",
        \"audiences\": [\"api://AzureADTokenExchange\"]
    }"

az ad app federated-credential create \
    --id "$APP_ID" \
    --parameters "{
        \"name\":\"github-pr\",
        \"issuer\": \"https://token.actions.githubusercontent.com\",
        \"subject\": \"repo: ${GITHUB_ORG}/${GITHUB_REPO}:pull_request\",
        \"audiences\": [\"api://AzureADTokenExchange\"]
    }"

# Outputs
echo "AZURE_CLIENT_ID=$APP_ID"
echo "AZURE_TENANT_ID=$TENANT_ID"
echo "AZURE_SUBSCRIPTION_ID=$SUBSCRIPTION_ID"