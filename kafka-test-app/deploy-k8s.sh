#!/bin/bash

# Deploy da aplicação Kafka em Kubernetes
# Opção 1: Build dentro do cluster (via init container)
# Opção 2: Usar Docker Hub

set -e

NAMESPACE="otel-demo"

#!/bin/bash

# Deploy da aplicação Kafka Test App no Kubernetes
# Sem dependência de Docker - usa o JAR já buildado

set -e

# Configuração
NAMESPACE="${1:-kafka-apps}"  # Padrão: kafka-apps, pode passar outro
REGION="${AWS_REGION:-us-east-1}"

echo "🚀 Deploy da Kafka Test App"
echo "📍 Namespace: ${NAMESPACE}"
echo "🌍 Região AWS: ${REGION}"
echo ""

# Step 1: Criar namespace
echo "📋 Criando namespace: ${NAMESPACE}..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Step 2: Criar ConfigMap com código-fonte
echo "📦 Criando ConfigMap com código-fonte..."
cd ..
tar czf /tmp/kafka-app-src.tar.gz kafka-test-app/
kubectl create configmap kafka-test-app-source \
  --from-file=source=/tmp/kafka-app-src.tar.gz \
  -n ${NAMESPACE} \
  --dry-run=client -o yaml | kubectl apply -f -
cd kafka-test-app

# Step 3: Criar Deployment
echo "⚙️  Criando Deployment..."
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: kafka-test-app
  namespace: ${NAMESPACE}
  labels:
    app: kafka-test-app
spec:
  replicas: 1
  selector:
    matchLabels:
      app: kafka-test-app
  template:
    metadata:
      labels:
        app: kafka-test-app
    spec:
      initContainers:
      - name: build-app
        image: maven:3.9.11-eclipse-temurin-17-alpine
        workingDir: /workspace
        command: ["sh", "-c"]
        args:
        - |
          cd /app-src && tar xzf source && \
          cd kafka-test-app && \
          mvn clean package -DskipTests -q && \
          cp target/kafka-test-app-1.0.0.jar /workspace/app.jar
        volumeMounts:
        - name: source-volume
          mountPath: /app-src
        - name: app-volume
          mountPath: /workspace
      containers:
      - name: kafka-test-app
        image: eclipse-temurin:17-jre-alpine
        workingDir: /app
        command: ["java", "-jar", "app.jar"]
        ports:
        - containerPort: 8080
          name: http
        env:
        - name: SPRING_KAFKA_BOOTSTRAP_SERVERS
          value: "kafka.otel-demo.svc.cluster.local:9092"
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /actuator/health
            port: 8080
          initialDelaySeconds: 60
          periodSeconds: 10
          timeoutSeconds: 5
          failureThreshold: 3
        readinessProbe:
          httpGet:
            path: /actuator/health
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3
      volumes:
      - name: source-volume
        configMap:
          name: kafka-test-app-source
      - name: app-volume
        emptyDir: {}
EOF

# Step 5: Criar Service
echo "🔗 Criando Service..."
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Service
metadata:
  name: kafka-test-app
  namespace: ${NAMESPACE}
  labels:
    app: kafka-test-app
spec:
  type: ClusterIP
  ports:
  - port: 8080
    targetPort: 8080
    protocol: TCP
    name: http
  selector:
    app: kafka-test-app
EOF

# Step 6: Aguardar deployment
echo "⏳ Aguardando deployment ficar pronto..."
kubectl wait --for=condition=available --timeout=300s \
  deployment/kafka-test-app -n ${NAMESPACE}

echo ""
echo "✅ Deploy concluído com sucesso!"
echo ""
echo "📊 Próximas ações:"
echo ""
echo "1️⃣  Ver logs:"
echo "   kubectl logs -n ${NAMESPACE} -l app=kafka-test-app -f"
echo ""
echo "2️⃣  Verificar pod:"
echo "   kubectl get pods -n ${NAMESPACE} -l app=kafka-test-app"
echo ""
echo "3️⃣  Port forward para actuator:"
echo "   kubectl port-forward -n ${NAMESPACE} svc/kafka-test-app 8080:8080"
echo "   curl http://localhost:8080/actuator/health"
echo ""
echo "4️⃣  Deletar deployment (quando terminar):"
echo "   kubectl delete namespace ${NAMESPACE}"
echo ""
echo ""
echo "Recomendado: Build no cluster (Maven init container)"
echo ""

echo "📋 Verificando cluster..."
kubectl get namespace $NAMESPACE > /dev/null 2>&1 || {
    echo "❌ Namespace $NAMESPACE não existe"
    exit 1
}

echo "✅ Cluster OK"
echo ""
echo "🔨 Deploy com Build no Cluster"
echo "⏳ Primeira execução pode levar 2-3 minutos..."
echo ""

# Aplicar deployment (com init container que faz o build)
echo "� Aplicando manifesto Kubernetes..."
kubectl apply -f k8s-deployment.yaml

echo ""
echo "✅ DEPLOYMENT INICIADO!"
echo ""
echo "� Para acompanhar o progresso:"
echo "   kubectl logs -n $NAMESPACE -l app=kafka-test-app -f"
echo ""
echo "� Status do pod:"
echo "   kubectl get pod -n $NAMESPACE -l app=kafka-test-app"
echo ""
echo "🔗 Para fazer port-forward do health check:"
echo "   kubectl port-forward -n $NAMESPACE svc/kafka-test-app 8080:8080"
echo ""
echo "📋 Para remover:"
echo "   kubectl delete deployment kafka-test-app -n $NAMESPACE"
echo "   kubectl delete service kafka-test-app -n $NAMESPACE"
