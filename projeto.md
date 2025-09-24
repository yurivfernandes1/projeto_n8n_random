https://docs.n8n.io/hosting/installation/docker/

https://docs.n8n.io/integrations/creating-nodes/build/programmatic-style-node/

https://docs.n8n.io/integrations/creating-nodes/test/run-node-locally/

Requisitos funcionais do conector personalizado:

 

    O conector deve se chamar Random e possuir uma única operação: “True Random Number Generator”

    A operação de gerar o número randômico deve possuir dois inputs: “Min” e “Max”, ambos devem aceitar apenas números.

    O “execute” do conector deve utilizar, obrigatoriamente, a API do Random.org para gerar números randômicos, mais especificamente este endpoint GET: https://www.random.org/integers/?num=1&min=1&max=60&col=1&base=10&format=plain&rnd=new

 
 Requisitos não funcionais:

    Utilize nomes amigáveis aos parâmetros criados nas descriptions

    Adicione um icone SVG para o Node

Critérios de avaliação

    Configuração da infra do n8n local, considerando a utilização de Docker compose e banco PostgreSQL

    Configuração correta da pasta interna de conectores personalizados (.n8n/custom)

    Organização de arquivos do conector personalizado

    Qualidade e limpeza do código para implementar o custom node

    Qualidade da integração com o Random.org

    Qualidade e atenção aos detalhes na criação do conector

    Qualidade e detalhamento do README para instalar e rodar o repositório contendo o Docker compose da aplicação, bem como o pacote npm do node

    Utilização das melhores práticas, conforme documentação oficial do n8n