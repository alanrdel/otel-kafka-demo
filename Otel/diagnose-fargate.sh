#!/bin/bash

# Script de diagnóstico para Fargate + LoadBalancer
# Use: bash diagnose-fargate.sh

CLUSTER="eks-k8s-2025-11-06-1762438314"
REGION="us-east-1"

echo "🔍 DIAGNÓSTICO FARGATE + LOADBALANCER"
echo "======================================"
echo ""

echo "📌 1. Informações do Cluster"
echo "---"
aws eks describe-cluster --name $CLUSTER --region $REGION \
  --query 'cluster.[name,status,platformVersion]' \
  --output table

echo ""
echo "📌 2. VPC Configuration"
echo "---"
aws eks describe-cluster --name $CLUSTER --region $REGION \
  --query 'cluster.resourcesVpcConfig' \
  --output json | jq '.'

echo ""
echo "📌 3. Fargate Profiles"
echo "---"
aws eks list-fargate-profiles --cluster-name $CLUSTER --region $REGION \
  --query 'fargateProfileNames' \
  --output table

echo ""
echo "📌 4. SecurityGroups"
echo "---"
VPC_ID=$(aws eks describe-cluster --name $CLUSTER --region $REGION \
  --query 'cluster.resourcesVpcConfig.vpcId' --output text)

aws ec2 describe-security-groups --region $REGION \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --query 'SecurityGroups[].{ID:GroupId,Name:GroupName,IngressRules:length(IpPermissions)}' \
  --output table

echo ""
echo "📌 5. NAT Gateways"
echo "---"
aws ec2 describe-nat-gateways --region $REGION \
  --query 'NatGateways[].{NatGatewayId,PublicIp,State:State}' \
  --output table

echo ""
echo "📌 6. LoadBalancers Kubernetes"
echo "---"
kubectl get svc -n otel-demo frontend-proxy-lb grafana-lb -o wide

echo ""
echo "📌 7. Pods Status"
echo "---"
kubectl get pods -n otel-demo | head -10

echo ""
echo "✅ Diagnóstico completo!"
echo "Se LoadBalancer estiver PENDING, veja: FARGATE-LOADBALANCER-ISSUE.md"
