# Infraestrutura como Código — HabitaData

## Objetivo

Esta pasta contém os arquivos de configuração e automação necessários para a implantação local do HabitaData na infraestrutura do Núcleo de Pesquisa de Habitação e Ensino de Arquitetura da Universidade Federal de Sergipe.

## Código-fonte

O código-fonte personalizado da aplicação está disponível em um repositório independente:

- Repositório: https://github.com/thaylaaf/chartbrew
- Branch: `customizacao-cliente`

A automação reutiliza os arquivos Docker existentes no repositório da aplicação, evitando a duplicação do código-fonte.

## Pré-requisitos

- Ubuntu Server 24.04 LTS;
- Docker Engine;
- Docker Compose v2;
- Git;
- Python 3;
- OpenSSL;
- Conexão com a internet durante a instalação.

## Arquitetura

A solução utiliza três serviços executados em containers:

| Serviço | Finalidade |
|---|---|
| HabitaData | Interface web e API |
| PostgreSQL 16 | Armazenamento persistente das informações |
| Redis | Cache e processamento auxiliar |

## Configuração de rede

| Serviço | Endereço previsto |
|---|---|
| Servidor local | 10.12.20.2 |
| Interface web | http://10.12.20.2:4018 |
| API | http://10.12.20.2:4019 |

O PostgreSQL e o Redis utilizam a rede interna dos containers, sem publicação direta de suas portas.

## Implantação

Após clonar o repositório acadêmico, acesse a pasta `iac`:

```bash
cd iac
```

Conceda permissão de execução ao script:

```bash
chmod +x scripts/instalar.sh
```

Execute a instalação:

```bash
./scripts/instalar.sh
```

O script realiza a obtenção do código-fonte personalizado, a configuração inicial das variáveis de ambiente, a geração das credenciais e a inicialização dos containers.

## Verificação

```bash
cd ~/habitadata
docker compose -f docker-compose-postgres.yml ps
```

Para consultar os registros da aplicação:

```bash
docker compose -f docker-compose-postgres.yml logs -f
```

Após verificar a disponibilidade da aplicação, deverá ser cadastrada a conta administrativa inicial.

## Segurança

As credenciais são geradas durante a instalação e armazenadas localmente no arquivo `.env`, que não deverá ser publicado no GitHub.

A instalação deverá respeitar as regras de acesso e segmentação de rede definidas no projeto lógico.

Para disponibilização externa, deverá ser configurado acesso HTTPS por meio de proxy reverso e certificado digital válido.

## Observações

A automação destina-se à instalação local prevista no projeto. O ambiente hospedado na AWS é utilizado exclusivamente para demonstração.

A instalação inicial não importa automaticamente os dashboards, usuários ou dados demonstrativos existentes na AWS. Esses elementos deverão ser configurados posteriormente.

O script deverá ser validado em um ambiente de instalação limpo antes da implantação definitiva.