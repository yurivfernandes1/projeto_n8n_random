#!/bin/sh

echo "🔧 Configurando custom node..."

# Limpar diretório nodes
rm -rf /home/node/.n8n/nodes/*

# Copiar arquivos compilados
if [ -d "/opt/custom-nodes/dist/nodes" ]; then
    echo "📦 Copiando arquivos compilados..."
    cp -r /opt/custom-nodes/dist/nodes/* /home/node/.n8n/nodes/
    echo "✅ Arquivos copiados!"
else
    echo "⚠️  Pasta dist não encontrada, compilando..."
    cd /opt/custom-nodes
    npm install
    npm run build
    cp -r dist/nodes/* /home/node/.n8n/nodes/
fi

echo "🚀 Iniciando N8N..."
exec n8n "$@"