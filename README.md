# ☕ CaféSerra | DevOps G1

[![CI/CD](https://github.com/GabbeSant/cafeserra-devops-g1/actions/workflows/ci-cd.yml/badge.svg?branch=main)](https://github.com/GabbeSant/cafeserra-devops-g1/actions/workflows/ci-cd.yml)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-009639?logo=nginx&logoColor=white)
![AWS EC2](https://img.shields.io/badge/AWS-EC2-FF9900)
![SENAI](https://img.shields.io/badge/SENAI-2026-C8102E)

Projeto final da disciplina de DevOps — Faculdade SENAI Mariano Ferraz, segundo semestre de 2026.

**Grupo G1 · Case 2 — Cafeicultura / Cooperativa**

[Aplicação na AWS](http://3.212.153.160) · [Docker Hub](https://hub.docker.com/r/gabesant/cafeserra-devops-g1) · [Histórico CI/CD](https://github.com/GabbeSant/cafeserra-devops-g1/actions)

> A aplicação está hospedada em um ambiente acadêmico AWS Academy. Sua disponibilidade depende da sessão e dos recursos do laboratório.

## 1. Sobre o projeto

A CaféSerra representa uma cooperativa de produtores de café arábica de montanha, com foco em cafeicultura digital e rastreabilidade. A one-page foi fornecida pelo professor; o trabalho do grupo consiste em containerizar, publicar e automatizar a entrega dessa aplicação na AWS, aplicando os conceitos estudados durante o semestre.

O objetivo é tornar a entrega reproduzível e rastreável, reduzindo operações manuais e validando a aplicação antes e depois de cada implantação.

## 2. Arquitetura

```mermaid
flowchart TD
    A[Desenvolvimento local] --> B[GitHub / Pull Request]
    B --> C[GitHub Actions: Build e Testes]
    C --> D[Artifact: imagem validada]
    D --> E[Publicação no Docker Hub]
    E --> F{Branch main?}
    F -->|Sim| G[Deploy via SSH na EC2]
    F -->|Não| H[Imagem develop disponível]
    G --> I[Docker / Nginx :80]
    I --> J[Validação HTTP interna e externa]
    K[Usuário] --> L[Elastic IP]
    L --> I
```

| Tecnologia | Responsabilidade |
| --- | --- |
| HTML5, CSS e JavaScript | Página institucional estática |
| Git e GitHub | Versionamento, colaboração e histórico |
| Docker e Nginx Alpine | Empacotamento e execução do servidor web |
| Docker Hub | Registro de imagens versionadas |
| GitHub Actions | Integração e implantação contínuas |
| Amazon EC2 | Hospedagem da aplicação |
| Elastic IP | Endereço público estável |
| SSH e GitHub Secrets | Autenticação e configuração do deploy |
| curl e grep | Testes automatizados de disponibilidade e conteúdo |

## 3. Estrutura do repositório

```text
cafeserra-devops-g1/
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── .dockerignore
├── Dockerfile
├── index.html
└── README.md
```

## 4. Executando localmente

### Pré-requisitos

- Git
- Docker Engine ou Docker Desktop em execução

```bash
git clone https://github.com/GabbeSant/cafeserra-devops-g1.git
cd cafeserra-devops-g1
docker build -t cafeserra:local .
docker run -d --name cafeserra-local -p 8080:80 cafeserra:local
```

Acesse [localhost:8080](http://localhost:8080).

```bash
docker ps
docker logs cafeserra-local
curl -I http://localhost:8080
```

No PowerShell, utilize `curl.exe` caso `curl` seja um alias. Espera-se HTTP 200 e, após o intervalo de verificação, status `healthy`.

Para encerrar e remover o container local:

```bash
docker rm -f cafeserra-local
```

### Executando uma imagem publicada

```bash
docker pull gabesant/cafeserra-devops-g1:main
docker run -d --name cafeserra-local -p 8080:80 gabesant/cafeserra-devops-g1:main
```

Utilize apenas uma das opções de execução por vez para evitar conflitos de nome e porta.

## 5. Containerização

O [Dockerfile](Dockerfile) utiliza `nginx:alpine` como imagem base, copia a one-page para `/usr/share/nginx/html/index.html` e executa o Nginx em primeiro plano na porta 80.

O `HEALTHCHECK` verifica a resposta HTTP local com `wget`, em intervalos de 30 segundos, timeout de 3 segundos e período inicial de 5 segundos. O `.dockerignore` reduz o contexto de build; ele não substitui um `.gitignore` para impedir commits de credenciais.

## 6. Pipeline CI/CD

O workflow está definido em [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml) e possui três jobs dependentes:

| Job | Atividades |
| --- | --- |
| Build e Testes | Checkout, build, execução temporária do container, teste HTTP e verificação do conteúdo CaféSerra e `web-srv-01`. Logs e remoção do container de teste. |
| Publicar no Docker Hub | Recuperação da imagem validada via artifact, autenticação, tags por SHA do commit e branch, publicação no registry. |
| Deploy em Produção | Download da imagem por SHA na EC2, substituição do container via SSH, validação HTTP interna e externa. |

A imagem aprovada nos testes é exportada com `docker save` e recuperada com `docker load`, evitando reconstrução entre os jobs. O artifact tem retenção de um dia.

### Gatilhos

| Evento | Build e testes | Publicação | Deploy |
| --- | :---: | :---: | :---: |
| Pull Request para `develop` ou `main` | Sim | Não | Não |
| Push em `develop` | Sim | Sim | Não |
| Push em `main` | Sim | Sim | Sim |

O workflow também permite execução manual por `workflow_dispatch`, respeitando as condições dos jobs.

### Estratégia de branches

- `feature/*`: desenvolvimento de alterações isoladas.
- `develop`: integração e validação das alterações antes da promoção.
- `main`: versão destinada à produção, com deploy automatizado.

As alterações são integradas preferencialmente por Pull Requests. A branch `develop` não possui uma EC2 de homologação independente nesta versão.

### Resultado validado

A [execução nº 7](https://github.com/GabbeSant/cafeserra-devops-g1/actions/runs/46343856819), na branch `main` (commit `80bf7a2`), concluiu os três jobs com sucesso em 49 segundos, após o [Pull Request nº 4](https://github.com/GabbeSant/cafeserra-devops-g1/pull/4).

## 7. Infraestrutura AWS

| Configuração | Valor |
| --- | --- |
| Instância | `cafeserra-g1-producao` |
| Sistema | Amazon Linux 2023 |
| Tipo | `t3.micro` |
| Região | `us-east-1` |
| Serviço | Docker + Nginx |
| Porta HTTP | 80 |
| Identificador na página | `web-srv-01` |
| Endereçamento | Elastic IP |

### Preparação inicial da EC2

```bash
sudo dnf install -y docker
sudo systemctl enable --now docker
sudo usermod -aG docker ec2-user
newgrp docker
```

O container é iniciado com `--restart unless-stopped`, permitindo reinicialização automática pelo Docker, desde que não tenha sido parado manualmente. O Elastic IP evita a mudança de endereço público entre ciclos de parada e início da instância, enquanto permanecer associado.

### Configuração dos Secrets

Em Settings → Secrets and variables → Actions, configurar os Repository secrets:

| Secret | Finalidade |
| --- | --- |
| `DOCKERHUB_USERNAME` | Usuário do Docker Hub |
| `DOCKERHUB_TOKEN` | Token com permissão de leitura e escrita |
| `EC2_HOST` | Endereço público estável da EC2 |
| `EC2_USER` | Usuário SSH (`ec2-user`) |
| `EC2_SSH_KEY` | Chave privada SSH |

Nunca publicar tokens, chaves privadas ou arquivos `.pem` no repositório. O ambiente acadêmico utiliza HTTP e SSH; a exposição pública da porta SSH foi adotada para permitir acesso dos runners hospedados do GitHub. Em produção real, recomenda-se restringir esse acesso e utilizar HTTPS e verificação de identidade do host SSH.

## 8. Diagnóstico e soluções

| Problema encontrado | Solução aplicada |
| --- | --- |
| Mudança de IP público após parada e início da EC2 | Associação de Elastic IP |
| Chave PEM rejeitada pelo OpenSSH no Windows | Restrição das permissões do arquivo com `icacls` |
| `Username and password required` no Docker Hub | Correção dos nomes dos GitHub Secrets |
| `curl: (56) Recv failure: Connection reset by peer` durante deploy | Novas tentativas com `--retry-all-errors`, intervalo de 2 segundos, timeout de 5 segundos por tentativa e logs de diagnóstico |

A falha HTTP ocorreu após a criação do container. A hipótese foi uma condição transitória durante a inicialização do Nginx; a correção permitiu que a execução seguinte fosse concluída com sucesso. Em caso de nova falha persistente, o job retorna erro e exibe o estado e os logs do container.

## 9. Escopo e melhorias futuras

### Implementado

- [x] Publicação da one-page na EC2
- [x] Versionamento e colaboração via GitHub
- [x] Dockerfile e health check
- [x] Pipeline automatizada de build, testes, publicação e deploy
- [x] Versionamento de imagens por SHA
- [x] Elastic IP e credenciais em Secrets
- [x] Validação HTTP e tratamento de falhas transitórias

### Evoluções possíveis

- Ambiente de homologação independente e regras de proteção de branches.
- Rollback automatizado, HTTPS e restrição do acesso SSH.
- Monitoramento contínuo com métricas e alertas.
- Load Balancer e Auto Scaling para alta disponibilidade.
- Identificação dinâmica da instância no rodapé.

A solução atual utiliza uma única EC2 e pode apresentar breve indisponibilidade durante a substituição do container. O contador de uptime da página mede o tempo desde sua abertura no navegador, não o uptime real do servidor. O health check e as validações da pipeline não equivalem a uma plataforma completa de observabilidade.

## 10. Equipe e contexto acadêmico

**G1 — Case 2: Cooperativa CaféSerra**

- [Gabriel Santoni Espindola](https://github.com/GabbeSant)
- [Bruno](https://github.com/BrunoGomes-dev285)

Disciplina: DevOps · Professor Nisflei Galoni · SENAI Mariano Ferraz · 2026.

Projeto acadêmico desenvolvido a partir da one-page disponibilizada pelo professor, com aplicação prática dos conceitos de cultura DevOps, Git, containerização, CI/CD e computação em nuvem.
