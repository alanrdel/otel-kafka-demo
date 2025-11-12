#!/bin/bash

# Script para build, containerizar e fazer deploy da aplicação Kafka no EKS

set -e

echo "🔨 Iniciando build e deploy da aplicação Kafka..."

# Variáveis de configuração
REGISTRY="${DOCKER_REGISTRY:-docker.io}"
USERNAME="${DOCKER_USERNAME:-seu-usuario}"
IMAGE_NAME="kafka-test-app"
IMAGE_TAG="1.0.0"
IMAGE="${REGISTRY}/${USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}"
NAMESPACE="otel-demo"

# Step 1: Build Maven
echo "📦 Step 1: Building Maven package..."
mvn clean package -DskipTests -q

# Step 2: Build Docker image
echo "🐳 Step 2: Building Docker image..."
docker build -t ${IMAGE} .

if [ "$1" = "push" ]; then
    # Step 3: Push para registry
    echo "📤 Step 3: Pushing image to registry..."
    docker push ${IMAGE}
    echo "✅ Image pushed: ${IMAGE}"
    
    # Step 4: Atualizar manifesto K8s
    echo "🚀 Step 4: Updating Kubernetes manifest..."
    sed -i.bak "s|image: <YOUR_REGISTRY>/kafka-test-app:1.0.0|image: ${IMAGE}|g" k8s-deployment.yaml
    
    # Step 5: Deploy no Kubernetes
    echo "📋 Step 5: Deploying to Kubernetes..."
    kubectl apply -f k8s-deployment.yaml
    
    # Step 6: Aguardar pod estar ready
    echo "⏳ Waiting for pod to be ready..."
    kubectl wait --for=condition=ready pod -l app=kafka-test-app -n ${NAMESPACE} --timeout=300s
    
    echo "✅ Deployment concluído!"
    echo ""
    echo "📝 Para ver os logs:"
    echo "   kubectl logs -n ${NAMESPACE} -l app=kafka-test-app -f"
    echo ""
    echo "🔗 Para port-forward do actuator:"
    echo "   kubectl port-forward -n ${NAMESPACE} svc/kafka-test-app 8080:8080"
else
    echo "✅ Image built locally: ${IMAGE}"
    echo ""
    echo "Para fazer push e deploy, execute:"
    echo "  DOCKER_REGISTRY=seu-registry DOCKER_USERNAME=seu-usuario ./build-and-deploy.sh push"
    echo ""
    echo "Ou manualmente:"
    echo "  docker push ${IMAGE}"
    echo "  sed -i.bak \"s|<YOUR_REGISTRY>|${IMAGE}|g\" k8s-deployment.yaml"
    echo "  kubectl apply -f k8s-deployment.yaml"
fi
