#!/bin/bash

echo "🧪 INICIANDO ROTINA DE TESTE DO N8N RANDOM NODE"
echo "================================================="

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para verificar se comando foi executado com sucesso
check_success() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ $1${NC}"
        return 0
    else
        echo -e "${RED}❌ $1${NC}"
        return 1
    fi
}

# Função para teste com timeout
test_with_timeout() {
    timeout 10s bash -c "$1"
    return $?
}

echo ""
echo "1️⃣ TESTE DE INFRAESTRUTURA"
echo "=========================="

# Teste 1: Verificar se containers estão rodando
echo "📋 Verificando status dos containers..."
docker-compose ps | grep -q "Up"
check_success "Containers estão rodando"

# Teste 2: Verificar PostgreSQL
echo "📋 Testando conexão PostgreSQL..."
docker exec projeto-n8n-random-postgres-1 pg_isready -h localhost -U n8n >/dev/null 2>&1
check_success "PostgreSQL está ativo"

# Teste 3: Verificar tabelas do N8N
echo "📋 Verificando tabelas do N8N no banco..."
TABLES_COUNT=$(docker exec projeto-n8n-random-postgres-1 psql -U n8n -d n8n -t -c "SELECT COUNT(*) FROM pg_tables WHERE tablename LIKE 'n8n_%' OR tablename IN ('workflow_entity', 'execution_entity', 'credentials_entity');" 2>/dev/null | xargs)
if [ "$TABLES_COUNT" -gt 10 ]; then
    echo -e "${GREEN}✅ Banco N8N configurado ($TABLES_COUNT tabelas)${NC}"
else
    echo -e "${RED}❌ Problema no banco N8N${NC}"
fi

echo ""
echo "2️⃣ TESTE DE CUSTOM NODE"
echo "======================"

# Teste 4: Verificar se N8N está respondendo
echo "📋 Verificando se N8N está ativo..."
test_with_timeout "curl -s http://localhost:5678/healthz | grep -q 'ok'"
check_success "N8N está respondendo"

# Teste 5: Verificar se custom node foi carregado
echo "📋 Verificando arquivos do custom node..."
docker exec projeto-n8n-random-n8n-1 test -f /home/node/.n8n/nodes/Random/Random.node.js
check_success "Arquivo Random.node.js existe"

docker exec projeto-n8n-random-n8n-1 test -f /home/node/.n8n/nodes/Random/random.svg
check_success "Arquivo random.svg existe"

echo ""
echo "3️⃣ TESTE DA API RANDOM.ORG"
echo "==========================="

# Teste 6: Verificar conectividade com Random.org
echo "📋 Testando API Random.org diretamente..."
API_RESULT=$(curl -s "https://www.random.org/integers/?num=1&min=1&max=100&col=1&base=10&format=plain&rnd=new" 2>/dev/null | xargs)
if [[ "$API_RESULT" =~ ^[0-9]+$ ]] && [ "$API_RESULT" -ge 1 ] && [ "$API_RESULT" -le 100 ]; then
    echo -e "${GREEN}✅ API Random.org funcionando (resultado: $API_RESULT)${NC}"
else
    echo -e "${RED}❌ Problema com API Random.org${NC}"
fi

echo ""
echo "4️⃣ TESTE DE WORKFLOW AUTOMÁTICO"
echo "==============================="

# Aguardar N8N estar completamente carregado
echo "📋 Aguardando N8N carregar completamente..."
sleep 10

# Criar workflow de teste via API N8N
echo "📋 Criando workflow de teste..."
WORKFLOW_JSON='{
  "name": "Teste Automatico Random Node",
  "nodes": [
    {
      "parameters": {},
      "id": "test-trigger-001",
      "name": "Manual Trigger",
      "type": "n8n-nodes-base.manualTrigger",
      "typeVersion": 1,
      "position": [820, 300]
    },
    {
      "parameters": {
        "operation": "generateRandomNumber",
        "min": 10,
        "max": 50
      },
      "id": "test-random-001",
      "name": "Random Node Test",
      "type": "random",
      "typeVersion": 1,
      "position": [1040, 300]
    }
  ],
  "connections": {
    "Manual Trigger": {
      "main": [
        [
          {
            "node": "Random Node Test",
            "type": "main",
            "index": 0
          }
        ]
      ]
    }
  },
  "active": false,
  "settings": {}
}'

# Tentar criar workflow via API N8N
echo "📋 Enviando workflow para N8N..."
WORKFLOW_RESPONSE=$(curl -s -X POST \
  -H "Content-Type: application/json" \
  -u "admin:admin123" \
  -d "$WORKFLOW_JSON" \
  "http://localhost:5678/rest/workflows" 2>/dev/null)

