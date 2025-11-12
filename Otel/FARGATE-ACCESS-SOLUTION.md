# Acessar Apps OpenTelemetry Demo em Fargate

## ⚠️ Problema: LoadBalancer não funciona em Fargate sem AWS Load Balancer Controller

Fargate tem limitações de networking que impedem a criação de LoadBalancers NLB automáticos.

---

## ✅ Solução: Port-Forward via bastion ou local kubeconfig

### Opção 1: Port-Forward Local (Mais Simples)

Se você tem acesso ao kubeconfig do cluster:

```bash
# Terminal 1 - Frontend
kubectl port-forward -n otel-demo svc/frontend-proxy 8080:8080

# Terminal 2 - Grafana
kubectl port-forward -n otel-demo svc/grafana 3000:80
```

Depois acesse:
- Frontend: http://localhost:8080
- Grafana: http://localhost:3000 (admin/admin)

---

### Opção 2: Port-Forward Remoto via SSH Tunnel (Se usando bastion)

Se você tem um Bastion host que acessa o cluster:

```bash
# Local no seu Mac:
ssh -L 8080:frontend-proxy.otel-demo.svc.cluster.local:8080 \
    -L 3000:grafana.otel-demo.svc.cluster.local:80 \
    ec2-user@<BASTION-IP>

# Depois:
# Frontend: http://localhost:8080
# Grafana: http://localhost:3000
```

---

### Opção 3: Script de Port-Forward Automático

```bash
#!/bin/bash

echo "🚀 Iniciando port-forwards..."

# Background processes
kubectl port-forward -n otel-demo svc/frontend-proxy 8080:8080 &
PID_FRONTEND=$!

kubectl port-forward -n otel-demo svc/grafana 3000:80 &
PID_GRAFANA=$!

echo "✅ Port-forwards iniciados!"
echo ""
echo "🌐 Acesse:"
echo "   Frontend: http://localhost:8080"
echo "   Grafana:  http://localhost:3000 (admin/admin)"
echo ""
echo "📊 Dados ainda estão fluindo para Dynatrace:"
echo "   https://bwm98081.live.dynatrace.com/"
echo ""
echo "⏹  Para parar, pressione Ctrl+C"

trap "kill $PID_FRONTEND $PID_GRAFANA" EXIT
wait
```

Salve como `port-forward-all.sh` e execute:
```bash
bash port-forward-all.sh
```

---

## 🎯 Status Atual

| Componente | Status | URL |
|-----------|--------|-----|
| Kubernetes Cluster | ✅ Running | eks-fargate-igor (us-east-1) |
| OTel Demo Services | ✅ 24/25 Running | Interno cluster |
| OTel Collector | ✅ Running | Enviando para Dynatrace |
| Dynatrace Integration | ✅ Ativo | https://bwm98081.live.dynatrace.com/ |
| LoadBalancer | ❌ Fargate limitation | Use port-forward |
| AWS LB Controller | ❌ Precisa IRSA/IAM role | Complexo em Fargate |

---

## 🔄 Fluxo de Dados (Continuando)

Mesmo sem acesso via browser, os dados estão fluindo:

```
OpenTelemetry Demo (24 serviços)
    ↓
OTel Collector (Pod)
    ↓
Dynatrace (bwm98081.live.dynatrace.com)
```

---

## 📋 Verificar Dados em Tempo Real

```bash
# Ver logs do collector exportando para Dynatrace
kubectl logs -n otel-demo deployment/otel-collector -f

# Você verá:
# info    Traces  ... spans: 10
# info    Metrics ... data points: 46
# info    Logs    ... log records: 2
```

---

## 🚀 Recomendação Imediata

1. Use **port-forward local** para acesso rápido ao frontend
2. Gere tráfego (compras no frontend)
3. Verifique dados em Dynatrace
4. Se precisar de produção, configure AWS Load Balancer Controller com IAM roles (mais complexo)

---

## 🛠️ Configurar Load Balancer Controller (Avançado)

Se precisar de LoadBalancer permanente:

1. Criar IAM Role com permissions de LoadBalancer
2. Configurar IRSA (IAM Roles for Service Accounts)
3. Adicionar annotations ao ServiceAccount
4. Controller conseguirá criar NLB

Mas para testes, **port-forward é mais rápido**.

---

## 📞 Resumo

- ✅ Serviços rodando no Fargate
- ✅ Dados fluindo para Dynatrace
- ⏳ Use port-forward para acesso local
- ❌ LoadBalancer requer configuração AWS complexa em Fargate
