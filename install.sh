#!/bin/bash

echo "🚀 Instalando projeto N8N Random..."
echo ""

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "❌ Docker não está instalado. Por favor, instale o Docker primeiro."
    exit 1
fi

# Verificar se Docker Compose está instalado
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose não está instalado. Por favor, instale o Docker Compose primeiro."
    exit 1
fi

echo "✅ Docker e Docker Compose encontrados"
echo ""

# Instalar dependências do custom node
echo "📦 Instalando dependências do custom node..."
cd custom-nodes
if command -v pnpm &> /dev/null; then
    pnpm install
elif command -v npm &> /dev/null; then
    npm install
else
    echo "❌ npm ou pnpm não encontrados. Por favor, instale Node.js primeiro."
    exit 1
fi

echo "✅ Dependências instaladas"
echo ""

# Compilar o custom node
echo "🔨 Compilando o custom node..."
if command -v pnpm &> /dev/null; then
    pnpm run build
else
    npm run build
fi

echo "✅ Custom node compilado"
echo ""

# Voltar para o diretório raiz
cd ..

# Iniciar os containers
echo "🐳 Iniciando containers Docker..."
docker-compose up -d

echo ""
echo "🎉 Instalação completa!"
echo ""
echo "📋 Próximos passos:"
echo "1. Aguarde alguns segundos para os containers iniciarem"
echo "2. Acesse http://localhost:5678"
echo "3. Login: admin / Senha: admin123"
echo "4. Crie um workflow e use o node 'Random'"
echo ""
echo "🔧 Comandos úteis:"
echo "docker-compose logs -f n8n     # Ver logs do N8N"
echo "docker-compose restart n8n     # Reiniciar N8N"
echo "docker-compose down            # Parar todos os containers"
echo ""