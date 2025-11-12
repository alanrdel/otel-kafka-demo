# Acessar Apps OpenTelemetry Demo na AWS EKS

## 📋 Status dos LoadBalancers

Os serviços foram criados com tipo LoadBalancer. Para obter os URLs externos:

```bash
kubectl get svc -n otel-demo frontend-proxy-lb grafana-lb
```

Os IPs podem levar 2-5 minutos para serem atribuídos pela AWS.

---

## 🌐 Serviços Disponíveis

### Frontend Demo (Principal)
**LoadBalancer**: `frontend-proxy-lb`
**Porta**: 80 (redirecionará para 8080)

Uma vez que o IP externo for atribuído, acesse:
```
http://<EXTERNAL-IP-FRONTEND>/
```

**O que faz**: Interface web do e-commerce demo
- Simule compras para gerar traces
- Gere dados de observabilidade

---

### Grafana (Dashboards)
**LoadBalancer**: `grafana-lb`
**Porta**: 80

Uma vez que o IP externo for atribuído, acesse:
```
http://<EXTERNAL-IP-GRAFANA>/
```

**Credenciais padrão**:
- User: `admin`
- Password: `admin`

**O que faz**: Dashboards com métricas Prometheus
- Visualize métricas em tempo real
- Correlacione com transações

---

## 🔍 Como Verificar os IPs

```bash
# Verificar status
kubectl get svc -n otel-demo frontend-proxy-lb grafana-lb

# Output esperado (após ~2 minutos):
# NAME                TYPE           CLUSTER-IP       EXTERNAL-IP        PORT(S)        AGE
# frontend-proxy-lb   LoadBalancer   172.20.124.155   a1b2c3d4e5f6.elb.us-east-1.amazonaws.com   80:32651/TCP   5m
# grafana-lb          LoadBalancer   172.20.77.87     f6g7h8i9j0k1.elb.us-east-1.amazonaws.com   80:31666/TCP   5m
```

---

## 🔄 Monitorar em Tempo Real

```bash
# Watch para ver quando os IPs aparecerem
kubectl get svc -n otel-demo frontend-proxy-lb -w

# Depois:
kubectl get svc -n otel-demo grafana-lb -w
```

---

## 🚀 Fluxo Recomendado

1. **Aguarde os IPs externos** (2-5 minutos)

2. **Acesse o Frontend** 
   - Clique em produtos
   - Faça uma compra
   - Gere dados de observabilidade

3. **Verifique em Grafana**
   - Acesse o LoadBalancer do Grafana
   - Veja dashboards em tempo real
   - Correlacione com suas ações no frontend

4. **Verifique em Dynatrace**
   - https://bwm98081.live.dynatrace.com/
   - Observability > Services
   - Veja os mesmos dados chegando

---

## 🛑 Limpeza (se necessário)

Para remover os LoadBalancers:
```bash
kubectl delete svc -n otel-demo frontend-proxy-lb grafana-lb
```

---

## 📊 Verificar Dados Fluindo para Dynatrace

```bash
# Ver logs do collector exportando para Dynatrace
kubectl logs -n otel-demo deployment/otel-collector --tail=50 | grep -i "dynatrace\|trace\|metric"
```

Você deve ver logs como:
- `info    Traces` - Traces sendo enviados
- `info    Metrics` - Métricas sendo enviadas
- `warn    Partial success` - Alguns tipos de métrica não suportados (normal)
