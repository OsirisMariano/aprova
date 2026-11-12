# Aprova

Micro-SaaS de gestão de reputação local: o cliente final escaneia um QR Code, avalia o
estabelecimento e o sistema **canaliza notas 4-5★ para o Google** e **retém notas 1-3★**
em um formulário privado, com sugestão de resposta por IA e alerta no Telegram.

## Telas

Protótipo navegável (wireframe) da jornada — não são capturas da interface entregue.

| Cliente · 5★ → Google | Cliente · 1-3★ → feedback privado |
|---|---|
| <img src="doc/screenshots/wireframe-cliente-5-estrelas.png" alt="Protótipo da tela de avaliação no celular com 5 estrelas e o botão de continuar para o Google" width="300"> | <img src="doc/screenshots/wireframe-cliente-1-estrela.png" alt="Protótipo da tela de avaliação no celular com 1 estrela e o formulário de feedback reservado" width="300"> |

<p align="center">
  <img src="doc/screenshots/wireframe-painel.png" alt="Protótipo do painel do empresário no desktop, com métricas, QR Code e feedbacks com sugestão de IA" width="900">
  <br>
  <sub>Painel do empresário · métricas, QR Code e feedbacks com sugestão de IA</sub>
</p>

## Stack

- Ruby on Rails 8 (views nativas, sem SPA)
- SQLite
- Tailwind CSS
- Docker + docker-compose (desenvolvimento)
- Integrações: Groq (IA) e Telegram Bot — ambas com degradação graciosa

## Como rodar (Docker)

Pré-requisitos: Docker + Docker Compose.

```bash
# 1. Subir a aplicação (build + banco + servidor)
docker compose up --build

# A aplicação ficará disponível em http://localhost:3000
```

O container executa `bin/rails db:prepare` na inicialização, então o banco é criado e
migrado automaticamente.

### Credenciais (`config/master.key`)

O Rails criptografa `config/credentials.yml.enc` com a chave em `config/master.key`.
Esse arquivo **não é versionado** (ver `.gitignore`).

- Quem já tem o projeto: o arquivo está na sua máquina local.
- Clone novo: gere uma nova chave com `bin/rails credentials:edit` (ou receba a chave
  do responsável pelo projeto). Sem ela a aplicação sobe em desenvolvimento, mas
  credenciais ficam indisponíveis.

## Comandos úteis

```bash
docker compose up -d                 # subir em background
docker compose logs -f web           # acompanhar logs
docker compose exec web bin/rails console
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rails test
docker compose exec web bin/rails tailwindcss:watch
docker compose down                  # parar
```

## Estrutura

```
app/            # controllers, models e views
config/         # configuração do Rails
db/migrate/     # migrações (fonte: doc/schema.sql)
doc/            # PRD, backlog e schema de referência
```

## Documentação

- `doc/PRD.md` — requisitos de produto
- `doc/backlog.md` — stories por sprint
- `doc/schema.sql` — modelo de dados de referência
- `doc/aprova_wireframe.html` — protótipo navegável das telas (abra no navegador; o GitHub exibe apenas o código)
