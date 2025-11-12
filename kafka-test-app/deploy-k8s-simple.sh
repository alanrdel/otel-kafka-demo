#!/bin/bash

# Deploy simples - copia o JAR e roda no Kubernetes
# Namespace: kafka-apps

NAMESPACE="kafka-apps"
JAR_PATH="target/kafka-test-app-1.0.0.jar"

# Verificar se JAR existe
if [ ! -f "$JAR_PATH" ]; then
    echo "❌ JAR não encontrado: $JAR_PATH"
    exit 1
fi

echo "📦 Criando ConfigMap com JAR..."
kubectl create configmap kafka-app-jar \
  --from-file=app.jar=$JAR_PATH \
  -n $NAMESPACE \
  --dry-run=client -o yaml | kubectl apply -f -

echo "✅ ConfigMap criado"

# Deploy
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: kafka-test-app
  namespace: $NAMESPACE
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
      - name: copy-jar
        image: busybox:latest
        command:
        - sh
        - -c
        - |
          echo "📋 Copiando JAR..."
          cp /config-jar/app.jar /workspace/app.jar
          echo "✅ JAR copiado com sucesso"
        volumeMounts:
        - name: config-jar-volume
          mountPath: /config-jar
        - name: app-volume
          mountPath: /workspace

      containers:
      - name: kafka-test-app
        image: eclipse-temurin:17-jre-alpine
        imagePullPolicy: IfNotPresent
        ports:
        - containerPort: 8080
          name: http
        env:
        - name: SPRING_KAFKA_BOOTSTRAP_SERVERS
          value: "kafka.otel-demo.svc.cluster.local:9092"
        command:
        - sh
        - -c
        - |
          echo "🚀 Iniciando aplicação Kafka..."
          cd /app
          java -jar app.jar
        workingDir: /app
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          exec:
            command:
            - sh
            - -c
            - netstat -an | grep 8080 || exit 1
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          exec:
            command:
            - sh
            - -c
            - netstat -an | grep 8080 || exit 1
          initialDelaySeconds: 20
          periodSeconds: 5
        volumeMounts:
        - name: app-volume
          mountPath: /app

      volumes:
      - name: config-jar-volume
        configMap:
          name: kafka-app-jar
      - name: app-volume
        emptyDir: {}

---
apiVersion: v1
kind: Service
metadata:
  name: kafka-test-app
  namespace: $NAMESPACE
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
echo "✅ Deployment criado!"
echo ""
echo "📝 Próximos passos:"
echo "  1. Aguardar pod estar READY: kubectl get pods -n $NAMESPACE -w"
echo "  2. Ver logs: kubectl logs -n $NAMESPACE -l app=kafka-test-app -f"
echo "  3. Port-forward: kubectl port-forward -n $NAMESPACE svc/kafka-test-app 8080:8080"
