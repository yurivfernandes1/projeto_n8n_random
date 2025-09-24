# Projeto N8N Random - Node Personalizado

Este projeto implementa um node personalizado para N8N que gera números verdadeiramente aleatórios usando a API do Random.org.

## ✅ Status da Implementação

### ✅ Requisitos Funcionais Implementados:
- ✅ Node chamado "Random" 
- ✅ Operação "True Random Number Generator"
- ✅ Parâmetros "Min" e "Max" (apenas números)
- ✅ Integração com API Random.org
- ✅ Endpoint: `https://www.random.org/integers/?num=1&min=X&max=Y&col=1&base=10&format=plain&rnd=new`

### ✅ Requisitos Não Funcionais Implementados:
- ✅ Nomes amigáveis para parâmetros
- ✅ Ícone SVG personalizado
- ✅ Integração com PostgreSQL
- ✅ Docker Compose configurado
- ✅ Pasta custom nodes configurada

### ✅ Status dos Sistemas:
- ✅ PostgreSQL: Funcionando (41 tabelas criadas)
- ✅ N8N: Funcionando (porta 5678)
- ✅ Custom Node: Compilado e carregado
- ✅ Volumes: Montados corretamente

- Docker e Docker Compose instalados
- Git (para clonar o repositório)
- Node.js 18+ e npm/pnpm (para desenvolvimento local do node)

## 🚀 Instalação e Execução

### 1. Clone o repositório

```bash
git clone https://github.com/yurivfernandes/projeto-n8n-random.git
cd projeto-n8n-random
```

### 2. Inicie a infraestrutura com Docker Compose

```bash
docker-compose up -d
```

Este comando irá:
- Criar um container PostgreSQL para o banco de dados
- Criar um container N8N conectado ao PostgreSQL
- Montar o volume para custom nodes em `./custom-nodes`

### 3. Acesse o N8N

Abra seu navegador e vá para: `http://localhost:5678`

**Credenciais padrão:**
- Usuário: `admin`
- Senha: `admin123`

### 4. Instale as dependências do custom node

```bash
cd custom-nodes
npm install
```

### 5. Compile o custom node

```bash
npm run build
```

### 6. Reinicie o N8N para carregar o novo node

```bash
docker-compose restart n8n
```

## 🔧 Desenvolvimento do Custom Node

### Estrutura do projeto

```
custom-nodes/
├── nodes/
│   └── Random/
│       ├── Random.node.ts     # Implementação principal do node
│       └── random.svg         # Ícone SVG do node
├── package.json               # Dependências e configurações
├── tsconfig.json             # Configuração TypeScript
└── gulpfile.js               # Build script para ícones
```

### Scripts disponíveis

```bash
npm run build        # Compila o TypeScript e processa ícones
npm run dev          # Modo watch para desenvolvimento
npm run lint         # Executa linting
npm run lintfix      # Corrige problemas de linting automaticamente
```

### Modificando o node

1. Edite o arquivo `nodes/Random/Random.node.ts`
2. Execute `npm run build`
3. Reinicie o N8N: `docker-compose restart n8n`

## 📦 Funcionalidades do Node Random

### Operação: True Random Number Generator

**Descrição:** Gera um número verdadeiramente aleatório usando a API do Random.org.

**Parâmetros:**
- **Minimum Value (min):** Valor mínimo para o número aleatório (inclusivo)
- **Maximum Value (max):** Valor máximo para o número aleatório (inclusivo)

**Saída:**
```json
{
  "randomNumber": 42,
  "min": 1,
  "max": 100,
  "source": "random.org",
  "timestamp": "2023-09-23T10:30:00.000Z",
  "apiUrl": "https://www.random.org/integers/?num=1&min=1&max=100&col=1&base=10&format=plain&rnd=new"
}
```

### Validações implementadas

- Valor mínimo não pode ser maior que o máximo
- Valores devem ser números inteiros
- Verificação se o número retornado está no range solicitado
- Tratamento de erros de rede e timeout
- Validação da resposta da API

## 🔧 Configuração da Infraestrutura

### Docker Compose

O `docker-compose.yml` configura:

**PostgreSQL:**
- Imagem: `postgres:15`
- Banco: `n8n`
- Usuário: `n8n`
- Senha: `n8n_password`
- Volume persistente para dados

**N8N:**
- Imagem: `n8nio/n8n`
- Porta: `5678`
- Autenticação básica habilitada
- Volume para custom nodes: `./custom-nodes:/home/node/.n8n/custom`
- Timezone: `America/Sao_Paulo`

### Variáveis de ambiente

Edite o arquivo `.env` para personalizar:

```env
# Database Configuration
POSTGRES_DB=n8n
POSTGRES_USER=n8n
POSTGRES_PASSWORD=n8n_password

# N8N Configuration
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=admin123
N8N_PORT=5678

# Timezone
GENERIC_TIMEZONE=America/Sao_Paulo
```

## 🧪 Testando o Node

### 1. No N8N UI

1. Crie um novo workflow
2. Adicione o node "Random" da categoria "Utilities"
3. Configure os parâmetros Min e Max
4. Execute o node
5. Verifique o resultado na aba "Data"

### 2. Workflow de exemplo

```json
{
  "name": "Test Random Node",
  "nodes": [
    {
      "parameters": {
        "min": 1,
        "max": 100
      },
      "id": "random-node",
      "name": "Random Number",
      "type": "random",
      "typeVersion": 1,
      "position": [250, 300]
    }
  ],
  "connections": {}
}
```

## 📊 Monitoramento e Logs

### Verificar status dos containers

```bash
docker-compose ps
```

### Ver logs do N8N

```bash
docker-compose logs -f n8n
```

### Ver logs do PostgreSQL

```bash
docker-compose logs -f postgres
```

## 🛠️ Troubleshooting

### Node não aparece na lista

1. Verifique se o build foi executado: `cd custom-nodes && npm run build`
2. Verifique se os arquivos estão na pasta `dist/`: `ls -la custom-nodes/dist/nodes/Random/`
3. Reinicie o N8N: `docker-compose restart n8n`
4. Verifique os logs: `docker-compose logs -f n8n`

### Erro na API Random.org

- Verifique sua conexão com a internet
- A Random.org pode ter limitações de rate limit
- Verifique se a URL da API está acessível: `curl "https://www.random.org/integers/?num=1&min=1&max=100&col=1&base=10&format=plain&rnd=new"`

### Problemas de compilação

1. Limpe e reinstale dependências:
```bash
cd custom-nodes
rm -rf node_modules package-lock.json
npm install
```

2. Recompile:
```bash
npm run build
```

## 🔒 Segurança

- Altere as credenciais padrão em produção
- Use variáveis de ambiente para senhas
- Configure HTTPS em produção
- Considere usar um proxy reverso (nginx/traefik)

## 📝 Contribuição

1. Fork o projeto
2. Crie uma branch para sua feature: `git checkout -b feature/nova-feature`
3. Commit suas mudanças: `git commit -am 'Adiciona nova feature'`
4. Push para a branch: `git push origin feature/nova-feature`
5. Crie um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## 🔗 Links Úteis

- [Documentação N8N](https://docs.n8n.io/)
- [Criando Custom Nodes](https://docs.n8n.io/integrations/creating-nodes/)
- [Random.org API](https://www.random.org/clients/http/)
- [Docker Compose](https://docs.docker.com/compose/)

## 📞 Suporte

Para dúvidas ou problemas, abra uma issue no GitHub ou entre em contato através do email: yuri@exemplo.com