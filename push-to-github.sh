#!/bin/bash

# Script para fazer login no GitHub e fazer push

echo "🔐 GitHub CLI - Login e Push"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Este script vai:"
echo "  1. Fazer login no GitHub"
echo "  2. Criar repositório 'otel-kafka-demo'"
echo "  3. Fazer push do código"
echo ""
echo "Pressione ENTER para continuar ou CTRL+C para cancelar..."
read

# Step 1: GitHub CLI Login
echo ""
echo "1️⃣  Fazendo login no GitHub..."
gh auth login --web

# Step 2: Criar repositório
echo ""
echo "2️⃣  Criando repositório no GitHub..."
gh repo create otel-kafka-demo \
  --source=. \
  --remote=origin \
  --push \
  --public \
  --description "OpenTelemetry Demo + Kafka Test App (Spring Boot)"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Sucesso!"
    echo ""
    echo "Seu repositório está em: https://github.com/alanrdel/otel-kafka-demo"
else
    echo ""
    echo "⚠️  Erro ao criar repositório."
    echo "Pode ser que já exista. Tentando fazer push..."
    
    cd /Users/alan.delcaro/Library/CloudStorage/OneDrive-Dynatrace/Documents/Clientes/Bradesco
    git branch -M main
    git push -u origin main
fi

echo ""
echo "🎉 Tudo pronto!"
