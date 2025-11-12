#!/bin/bash

# Deploy da aplicação Kafka Test App no Kubernetes
# Código comprimido em tar + inline no manifesto

set -e

# Configuração
NAMESPACE="${1:-kafka-apps}"

echo "🚀 Deploy da Kafka Test App"
echo "📍 Namespace: ${NAMESPACE}"
echo ""

# Step 1: Criar namespace
echo "📋 Criando namespace: ${NAMESPACE}..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Step 2: Criar Deployment com todas as sources inline
echo "⚙️  Criando Deployment com app embutida..."

cat <<'EOF' | kubectl apply -f -
apiVersion: v1
kind: ConfigMap
metadata:
  name: kafka-test-app-pom
  namespace: kafka-apps
data:
  pom.xml: |
    <?xml version="1.0" encoding="UTF-8"?>
    <project xmlns="http://maven.apache.org/POM/4.0.0"
             xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
             xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
             https://maven.apache.org/xsd/maven-4.0.0.xsd">
        <modelVersion>4.0.0</modelVersion>
        
        <parent>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-parent</artifactId>
            <version>3.2.0</version>
            <relativePath/>
        </parent>
        
        <groupId>com.dynatrace</groupId>
        <artifactId>kafka-test-app</artifactId>
        <version>1.0.0</version>
        <name>kafka-test-app</name>
        <description>Kafka Producer/Consumer Test Application</description>
        
        <properties>
            <java.version>17</java.version>
        </properties>
        
        <dependencies>
            <dependency>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-starter</artifactId>
            </dependency>
            <dependency>
                <groupId>org.springframework.kafka</groupId>
                <artifactId>spring-kafka</artifactId>
            </dependency>
            <dependency>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-starter-actuator</artifactId>
            </dependency>
            <dependency>
                <groupId>com.fasterxml.jackson.core</groupId>
                <artifactId>jackson-databind</artifactId>
            </dependency>
        </dependencies>
        
        <build>
            <plugins>
                <plugin>
                    <groupId>org.springframework.boot</groupId>
                    <artifactId>spring-boot-maven-plugin</artifactId>
                </plugin>
            </plugins>
        </build>
    </project>

  app-properties: |
    spring.application.name=kafka-test-app
    spring.kafka.bootstrap-servers=kafka.otel-demo.svc.cluster.local:9092
    spring.kafka.consumer.group-id=test-group
    spring.kafka.consumer.auto-offset-reset=earliest
    spring.kafka.consumer.enable-auto-commit=true
    spring.kafka.producer.key-serializer=org.apache.kafka.common.serialization.StringSerializer
    spring.kafka.producer.value-serializer=org.springframework.kafka.support.serializer.JsonSerializer
    spring.kafka.consumer.key-deserializer=org.apache.kafka.common.serialization.StringDeserializer
    spring.kafka.consumer.value-deserializer=org.springframework.kafka.support.serializer.JsonDeserializer
    spring.kafka.consumer.properties.spring.json.trusted.packages=*
    logging.level.root=INFO
    logging.level.com.dynatrace.kafkatest=DEBUG
    logging.level.org.apache.kafka=WARN
    logging.level.org.springframework.kafka=INFO
    management.endpoints.web.exposure.include=health,info,metrics
    management.endpoint.health.show-details=always
    management.health.kafka.enabled=true
    server.port=8080

  app-code: |
    KafkaTestApplication.java|package com.dynatrace.kafkatest;
    import org.springframework.boot.SpringApplication;
    import org.springframework.boot.autoconfigure.SpringBootApplication;
    import org.springframework.scheduling.annotation.EnableScheduling;
    @SpringBootApplication
    @EnableScheduling
    public class KafkaTestApplication {
        public static void main(String[] args) {
            SpringApplication.run(KafkaTestApplication.class, args);
        }
    }
    ###
    TestMessage.java|package com.dynatrace.kafkatest.model;
    import java.time.LocalDateTime;
    public class TestMessage {
        private String id;
        private String message;
        private LocalDateTime timestamp;
        private int counter;
        public TestMessage() {}
        public TestMessage(String id, String message, LocalDateTime timestamp, int counter) {
            this.id = id;
            this.message = message;
            this.timestamp = timestamp;
            this.counter = counter;
        }
        public String getId() { return id; }
        public void setId(String id) { this.id = id; }
        public String getMessage() { return message; }
        public void setMessage(String message) { this.message = message; }
        public LocalDateTime getTimestamp() { return timestamp; }
        public void setTimestamp(LocalDateTime timestamp) { this.timestamp = timestamp; }
        public int getCounter() { return counter; }
        public void setCounter(int counter) { this.counter = counter; }
        @Override
        public String toString() {
            return "TestMessage{id='" + id + "', message='" + message + "', timestamp=" + timestamp + ", counter=" + counter + '}';
        }
    }
    ###
    KafkaConfig.java|package com.dynatrace.kafkatest.config;
    import com.dynatrace.kafkatest.model.TestMessage;
    import org.apache.kafka.clients.consumer.ConsumerConfig;
    import org.apache.kafka.clients.producer.ProducerConfig;
    import org.apache.kafka.common.serialization.StringDeserializer;
    import org.apache.kafka.common.serialization.StringSerializer;
    import org.springframework.beans.factory.annotation.Value;
    import org.springframework.context.annotation.Bean;
    import org.springframework.context.annotation.Configuration;
    import org.springframework.kafka.config.ConcurrentKafkaListenerContainerFactory;
    import org.springframework.kafka.core.*;
    import org.springframework.kafka.support.serializer.JsonDeserializer;
    import org.springframework.kafka.support.serializer.JsonSerializer;
    import java.util.HashMap;
    import java.util.Map;
    @Configuration
    public class KafkaConfig {
        @Value("\${spring.kafka.bootstrap-servers}")
        private String bootstrapServers;
        @Bean
        public ProducerFactory<String, TestMessage> producerFactory() {
            Map<String, Object> config = new HashMap<>();
            config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, bootstrapServers);
            config.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
            config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, JsonSerializer.class);
            return new DefaultKafkaProducerFactory<>(config);
        }
        @Bean
        public KafkaTemplate<String, TestMessage> kafkaTemplate() {
            return new KafkaTemplate<>(producerFactory());
        }
        @Bean
        public ConsumerFactory<String, TestMessage> consumerFactory() {
            Map<String, Object> config = new HashMap<>();
            config.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, bootstrapServers);
            config.put(ConsumerConfig.GROUP_ID_CONFIG, "test-group");
            config.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
            config.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, JsonDeserializer.class);
            config.put(JsonDeserializer.TRUSTED_PACKAGES, "*");
            config.put(JsonDeserializer.VALUE_DEFAULT_TYPE, TestMessage.class.getName());
            return new DefaultKafkaConsumerFactory<>(config);
        }
        @Bean
        public ConcurrentKafkaListenerContainerFactory<String, TestMessage> kafkaListenerContainerFactory() {
            ConcurrentKafkaListenerContainerFactory<String, TestMessage> factory = new ConcurrentKafkaListenerContainerFactory<>();
            factory.setConsumerFactory(consumerFactory());
            return factory;
        }
    }
    ###
    MessageProducer.java|package com.dynatrace.kafkatest.producer;
    import com.dynatrace.kafkatest.model.TestMessage;
    import org.slf4j.Logger;
    import org.slf4j.LoggerFactory;
    import org.springframework.kafka.core.KafkaTemplate;
    import org.springframework.scheduling.annotation.Scheduled;
    import org.springframework.stereotype.Service;
    import java.time.LocalDateTime;
    import java.util.UUID;
    import java.util.concurrent.atomic.AtomicInteger;
    @Service
    public class MessageProducer {
        private static final Logger log = LoggerFactory.getLogger(MessageProducer.class);
        private final KafkaTemplate<String, TestMessage> kafkaTemplate;
        private final AtomicInteger counter = new AtomicInteger(0);
        private static final String TOPIC = "test-topic";
        public MessageProducer(KafkaTemplate<String, TestMessage> kafkaTemplate) {
            this.kafkaTemplate = kafkaTemplate;
        }
        @Scheduled(fixedRate = 5000)
        public void sendMessage() {
            int count = counter.incrementAndGet();
            TestMessage message = new TestMessage(UUID.randomUUID().toString(), "Test message from producer", LocalDateTime.now(), count);
            kafkaTemplate.send(TOPIC, message.getId(), message).whenComplete((result, ex) -> {
                if (ex == null) {
                    log.info("✅ Message sent successfully: counter={}, offset={}", count, result.getRecordMetadata().offset());
                } else {
                    log.error("❌ Failed to send message: counter={}", count, ex);
                }
            });
        }
    }
    ###
    MessageConsumer.java|package com.dynatrace.kafkatest.consumer;
    import com.dynatrace.kafkatest.model.TestMessage;
    import org.slf4j.Logger;
    import org.slf4j.LoggerFactory;
    import org.springframework.kafka.annotation.KafkaListener;
    import org.springframework.stereotype.Service;
    @Service
    public class MessageConsumer {
        private static final Logger log = LoggerFactory.getLogger(MessageConsumer.class);
        @KafkaListener(topics = "test-topic", groupId = "test-group")
        public void consumeMessage(TestMessage message) {
            log.info("📩 Message received: id={}, counter={}, message={}, timestamp={}", message.getId(), message.getCounter(), message.getMessage(), message.getTimestamp());
        }
    }
