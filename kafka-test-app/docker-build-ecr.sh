#!/bin/bash

# Build de imagem Docker e push para ECR (AWS)

set -e

# Configuração
AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID}"  # Ex: 123456789012
AWS_REGION="${AWS_REGION:-us-east-1}"
IMAGE_NAME="kafka-test-app"
IMAGE_TAG="1.0.0"

if [ -z "$AWS_ACCOUNT_ID" ]; then
    echo "❌ AWS_ACCOUNT_ID não está definida"
    echo "Use: AWS_ACCOUNT_ID=123456789012 AWS_REGION=us-east-1 ./docker-build-ecr.sh"
    exit 1
fi

ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
IMAGE_URI="${ECR_REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}"

echo "🔐 Fazendo login no ECR..."
aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}

echo "🐳 Build da imagem Docker..."
docker build -t ${IMAGE_URI} .

echo "📤 Push para ECR..."
docker push ${IMAGE_URI}

echo "✅ Imagem criada e enviada com sucesso: ${IMAGE_URI}"
echo ""
echo "Para fazer deploy, atualize k8s-deployment.yaml com:"
echo "  image: ${IMAGE_URI}"
echo ""
echo "Então aplique:"
echo "  kubectl apply -f k8s-deployment.yaml"
