# Kafka Test Application

Aplicação Spring Boot simples para testar producer e consumer do Kafka no cluster EKS.

## Funcionalidades

- ✅ **Producer**: Envia mensagens automaticamente a cada 5 segundos para o tópico `test-topic`
- ✅ **Consumer**: Consome mensagens do tópico `test-topic` com grupo `test-group`
- ✅ **Health Checks**: Actuator habilitado para monitoramento
- ✅ **JSON Serialization**: Mensagens serializadas em JSON

## Estrutura do Projeto

```
kafka-test-app/
├── pom.xml
├── Dockerfile
├── k8s-deployment.yaml
└── src/
    └── main/
        ├── java/com/dynatrace/kafkatest/
        │   ├── KafkaTestApplication.java
        │   ├── config/
        │   │   └── KafkaConfig.java
        │   ├── model/
        │   │   └── TestMessage.java
        │   ├── producer/
        │   │   └── MessageProducer.java
        │   └── consumer/
        │       └── MessageConsumer.java
        └── resources/
            └── application.properties
```

## Build e Deploy

### 1. Build da aplicação

```bash
cd kafka-test-app
mvn clean package
```

### 2. Build da imagem Docker

```bash
# Opção 1: Docker Hub
docker build -t <seu-dockerhub-user>/kafka-test-app:1.0.0 .
docker push <seu-dockerhub-user>/kafka-test-app:1.0.0

# Opção 2: AWS ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
docker build -t <account-id>.dkr.ecr.us-east-1.amazonaws.com/kafka-test-app:1.0.0 .
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/kafka-test-app:1.0.0
```

### 3. Atualizar manifesto Kubernetes

Edite `k8s-deployment.yaml` e substitua `<YOUR_REGISTRY>` pelo registry usado:

```yaml
image: <seu-dockerhub-user>/kafka-test-app:1.0.0
# ou
image: <account-id>.dkr.ecr.us-east-1.amazonaws.com/kafka-test-app:1.0.0
```

### 4. Deploy no Kubernetes

```bash
kubectl apply -f k8s-deployment.yaml
```

### 5. Verificar deployment

```bash
# Verificar pod
kubectl get pods -n otel-demo -l app=kafka-test-app

# Ver logs do producer/consumer
kubectl logs -n otel-demo -l app=kafka-test-app -f

# Verificar health
kubectl port-forward -n otel-demo svc/kafka-test-app 8080:8080
# Abrir http://localhost:8080/actuator/health
```

## Configuração

### Kafka Broker
- **Bootstrap Servers**: `kafka.otel-demo.svc.cluster.local:9092`
- **Topic**: `test-topic`
- **Consumer Group**: `test-group`

### Producer
- Envia mensagens a cada **5 segundos**
- Mensagem contém: ID (UUID), mensagem de texto, timestamp, contador

### Consumer
- Auto-offset: `earliest`
- Auto-commit: habilitado
- Trusted packages: `*` (para deserialização JSON)

## Exemplo de Logs

**Producer:**
```
✅ Sent message ID: 123e4567-e89b-12d3-a456-426614174000, Counter: 1
✅ Sent message ID: 123e4567-e89b-12d3-a456-426614174001, Counter: 2
```

**Consumer:**
```
📩 Received message: TestMessage(id=123e4567-e89b-12d3-a456-426614174000, message=Test message #1, timestamp=2024-01-15T10:30:00, counter=1)
📩 Received message: TestMessage(id=123e4567-e89b-12d3-a456-426614174001, message=Test message #2, timestamp=2024-01-15T10:30:05, counter=2)
```

## Health Endpoints

- **Health**: `/actuator/health`
- **Info**: `/actuator/info`
- **Metrics**: `/actuator/metrics`

## Requisitos

- Java 17
- Maven 3.6+
- Docker
- Kubernetes cluster com Kafka (kafka.otel-demo.svc.cluster.local:9092)
