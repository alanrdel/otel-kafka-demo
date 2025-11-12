#!/bin/bash

echo "⏳ Aguardando IPs externos dos LoadBalancers..."
echo ""

# Frontend
echo "🌐 Frontend Demo:"
kubectl get svc -n otel-demo frontend-proxy-lb -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{.status.loadBalancer.ingress[0].ip}' 2>/dev/null | xargs -I {} echo "   http://{}"

echo ""

# Grafana
echo "📊 Grafana:"
kubectl get svc -n otel-demo grafana-lb -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{.status.loadBalancer.ingress[0].ip}' 2>/dev/null | xargs -I {} echo "   http://{}"

echo ""
echo "💡 Se os IPs não aparecerem ainda, execute novamente em alguns minutos."
