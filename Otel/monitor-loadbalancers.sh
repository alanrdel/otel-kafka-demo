#!/bin/bash

# Script para monitorar LoadBalancers até obter IPs
# Execute: bash monitor-loadbalancers.sh

NAMESPACE="otel-demo"
CHECK_INTERVAL=30  # segundos

echo "🔍 Monitorando LoadBalancers do OpenTelemetry Demo..."
echo "   Namespace: $NAMESPACE"
echo "   Intervalo: ${CHECK_INTERVAL}s"
echo ""
echo "⏹  Pressione Ctrl+C para parar"
echo ""

while true; do
    FRONTEND=$(kubectl get svc -n $NAMESPACE frontend-proxy-lb -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{.status.loadBalancer.ingress[0].ip}' 2>/dev/null)
    GRAFANA=$(kubectl get svc -n $NAMESPACE grafana-lb -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{.status.loadBalancer.ingress[0].ip}' 2>/dev/null)
    
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    
    echo "[$TIMESTAMP]"
    
    if [ -z "$FRONTEND" ]; then
        echo "  🌐 Frontend: ⏳ Aguardando IP..."
    else
        echo "  🌐 Frontend: ✅ http://$FRONTEND"
    fi
    
    if [ -z "$GRAFANA" ]; then
        echo "  📊 Grafana:  ⏳ Aguardando IP..."
    else
        echo "  📊 Grafana:  ✅ http://$GRAFANA"
    fi
    
    # Se ambos tiverem IPs, para
    if [ ! -z "$FRONTEND" ] && [ ! -z "$GRAFANA" ]; then
        echo ""
        echo "✅ Todos os IPs foram atribuídos!"
        echo ""
        echo "🚀 URLs Prontas para Acesso:"
        echo "   Frontend: http://$FRONTEND"
        echo "   Grafana:  http://$GRAFANA"
        echo ""
        echo "📋 Próximos Passos:"
        echo "   1. Acesse http://$FRONTEND"
        echo "   2. Faça algumas compras/interações"
        echo "   3. Verifique em Grafana: http://$GRAFANA"
        echo "   4. Acesse Dynatrace: https://bwm98081.live.dynatrace.com/"
        break
    fi
    
    echo ""
    sleep $CHECK_INTERVAL
done
