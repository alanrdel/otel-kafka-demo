# OpenTelemetry Demo + Kafka Test App

Repositório contendo:
1. **OpenTelemetry Demo** - Aplicação distribuída de demonstração
2. **Kafka Test App** - Aplicação Spring Boot para testar Producer/Consumer Kafka

## 📁 Estrutura

```
.
├── opentelemetry-demo/          # OTel Demo (submodule ou clone)
├── kafka-test-app/              # Aplicação Spring Boot Kafka
│   ├── src/
│   ├── pom.xml
│   ├── Dockerfile
│   ├── k8s-deployment.yaml
│   ├── deploy-k8s-simple.sh
│   └── README.md
├── docker-compose.yml           # Stack local
└── README.md                     # Este arquivo
```

## 🚀 Quick Start

### 1. Kafka Test App

```bash
cd kafka-test-app

# Build
mvn clean package

# Deploy em Kubernetes
./deploy-k8s-simple.sh

# Ver logs
kubectl logs -n kafka-apps -l app=kafka-test-app -f
```

### 2. Infraestrutura

- **Cluster**: EKS Fargate (eks-fargate-igor, us-east-1)
- **Namespace padrão**: otel-demo
- **Namespace app Kafka**: kafka-apps
- **Kafka**: kafka.otel-demo.svc.cluster.local:9092
- **Observability**: Dynatrace (bwm98081.live.dynatrace.com)

## 📋 Documentação

- [Kafka Test App](./kafka-test-app/README.md) - Documentação completa da app
- [Deployment Guide](./kafka-test-app/DEPLOY_GUIDE.md) - Guia de deployment
- [Checklist](./kafka-test-app/CHECKLIST.md) - Checklist de validação

## 🔧 Requisitos

- Java 17+
- Maven 3.9+
- kubectl configurado para o cluster EKS
- Docker (opcional, para build local de imagem)

## 📝 Nota

O projeto usa:
- Spring Boot 3.2.0
- Spring Kafka 3.1.0
- OTel Collector (integração automática)

---

**Última atualização**: 12 de Novembro de 2025
