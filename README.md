# ☕ CaféSerra | DevOps G1

[![Produção](https://github.com/GabbeSant/cafeserra-devops-g1/actions/workflows/ci-cd.yml/badge.svg?branch=main)](https://github.com/GabbeSant/cafeserra-devops-g1/actions/workflows/ci-cd.yml)
[![Homologação](https://github.com/GabbeSant/cafeserra-devops-g1/actions/workflows/ci-cd.yml/badge.svg?branch=develop)](https://github.com/GabbeSant/cafeserra-devops-g1/actions/workflows/ci-cd.yml)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?logo=nginx&logoColor=white)
![AWS EC2](https://img.shields.io/badge/AWS-EC2-FF9900)
![SENAI](https://img.shields.io/badge/SENAI-2026-C8102E)

Projeto final da disciplina de DevOps — Faculdade SENAI Mariano Ferraz, segundo semestre de 2026.

**Grupo G1 · Case 2 — Cafeicultura / Cooperativa**

[Produção](http://3.212.153.160) · [Homologação](http://23.21.244.229) · [Docker Hub](https://hub.docker.com/r/gabesant/cafeserra-devops-g1) · [GitHub Actions](https://github.com/GabbeSant/cafeserra-devops-g1/actions)

> A aplicação está hospedada no AWS Academy. A disponibilidade dos ambientes depende da sessão e dos recursos do laboratório acadêmico.

---

## 1. Sobre o projeto

A CaféSerra representa uma cooperativa de produtores de café arábica de montanha, com foco em cafeicultura digital e rastreabilidade.

A aplicação institucional foi disponibilizada pelo professor. O trabalho do grupo consiste em containerizar, publicar e automatizar sua entrega na AWS, aplicando os conceitos de DevOps estudados durante o semestre.

### Objetivos

- Automatizar a construção e entrega da aplicação.
- Garantir a rastreabilidade das versões publicadas.
- Reduzir intervenções manuais durante o deploy.
- Separar os ambientes de homologação e produção.
- Validar automaticamente a disponibilidade e o conteúdo da aplicação.
- Padronizar o processo de colaboração e integração de código.

## 2. Arquitetura da solução

```mermaid
flowchart TD
    A[Desenvolvimento local] --> B[Feature Branch]
    B --> C[Pull Request]
    C --> D[CI: Build e Testes]
    D --> E{Testes aprovados?}
    E -->|Não| F[Corrigir alterações]
    F --> B
    E -->|Sim| G[Merge develop]
    G --> H[Build e Testes]
    H --> I[Docker Hub]
    I --> J[Deploy Homologação]
    J --> K[EC2 Homologação]
    K --> L[Validação HTTP]
    L --> M[Pull Request para main]
    M --> N[Build e Testes]
    N --> O[Merge main]
    O --> P[Build e publicação]
    P --> Q[Docker Hub]
    Q --> R[Deploy Produção]
    R --> S[EC2 Produção]
    S --> T[Validação HTTP]
```

### Infraestrutura

```mermaid
flowchart LR
    A[GitHub Actions] --> B[Docker Hub]
    A --> C[Environment homologacao]
    A --> D[Environment producao]

    subgraph HML[Homologação]
        E[Elastic IP]
        F[EC2 t3.micro]
        G[Docker e Nginx]
        E --> F --> G
    end

    subgraph PRD[Produção]
        H[Elastic IP]
        I[EC2 t3.micro]
        J[Docker e Nginx]
        H --> I --> J
    end

    C -->|SSH| F
    D -->|SSH| I
    B -->|Docker Pull| G
    B -->|Docker Pull| J
```

## 3. Tecnologias utilizadas

| Tecnologia | Responsabilidade |
|---|---|
| HTML5, CSS e JavaScript | Aplicação institucional |
| Git | Controle de versão |
| GitHub | Colaboração e hospedagem do código |
| Docker | Containerização |
| Nginx Alpine | Servidor web |
| Docker Hub | Registro de imagens |
| GitHub Actions | Automação CI/CD |
| GitHub Environments | Separação dos ambientes |
| GitHub Secrets | Armazenamento de credenciais |
| AWS EC2 | Hospedagem |
| Elastic IP | Endereçamento público estável |
| Shell Script | Configuração dinâmica dos containers |
| curl e grep | Testes automatizados |
| SSH | Comunicação com os servidores |

## 4. Estrutura do repositório

```text
cafeserra-devops-g1/
├── .github/
│   ├── workflows/
│   │   └── ci-cd.yml
│   └── pull_request_template.md
├── scripts/
│   └── 40-configure-environment.sh
├── .dockerignore
├── .gitignore
├── Dockerfile
├── index.html
└── README.md
```

## 5. Ambientes

A solução possui duas instâncias EC2 independentes.

| Configuração | Homologação | Produção |
|---|---|---|
| Branch | `develop` | `main` |
| GitHub Environment | `homologacao` | `producao` |
| Instância | `cafeserra-g1-homologacao` | `cafeserra-g1-producao` |
| Elastic IP | `23.21.244.229` | `3.212.153.160` |
| Sistema operacional | Amazon Linux 2023 | Amazon Linux 2023 |
| Tipo | t3.micro | t3.micro |
| Região | us-east-1 | us-east-1 |
| Porta HTTP | 80 | 80 |
| Identificador | `web-srv-hml` | `web-srv-prd` |

### Homologação

Utilizada para integração, implantação e validação das alterações antes da promoção para produção.

Acesso: http://23.21.244.229

### Produção

Ambiente destinado à disponibilização da versão final da aplicação.

Acesso: http://3.212.153.160

## 6. Estratégia de branches

```text
feature/*
    │
    ▼
 Pull Request
    │
    ▼
 develop ──────► Homologação
    │
    ▼
 Pull Request
    │
    ▼
 main ─────────► Produção
```

- `feature/*`: desenvolvimento isolado de funcionalidades e correções.
- `develop`: integração e validação das alterações.
- `main`: versão destinada à produção.

As alterações são integradas por Pull Requests, utilizando testes automatizados e um modelo padronizado de descrição.

O arquivo `.github/pull_request_template.md` estabelece campos para descrição, classificação da alteração, evidências e checklist de validação.

A proteção da branch `main` pode exigir Pull Requests, aprovação de revisores e aprovação dos testes de CI antes do merge.

## 7. Containerização

A aplicação utiliza a imagem oficial `nginx:alpine`, com configuração dinâmica durante a inicialização do container.

### Dockerfile

```dockerfile
FROM nginx:alpine

LABEL description="Cooperativa CafeSerra - DevOps G1"

ENV APP_ENV=local

COPY index.html /usr/share/nginx/html/index.html

COPY scripts/40-configure-environment.sh /docker-entrypoint.d/40-configure-environment.sh

RUN chmod +x /docker-entrypoint.d/40-configure-environment.sh

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
    CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
```

### Identificação dinâmica

O script `40-configure-environment.sh` é executado pelo entrypoint oficial do Nginx antes da inicialização do servidor.

A variável `APP_ENV` determina o identificador exibido no rodapé.

| APP_ENV | Identificador |
|---|---|
| `local` | `web-srv-01` |
| `homologacao` | `web-srv-hml` |
| `producao` | `web-srv-prd` |

Essa estratégia evita a manutenção de arquivos HTML diferentes para cada ambiente e permite utilizar a mesma configuração de imagem Docker.

## 8. Executando localmente

### Pré-requisitos

- Git
- Docker Engine ou Docker Desktop

### Clonar e construir

```bash
git clone https://github.com/GabbeSant/cafeserra-devops-g1.git
cd cafeserra-devops-g1
docker build -t cafeserra:local .
```

### Desenvolvimento

```bash
docker run -d --name cafeserra-local -e APP_ENV=local -p 8080:80 cafeserra:local
```

Acesso: http://localhost:8080

### Simulação de homologação

```bash
docker run -d --name cafeserra-hml -e APP_ENV=homologacao -p 8081:80 cafeserra:local
```

Acesso: http://localhost:8081

### Simulação de produção

```bash
docker run -d --name cafeserra-prd -e APP_ENV=producao -p 8082:80 cafeserra:local
```

Acesso: http://localhost:8082

### Diagnóstico

```bash
docker ps
docker logs cafeserra-local
docker logs cafeserra-hml
docker logs cafeserra-prd
```

### Remover containers locais

```bash
docker rm -f cafeserra-local cafeserra-hml cafeserra-prd
```

## 9. Pipeline CI/CD

O workflow está definido em `.github/workflows/ci-cd.yml`.

### Fluxo de execução

```mermaid
flowchart TD
    A[Checkout] --> B[Docker Build]
    B --> C[Teste Local]
    C --> D[Teste Homologação]
    D --> E[Teste Produção]
    E --> F{Pull Request?}
    F -->|Sim| G[Encerrar CI]
    F -->|Não| H[Exportar imagem validada]
    H --> I[Publicar Docker Hub]
    I --> J{Branch}
    J -->|develop| K[Deploy Homologação]
    J -->|main| L[Deploy Produção]
    K --> M[Validação interna e externa]
    L --> M
```

### Job 1 — Build e Testes

Responsável por:

1. Recuperar o código-fonte.
2. Construir a imagem Docker.
3. Executar três containers temporários.
4. Validar a disponibilidade HTTP.
5. Verificar o conteúdo institucional.
6. Verificar o identificador de cada ambiente.
7. Verificar a descrição de cada ambiente.
8. Coletar logs e remover containers temporários.
9. Exportar a imagem validada quando aplicável.

### Job 2 — Publicação

Responsável por:

1. Recuperar a imagem validada via artifact.
2. Carregar a imagem com `docker load`.
3. Autenticar no Docker Hub.
4. Versionar por SHA do commit.
5. Adicionar a tag correspondente à branch.
6. Publicar as imagens no registry.

A imagem validada é exportada com `docker save`, evitando reconstrução entre os jobs de teste e publicação.

### Job 3 — Deploy

Responsável por:

1. Selecionar o GitHub Environment conforme a branch.
2. Recuperar as credenciais do ambiente.
3. Conectar à EC2 via SSH.
4. Baixar a imagem correspondente ao SHA do commit.
5. Remover o container anterior.
6. Iniciar o novo container com `APP_ENV`.
7. Validar a disponibilidade HTTP interna.
8. Validar o identificador do servidor.
9. Realizar a validação HTTP externa.

### Gatilhos

| Evento | CI | Docker Hub | Homologação | Produção |
|---|---|---|---|---|
| Pull Request | Sim | Não | Não | Não |
| Push develop | Sim | Sim | Sim | Não |
| Push main | Sim | Sim | Não | Sim |

O workflow também permite execução manual por `workflow_dispatch`.

### Controle de concorrência

A pipeline utiliza um grupo de concorrência por branch:

```yaml
concurrency:
  group: deploy-${{ github.ref_name }}
  cancel-in-progress: false
```

Essa configuração evita deploys simultâneos no mesmo ambiente.

## 10. Testes automatizados

A pipeline valida a imagem em três configurações distintas.

| Verificação | Local | Homologação | Produção |
|---|---|---|---|
| Disponibilidade HTTP | Sim | Sim | Sim |
| Conteúdo CaféSerra | Sim | Sim | Sim |
| Identificador correto | Sim | Sim | Sim |
| Descrição do ambiente | Sim | Sim | Sim |

Os testes são implementados utilizando `curl` e `grep`.

Caso uma verificação falhe, os jobs dependentes de publicação e deploy não são executados.

Após o deploy, a pipeline verifica novamente a disponibilidade e o identificador do servidor, interna e externamente.

## 11. Docker Hub e versionamento

Repositório:

https://hub.docker.com/r/gabesant/cafeserra-devops-g1

### Estratégia de tags

| Tag | Finalidade |
|---|---|
| `v1` | Versão inicial publicada manualmente |
| `develop` | Última imagem publicada pela develop |
| `main` | Última imagem publicada pela main |
| SHA do commit | Rastreabilidade da versão |

O deploy utiliza a tag correspondente ao SHA do commit, evitando depender exclusivamente de tags mutáveis.

### Download da imagem

```bash
docker pull gabesant/cafeserra-devops-g1:main
```

## 12. Provisionamento AWS

### Produção

O servidor de produção foi inicialmente configurado manualmente:

```bash
sudo dnf install -y docker
sudo systemctl enable --now docker
sudo usermod -aG docker ec2-user
newgrp docker
```

### Homologação

O provisionamento da homologação foi automatizado utilizando User Data durante a criação da instância EC2:

```bash
#!/bin/bash
dnf install -y docker
systemctl enable --now docker
usermod -aG docker ec2-user
```

A conclusão do provisionamento foi validada com:

```bash
sudo cloud-init status --wait
docker --version
systemctl is-active docker
docker ps
```

Após a instalação do Docker, a primeira implantação da aplicação na homologação foi realizada pela própria pipeline.

### Elastic IP

Cada instância possui um Elastic IP independente, permitindo utilizar endereços estáveis durante as implantações.

### Reinicialização automática

Os containers são executados com:

```bash
--restart unless-stopped
```

Essa política permite reinicialização automática pelo Docker, respeitando interrupções manuais.

## 13. Segurança e credenciais

### Repository Secrets

| Secret | Finalidade |
|---|---|
| DOCKERHUB_USERNAME | Usuário do registry |
| DOCKERHUB_TOKEN | Token de autenticação |

### Environment Secrets

Cada ambiente possui suas próprias configurações de conexão.

| Secret | Finalidade |
|---|---|
| EC2_HOST | Endereço público da instância |
| EC2_USER | Usuário SSH |
| EC2_SSH_KEY | Chave privada SSH |

As branches destinadas aos ambientes são:

- `develop` para `homologacao`.
- `main` para `producao`.

### Proteção de arquivos

O `.gitignore` evita o versionamento acidental de arquivos sensíveis, como:

- Chaves privadas `.pem`, `.key` e `.ppk`.
- Arquivos `.env`.
- Logs e arquivos temporários.

O `.dockerignore` restringe o envio de arquivos desnecessários ao contexto de construção da imagem.

Nenhuma credencial deve ser publicada no repositório.

## 14. Disponibilidade e diagnóstico

### Health Check

O Dockerfile possui uma verificação periódica de disponibilidade HTTP:

- Intervalo: 30 segundos.
- Timeout: 3 segundos.
- Período inicial: 5 segundos.

### Resiliência HTTP

As validações utilizam novas tentativas para lidar com falhas transitórias durante a inicialização do Nginx.

```bash
curl --retry 10 --retry-all-errors \
  --retry-delay 2 --max-time 5 \
  -fsS http://localhost
```

Caso a indisponibilidade persista, a pipeline retorna erro.

Os logs e o estado dos containers auxiliam no diagnóstico.

## 15. Problemas encontrados e soluções

| Problema | Solução |
|---|---|
| Alteração do IP público da EC2 | Associação de Elastic IP |
| Permissões da chave SSH no Windows | Restrição de permissões com icacls |
| Falha na autenticação do Docker Hub | Correção dos Repository Secrets |
| Connection reset durante deploy | Implementação de retries HTTP |
| Ausência de ambiente independente de validação | Criação da EC2 de homologação |
| Identificador igual nos servidores | Configuração dinâmica via APP_ENV |
| Risco de versionamento de credenciais | Criação do .gitignore |
| Possibilidade de deploys concorrentes | Controle de concorrência por branch |

## 16. Evidências e resultados

- [Histórico completo do GitHub Actions](https://github.com/GabbeSant/cafeserra-devops-g1/actions)
- [Imagens publicadas no Docker Hub](https://hub.docker.com/r/gabesant/cafeserra-devops-g1/tags)
- [Pull Requests do projeto](https://github.com/GabbeSant/cafeserra-devops-g1/pulls?q=is%3Apr)

### Execuções validadas

| Execução | Branch | Resultado |
|---|---|---|
| [Pipeline nº 7](https://github.com/GabbeSant/cafeserra-devops-g1/actions/runs/46343856819) | main | Sucesso |
| [Pipeline nº 12](https://github.com/GabbeSant/cafeserra-devops-g1/actions/runs/46450223727) | develop | Sucesso |
| [Pipeline nº 16](https://github.com/GabbeSant/cafeserra-devops-g1/actions/runs/46454171178) | develop | Sucesso |

A execução nº 16 validou a versão com identificação dinâmica dos ambientes, testes automatizados e implantação em homologação.

## 17. Escopo e evolução

### Implementado

- [x] Versionamento com Git e GitHub.
- [x] Estratégia de branches.
- [x] Integração por Pull Requests.
- [x] Pull Request Template.
- [x] Dockerfile.
- [x] Docker Hub.
- [x] Pipeline CI/CD.
- [x] Testes automatizados.
- [x] Deploy automatizado.
- [x] Versionamento de imagens por SHA.
- [x] Duas instâncias EC2.
- [x] Elastic IP independente por ambiente.
- [x] GitHub Environments.
- [x] Provisionamento via User Data em homologação.
- [x] Identificação dinâmica dos servidores.
- [x] Controle de concorrência.
- [x] Health Check.
- [x] Validação HTTP interna e externa.
- [x] Proteção contra commits acidentais de credenciais.
- [x] Validação da versão final em produção.
- [x] Proteção obrigatória da branch main.

### Melhorias futuras

- Rollback automatizado.
- HTTPS e certificados TLS.
- Credenciais SSH independentes por ambiente.
- Verificação da identidade dos hosts SSH.
- Restrição do acesso SSH.
- Monitoramento contínuo com métricas e alertas.
- Load Balancer e Auto Scaling.
- Promoção da mesma imagem entre os ambientes sem reconstrução.

### Limitações

Cada ambiente utiliza uma única EC2. Não há alta disponibilidade dentro de cada ambiente.

A substituição do container pode provocar uma breve indisponibilidade.

O contador de uptime exibido no rodapé representa o tempo desde a abertura da página no navegador, não o uptime real do servidor.

Os health checks e logs fornecem verificações de disponibilidade e diagnóstico, mas não constituem uma plataforma completa de observabilidade.

## 18. Equipe

**G1 — Case 2: Cooperativa CaféSerra**

| Integrante | GitHub |
|---|---|
| Gabriel Santoni Espindola | [GabbeSant](https://github.com/GabbeSant) |
| Bruno Gomes Santana | [BrunoGomes-dev285](https://github.com/BrunoGomes-dev285) |

**Instituição:** Faculdade SENAI Mariano Ferraz

**Disciplina:** DevOps

**Professor:** Nisflei Galoni

**Período:** Segundo semestre de 2026

---

Projeto acadêmico desenvolvido para aplicação prática dos conceitos de cultura DevOps, controle de versão, containerização, integração contínua, entrega contínua e computação em nuvem.
