# Acessar Apps OpenTelemetry Demo via Browser

## 🌐 Serviços Disponíveis

### Frontend Demo (Principal)
```bash
kubectl port-forward -n otel-demo svc/frontend-proxy 8080:8080
```
**URL**: http://localhost:8080

**O que é**: Interface web do e-commerce demo com gRPC Gateway
- Gera traces, metrics e logs
- Acesse para simular compras e gerar dados de observabilidade

---

### Grafana (Dashboards)
```bash
kubectl port-forward -n otel-demo svc/grafana 3000:80
```
**URL**: http://localhost:3000

**Credenciais padrão**: 
- User: `admin`
- Password: `admin`

**O que é**: Dashboards de métricas prometheus
- Visualizar métricas em tempo real
- Dashboards pré-configurados

---

### Jaeger (Distributed Tracing)
```bash
kubectl port-forward -n otel-demo svc/jaeger-query 16686:16686
```
**URL**: http://localhost:16686

**O que é**: UI de tracing distribuído
- Visualizar traces das transações
- Correlacionar chamadas entre serviços
- Analisar latência

---

### Prometheus (Métricas)
```bash
kubectl port-forward -n otel-demo svc/prometheus 9090:9090
```
**URL**: http://localhost:9090

**O que é**: TSDB de métricas
- Consultar métricas em PromQL
- Visualizar série temporal

---

### Load Generator (Simular Tráfego)
```bash
kubectl port-forward -n otel-demo svc/load-generator 8089:8089
```
**URL**: http://localhost:8089

**O que é**: Ferramentas de geração de carga
- Simular usuários
- Gerar mais dados

---

## 🚀 Script para Abrir Tudo

```bash
# Em abas diferentes do terminal, execute:

# Aba 1 - Frontend
kubectl port-forward -n otel-demo svc/frontend-proxy 8080:8080

# Aba 2 - Grafana
kubectl port-forward -n otel-demo svc/grafana 3000:80

# Aba 3 - Jaeger
kubectl port-forward -n otel-demo svc/jaeger-query 16686:16686

# Aba 4 - Prometheus
kubectl port-forward -n otel-demo svc/prometheus 9090:9090
```

Depois acesse:
- http://localhost:8080 → Frontend Demo
- http://localhost:3000 → Grafana
- http://localhost:16686 → Jaeger
- http://localhost:9090 → Prometheus

---

## 📊 Fluxo Recomendado

1. **Abrir Frontend** (http://localhost:8080)
   - Fazer alguns cliques/compras para gerar dados

2. **Verificar Jaeger** (http://localhost:16686)
   - Ver traces das requisições que fez
   - Escolher serviço no dropdown

3. **Ir para Grafana** (http://localhost:3000)
   - Ver dashboards com métricas em tempo real
   - Correlacionar com os traces

4. **Login no Dynatrace**
   - https://bwm98081.live.dynatrace.com/
   - Observability > Services
   - Verificar dados chegando em tempo real

