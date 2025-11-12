#!/bin/bash
# Script para fazer deploy do OpenTelemetry Demo com Dynatrace

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}=== OpenTelemetry Demo - Dynatrace Integration ===${NC}"

# Variáveis
NAMESPACE="otel-demo"
RELEASE_NAME="my-otel-demo"
DYNATRACE_ENDPOINT="https://bwm98081.live.dynatrace.com/api/v2/otlp"
DYNATRACE_TOKEN="DT_TOKEN_REDACTED.PKD36YI6EQKJI77HS75LF6JLECJHF5DQ7ELXK55DJ7MSOFVGABYC6THJU7EFFBKH"

# Criar namespace
echo -e "${YELLOW}1. Criando namespace ${NAMESPACE}...${NC}"
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Criar Secret com token do Dynatrace
echo -e "${YELLOW}2. Criando Secret com token do Dynatrace...${NC}"
kubectl create secret generic dynatrace-token \
  --from-literal=authorization-header="Api-Token ${DYNATRACE_TOKEN}" \
  -n ${NAMESPACE} \
  --dry-run=client -o yaml | kubectl apply -f -

# Verificar se o chart está adicionado
echo -e "${YELLOW}3. Verificando Helm repo...${NC}"
helm repo list | grep open-telemetry || helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update

# Instalar Helm chart
echo -e "${YELLOW}4. Instalando OpenTelemetry Demo com Dynatrace...${NC}"
helm upgrade --install ${RELEASE_NAME} open-telemetry/opentelemetry-demo \
  --values my-values-file.yaml \
  --namespace ${NAMESPACE} \
  --set default.env[3].value="https://bwm98081.live.dynatrace.com/api/v2/otlp"

echo -e "${GREEN}✓ Deploy completado!${NC}"
echo ""
echo -e "${YELLOW}Próximas passos:${NC}"
echo "1. Aguarde os pods ficarem prontos:"
echo "   kubectl get pods -n ${NAMESPACE} -w"
echo ""
echo "2. Verifique o status:"
echo "   helm status ${RELEASE_NAME} -n ${NAMESPACE}"
echo ""
echo "3. Para acessar Grafana:"
echo "   kubectl port-forward -n ${NAMESPACE} svc/grafana 3000:3000"
echo ""
echo "4. Para acessar Jaeger:"
echo "   kubectl port-forward -n ${NAMESPACE} svc/jaeger-query 16686:16686"
echo ""
echo -e "${YELLOW}Token Dynatrace configurado:${NC}"
echo "Endpoint: ${DYNATRACE_ENDPOINT}"
