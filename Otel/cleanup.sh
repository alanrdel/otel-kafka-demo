#!/bin/bash
# Script para limpeza completa antes do deploy

echo "Limpando recursos antigos..."

# Deletar release Helm
helm uninstall my-otel-demo -n otel-demo 2>/dev/null || true

# Aguardar
sleep 5

# Deletar namespace
kubectl delete namespace otel-demo --grace-period=0 --force 2>/dev/null || true

# Aguardar
sleep 5

# Limpar ClusterRoles e ClusterRoleBindings
kubectl delete clusterrole grafana-clusterrole 2>/dev/null || true
kubectl delete clusterrole otel-collector 2>/dev/null || true
kubectl delete clusterrole prometheus 2>/dev/null || true
kubectl delete clusterrolebinding grafana-clusterrolebinding 2>/dev/null || true
kubectl delete clusterrolebinding otel-collector 2>/dev/null || true
kubectl delete clusterrolebinding prometheus 2>/dev/null || true

echo "Limpeza concluída!"
echo ""
echo "Agora execute:"
echo "helm install my-otel-demo open-telemetry/opentelemetry-demo --values values-collector-only.yaml -n otel-demo --create-namespace"