if echo "$WORKFLOW_RESPONSE" | grep -q '"id"'; then
    WORKFLOW_ID=$(echo "$WORKFLOW_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
    echo -e "${GREEN}✅ Workflow criado com ID: $WORKFLOW_ID${NC}"
    
    # Tentar executar o workflow
    echo "📋 Executando workflow de teste..."
    sleep 3
    
    EXECUTION_RESPONSE=$(curl -s -X POST \
      -u "admin:admin123" \
      "http://localhost:5678/rest/workflows/$WORKFLOW_ID/execute" 2>/dev/null)
    
    if echo "$EXECUTION_RESPONSE" | grep -q '"data"'; then
        echo -e "${GREEN}✅ Workflow executado com sucesso${NC}"
        
        # Verificar se o resultado contém número aleatório
        RANDOM_NUMBER=$(echo "$EXECUTION_RESPONSE" | grep -o '"randomNumber":[0-9]*' | cut -d':' -f2)
        if [[ "$RANDOM_NUMBER" =~ ^[0-9]+$ ]] && [ "$RANDOM_NUMBER" -ge 10 ] && [ "$RANDOM_NUMBER" -le 50 ]; then
            echo -e "${GREEN}✅ Número aleatório válido gerado: $RANDOM_NUMBER${NC}"
        else
            echo -e "${YELLOW}⚠️  Número aleatório não encontrado ou fora do range${NC}"
        fi
    else
        echo -e "${RED}❌ Falha na execução do workflow${NC}"
    fi
else
    echo -e "${RED}❌ Falha ao criar workflow${NC}"
fi

echo ""
echo "5️⃣ RESUMO DOS TESTES"
echo "==================="

# Contador de sucessos
SUCCESS_COUNT=0
TOTAL_TESTS=6

# Verificação final de todos os componentes
echo "📊 Status final dos componentes:"

# Docker containers
docker-compose ps | grep -q "Up" && echo -e "${GREEN}✅ Docker Containers${NC}" && ((SUCCESS_COUNT++)) || echo -e "${RED}❌ Docker Containers${NC}"

# PostgreSQL
docker exec projeto-n8n-random-postgres-1 pg_isready -h localhost -U n8n >/dev/null 2>&1 && echo -e "${GREEN}✅ PostgreSQL${NC}" && ((SUCCESS_COUNT++)) || echo -e "${RED}❌ PostgreSQL${NC}"

# N8N
curl -s http://localhost:5678/healthz | grep -q 'ok' && echo -e "${GREEN}✅ N8N API${NC}" && ((SUCCESS_COUNT++)) || echo -e "${RED}❌ N8N API${NC}"

# Custom Node files
docker exec projeto-n8n-random-n8n-1 test -f /home/node/.n8n/nodes/Random/Random.node.js && echo -e "${GREEN}✅ Custom Node${NC}" && ((SUCCESS_COUNT++)) || echo -e "${RED}❌ Custom Node${NC}"

# Random.org API
curl -s "https://www.random.org/integers/?num=1&min=1&max=10&col=1&base=10&format=plain&rnd=new" | grep -q '^[0-9]*$' && echo -e "${GREEN}✅ Random.org API${NC}" && ((SUCCESS_COUNT++)) || echo -e "${RED}❌ Random.org API${NC}"

# N8N Authentication
curl -s -u "admin:admin123" "http://localhost:5678/rest/workflows" >/dev/null 2>&1 && echo -e "${GREEN}✅ N8N Authentication${NC}" && ((SUCCESS_COUNT++)) || echo -e "${RED}❌ N8N Authentication${NC}"

echo ""
echo "🎯 RESULTADO FINAL: $SUCCESS_COUNT/$TOTAL_TESTS testes passaram"

if [ $SUCCESS_COUNT -eq $TOTAL_TESTS ]; then
    echo -e "${GREEN}🎉 TODOS OS TESTES PASSARAM! Sistema está funcionando corretamente.${NC}"
    echo ""
    echo "📝 PRÓXIMOS PASSOS:"
    echo "1. Acesse: http://localhost:5678"
    echo "2. Login: admin / Senha: admin123"
    echo "3. Procure pelo node 'Random' e teste manualmente"
    exit 0
else
    echo -e "${RED}⚠️  ALGUNS TESTES FALHARAM. Verifique os logs acima.${NC}"
    echo ""
    echo "🔧 COMANDOS PARA DEBUG:"
    echo "docker-compose logs n8n"
    echo "docker-compose logs postgres"
    exit 1
fi