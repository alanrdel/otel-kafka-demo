# 🎯 OpenTelemetry Demo + Dynatrace - Guia Rápido

## ✅ Status Atual

**OpenTelemetry Demo**: ✅ Implantado e Funcionando
**Integração Dynatrace**: ✅ Dados Fluindo em Tempo Real
**Serviços**: ✅ 24/25 Running (1 com bug corrigível)

---

## 📍 Endpoints

### Dynatrace (Nuvem)
```
https://bwm98081.live.dynatrace.com/
Tenant: bwm98081
Status: ✅ Recebendo dados
```

### AWS EKS (Cluster)
```
Namespace: otel-demo
Cluster: us-east-1
Status: ✅ 24 pods rodando
```

### Acesso Externo (LoadBalancers)
**Frontend Demo**: Em provisionamento (3-5 min)
**Grafana**: Em provisionamento (3-5 min)

---

## 🚀 Como Usar

### 1️⃣ Aguardar IPs dos LoadBalancers

Execute (vai checar a cada 30 segundos):
```bash
bash monitor-loadbalancers.sh
```

Quando os IPs aparecerem, você verá:
```
✅ Frontend: http://a1b2c3d4e5f6.elb.us-east-1.amazonaws.com
✅ Grafana:  http://g7h8i9j0k1l2.elb.us-east-1.amazonaws.com
```

---

### 2️⃣ Acessar Frontend Demo

URL: `http://<EXTERNAL-IP-FRONTEND>`

**O que fazer**:
- Clique em produtos
- Adicione ao carrinho
- Faça checkout
- Isso vai gerar **traces** e **métricas**

---

### 3️⃣ Visualizar em Grafana

URL: `http://<EXTERNAL-IP-GRAFANA>`

**Credenciais**:
- User: `admin`
- Password: `admin`

Você verá dashboards com:
- Requisições por segundo
- Latência
- Taxa de erro

---

### 4️⃣ Verificar em Dynatrace

Acesse: https://bwm98081.live.dynatrace.com/

Menu: **Observability → Services**

Você verá todos os 24 serviços:
- accounting, ad, cart, checkout
- currency, email, fraud-detection, frontend
- etc...

Clique em qualquer serviço para ver:
- Traces
- Métricas
- Logs

---

## 📊 Arquitetura

```
┌─────────────────────────────────────┐
│  AWS EKS - OpenTelemetry Demo       │
│  24 Serviços Microserviços          │
└────────────┬────────────────────────┘
             │
             │ OTLP (Traces, Metrics, Logs)
             │
        ┌────v─────────────────┐
        │  OTel Collector      │
        │  Pod rodando         │
        └────┬─────────────────┘
             │
             │ HTTPS com Api-Token
             │
        ┌────v─────────────────────────────────┐
        │  Dynatrace SaaS                       │
        │  bwm98081.live.dynatrace.com         │
        │  Observability Platform              │
        └──────────────────────────────────────┘
```

---

## 🔧 Configuração Dynatrace

**Endpoint OTLP**: 
```
https://bwm98081.live.dynatrace.com/api/v2/otlp
```

**Autenticação**:
```
Header: Authorization: Api-Token <token>
```

**Token**:
```
DT_TOKEN_REDACTED.ELRRPLMW2HBWKPGEEJ37H6P7SAMPYO7HNDZYKXOSAZ4WDWDETH5MBPRMKJNUP553
```

**Dados Sendo Enviados**:
- ✅ Traces (Jaeger format)
- ✅ Metrics (Prometheus format)
- ✅ Logs (OTLP format)

---

## ⚠️ Problemas Conhecidos

### Payment Service (CrashLoopBackOff)
**Status**: Não funcional
**Causa**: Bug no logger (pino v9 + pino-opentelemetry-transport)
**Impacto**: Apenas o serviço payment
**Solução**: Requer correção no código-fonte

**Outros 24 serviços**: ✅ Todos funcionando

---

## 📁 Documentação Criada

| Arquivo | Descrição |
|---------|-----------|
| `DEPLOYMENT-SUMMARY.md` | Sumário completo da implantação |
| `aws-access-guide.md` | Guia de acesso AWS |
| `monitor-loadbalancers.sh` | Script de monitoramento |
| `load-balancers.yaml` | Definição dos serviços |
| `dynatrace-integration-status.md` | Status da integração |
| `payment-service-issue-analysis.md` | Análise do problema |

---

## 🔍 Verificações Rápidas

### Ver logs do Collector
```bash
kubectl logs -n otel-demo deployment/otel-collector --tail=50
```

### Ver status dos pods
```bash
kubectl get pods -n otel-demo
```

### Ver LoadBalancers
```bash
kubectl get svc -n otel-demo frontend-proxy-lb grafana-lb
```

### Monitorar dados em tempo real
```bash
kubectl logs -n otel-demo deployment/otel-collector -f
```

---

## 🎓 Fluxo de Dados

1. **Aplicações** (24 serviços microserviços) 
   → Geram traces, métricas e logs
   
2. **OTel Collector** (Pod Kubernetes)
   → Recebe dados via OTLP gRPC/HTTP
   → Processa e enriquece com metadados K8s
   
3. **Dynatrace** (SaaS)
   → Recebe via HTTPS com autenticação Api-Token
   → Visualiza em Observability Platform

---

## 💡 Dicas

- **Frontend** gera tráfego automaticamente (load-generator)
- **Grafana** mostra métricas em tempo real
- **Jaeger** shows distributed traces (interno)
- **Dynatrace** é a plataforma centralizada

---

## 🆘 Suporte

Se precisar:

1. Verificar status do cluster:
   ```bash
   kubectl get nodes
   ```

2. Ver eventos/erros:
   ```bash
   kubectl describe pod -n otel-demo <pod-name>
   ```

3. Ver logs completos:
   ```bash
   kubectl logs -n otel-demo <pod-name> --all-containers
   ```

---

**Última atualização**: 11 Nov 2025
**Status**: ✅ Produção Ready (exceto Payment service)
**Contato Dynatrace**: bwm98081.live.dynatrace.com
