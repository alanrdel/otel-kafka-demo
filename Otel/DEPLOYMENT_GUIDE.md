# OpenTelemetry Demo - Integração com Dynatrace

## 📋 Informações de Conexão

- **Endpoint OTLP**: `https://bwm98081.live.dynatrace.com/api/v2/otlp`
- **Token**: `DT_TOKEN_REDACTED.PKD36YI6EQKJI77HS75LF6JLECJHF5DQ7ELXK55DJ7MSOFVGABYC6THJU7EFFBKH`
- **Formato de Autenticação**: `Api-Token` (não Bearer)
- **Header HTTP**: `Authorization: Api-Token <seu-token>`

### ⚠️ Importante
O Dynatrace usa `Api-Token` como formato de autenticação, **não** `Bearer`. Isso é essencial para a conexão funcionar corretamente.

Referência: https://docs.dynatrace.com/docs/ingest-from/opentelemetry/otlp-api

## 🚀 Opção 1: Deploy com Script (Recomendado)

```bash
# Tornar o script executável
chmod +x deploy-otel-dynatrace.sh

# Executar o deploy
./deploy-otel-dynatrace.sh
```

## 🔧 Opção 2: Deploy Manual com Helm

### Passo 1: Criar Namespace
```bash
kubectl create namespace otel-demo
```

### Passo 2: Criar Secret com Token Dynatrace
```bash
kubectl create secret generic dynatrace-token \
  --from-literal=authorization-header="Api-Token DT_TOKEN_REDACTED.PKD36YI6EQKJI77HS75LF6JLECJHF5DQ7ELXK55DJ7MSOFVGABYC6THJU7EFFBKH" \
  -n otel-demo
```

### Passo 3: Adicionar Helm Repo
```bash
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update
```

### Passo 4: Instalar Chart com Values
```bash
helm install my-otel-demo open-telemetry/opentelemetry-demo \
  --values my-values-file.yaml \
  --namespace otel-demo
```

## 🔍 Verificar o Deploy

### Ver status dos pods
```bash
kubectl get pods -n otel-demo -w
```

### Ver status do Helm release
```bash
helm status my-otel-demo -n otel-demo
```

### Ver logs do collector
```bash
kubectl logs -n otel-demo deployment/otel-collector -f
```

## 🌐 Acessar Componentes

### Grafana
```bash
kubectl port-forward -n otel-demo svc/grafana 3000:3000
# Acesse: http://localhost:3000
```

### Jaeger UI
```bash
kubectl port-forward -n otel-demo svc/jaeger-query 16686:16686
# Acesse: http://localhost:16686
```

### Prometheus
```bash
kubectl port-forward -n otel-demo svc/prometheus 9090:9090
# Acesse: http://localhost:9090
```

### Frontend Demo
```bash
kubectl port-forward -n otel-demo svc/frontend 8080:8080
# Acesse: http://localhost:8080
```

## 📝 Arquivos Criados

1. **my-values-file.yaml** - Configuração básica com Dynatrace no collector
2. **my-values-file-dynatrace.yaml** - Versão alternativa usando Secret
3. **otel-collector-config.yaml** - ConfigMap customizado para o collector
4. **deploy-otel-dynatrace.sh** - Script automatizado de deploy

## ⚙️ Personalização

### Modificar configuração do collector
Edite o arquivo `otel-collector-config.yaml` e aplique:
```bash
kubectl apply -f otel-collector-config.yaml
```

### Escalar componentes
```bash
kubectl scale deployment <nome-do-componente> --replicas=3 -n otel-demo
```

### Remover o deploy
```bash
helm uninstall my-otel-demo -n otel-demo
kubectl delete namespace otel-demo
```

## 🔐 Segurança

⚠️ **Importante**: O token do Dynatrace está incluído nos arquivos. Para ambiente de produção:

1. Usar CI/CD para injetar o token dinamicamente
2. Armazenar token em um Secret Management (ex: HashiCorp Vault)
3. Usar RBAC para limitar acesso aos Secrets

Exemplo com variável de ambiente:
```bash
DYNATRACE_TOKEN=$(kubectl get secret dynatrace-token -n otel-demo -o jsonpath='{.data.authorization-header}' | base64 -d)
```

## 📊 Validar Integração com Dynatrace

1. Acesse sua conta Dynatrace
2. Vá para **Observability > Services**
3. Você deve ver os serviços da demo aparecendo
4. Verifique **Traces**, **Metrics** e **Logs**

## 🆘 Troubleshooting

### Pods não inicializam
```bash
kubectl describe pod <pod-name> -n otel-demo
```

### Problemas de conectividade com Dynatrace
```bash
kubectl logs -n otel-demo deployment/otel-collector | grep -i error
```

### Verificar header de autorização
```bash
kubectl get secret dynatrace-token -n otel-demo -o jsonpath='{.data.authorization-header}' | base64 -d
```

## 📖 Referências

- [OpenTelemetry Demo Kubernetes](https://opentelemetry.io/docs/demo/kubernetes-deployment)
- [Dynatrace OTLP Integration](https://docs.dynatrace.com/docs/ref/api/environment-api/otlp)
- [Helm Chart OpenTelemetry](https://github.com/open-telemetry/opentelemetry-helm-charts)
