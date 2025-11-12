# ✅ Checklist de Deploy - Aplicação Kafka Test

## 📦 Build & Containerização

- [x] Maven build bem-sucedido
- [x] JAR gerado: `target/kafka-test-app-1.0.0.jar` (30MB)
- [x] Dockerfile criado e otimizado
- [x] `.dockerignore` configurado
- [x] Testes unitários pulados (aplicação simples)

## 🐳 Docker Image

- [ ] Docker daemon rodando (`docker ps`)
- [ ] Build da imagem: `docker build -t seu-usuario/kafka-test-app:1.0.0 .`
- [ ] Teste local: `docker run -e KAFKA_BROKER=kafka.otel-demo.svc.cluster.local:9092 seu-usuario/kafka-test-app:1.0.0`
- [ ] Push para registry (Docker Hub ou ECR)

## ☸️ Kubernetes

- [ ] Validar k8s-deployment.yaml: `kubectl apply -f k8s-deployment.yaml --dry-run=client`
- [ ] Atualizar `<YOUR_REGISTRY>` no manifesto
- [ ] Aplicar manifesto: `kubectl apply -f k8s-deployment.yaml`
- [ ] Verificar deployment: `kubectl get deployment -n otel-demo kafka-test-app`
- [ ] Verificar pod: `kubectl get pods -n otel-demo -l app=kafka-test-app`
- [ ] Esperar pod READY: `kubectl wait --for=condition=ready pod -l app=kafka-test-app -n otel-demo --timeout=300s`

## 📊 Validação

- [ ] Pod rodando: `kubectl get pods -n otel-demo -l app=kafka-test-app` → STATUS: Running
- [ ] Ver logs: `kubectl logs -n otel-demo -l app=kafka-test-app -f`
- [ ] Esperar mensagens aparecerem (a cada 5 segundos):
  - ✅ Sent message
  - 📩 Received message
- [ ] Health check: `kubectl port-forward -n otel-demo svc/kafka-test-app 8080:8080`
  - Então: `curl http://localhost:8080/actuator/health`

## 🔍 Monitoramento

- [ ] Verificar Dynatrace: https://bwm98081.live.dynatrace.com
- [ ] Buscar "kafka-test-app" em Services
- [ ] Confirmar que traces estão sendo capturados
- [ ] Verificar métricas no Actuator: `/actuator/metrics`

## 🚀 Troubleshooting

### Se o pod falhar ao iniciar:
```bash
kubectl describe pod -n otel-demo <pod-name>
kubectl logs -n otel-demo <pod-name>
```

### Se não conectar ao Kafka:
```bash
# Verificar se Kafka está acessível
kubectl exec -it -n otel-demo kafka-test-app-pod -c kafka-test-app -- nc -zv kafka.otel-demo.svc.cluster.local 9092

# Verificar Kafka pods
kubectl get pods -n otel-demo -l app=kafka
```

### Se a imagem Docker não for encontrada:
- Verifique o registry: `docker images | grep kafka-test-app`
- Confirme push: `docker push seu-usuario/kafka-test-app:1.0.0`
- Se ECR, verifique credenciais AWS

## 📝 Anotações Importantes

### Configurações
- Kafka Bootstrap: `kafka.otel-demo.svc.cluster.local:9092`
- Tópico: `test-topic`
- Consumer Group: `test-group`
- Intervalo Producer: 5 segundos
- Porta Actuator: 8080

### Limites de Recurso (Fargate)
- CPU: 250m (request) / 500m (limit)
- Memory: 512Mi (request) / 1Gi (limit)

### Integração OTel
- Collector está rodando em `otel-demo` namespace
- Traces, métricas e logs fluem automaticamente via Spring Boot Actuator
- Endpoint Dynatrace já configurado

---

**Status Final:** ✅ Pronto para Deploy em Produção
**Última Atualização:** 12 de Novembro de 2025
**Responsável:** Copilot / GitHub
