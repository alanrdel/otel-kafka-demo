#!/bin/bash

# Script de Port-Forward para OpenTelemetry Demo em Fargate
# Uso: bash port-forward-all.sh

NAMESPACE="otel-demo"
FRONTEND_PORT=8080
GRAFANA_PORT=3000

echo "🚀 Iniciando Port-Forwards para OpenTelemetry Demo..."
echo ""

# Iniciar port-forwards em background
echo "⏳ Frontend... (porta $FRONTEND_PORT)"
kubectl port-forward -n $NAMESPACE svc/frontend-proxy $FRONTEND_PORT:8080 &
PID_FRONTEND=$!

sleep 1

echo "⏳ Grafana... (porta $GRAFANA_PORT)"
kubectl port-forward -n $NAMESPACE svc/grafana $GRAFANA_PORT:80 &
PID_GRAFANA=$!

sleep 2

echo ""
echo "✅ Port-forwards iniciados com sucesso!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🌐 ACESSE OS SERVIÇOS:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "  🛍️  Frontend Demo:"
echo "     http://localhost:$FRONTEND_PORT"
echo "     → Faça compras para gerar observabilidade"
echo ""
echo "  📊 Grafana (Dashboards):"
echo "     http://localhost:$GRAFANA_PORT"
echo "     → Credenciais: admin / admin"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📡 Dados também são enviados para:"
echo "   Dynatrace: https://bwm98081.live.dynatrace.com/"
echo ""
echo "🔍 Verificar dados em tempo real:"
echo "   kubectl logs -n otel-demo deployment/otel-collector -f"
echo ""
echo "⏹  Para parar: Pressione Ctrl+C"
echo ""

# Handler para limpar processos ao sair
cleanup() {
    echo ""
    echo "🛑 Encerrando port-forwards..."
    kill $PID_FRONTEND $PID_GRAFANA 2>/dev/null
    echo "✅ Finalizado!"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Aguardar indefinidamente
wait
