#!/bin/bash

# Deploy da aplicação Kafka Test App no Kubernetes
# Clone o código fonte do Git e compila com Maven

set -e

# Configuração
NAMESPACE="${1:-kafka-apps}"
GIT_REPO="${GIT_REPO:-https://github.com/seu-usuario/kafka-test-app.git}"  # Você precisa fazer fork ou colocar em seu repo
GIT_BRANCH="${GIT_BRANCH:-main}"

echo "🚀 Deploy da Kafka Test App via Git"
echo "📍 Namespace: ${NAMESPACE}"
echo "🔗 Git Repo: ${GIT_REPO}"
echo ""

# Step 1: Criar namespace
echo "📋 Criando namespace: ${NAMESPACE}..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Step 2: Criar ConfigMap com pom.xml e código (pequeno)
echo "📦 Preparando código-fonte..."

# Step 3: Criar Deployment que compila em time real
echo "⚙️  Criando Deployment com init container que compila..."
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
          echo "📥 Clonando repositório..."
          git clone --depth 1 --branch ${GIT_BRANCH} ${GIT_REPO} app-source
          cd app-source
          echo "🔨 Buildando aplicação com Maven..."
          mvn clean package -DskipTests -q
          cp target/kafka-test-app-1.0.0.jar /workspace/app.jar
          echo "✅ Build concluído!"
        volumeMounts:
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
          initialDelaySeconds: 120
          periodSeconds: 10
          timeoutSeconds: 5
          failureThreshold: 3
        readinessProbe:
          httpGet:
            path: /actuator/health
            port: 8080
          initialDelaySeconds: 90
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3
      volumes:
      - name: app-volume
        emptyDir: {}
EOF

# Step 4: Criar Service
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

# Step 5: Aguardar deployment (com timeout maior para build)
echo "⏳ Aguardando build do Maven e deployment ficar pronto (pode levar alguns minutos)..."
kubectl wait --for=condition=available --timeout=900s \
  deployment/kafka-test-app -n ${NAMESPACE} || true

echo ""
echo "✅ Deployment aplicado!"
echo ""
echo "📊 Próximas ações:"
echo ""
echo "1️⃣  Ver logs (incluindo build Maven):"
echo "   kubectl logs -n ${NAMESPACE} -l app=kafka-test-app -f"
echo ""
echo "2️⃣  Verificar status do pod:"
echo "   kubectl get pods -n ${NAMESPACE} -l app=kafka-test-app"
echo ""
echo "3️⃣  Descrever pod (para ver possíveis erros):"
echo "   kubectl describe pod -n ${NAMESPACE} -l app=kafka-test-app"
echo ""
echo "4️⃣  Port forward para actuator (quando pod estiver READY):"
echo "   kubectl port-forward -n ${NAMESPACE} svc/kafka-test-app 8080:8080"
echo "   curl http://localhost:8080/actuator/health"
echo ""
echo "5️⃣  Deletar deployment (quando terminar):"
echo "   kubectl delete namespace ${NAMESPACE}"
echo ""