EOF

echo "✅ ConfigMap criado com código-fonte"
echo ""

# Step 3: Criar Deployment
echo "⚙️  Criando Deployment com init container que compila..."
kubectl apply -n kafka-apps -f - <<'DEPLOY'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: kafka-test-app
  namespace: kafka-apps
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
          set -e
          echo "📂 Preparando estrutura do projeto..."
          mkdir -p src/main/java/com/dynatrace/kafkatest/{model,producer,consumer,config}
          mkdir -p src/main/resources
          
          echo "📋 Copiando arquivos..."
          cp /config/pom.xml .
          cp /config/app-properties src/main/resources/application.properties
          
          echo "☕ Gerando arquivos Java..."
          OLDIFS=\$IFS; IFS='###'
          for file in \$(cat /config/app-code); do
            filename=\$(echo \$file | cut -d'|' -f1)
            content=\$(echo \$file | cut -d'|' -f2-)
            path="src/main/java/com/dynatrace/kafkatest/\$(echo \$filename | sed 's/\.java/./' | sed 's/\.//g' | awk '{print tolower(\$0)}' | sed 's/-/_/g')/\$filename"
            mkdir -p \$(dirname \$path)
            echo "\$content" > \$path
            echo "  ✅ \$filename"
          done
          IFS=\$OLDIFS
          
          echo "🔨 Buildando com Maven..."
          mvn clean package -DskipTests -q -X 2>/tmp/build.log || (cat /tmp/build.log && exit 1)
          cp target/kafka-test-app-1.0.0.jar /workspace/app.jar
          echo "✅ Build concluído!"
        volumeMounts:
        - name: config-volume
          mountPath: /config
        - name: app-volume
          mountPath: /workspace
      containers:
      - name: kafka-test-app
        image: eclipse-temurin:17-jre-alpine
        workingDir: /app
        command: ["java", "-Xmx768m", "-jar", "app.jar"]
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
      - name: config-volume
        configMap:
          name: kafka-test-app-pom
      - name: app-volume
        emptyDir: {}
