# Guia de Deployment em Kubernetes

## Opção 1: Deployment Rápido (Recomendado)

### Pré-requisitos
- Kubernetes cluster (EKS) rodando
- Namespace `otel-demo` existente
- Kafka rodando em `kafka.otel-demo.svc.cluster.local:9092`
- kubectl configurado

### Passo 1: Build do JAR

```bash
mvn clean package -DskipTests
```

Resultado: `target/kafka-test-app-1.0.0.jar` (30MB)

### Passo 2: Deploy em Kubernetes

```bash
./deploy-k8s.sh
```

O script fará:
1. ✅ Criar ConfigMap com o JAR
2. ✅ Aplicar manifesto K8s (Deployment + Service)
3. ✅ Aguardar pod estar pronto
4. ✅ Mostrar status

## Opção 2: Deployment Manual (Passo a Passo)

### Passo 1: Build do JAR
```bash
mvn clean package -DskipTests
```

### Passo 2: Criar ConfigMap
```bash
kubectl create configmap kafka-test-app-jar \
    --from-file=kafka-test-app-1.0.0.jar=target/kafka-test-app-1.0.0.jar \
    -n otel-demo
```

### Passo 3: Aplicar manifesto K8s
```bash
kubectl apply -f k8s-deployment.yaml
```

### Passo 4: Verificar Status
```bash
# Listar pods
kubectl get pods -n otel-demo -l app=kafka-test-app

# Ver detalhes
kubectl describe pod -n otel-demo -l app=kafka-test-app

# Ver logs
kubectl logs -n otel-demo -l app=kafka-test-app -f
```

## Opção 3: Deploy com Docker Hub (se desejar)

### Passo 1: Build do JAR
```bash
mvn clean package -DskipTests
```

### Passo 2: Build da imagem Docker
```bash
docker build -t seu-usuario/kafka-test-app:1.0.0 .
```

### Passo 3: Push para Docker Hub
```bash
docker login
docker push seu-usuario/kafka-test-app:1.0.0
```

### Passo 4: Atualizar manifesto K8s
Editar `k8s-deployment.yaml` e ajustar a seção de containers:

```yaml
containers:
- name: kafka-test-app
  image: seu-usuario/kafka-test-app:1.0.0
  # Remover volume mount do JAR
```

### Passo 5: Deploy
```bash
kubectl apply -f k8s-deployment.yaml
```

## Verificação do Deployment

### Logs da aplicação
```bash
# Em tempo real
kubectl logs -n otel-demo -l app=kafka-test-app -f

# Últimas 50 linhas
kubectl logs -n otel-demo -l app=kafka-test-app --tail=50
```

### Health Check
```bash
# Port-forward
kubectl port-forward -n otel-demo svc/kafka-test-app 8080:8080

# Em outro terminal
curl http://localhost:8080/actuator/health
```

Resposta esperada:
```json
{
  "status": "UP",
  "components": {
    "kafka": {
      "status": "UP"
    }
  }
}
```

### Métricas
```bash
curl http://localhost:8080/actuator/metrics
```

## Monitoramento no Dynatrace

A aplicação está automaticamente integrada com Dynatrace via OTel Collector:

1. Acesse: https://bwm98081.live.dynatrace.com
2. Navegue para: Applications > kafka-test-app
3. Observe:
   - Distribuição de tópicos Kafka
   - Latência do producer/consumer
   - Taxa de erro
   - Traces distribuídos

## Troubleshooting

### Pod não inicia
```bash
kubectl describe pod -n otel-demo -l app=kafka-test-app
kubectl logs -n otel-demo -l app=kafka-test-app
```

### ConfigMap não encontrado
```bash
kubectl get configmap -n otel-demo kafka-test-app-jar
```

### Conexão Kafka falha
Verificar:
```bash
# Kafka pod existe?
kubectl get pods -n otel-demo -l app=kafka

# Kafka está pronto?
kubectl logs -n otel-demo -l app=kafka | tail -20

# DNS resolução funciona?
kubectl run -it --rm debug --image=alpine --restart=Never -- nslookup kafka.otel-demo.svc.cluster.local
```

### Remover deployment
```bash
kubectl delete deployment kafka-test-app -n otel-demo
kubectl delete service kafka-test-app -n otel-demo
kubectl delete configmap kafka-test-app-jar -n otel-demo
```

## Logs Esperados

### Producer (a cada 5 segundos)
```
✅ Message sent successfully: counter=1, offset=0
✅ Message sent successfully: counter=2, offset=1
✅ Message sent successfully: counter=3, offset=2
```

### Consumer (em tempo real)
```
📩 Message received: id=550e8400-e29b-41d4-a716-446655440000, counter=1, message=Test message from producer, timestamp=2024-01-15T10:30:00
📩 Message received: id=550e8400-e29b-41d4-a716-446655440001, counter=2, message=Test message from producer, timestamp=2024-01-15T10:30:05
```

## Escalabilidade

Para aumentar replicas:
```bash
kubectl scale deployment kafka-test-app --replicas=3 -n otel-demo
```

Cada réplica terá seu próprio consumer group independente, de forma que:
- Cada réplica consome suas próprias partições
- Load balancing automático
- HA (High Availability)

## Clean Up

Para remover completamente:
```bash
kubectl delete -f k8s-deployment.yaml
kubectl delete configmap kafka-test-app-jar -n otel-demo
```
