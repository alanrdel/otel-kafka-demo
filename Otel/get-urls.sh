#!/bin/bash

# Script para obter URLs dos LoadBalancers

echo "🌐 URLs de Acesso - OpenTelemetry Demo"
echo "======================================"
echo ""

FRONTEND=$(kubectl get svc frontend-nlb -n otel-demo -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
GRAFANA=$(kubectl get svc grafana-nlb -n otel-demo -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "🛍️  Frontend Demo:"
echo "   http://$FRONTEND"
echo ""
echo "📊 Grafana (Dashboards):"
echo "   http://$GRAFANA"
echo "   Credenciais: admin / admin"
echo ""
echo "📡 Dynatrace:"
echo "   https://bwm98081.live.dynatrace.com/"
echo ""
echo "✅ Dados fluindo em tempo real!"
