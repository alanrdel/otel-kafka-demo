#!/bin/bash

# Deploy da aplicação Kafka Test App no Kubernetes
# Usa o JAR buildado localmente embarcado em uma Secret

set -e

# Configuração
NAMESPACE="${1:-kafka-apps}"

echo "🚀 Deploy da Kafka Test App (JAR Local)"
echo "📍 Namespace: ${NAMESPACE}"
echo ""

# Step 1: Verificar se JAR existe
if [ ! -f "target/kafka-test-app-1.0.0.jar" ]; then
    echo "❌ JAR não encontrado em target/!"
    echo "Execute: mvn clean package -DskipTests"
    exit 1
fi

JAR_SIZE=$(du -h target/kafka-test-app-1.0.0.jar | cut -f1)
echo "✅ JAR encontrado: $JAR_SIZE"
echo ""

# Step 2: Criar namespace
echo "📋 Criando namespace: ${NAMESPACE}..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Step 3: Criar Secret com JAR (base64)
echo "📦 Criando Secret com JAR (via base64)..."
JAR_B64=$(base64 -i target/kafka-test-app-1.0.0.jar | tr -d '\n')

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Secret
metadata:
  name: kafka-test-app-jar
  namespace: ${NAMESPACE}
type: Opaque
data:
  app.jar: ${JAR_B64}
EOF

# Step 4: Criar Deployment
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
      - name: extract-jar
        image: busybox:1.35.0
        command: ['sh', '-c']
        args:
        - |
          base64 -d /secret/app.jar.b64 > /app/app.jar
          ls -lh /app/app.jar
        volumeMounts:
        - name: jar-secret
          mountPath: /secret
        - name: app-volume
          mountPath: /app
      containers:
      - name: kafka-test-app
        image: eclipse-temurin:17-jre-alpine
        workingDir: /app
        command: ["java"]
        args: 
        - "-Xmx768m"
        - "-jar"
        - "app.jar"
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
      - name: jar-secret
        secret:
          secretName: kafka-test-app-jar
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

echo ""
echo "⏳ Aguardando deployment ficar pronto..."
kubectl wait --for=condition=available --timeout=300s \
  deployment/kafka-test-app -n ${NAMESPACE} 2>/dev/null || echo "⚠️  Aguarde alguns segundos e verifique o status"

echo ""
echo "✅ Deployment concluído!"
echo ""
echo "📊 Status e Próximas Ações:"
echo ""
echo "1️⃣  Ver pods:"
echo "   kubectl get pods -n ${NAMESPACE}"
echo ""
echo "2️⃣  Ver logs em tempo real:"
echo "   kubectl logs -n ${NAMESPACE} -l app=kafka-test-app -f"
echo ""
echo "3️⃣  Port forward para testar health check:"
echo "   kubectl port-forward -n ${NAMESPACE} svc/kafka-test-app 8080:8080 &"
echo "   sleep 2 && curl http://localhost:8080/actuator/health | jq"
echo ""
echo "4️⃣  Deletar deployment:"
echo "   kubectl delete namespace ${NAMESPACE}"
echo ""
