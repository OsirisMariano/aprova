# Documento de Requisitos de Produto (PRD)

**Nome do Projeto:** Aprova

**Versão:** 1.0 (MVP)

**Status:** Aprovado para Modelagem

**Objetivo:** Capturar feedbacks em tempo real de estabelecimentos locais, canalizando avaliações positivas (4-5 estrelas) para o Google Meu Negócio e filtrando insatisfações (1-3 estrelas) internamente com auxílio de IA.

## 1. Visão Geral do Produto

O **Aprova** é uma plataforma B2B em modelo SaaS enxuto (micro-SaaS) focada na gestão de reputação local para pequenos e médios negócios (restaurantes, clínicas, oficinas, estúdios). A solução funciona através de um QR Code exposto no estabelecimento que direciona o cliente final para um fluxo seletivo de avaliação.

## 2. Jornada do Cliente Final

A experiência do cliente deve ser **mobile-first**, extremamente rápida e com **zero atrito** (sem exigência de download de app, login ou cadastros extensos).

### 2.1. Fluxo de Navegação

1. **Entrada:** Cliente escaneia o QR Code físico ou acessa a URL curta (ex: `aprova.app/r/nome-do-local`).

2. **Tela Principal de Avaliação (Landing Page):**

   * Exibição da logo, nome do estabelecimento e unidade.

   * Pergunta central: *"Como foi sua experiência hoje?"*.

   * Componente de 5 estrelas interativas.

### 2.2. Ramificação por Nota (Filtro Inteligente)

* **Fluxo Promotor (Notas 4 ou 5 Estrelas):**

  * Exibe mensagem de agradecimento empática (*"Que ótimo! Ficamos muito felizes."*).

  * Apresenta botão em destaque: **"Avaliar no Google"**.

  * Ao clicar, o sistema registra a métrica no backend e abre em nova aba o link direto da página de avaliações do Google Place do negócio.

* **Fluxo Detrator / Retenção Interna (Notas 1, 2 ou 3 Estrelas):**

  * Exibe mensagem de escuta ativa (*"Puxa, lamentamos! Conte-nos o que aconteceu para podermos melhorar."*).

  * Campo de texto multilinha (*textarea*) para descrição do problema (obrigatório, mín. 10 caracteres).

  * Campo opcional: **WhatsApp** para contato de retorno (canal exclusivo de contato com o cliente). O número deve ser normalizado para o formato internacional `55 + DDD + número` (apenas dígitos) antes de gerar o link `wa.me`.

  * Botão de ação: **"Enviar Feedback Privado"**.

### 2.3. Tela de Confirmação

* Exibição de mensagem confirmando o envio diretamente para a gerência/diretoria do local.

## 3. Jornada do Dono do Negócio (Tenant)

O painel administrativo e de notificações deve ser focado em agilidade operacional e resolução rápida de problemas.

### 3.1. Onboarding e Configuração Inicial

* Cadastro simples da conta da empresa (Nome Fantasia, Categoria, Logotipo).

* Inserção da URL direta do perfil do Google Place.

* Conexão rápida com o Telegram Bot (através de um código/PIN de pareamento) para recebimento de alertas.

### 3.2. Central de Materiais (QR Code)

* Gerador automático de QR Code vinculado à empresa.

* Download do arquivo em alta resolução **PNG** (PDF no pós-MVP) contendo modelo pronto de placa de mesa/balcão.

### 3.3. Sistema de Notificação em Tempo Real (Telegram Bot)

* Disparo imediato de alerta no grupo/chat do Telegram do dono para cada nota $\le 3$ recebida:

  * Nota atribuída e data/hora.

  * Texto completo do comentário.

  * Dados de contato do cliente (se informados).

  * **Sugestão de Resposta da IA** (gerada via Groq/Ollama).

  * Link de atalho para o painel.

### 3.4. Dashboard Administrativo

* **Métricas Principais:**

  * Total de escaneamentos/acessos.

  * Quantidade de redirecionamentos ao Google (4-5 estrelas).

  * Quantidade de reclamações privadas retidas (1-3 estrelas).

  * **Notas 5★ hoje**: quantidade de avaliações com nota máxima recebidas no dia corrente (fuso `America/Sao_Paulo`), com comparação em relação a ontem. É o **primeiro bloco do dashboard**: no mobile aparece acima do gráfico e, no desktop, na coluna da esquerda. Não acompanha o filtro de período (24h/7d/30d/90d) do gráfico.

