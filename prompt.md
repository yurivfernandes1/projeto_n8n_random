# Prompt Completo para Criar Projeto N8N com Custom Node Random

## 📋 Contexto do Projeto

Crie um projeto N8N completo com infraestrutura Docker e um custom node personalizado para geração de números aleatórios usando a API do Random.org.

## 🎯 Requisitos Funcionais

### Custom Node "Random"
1. **Nome**: O node deve se chamar "Random"
2. **Operação**: Única operação chamada "True Random Number Generator"
3. **Parâmetros de entrada**:
   - `Min`: Valor mínimo (aceita apenas números inteiros)
   - `Max`: Valor máximo (aceita apenas números inteiros)
4. **API**: Integração obrigatória com Random.org usando o endpoint:
   ```
   https://www.random.org/integers/?num=1&min={MIN}&max={MAX}&col=1&base=10&format=plain&rnd=new
   ```
5. **Saída**: JSON contendo:
   - `randomNumber`: Número gerado
   - `min`: Valor mínimo usado
   - `max`: Valor máximo usado
   - `source`: "random.org"
   - `timestamp`: Data/hora da geração
   - `apiUrl`: URL completa da API chamada

## 🔧 Requisitos Não Funcionais

### Infraestrutura
1. **Docker Compose** com:
   - Container N8N (imagem oficial n8nio/n8n)
   - Container PostgreSQL como banco de dados
   - Volumes persistentes para dados
   - Configuração de custom nodes
2. **Banco PostgreSQL** configurado com:
   - Usuário e senha específicos
   - Database dedicado para N8N
   - Tabelas criadas automaticamente
3. **Configuração N8N**:
   - Autenticação básica habilitada
   - Porta 5678 exposta
   - Custom nodes carregados corretamente

### Custom Node
1. **Estrutura TypeScript** com:
   - Pasta `/custom-nodes` na raiz
   - `package.json` com dependências corretas
   - `tsconfig.json` para compilação
   - Estrutura `/nodes/Random/` para o node
2. **Implementação**:
   - Classe TypeScript implementando INodeType
   - Validações de entrada (min não pode ser > max)
   - Tratamento de erros da API
   - Nomes amigáveis nos parâmetros
3. **Ícone SVG**: Arquivo `random.svg` personalizado
4. **Build system**: Scripts npm para compilar e processar ícones

### Qualidade de Código
1. **Validações**:
   - Verificar se min <= max
   - Validar se são números inteiros
   - Verificar se número retornado está no range
   - Tratamento de timeout e erros de rede
2. **Tratamento de Erros**:
   - Mensagens em português
   - Diferentes tipos de erro (rede, API, validação)
   - Suporte ao modo "continue on fail"
3. **Melhores Práticas**:
   - Código limpo e bem documentado
   - Seguir padrões do N8N
   - ESLint e Prettier configurados

### Documentação e Testes
1. **README.md completo** com:
   - Instruções de instalação passo a passo
   - Comandos Docker
   - Como compilar o custom node
   - Guia de uso do node Random
   - Troubleshooting
   - Exemplos de workflow
2. **Scripts de automação**:
   - `install.sh` para setup automático
   - `test-automation.sh` para testes completos
3. **Arquivos de exemplo**:
   - `example-workflow.json` com workflow pronto
   - `.env` com variáveis de ambiente
4. **Configurações**:
   - `.gitignore` apropriado
   - `.eslintrc.json` e `.prettierrc.json`

## 🛠️ Estrutura de Arquivos Esperada

```
projeto-n8n-random/
├── docker-compose.yml          # Orquestração dos containers
├── .env                        # Variáveis de ambiente
├── docker-entrypoint.sh        # Script de inicialização custom
├── README.md                   # Documentação completa
├── TESTE.md                    # Guia de testes
├── example-workflow.json       # Workflow exemplo
├── install.sh                  # Script instalação automática
├── test-automation.sh          # Rotina de testes automatizada
├── .gitignore                  # Arquivos ignorados
├── LICENSE                     # Licença do projeto
└── custom-nodes/               # Pasta do custom node
    ├── package.json            # Dependências do node
    ├── tsconfig.json           # Configuração TypeScript
    ├── gulpfile.js             # Processamento de ícones
    ├── .eslintrc.json          # Configuração linting
    ├── .prettierrc.json        # Configuração formatação
    ├── nodes/Random/           # Implementação do node
    │   ├── Random.node.ts      # Código principal
    │   └── random.svg          # Ícone SVG
    └── dist/                   # Arquivos compilados
        └── nodes/Random/
            ├── Random.node.js
            ├── Random.node.d.ts
            └── random.svg
```

## ✅ Critérios de Avaliação

### Infraestrutura (25%)
- [ ] Docker Compose funciona sem erros
- [ ] PostgreSQL conecta e cria tabelas N8N
- [ ] N8N inicia e fica acessível na porta 5678
- [ ] Custom nodes são carregados corretamente

### Custom Node (35%)
- [ ] Node "Random" aparece na interface N8N
- [ ] Operação "True Random Number Generator" funciona
- [ ] Parâmetros Min/Max aceitos corretamente
- [ ] API Random.org é chamada com parâmetros corretos
- [ ] Retorno JSON contém todos os campos esperados
- [ ] Validações de entrada funcionam
- [ ] Tratamento de erros robusto

### Qualidade do Código (20%)
- [ ] Código TypeScript bem estruturado
- [ ] Seguindo padrões e melhores práticas N8N
- [ ] Comentários e documentação no código
- [ ] Tratamento adequado de exceções
- [ ] Validações completas de entrada

### Documentação (20%)
- [ ] README.md detalhado e preciso
- [ ] Instruções de instalação funcionam
- [ ] Comandos de troubleshooting úteis
- [ ] Exemplos e guias de uso claros
- [ ] Scripts de automação funcionais

## 🚀 Comandos Finais Esperados

Após a implementação, estes comandos devem funcionar:

```bash
# Instalar e iniciar o projeto
./install.sh

# Ou manualmente:
docker-compose up -d
cd custom-nodes && npm install && npm run build
docker-compose restart n8n

# Testar tudo automaticamente
./test-automation.sh

# Acessar N8N
# URL: http://localhost:5678
# Login: admin / Senha: admin123
```

## 🎯 Resultado Final

O usuário deve conseguir:
1. Executar os comandos acima sem erros
2. Acessar N8N via navegador
3. Encontrar o node "Random" na lista
4. Criar um workflow usando o node
5. Executar e obter números aleatórios válidos do Random.org
6. Ver todos os dados de saída formatados corretamente

## 📝 Observações Técnicas

- **Versões**: Use imagens Docker oficiais mais recentes estáveis
- **Segurança**: Credenciais configuráveis via .env
- **Persistência**: Volumes Docker para dados permanentes
- **Logs**: Logs detalhados para debug
- **Performance**: Timeout configurado para API externa
- **Compatibilidade**: Testado em macOS (Docker Desktop)