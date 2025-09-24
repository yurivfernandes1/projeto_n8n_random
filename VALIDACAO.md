# ✅ Checklist de Validação do Projeto N8N Random

## 🔍 Como Usar Este Checklist

Execute cada item abaixo e marque como ✅ (sucesso) ou ❌ (falha).

## 📋 Validação de Arquivos

### Estrutura Base
- [ ] `docker-compose.yml` existe e tem containers n8n + postgres
- [ ] `.env` existe com credenciais configuradas  
- [ ] `README.md` existe e tem mais de 100 linhas
- [ ] `install.sh` existe e é executável
- [ ] `test-automation.sh` existe e é executável
- [ ] `.gitignore` existe e ignora node_modules/dist

### Custom Node
- [ ] `custom-nodes/package.json` existe
- [ ] `custom-nodes/tsconfig.json` existe
- [ ] `custom-nodes/nodes/Random/Random.node.ts` existe
- [ ] `custom-nodes/nodes/Random/random.svg` existe
- [ ] Pasta `custom-nodes/dist/` existe após build

## 🐳 Validação Docker

### Containers
```bash
docker-compose ps
```
- [ ] Container postgres está "Up" e "healthy"
- [ ] Container n8n está "Up" e "healthy"

### Banco de Dados
```bash
docker exec projeto-n8n-random-postgres-1 psql -U n8n -d n8n -c "\dt" | wc -l
```
- [ ] Resultado > 40 (tabelas N8N criadas)

### N8N Acessível
```bash
curl -s http://localhost:5678/healthz
```
- [ ] Retorna `{"status":"ok"}`

## 🔧 Validação Custom Node

### Arquivos Compilados
```bash
docker exec projeto-n8n-random-n8n-1 ls -la /home/node/.n8n/nodes/Random/
```
- [ ] Arquivo `Random.node.js` existe
- [ ] Arquivo `random.svg` existe

### Conteúdo do Node
```bash
docker exec projeto-n8n-random-n8n-1 grep -o '"displayName": *"[^"]*"' /home/node/.n8n/nodes/Random/Random.node.js
```
- [ ] Retorna `"displayName": "Random"`

```bash
docker exec projeto-n8n-random-n8n-1 grep -o '"name": *"random"' /home/node/.n8n/nodes/Random/Random.node.js
```
- [ ] Retorna `"name": "random"`

## 🌐 Validação API Externa

### Random.org Conectividade
```bash
curl -s "https://www.random.org/integers/?num=1&min=1&max=100&col=1&base=10&format=plain&rnd=new"
```
- [ ] Retorna um número entre 1 e 100

## 🎨 Validação Interface N8N

### Acesso Manual
1. Abrir http://localhost:5678
2. Login: `admin` / Senha: `admin123`
- [ ] Login funciona sem erro
- [ ] Interface N8N carrega corretamente

### Node na Lista
1. Clicar em "Add workflow"
2. Procurar por "Random" na lista de nodes
- [ ] Node "Random" aparece na categoria "Transform"
- [ ] Ícone SVG aparece corretamente

### Configuração do Node
1. Arrastar node "Random" para o canvas
2. Verificar propriedades:
- [ ] Operação padrão é "True Random Number Generator"
- [ ] Campo "Minimum Value" com valor padrão 1
- [ ] Campo "Maximum Value" com valor padrão 100
- [ ] Campos aceitam apenas números

## ⚡ Validação Execução

### Workflow Simples
1. Criar workflow: Manual Trigger → Random Node
2. Configurar Random: Min=10, Max=50
3. Executar workflow
- [ ] Execução completa sem erros
- [ ] Output contém `randomNumber` entre 10 e 50
- [ ] Output contém `source: "random.org"`
- [ ] Output contém `timestamp` válido
- [ ] Output contém `apiUrl` correto

### Validações de Entrada
1. Configurar Min=100, Max=50 (inválido)
2. Executar
- [ ] Erro apropriado sobre min > max

1. Configurar Min=1.5 (decimal)
2. Executar  
- [ ] Erro sobre números não inteiros

## 🧪 Validação Scripts

### Script de Instalação
```bash
./install.sh
```
- [ ] Executa sem erros fatais
- [ ] N8N fica acessível após execução

### Script de Testes
```bash
./test-automation.sh
```
- [ ] Pelo menos 5/6 testes passam
- [ ] Mostra resumo final com status

## 📚 Validação Documentação

### README.md
- [ ] Tem seção de instalação clara
- [ ] Tem exemplos de uso do node
- [ ] Tem comandos de troubleshooting
- [ ] Tem credenciais de acesso

### Exemplo de Workflow
- [ ] Arquivo `example-workflow.json` existe
- [ ] JSON é válido (não há erros de sintaxe)

## ✅ Resultado Final

**Total de itens validados: ___ / 45**

### Critérios de Aprovação:
- ✅ **Excelente**: 40-45 itens (89-100%)
- ✅ **Bom**: 35-39 itens (78-87%)  
- ⚠️ **Aceitável**: 30-34 itens (67-77%)
- ❌ **Insuficiente**: < 30 itens (< 67%)

### Problemas Críticos (Não podem falhar):
- [ ] Docker containers funcionando
- [ ] PostgreSQL conectado
- [ ] N8N acessível via browser
- [ ] Node Random aparece na interface
- [ ] Workflow executa e retorna número válido

**Status do Projeto: ____________**

---
*Data da validação: ___________*  
*Validado por: _______________*