## Backlog do MVP (Aprova)

### ✅ Decisões fechadas (v1.0)

* **Nome do produto:** Aprova
* **Stack:** Ruby on Rails 8 + Docker + SQLite + Tailwind CSS
* **Canal de contato com o cliente:** WhatsApp (campo opcional + botão `wa.me` no painel)
* **Notificações:** Telegram Bot API | **IA:** Groq API (Llama 3) com fallback
* **Rate limit anti-spam:** via tabela `reviews` (IP + timestamp + unidade)
* **Google Places API:** **fora do MVP** → pós-MVP (STORY-18)

Organizamos o desenvolvimento em 4 Sprints (Ciclos) curtos. Cada ciclo foca em uma camada funcional do produto.

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│    SPRINT 1     │ ──► │    SPRINT 2     │ ──► │    SPRINT 3     │ ──► │    SPRINT 4     │
│ (Estrutura Base)│     │(Coleta & Filtro)│     │(IA & Telegram)  │     │ (Painel Admin)  │
└─────────────────┘     └─────────────────┘     └─────────────────┘     └─────────────────┘

```

### 🚀 Sprint 1: Fundação & Modelos do Banco (Setup Inicial)

**Objetivo:** Ter a aplicação rodando localmente com o banco de dados configurado e os modelos criados.

* \[x\] **STORY-01:** Inicializar o projeto **Ruby on Rails 8 + Docker + SQLite + Tailwind CSS**.

* \[x\] **STORY-02:** Criar as migrações/tabelas do banco a partir do nosso arquivo `schema.sql` (`Tenants`, `TenantSettings`, `Outlets`, `Reviews`, `AiSuggestions`, `Accesses`).

* \[x\] **SEED-01 (demo):** Preparar dados mínimos de demonstração (tenant, outlet, acessos, reviews e `tenant_settings` com `chat_id` do Telegram) para que o dashboard não apareça vazio.

* \[x\] **STORY-03:** Criar as validações e relacionamentos nos modelos (ex: uma empresa tem muitas unidades; um review pertence a uma unidade; um acesso pertence a uma unidade).

* \[x\] **STORY-04:** Criar uma rota de healthcheck (página simples que confirma se o banco SQLite está conectado e respondendo).

### 📱 Sprint 2: A Rota Pública de Avaliação (Jornada do Cliente)

**Objetivo:** Fazer o cliente conseguir escanear o QR Code, avaliar com estrelas e ser direcionado corretamente.

* \[x\] **STORY-05:** Criar a rota pública `GET /r/:slug` que busca a unidade pelo slug e exibe a tela mobile de avaliação de 5 estrelas (registrando o acesso na tabela `accesses` para a métrica de escaneamentos).

* \[x\] **STORY-06:** Implementar a lógica de direcionamento por nota no submit do formulário:

  * Se 4 ou 5 estrelas: Salva o registro no banco com ação `redirected_google` e redireciona para o `google_place_url`.

  * Se 1, 2 ou 3 estrelas: Abre a tela para o cliente digitar o comentário e o **WhatsApp** (opcional) para retorno.

* \[x\] **STORY-07:** Criar a rota de recebimento do feedback privado `POST /r/:slug/feedback` que grava o comentário na tabela `reviews` com estado `pending`.

* \[x\] **STORY-08:** Adicionar proteção contra spam consultando a tabela `reviews` (`ip_address` + `created_at` + `outlet_id`): máximo de 1 envio por IP a cada 15 minutos por unidade. A tabela `accesses` continua servindo **apenas** para a métrica de escaneamentos do dashboard.

### 🤖 Sprint 3: Camada de Inteligência & Notificação (IA + Telegram)

> **Objetivo:** Quando chegar uma reclamação, avisar o dono no Telegram com uma sugestão de resposta gerada por IA.

* \[x\] **STORY-09:** Criar a integração com o Bot do Telegram (envio de mensagem HTTP POST simples para a API do Telegram).

* \[x\] **STORY-10:** Criar a integração com a API da Groq (ou Ollama local) para processar o comentário do cliente e retornar um texto de resposta empático.

> **Observação da demo:** nesta etapa a integração da STORY-10 usa respostas simuladas, sem chamadas a APIs de terceiros. A integração real com Groq/Ollama será habilitada posteriormente, mediante configuração segura da credencial e validação do ambiente.

* \[x\] **STORY-11:** Unir os fluxos em segundo plano (*Background Job*): ao salvar uma nota $\le 3$, chama a IA, gera a sugestão na tabela `ai_suggestions` e dispara o alerta no Telegram com o texto pronto.

* \[x\] **STORY-12:** Adicionar *fallback*: se a IA falhar ou estiver sem internet, enviar uma mensagem padrão no Telegram para não travar a aplicação.

## 📊 Sprint 4: Painel do Empresário (Dashboard Admin)

> **Objetivo:** O dono do negócio conseguir se logar, ver métricas, ler feedbacks e baixar o QR Code.

* \[x\] **STORY-13:** Implementar autenticação simples (login e senha para o Tenant).

* \[x\] **STORY-14:** Criar a tela de Onboarding/Configurações (onde o dono insere o link do Google Place e vincula o Telegram).

* \[x\] **STORY-15:** Criar o Dashboard com indicadores rápidos usando **apenas dados próprios** (Total de acessos via `accesses`, Quantidade de 4-5 estrelas redirecionadas e Quantidade de 1-3 estrelas retidas).

* \[x\] **STORY-16:** Criar a caixa de entrada de feedbacks privados com o botão "Copiar sugestão da IA" e o botão **"Responder via WhatsApp"** (link `wa.me` com a sugestão da IA pré-preenchida). Os botões de transição de status ("Marcar como respondido" e "Arquivar") foram entregues na STORY-20.

* \[x\] **STORY-17:** Adicionar a página de geração de QR Code para a empresa imprimir e colocar nas mesas/balcão. Exportação apenas em **PNG** (PDF no pós-MVP).

---


## 🧭 Sprint 5: Refinamento de UI e Operação

* \[x\] **STORY-19:** Criar layout administrativo com sidebar, header e gráfico de acessos dos últimos 30 dias (SVG server-side, sem dependências) — [#24](https://github.com/OsirisMariano/aprova/issues/24) ✔️ em `develop`, entrega na 1.1.0.
* \[x\] **STORY-20:** Implementar transição de status dos feedbacks (Pendente → Respondido → Arquivado) com abas de filtro na caixa de entrada — [#25](https://github.com/OsirisMariano/aprova/issues/25) ✔️ em `develop`, entrega na 1.1.0.
* \[x\] **STORY-21:** Reduzir o gráfico de acessos para 2/3 da largura e adicionar ao lado o card **"Notas 5★ hoje"** (avaliações 5★ do dia corrente no fuso de Brasília + comparação com ontem, independente do filtro de período) — [#40](https://github.com/OsirisMariano/aprova/issues/40) ✔️ em `develop` (PR [#41](https://github.com/OsirisMariano/aprova/pull/41)).

  * Critérios de aceite: conta apenas 5★ da própria unidade/tenant; usa `Time.zone` (America/Sao_Paulo) na virada do dia; mostra 0 sem quebrar o layout; no mobile os blocos empilham; o card não segue o filtro 24h/7d/30d/90d.

* \[x\] **STORY-22:** Dar destaque ao card **"Notas 5★ hoje"**: no mobile aparece antes do gráfico e, no desktop, na coluna da esquerda (gráfico à direita), com número maior e fundo âmbar sutil — [#42](https://github.com/OsirisMariano/aprova/issues/42) ✔️ em `develop` (PR [#43](https://github.com/OsirisMariano/aprova/pull/43)).

  * Critérios de aceite: ordem do DOM é card → gráfico; card estica na altura do gráfico com o selo comparativo no rodapé; sem `order-*` no CSS; nenhuma mudança de query/regra de negócio.

> **Status do sprint:** STORY-19, STORY-20, STORY-21 e STORY-22 concluídas em `develop`.

---

## 🗂️ Sprint 6: Operação da Caixa de Entrada

> **Objetivo:** tornar a caixa de entrada utilizável com volume real de feedbacks, sem aumentar o peso da página nem exigir JavaScript.

* \[x\] **STORY-25:** Paginar a caixa de entrada de feedbacks em **10 itens por página**, com navegação para as próximas 10 e indicação da posição atual — sem gem de paginação e sem migração. ✔️ em `develop` (merge `0e2dd4f`, feat `d349940`), entrega na 1.3.0.

  * **Contexto:** hoje `Admin::FeedbacksController#index` devolve todos os feedbacks do tenant no status selecionado (`order(created_at: :desc)`), e cada item renderiza comentário, sugestão da IA e botões de ação. Com volume alto a página fica pesada e a navegação, impraticável.
  * **Escopo:** página `?status=<status>&page=N` com 10 itens; rodapé de navegação; ajustes de ordenação; preservação da aba e da página nas transições de status.
  * **Critérios de aceite:**
    1. **Tamanho da página** — Dado que existem mais de 10 feedbacks no status selecionado, quando o dono abre a caixa de entrada, então são exibidos no máximo **10** itens e o rodapé informa o intervalo e o total (ex: "Mostrando 1–10 de 47").
    2. **Ordenação estável** — Dado que dois ou mais feedbacks têm o mesmo `created_at`, quando o dono navega entre as páginas, então nenhum item aparece duplicado nem desaparece; a ordenação é `created_at DESC, id DESC`.
    3. **Navegação** — Dado que existe mais de uma página, quando o dono clica em "Próximas", então vê os 10 seguintes; na primeira página "Anterior" fica indisponível e, na última, "Próximas" fica indisponível; o indicador mostra "página N de M".
    4. **Aba preservada** — Dado que o dono está em "Respondidos" na página 2, quando clica em "Próximas", então continua em "Respondidos" na página 3; ao trocar de aba, a paginação volta para a página 1.
    5. **Parâmetro inválido** — Dado `page` ausente, vazio, não numérico, zero, negativo ou além da última página, quando a página é carregada, então o sistema responde `200` com a primeira ou a última página válida, **sem erro e sem lista vazia**.
    6. **Contadores independentes** — Dado que existem 47 pendentes, quando o dono está na página 2, então os selos das abas continuam mostrando **47** (total real do status, não o tamanho da página).
    7. **Transição de status coerente** — Dado que o dono marca o último item da página 3 como respondido, quando a página recarrega, então ele permanece na aba e na página **válida** mais próxima (clamp para a última página existente se a atual esvaziar).
    8. **Estado vazio preservado** — Dado um status sem feedbacks, quando o dono abre a aba, então vê a mensagem "Nenhum feedback nesta aba." e nenhum rodapé de paginação.
    9. **Mobile** — Dado viewport estreito, quando o rodapé é exibido, então ele empilha sem overflow horizontal e os botões mantêm área de toque confortável.
    10. **Sem dependência nova** — paginação server-side (SQLite `LIMIT`/`OFFSET`), sem gem, sem migração, sem JS de cliente; a solução passa nos testes existentes.
  * **Testes esperados:** página com 10 itens; conteúdo da página 2; aba preservada na navegação; `page` inválida e fora do intervalo; clamp após transição de status; contadores iguais ao total.
  * **Fora de escopo:** scroll infinito, busca textual, filtro por unidade ou por nota, alteração da ordenação cronológica e qualquer mudança em `reviews`/`schema.sql`.

