# Soluções para LoadBalancer não Funcionar em Fargate

## 🔍 Problema Identificado

Você está usando **AWS Fargate**, que tem limitações diferentes de EC2:
- Fargate não suporta SecurityGroups com regras de ingresso padrão
- LoadBalancer precisa de configuração especial de rede
- Pode estar faltando: NAT Gateway, VPC Endpoint, ou Ingress Controller

---

## ✅ Soluções (em ordem de recomendação)

### Solução 1: Usar NodePort em vez de LoadBalancer (Mais Rápido)

```bash
kubectl patch svc -n otel-demo frontend-proxy-lb -p '{"spec": {"type": "NodePort"}}'
kubectl patch svc -n otel-demo grafana-lb -p '{"spec": {"type": "NodePort"}}'
```

Depois obter as portas:
```bash
kubectl get svc -n otel-demo frontend-proxy-lb grafana-lb
```

Você verá:
```
NAME                TYPE       CLUSTER-IP       EXTERNAL-IP   PORT(S)           
frontend-proxy-lb   NodePort   172.20.124.155   <none>        80:31234/TCP   
grafana-lb          NodePort   172.20.77.87     <none>        80:31567/TCP 
```

Depois acessar via IP do Node (Fargate) + porta NodePort

---

### Solução 2: Usar AWS Load Balancer Controller (Recomendado para Produção)

Instalar o controller:
```bash
helm repo add eks https://aws.github.io/eks-charts
helm repo update
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=eks-k8s-2025-11-06-1762438314 \
  --set serviceAccount.create=true
```

Criar Ingress em vez de LoadBalancer:
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: otel-demo-ingress
  namespace: otel-demo
  annotations:
    kubernetes.io/ingress.class: alb
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
spec:
  rules:
  - host: frontend.seudominio.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: frontend-proxy
            port:
              number: 8080
  - host: grafana.seudominio.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: grafana
            port:
              number: 80
```

---

### Solução 3: Usar Port-Forward via Bastion/Jump Host

Se você tem um EC2 Bastion:

```bash
# No seu Mac, via jump host:
ssh -L 8080:frontend-proxy.otel-demo.svc.cluster.local:8080 \
    -L 3000:grafana.otel-demo.svc.cluster.local:80 \
    ec2-user@<BASTION-IP>
```

Depois acessar:
- http://localhost:8080 → Frontend
- http://localhost:3000 → Grafana

---

### Solução 4: Verificar SecurityGroup e VPC (Debug)

```bash
# Verificar SecurityGroups do cluster
aws ec2 describe-security-groups \
  --filters "Name=group-name,Values=eks-cluster-sg*" \
  --region us-east-1

# Verificar regras de entrada
aws ec2 describe-security-groups \
  --group-ids sg-xxxxx \
  --region us-east-1 \
  --query 'SecurityGroups[0].IpPermissions'

# Verificar se há NAT Gateway
aws ec2 describe-nat-gateways --region us-east-1
```

---

## 🚀 Ação Imediata Recomendada

### Opção A: Mais Rápida (5 min)
1. Mudar LoadBalancer para NodePort
2. Obter IP do Node Fargate
3. Acessar via `http://<FARGATE-IP>:<NODE-PORT>`

### Opção B: Mais Robusta (20 min)
1. Instalar AWS Load Balancer Controller
2. Criar Ingress ALB
3. Acessar via ALB DNS

---

## 📋 Informações Necessárias

Para ajudar melhor, preciso saber:

1. **Seu cluster tem NAT Gateway?**
   ```bash
   aws ec2 describe-nat-gateways --region us-east-1
   ```

2. **Qual é a VPC do seu cluster?**
   ```bash
   aws eks describe-cluster --name eks-k8s-2025-11-06-1762438314 \
     --region us-east-1 \
     --query 'cluster.resourcesVpcConfig'
   ```

3. **Quais subnets estão associadas a Fargate?**
   ```bash
   aws eks describe-fargateprofile \
     --cluster-name eks-k8s-2025-11-06-1762438314 \
     --fargate-profile-name otel-demo \
     --region us-east-1
   ```

---

## 🔧 Script de Diagnóstico Completo

```bash
#!/bin/bash

CLUSTER="eks-k8s-2025-11-06-1762438314"
REGION="us-east-1"

echo "=== EKS Cluster Info ==="
aws eks describe-cluster --name $CLUSTER --region $REGION \
  --query 'cluster.[name,status,platformVersion,resourcesVpcConfig.vpcId]'

echo -e "\n=== Fargate Profiles ==="
aws eks list-fargate-profiles --cluster-name $CLUSTER --region $REGION

echo -e "\n=== Security Groups ==="
aws ec2 describe-security-groups --region $REGION \
  --query 'SecurityGroups[?Tags[?Key==`eks:cluster-name`]].{ID:GroupId,Name:GroupName}'

echo -e "\n=== NAT Gateways ==="
aws ec2 describe-nat-gateways --region $REGION \
  --query 'NatGateways[].{NatGatewayId,PublicIp,State:State}'

echo -e "\n=== LoadBalancers Pending ==="
kubectl get svc -n otel-demo -o wide | grep -i pending
```

---

## 💡 Resumo

| Solução | Tempo | Complexidade | Custo |
|---------|-------|--------------|-------|
| NodePort | 5 min | ⭐ | 🟢 Baixo |
| AWS LB Controller + Ingress | 20 min | ⭐⭐⭐ | 🔴 Alto |
| Port-Forward Bastion | 10 min | ⭐⭐ | 🟢 Baixo |
| Configurar NAT + SG | 30 min | ⭐⭐⭐⭐ | 🔴 Médio |

**Recomendação Imediata**: Use **NodePort** para teste rápido → depois migre para **Ingress ALB** se precisar produção.

EOF
cat /Users/alan.delcaro/Library/CloudStorage/OneDrive-Dynatrace/Documents/Clientes/Bradesco/FARGATE-LOADBALANCER-ISSUE.md