* **Caixa de Entrada de Feedbacks:**

  * Listagem cronológica dos feedbacks privados com status (*Pendente*, *Respondido*, *Arquivado*).
  * **Paginação de 10 feedbacks por página**, preservando a aba de status selecionada ao navegar. O rodapé informa o intervalo exibido e o total (ex.: *"Mostrando 1–10 de 47"*) e oferece navegação para a página anterior e para a próxima. A ordenação é cronológica decrescente e **estável**: nenhum feedback se repete nem desaparece ao trocar de página.
  * Os selos das abas exibem o **total real** de cada status, independentemente da página atual.
  * Um valor de página inválido ou fora do intervalo resolve para a primeira ou para a última página válida, sem erro e sem lista vazia.
  * Abas de filtro por status (*Pendentes*, *Respondidos*, *Arquivados*) na caixa de entrada. Ao trocar de aba, a paginação retorna à primeira página.
  * Botões de ação **"Marcar como respondido"** e **"Arquivar"** para transição de status a partir de pendentes.
  * Botão para regerar ou copiar a sugestão de resposta criada pela IA.
  * Botão **"Responder via WhatsApp"**: abre uma conversa com o cliente (link `wa.me` com o número informado) com a sugestão da IA já pré-preenchida no texto da mensagem.

## 4. Regras de Negócio e Limites de Sistema

### 4.1. Regras de Negócio

1. **Lógica Rígida de Direcionamento:**

   * Nota $\ge 4$: Obrigatoriamente direciona para a ação do Google.

   * Nota $\le 3$: Obrigatoriamente direciona para o formulário privado interno.

2. **Opcionalidade de Identificação:** O cliente final pode enviar uma reclamação anonimamente. Contudo, o campo de contato é sugerido para viabilizar a retratação.

3. **Isolamento de Dados (Multi-tenancy):** Cada empresa/tenant acessa estritamente suas próprias métricas, configurações e histórico de mensagens.

### 4.2. Limites de Proteção e Segurança (Anti-Abuso)

1. **Rate Limiting por IP:** Máximo de 1 envio por IP a cada 15 minutos por estabelecimento para evitar spam/flooding de feedbacks maliciosos. A verificação de envio é feita por consulta na tabela **`reviews`** (`ip_address` + `created_at` + `outlet_id`). A tabela **`accesses`** serve exclusivamente para a métrica de escaneamentos (registro gravado a cada visita à rota pública, contendo `ip_address` + `created_at` + `outlet_id`).

2. **Resiliência da IA (Fallback System):** Caso a API de Inteligência Artificial (Groq/Ollama) apresente timeout ou erro, o sistema envia uma mensagem padronizada no Telegram sem interromper a gravação do feedback.

3. **Tamanho do Comentário:** Limite estrito de no máximo 1.000 caracteres por avaliação interna.

4. **Isolamento de Terceiros (degradação graciosa):** Toda integração externa (Telegram, Groq) deve falhar de forma silenciosa e não bloquear o fluxo principal de avaliação. Se uma chave não estiver configurada, o recurso correspondente fica simplesmente inativo, sem quebrar o restante do sistema.

## 5. Mapeamento da Stack Tecnológica (Custo \$0 Inicial)

Decisão fechada para o MVP:

* **Framework:** Ruby on Rails 8.
* **Ambiente:** Docker + docker-compose.yml (desenvolvimento e produção).
* **Banco de Dados:** SQLite.
* **Frontend:** Tailwind CSS (views nativas do Rails, sem SPA).
* **Camada de IA:** Groq API (Llama 3) com fallback para mensagem padrão.
* **Notificações:** Telegram Bot API.
* **Contato com o cliente:** WhatsApp (links `wa.me` — zero configuração).
* **Hospedagem:** Render, Fly.io ou Vercel (definir na fase de deploy).

> **Fora do escopo do MVP:** Google Places API (ver §6).

## 6. Trilha Pós-MVP (v1.1)

Itens adiados intencionalmente para manter o MVP enxuto e sem configurações complexas (conta de billing, chaves de API de terceiros):

1. **Google Places API:**
   * Card **"Nota Média Google"** no dashboard (espelhar nota e nº de avaliações do negócio).
   * Armazenamento do `google_place_id` na tabela `outlets` para gerar o link oficial de avaliações automaticamente.
2. **Geração de placa em PDF** com melhor acabamento gráfico.
3. **Multi-usuário por tenant** (vários colaboradores com permissões).

> Enquanto isso, o dono do negócio visualiza sua nota média diretamente no Google Meu Negócio; o card correspondente aparece no protótipo com o selo **"⏳ Em breve"**.