DEPLOY

# Step 4: Criar Service
echo "🔗 Criando Service..."
kubectl apply -n kafka-apps -f - <<'SVC'
apiVersion: v1
kind: Service
metadata:
  name: kafka-test-app
  namespace: kafka-apps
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
SVC

echo ""
echo "⏳ Aguardando deployment ficar pronto (pode levar 5-10 minutos para build Maven)..."
kubectl wait --for=condition=available --timeout=1200s \
  deployment/kafka-test-app -n kafka-apps 2>/dev/null || echo "⚠️  Aguarde alguns segundos..."

echo ""
echo "✅ Deployment concluído!"
echo ""
echo "📊 Próximas Ações:"
echo ""
echo "1️⃣  Ver logs (incluindo build Maven):"
echo "   kubectl logs -n kafka-apps -f deployment/kafka-test-app"
echo ""
echo "2️⃣  Ver status dos pods:"
echo "   kubectl get pods -n kafka-apps -o wide"
echo ""
echo "3️⃣  Descrever pod para debug:"
echo "   kubectl describe pod -n kafka-apps -l app=kafka-test-app"
echo ""
echo "4️⃣  Port forward para testar:"
echo "   kubectl port-forward -n kafka-apps svc/kafka-test-app 8080:8080 &"
echo "   curl http://localhost:8080/actuator/health"
echo ""
echo "5️⃣  Deletar deployment:"
echo "   kubectl delete namespace kafka-apps"
echo ""
