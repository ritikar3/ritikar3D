name: SafeHer Cloud Infrastructure Deployment

on:
  workflow_dispatch:

env:
  AWS_REGION: us-east-1
  STACK_NAME: SafeHer-Cloud-Infrastructure
  TEMPLATE_FILE: SafeHerStack.yaml

jobs:
  deploy-safeher:
    name: Deploy SafeHer Infrastructure
    runs-on: ubuntu-latest

    permissions:
      contents: read

    steps:
      # Checkout Repository
      - name: Checkout Repository
        uses: actions/checkout@v4

      # Configure AWS Credentials
      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-session-token: ${{ secrets.AWS_SESSION_TOKEN }}
          aws-region: ${{ env.AWS_REGION }}

      # Display Repository Files
      - name: Display Repository Structure
        run: |
          echo "Repository Structure"
          ls -R

      # Validate CloudFormation Template
      - name: Validate CloudFormation Template
        run: |
          aws cloudformation validate-template \
          --template-body file://${{ env.TEMPLATE_FILE }}

      # Deploy Infrastructure
      - name: Deploy SafeHer Cloud Infrastructure
        run: |
          aws cloudformation deploy \
          --stack-name ${{ env.STACK_NAME }} \
          --template-file ${{ env.TEMPLATE_FILE }} \
          --capabilities CAPABILITY_NAMED_IAM \
          --no-fail-on-empty-changeset

      # Wait Until Deployment Completes
      - name: Wait for Stack Completion
        run: |
          aws cloudformation wait stack-create-complete \
          --stack-name ${{ env.STACK_NAME }} || \
          aws cloudformation wait stack-update-complete \
          --stack-name ${{ env.STACK_NAME }}

      # Display Stack Information
      - name: Stack Information
        run: |
          aws cloudformation describe-stacks \
          --stack-name ${{ env.STACK_NAME }} \
          --query "Stacks[0].[StackName,StackStatus,CreationTime]" \
          --output table

      # Display Stack Outputs
      - name: Stack Outputs
        run: |
          aws cloudformation describe-stacks \
          --stack-name ${{ env.STACK_NAME }} \
          --query "Stacks[0].Outputs" \
          --output table

      # List Created Resources
      - name: List CloudFormation Resources
        run: |
          aws cloudformation list-stack-resources \
          --stack-name ${{ env.STACK_NAME }} \
          --output table

      # Deployment Complete
      - name: Deployment Successful
        run: |
          echo "========================================="
          echo " SafeHer Infrastructure Deployed"
          echo " Stack Name : $STACK_NAME"
          echo " Region     : $AWS_REGION"
          echo "========================================="
