# 🚀 Deploy da Aplicação Kafka Test no EKS

## ✅ Status Atual

O build Maven foi **concluído com sucesso**!

- ✅ JAR buildado: `kafka-test-app-1.0.0.jar` (30MB)
- ✅ Dockerfile criado
- ✅ Kubernetes manifests preparados
- ✅ application.properties configurado
- ✅ Scripts de automação prontos

## 📋 Próximos Passos

### Step 1: Construir Imagem Docker

**Opção 1: Docker Hub**
```bash
cd kafka-test-app

# Build local (quando Docker estiver rodando)
docker build -t seu-usuario/kafka-test-app:1.0.0 .

# Push para Docker Hub
docker push seu-usuario/kafka-test-app:1.0.0
```

**Opção 2: AWS ECR (recomendado para EKS)**
```bash
cd kafka-test-app

# Usar script automatizado
AWS_ACCOUNT_ID=123456789012 AWS_REGION=us-east-1 ./docker-build-ecr.sh

# OU manualmente:
aws ecr create-repository --repository-name kafka-test-app --region us-east-1
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 123456789012.dkr.ecr.us-east-1.amazonaws.com
docker build -t 123456789012.dkr.ecr.us-east-1.amazonaws.com/kafka-test-app:1.0.0 .
docker push 123456789012.dkr.ecr.us-east-1.amazonaws.com/kafka-test-app:1.0.0
```

### Step 2: Atualizar Manifesto Kubernetes

Edite `k8s-deployment.yaml` e substitua `<YOUR_REGISTRY>` na linha ~20:

```yaml
image: seu-usuario/kafka-test-app:1.0.0
# OU
image: 123456789012.dkr.ecr.us-east-1.amazonaws.com/kafka-test-app:1.0.0
```

Se estiver usando ECR privado, você pode precisar criar um Image Pull Secret:
```bash
kubectl create secret docker-registry ecr-secret \
  --docker-server=123456789012.dkr.ecr.us-east-1.amazonaws.com \
  --docker-username=AWS \
  --docker-password=$(aws ecr get-login-password --region us-east-1) \
  -n otel-demo
```

E adicionar ao manifesto no `spec.template.spec`:
```yaml
imagePullSecrets:
- name: ecr-secret
```

### Step 3: Deploy no EKS

```bash
# Aplicar manifesto
kubectl apply -f k8s-deployment.yaml

# Verificar deployment
kubectl get deployment -n otel-demo kafka-test-app

# Verificar pods
kubectl get pods -n otel-demo -l app=kafka-test-app

# Aguardar pod estar ready
kubectl wait --for=condition=ready pod -l app=kafka-test-app -n otel-demo --timeout=300s
```

### Step 4: Verificar Funcionamento

```bash
# Ver logs em tempo real
kubectl logs -n otel-demo -l app=kafka-test-app -f

# Esperado: mensagens sendo produzidas e consumidas a cada 5 segundos
# Produzidas:  ✅ Message sent successfully: counter=1, offset=0
# Consumidas:  📩 Message received: id=xxx, counter=1, message=Test message...
```

### Step 5: Acessar Health Checks (opcional)

```bash
# Encaminhar porta localmente
kubectl port-forward -n otel-demo svc/kafka-test-app 8080:8080

# Em outro terminal:
curl http://localhost:8080/actuator/health
curl http://localhost:8080/actuator/metrics
```

## 📊 Monitoramento via Dynatrace

Como a aplicação roda no mesmo namespace do OTel Demo com o collector ativo:

1. Traces: Serão automaticamente capturados pelo OTel Collector
2. Logs: Enviados via stdout/kubectl logs
3. Métricas: Disponíveis no `/actuator/metrics`

Para visualizar no Dynatrace:
- Acesse: https://bwm98081.live.dynatrace.com
- Procure por: "kafka-test-app" nas services
- Explore traces, logs e métricas

## 🔧 Configuração

A aplicação está configurada em `application.properties`:

```properties
# Kafka
spring.kafka.bootstrap-servers=kafka.otel-demo.svc.cluster.local:9092
spring.kafka.consumer.group-id=test-group

# Producer: envia a cada 5000ms (5 segundos)
# Consumer: consome do tópico "test-topic"

# Portas e Actuator
server.port=8080
management.endpoints.web.exposure.include=health,info,metrics
```

## 🐛 Troubleshooting

**Pod em CrashLoopBackOff?**
```bash
kubectl logs -n otel-demo <pod-name>
kubectl describe pod -n otel-demo <pod-name>
```

**Erro de conexão Kafka?**
Verifique se o Kafka está rodando:
```bash
kubectl get pod -n otel-demo -l app=kafka
kubectl logs -n otel-demo -l app=kafka
```

**Imagem não encontrada?**
- Verifique se image URI está correta em k8s-deployment.yaml
- Se privado (ECR), confirme que o Image Pull Secret foi criado
- Teste: `aws ecr describe-images --repository-name kafka-test-app --region us-east-1`

## 📁 Arquivos Criados

```
kafka-test-app/
├── pom.xml                          # Maven config (Spring Boot 3.2.0)
├── Dockerfile                       # Multi-stage build
├── k8s-deployment.yaml              # Deployment + Service
├── application.properties            # Configuração da aplicação
├── build-and-deploy.sh              # Script de automação
├── docker-build-ecr.sh              # Build para ECR
├── README.md                        # Documentação
└── src/main/java/...
    ├── KafkaTestApplication.java    # Main class
    ├── config/KafkaConfig.java      # Configuração Kafka
    ├── model/TestMessage.java       # Classe de mensagem
    ├── producer/MessageProducer.java # Producer (5s interval)
    └── consumer/MessageConsumer.java # Consumer (log)
```

## ✨ Próximas Melhorias (Opcional)

1. Adicionar prometheus metrics personalizadas
2. Integrar com Distributed Tracing (já configurado via OTel)
3. Adicionar testes unitários
4. Configurar CI/CD no GitHub Actions/GitLab CI
5. Adicionar persistent storage para offsets
6. Implementar circuit breaker e retry logic

---

**Status:** ✅ Pronto para Deploy
**Data:** 12 de Novembro de 2025
