# 🧪 Guia de Teste - Projeto N8N Random

## ✅ Verificações de Status

### 1. Verificar se os containers estão rodando
```bash
docker-compose ps
```
**Resultado esperado:** 2 containers (postgres e n8n) em status "Up"

### 2. Verificar se o PostgreSQL está funcionando
```bash
docker exec projeto-n8n-random-postgres-1 psql -U n8n -d n8n -c "\dt" | wc -l
```
**Resultado esperado:** Mais de 40 linhas (tabelas do N8N)

### 3. Verificar se o N8N está acessível
```bash
curl -s http://localhost:5678/healthz
```
**Resultado esperado:** `{"status":"ok"}`

### 4. Verificar se o custom node foi carregado
```bash
docker exec projeto-n8n-random-n8n-1 ls -la /home/node/.n8n/nodes/Random/
```
**Resultado esperado:** Arquivos `Random.node.js` e `random.svg`

## 🔧 Como Testar o Node Random

### Passo 1: Acesse o N8N
- URL: http://localhost:5678
- Usuário: `admin`
- Senha: `admin123`

### Passo 2: Criar um novo workflow
1. Clique em "Add workflow"
2. Adicione um node "Manual Trigger"
3. Procure por "Random" nos nodes disponíveis
4. Adicione o node "Random"
5. Configure:
   - Operation: "True Random Number Generator"
   - Minimum Value: 1
   - Maximum Value: 100
6. Conecte o Manual Trigger ao Random node
7. Execute o workflow

### Passo 3: Verificar o resultado
O output deve ser algo como:
```json
{
  "randomNumber": 42,
  "min": 1,
  "max": 100,
  "source": "random.org",
  "timestamp": "2023-09-23T21:22:00.000Z",
  "apiUrl": "https://www.random.org/integers/?num=1&min=1&max=100&col=1&base=10&format=plain&rnd=new"
}
```

## 🐛 Troubleshooting

### Node "Random" não aparece na lista
```bash
# Verificar se está compilado
ls custom-nodes/dist/nodes/Random/

# Recompilar se necessário
cd custom-nodes && npm run build && cd ..

# Reiniciar N8N
docker-compose restart n8n
```

### Erro na API Random.org
```bash
# Testar API manualmente
curl "https://www.random.org/integers/?num=1&min=1&max=100&col=1&base=10&format=plain&rnd=new"
```
**Resultado esperado:** Um número entre 1 e 100

### Erro de conexão com banco
```bash
# Verificar logs do PostgreSQL
docker-compose logs postgres

# Verificar conexão
docker exec projeto-n8n-random-postgres-1 pg_isready -h localhost -U n8n
```

## 📊 Workflow de Exemplo

Um workflow JSON de exemplo está disponível em `example-workflow.json`. Para importar:

1. No N8N, vá em "Settings" → "Import from file"
2. Selecione o arquivo `example-workflow.json`
3. Execute o workflow

## ✅ Checklist de Validação

- [ ] Containers rodando (postgres + n8n)
- [ ] PostgreSQL com tabelas criadas
- [ ] N8N acessível via browser
- [ ] Custom node "Random" visível na lista
- [ ] Workflow executa sem erros
- [ ] API Random.org retorna números válidos
- [ ] Output contém todos os campos esperados
- [ ] Validação de Min/Max funciona
- [ ] Tratamento de erros ativo