> **Status do sprint:** STORY-25 concluída; entregue na 1.3.0.

## 📅 Pós-MVP (v1.1) — Fora dos Sprints 1-4

* \[ \] **STORY-18:** Integrar a **Google Places API**: card "Nota Média Google" no dashboard (Place Details) e coluna `google_place_id` em `outlets` para gerar o link oficial de avaliações automaticamente.

---

## 🗒️ Pós-demo / antes do lançamento real

Itens adiados conscientemente para manter a demo enxuta:

* \[ \] Cadastro próprio do tenant (signup) — na demo o tenant vem do seed.
* \[ \] Pareamento do Telegram via PIN (`telegram_verification_code`) — na demo o `chat_id` vem do seed.
* \[ \] Regenerar sugestão da IA (`ai_suggestions` é 1:1 com `reviews`).
* \[ \] Contagem fiel das métricas: registrar redirecionamento no clique do botão Google e criar o review já na nota 1-3★.
* \[ \] Categoria e logotipo no cadastro do tenant.
* \[ \] LGPD: aviso de privacidade no formulário público e política de retenção (IP e WhatsApp).
* \[ \] Trocar alertas de Telegram por WhatsApp (Evolution API ou Cloud API).

---

## 🎬 Pós-release — Material de demonstração

Itens de comunicação/portfólio, sem impacto no produto. Fazer **depois** que a 1.1.0 estiver em produção, para o material refletir exatamente o que o usuário final vê.

* \[ \] **STORY-23:** Gerar GIFs de demonstração do Aprova com duas visões:
  * **Cliente (mobile, 390×844):** `/r/:slug` → 5 estrelas → tela “Avaliar no Google” (sem clicar, para não sair do app) → 2 estrelas → comentário + WhatsApp → confirmação.
  * **Empresário (desktop, 1280×720):** login → dashboard com o gráfico (alternando períodos) → caixa de entrada (abas de status) → feedback com sugestão da IA e botão “Responder via WhatsApp”.
  * **Ferramentas:** `agent-browser record` (WebM) + `ffmpeg` (paleta otimizada, ~12 fps, alvo < 3 MB por arquivo). Nenhuma dependência nova.
  * **Cuidados:** limpar `reviews` recentes para não bater no rate limit de 15 min, não clicar no link externo do Google e usar banco descartável/seed de demo.
  * **Formato preferido:** dois arquivos (`cliente.gif` e `painel.gif`); alternativa é um GIF único composto.
  * **Publicação:** anexar na issue de release e/ou commit em `doc/demo/` para uso no README.
