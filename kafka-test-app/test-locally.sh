#!/bin/bash

# Script para testar a aplicação Kafka localmente com Docker Compose
# Use quando quiser testar antes de fazer deploy no EKS

cat <<'EOF'
⚠️  ATENÇÃO: Este script requer Docker e Docker Compose instalados

Para instalar:
  Mac: brew install docker docker-compose (via Docker Desktop)
  Linux: sudo apt-get install docker.io docker-compose

EOF

# Criar docker-compose.yml temporário
cat > docker-compose.test.yml <<'COMPOSE'
version: '3.8'

services:
  zookeeper:
    image: confluentinc/cp-zookeeper:7.5.0
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
    ports:
      - "2181:2181"

  kafka:
    image: confluentinc/cp-kafka:7.5.0
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://kafka:29092,PLAINTEXT_HOST://localhost:9092
      KAFKA_LISTENER_SECURITY_PROTOCOL_MAP: PLAINTEXT:PLAINTEXT,PLAINTEXT_HOST:PLAINTEXT
      KAFKA_INTER_BROKER_LISTENER_NAME: PLAINTEXT
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

  kafka-test-app:
    build: .
    depends_on:
      - kafka
    ports:
      - "8080:8080"
    environment:
      SPRING_KAFKA_BOOTSTRAP_SERVERS: kafka:29092
      SPRING_PROFILES_ACTIVE: test
    command: java -jar app.jar

COMPOSE

echo "✅ docker-compose.test.yml criado"
echo ""
echo "Para testar localmente:"
echo "  docker-compose -f docker-compose.test.yml up -d"
echo "  sleep 10"
echo "  docker-compose -f docker-compose.test.yml logs -f kafka-test-app"
echo ""
echo "Para parar:"
echo "  docker-compose -f docker-compose.test.yml down -v"
