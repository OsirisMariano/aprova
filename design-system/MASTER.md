# Aprova — Design System (MASTER)

**Versão:** 1.0
**Última atualização:** 2026-11-06
**Status:** fonte de verdade visual do produto
**Produto:** micro-SaaS B2B de gestão de reputação local (QR Code → avaliação → Google ou feedback privado)

> Este arquivo é a referência para qualquer tela do Aprova. Overrides de página,
> quando existirem, devem ficar em `design-system/pages/<pagina>.md` e prevalecer
> apenas sobre o escopo daquela página.

---

## 1. Princípios

1. **Zero atrito no mobile.** O cliente final chega por QR Code, muitas vezes em
   pé, com pressa e em rede instável. A primeira tela deve ser compreendida em
   menos de 3 segundos.
2. **Uma decisão por tela.** A avaliação pede uma única ação: escolher de 1 a 5
   estrelas. O restante (Google ou formulário) aparece depois.
3. **Sobriedade no painel, acolhimento no público.** O tenant precisa de
   densidade, previsibilidade e leitura rápida. O cliente final precisa de
   espaço, tipografia generosa e ausência de jargão.
4. **Confiança discreta.** Nada de efeitos chamativos, gradientes agressivos ou
   excesso de cores. A marca aparece no detalhe: tipografia, ritmo, contraste.
5. **Acessibilidade não é opcional.** WCAG AA, foco visível, alvos de toque e
   respeito a `prefers-reduced-motion` fazem parte da definição de pronto.

### Direção visual

**Clean SaaS + Modern Minimalist / Swiss Style**, com grid disciplinado,
bastante respiro, cartões brancos sobre fundo neutro levemente tingido,
tipografia como principal elemento de hierarquia e cor usada de forma semântica
(azul = ação/confiança, verde = promotor, âmbar = escuta ativa).

**Evitar:** glassmorphism, neumorfismo, sombras pesadas, gradientes saturados,
emojis como ícones, ícones sem rótulo, textos em caixa alta além de kickers,
bordas duras pretas, animações coreografadas.

---

## 2. Cores

### 2.1 Tokens semânticos

| Token | Hex | Uso |
|---|---|---|
| `--color-brand-50` | `#eef2ff` | fundo de destaque suave, ícones de apoio |
| `--color-brand-100` | `#e0e7ff` | chips e estados selecionados discretos |
| `--color-brand-500` | `#6366f1` | hover de botões primários |
| `--color-brand-600` | `#4f46e5` | **ação primária**, links, foco |
| `--color-brand-700` | `#4338ca` | pressed / texto sobre fundo claro |
| `--color-brand-900` | `#312e81` | títulos de marca em superfícies claras |
| `--color-promoter-50` | `#ecfdf5` | fundo do estado promotor |
| `--color-promoter-100` | `#d1fae5` | ícones e badges promotores |
| `--color-promoter-600` | `#059669` | **acento promotor** (ícones, bordas, destaques) |
| `--color-promoter-700` | `#047857` | **superfície de CTA promotor com texto branco** |
| `--color-promoter-800` | `#065f46` | texto sobre fundo verde claro |
| `--color-detractor-50` | `#fffbeb` | fundo do estado detrator |
| `--color-detractor-100` | `#fef3c7` | badges de escuta ativa |
| `--color-detractor-500` | `#f59e0b` | **acento detrator / superfície do CTA** |
| `--color-detractor-700` | `#b45309` | texto/ícone sobre fundo âmbar claro |
| `--color-detractor-950` | `#451a03` | **texto sobre CTA âmbar** |
| `--color-slate-50` | `#f8fafc` | fundo geral |
| `--color-slate-200` | `#e2e8f0` | bordas |
| `--color-slate-500` | `#64748b` | texto secundário |
| `--color-slate-900` | `#0f172a` | texto principal |
| `--color-danger-50` | `#fef2f2` | fundo de erro |
| `--color-danger-700` | `#b91c1c` | texto de erro |

> Os tokens `brand`, `promoter`, `detractor` e `danger` são aliases semânticos
> declarados em `app/assets/tailwind/application.css`. As escalas nativas do
> Tailwind (`indigo`, `emerald`, `amber`, `slate`) continuam disponíveis para o
> painel administrativo existente.

### 2.2 Regras de contraste (WCAG AA — 4.5:1 para texto normal)

| Combinação | Contraste | Veredito |
|---|---|---|
| branco sobre `brand-600` `#4f46e5` | 6.3:1 | ✅ AA |
| branco sobre `promoter-700` `#047857` | 5.5:1 | ✅ AA |
| `detractor-950` sobre `detractor-500` | 7.0:1 | ✅ AA |
| `slate-500` sobre branco | 4.8:1 | ✅ AA |
| branco sobre `promoter-600` `#059669` | 3.8:1 | ❌ apenas texto grande |
| branco sobre `detractor-500` | 2.1:1 | ❌ proibido |
| `slate-400` sobre branco | 2.9:1 | ❌ apenas decorativo/ícone |

**Consequências práticas**

- CTA promotor usa `emerald-700` como superfície quando o texto é branco.
- CTA detrator usa `amber-500` como superfície com texto `amber-950`.
- `slate-400` nunca carrega informação textual essencial.
- Nunca comunicar estado apenas por cor: sempre acompanhar de ícone e/ou texto.

### 2.3 Semântica de estado

| Estado | Cor | Componente |
|---|---|---|
| Ação / confiança | `brand-600` | botão primário, links, foco |
| Promotor (4–5★) | `promoter-600/700` | CTA “Avaliar no Google”, selo positivo |
| Detrator (1–3★) | `detractor-500` | CTA de escuta, badge de nota |
| Sucesso | `promoter-700` | confirmação, toasts |
| Erro | `danger-700` | validação, alertas |
| Neutro | `slate-*` | texto, bordas, superfícies |

---

## 3. Tipografia

### 3.1 Famílias

| Papel | Família | Pesos | Fallback |
|---|---|---|---|
| Display / títulos | **Plus Jakarta Sans** | 500, 600, 700, 800 | `Inter, ui-sans-serif, system-ui, sans-serif` |
| Corpo / UI | **Inter** | 400, 500, 600 | `ui-sans-serif, system-ui, -apple-system, "Segoe UI", sans-serif` |

Carregamento via Google Fonts com `display=swap`, `preconnect` para
`fonts.googleapis.com` e `fonts.gstatic.com` (crossorigin). Sem bibliotecas de
fonte locais no MVP.

### 3.2 Escala

| Token | Tamanho / linha | Uso |
|---|---|---|
| `text-xs` | 12 / 16 | kicker, rodapé, metadados |
| `text-sm` | 14 / 20 | corpo secundário, hints, labels |
| `text-base` | 16 / 24 | corpo padrão, botões |
| `text-lg` | 18 / 28 | subtítulos de card |
| `text-xl` | 20 / 28 | título do estabelecimento |
| `text-2xl` | 24 / 32 | pergunta central no desktop |
| `text-3xl` | 30 / 36 | títulos de página no painel |

**Regras**

- Títulos usam `font-display` com `tracking-tight`.
- Corpo usa `font-sans`; nunca cair abaixo de 14px em texto informativo.
- Kicker: 11px, `uppercase`, `tracking-[0.18em]`, `font-semibold`, `slate-500`.
- Linha de leitura do público: máximo ~34 caracteres por linha no card mobile.

---

## 4. Espaçamento, raios e sombras

### 4.1 Espaçamento (base 4px)

| Token | Valor | Uso |
|---|---|---|
| `space-1` | 4px | ajustes ópticos |
| `space-2` | 8px | gap entre estrelas, ícones |
| `space-3` | 12px | gap interno de chips |
| `space-4` | 16px | padding lateral mobile |
| `space-6` | 24px | padding do card |
| `space-8` | 32px | padding do card em `sm+` |
| `space-12` | 48px | separação entre blocos |

### 4.2 Raios

| Token | Valor | Uso |
|---|---|---|
| `rounded-lg` | 8px | inputs, botões do painel |
| `rounded-xl` | 12px | alertas, botões secundários |
| `rounded-2xl` | 16px | CTA, estrelas, logo |
| `rounded-3xl` | 24px | card público |
| `rounded-full` | — | badges, avatares circulares |

### 4.3 Sombras

| Token | Uso |
|---|---|
| `shadow-sm` | cards do painel, inputs |
| `shadow-xl shadow-slate-900/5` | card público em destaque |
| Nenhuma sombra colorida | manter sobriedade |

---

## 5. Layout e responsividade

### 5.1 Fluxo público (mobile-first)

- Container: `max-width: 28rem` (448px), centralizado.
- Padding da página: 12px mobile, 24px `sm+`; padding vertical mínimo 24px.
- Card: `rounded-3xl`, borda `slate-200`, fundo branco, padding 20px / 32px.
- Logo: caixa fixa **80×80px** com `object-cover` e `width`/`height`
  explícitos — evita CLS.
- Estrelas: 5 alvos de **44×44px** (48×48px a partir de 380px), gap **8px**,
  ícone 32–36px.
- CTA: largura total, altura mínima **48px**.
- Rodapé “Powered by Aprova” a 24px do card.

### 5.2 Breakpoints

| Breakpoint | Largura | Uso |
|---|---|---|
| base | 0–639px | smartphone — caso principal do fluxo público |
| `sm` | ≥640px | tablet / card com mais respiro |
| `md` | ≥768px | formulário em duas colunas (pós-MVP) |
| `lg` | ≥1024px | painel com sidebar fixa |
| `xl` | ≥1280px | painel com conteúdo mais largo |

O fluxo público **não** deve crescer além de 448px, mesmo em desktop.

### 5.3 Área segura

- Respeitar `env(safe-area-inset-*)` quando houver barra fixa no rodapé
  (pós-MVP).
- Evitar conteúdo essencial nos primeiros/últimos 16px em telas com notch.

---

## 6. Movimento

- Duração padrão: **150–250ms**.
- Easing: `ease-out` para entrada, `ease-in` para saída.
- Interações permitidas: hover de cor, `active:scale-[0.98]`, fade de estado.
- Proibido: parallax, scroll reveal no fluxo público, animações em loop.
- `@media (prefers-reduced-motion: reduce)` remove transições não essenciais.
- Nenhuma informação depende de animação.

---

## 7. Acessibilidade

### 7.1 Requisitos obrigatórios

- Contraste mínimo **4.5:1** para texto normal e **3:1** para texto grande/ícones
  informativos.
- Foco visível em todos os elementos interativos (`outline` de 2px, offset 2px).
- Alvos de toque com **no mínimo 44×44px**; adotamos **44×44px em telas até
  379px** e **48×48px a partir de 380px** no fluxo público.
- Espaçamento mínimo de **8px** entre alvos adjacentes.
- Estrelas implementadas como `fieldset` + `legend` + `input[type=radio]`
  nativos, navegáveis por teclado e leitores de tela.
- Mensagens de erro com `role="alert"` e associação ao campo.
- Ícones decorativos com `aria-hidden="true"`; ícones funcionais com rótulo
  textual visível ou `aria-label`.
- Nunca usar emoji como ícone de ação.
- `lang="pt-BR"` no documento.

### 7.2 Prevenção de CLS

- Logo com dimensões fixas e `width`/`height` no HTML.
- Reservar altura para a área de hint das estrelas (`min-height: 72px`).
- Fontes com `display=swap` + fallback métrico próximo.
- Evitar inserir banners acima do conteúdo após o primeiro paint.
- Alertas de flash têm espaço reservado no topo do card.

---

## 8. Componentes

### 8.1 Botão primário (`.review-cta`)

| Propriedade | Valor |
|---|---|
| Altura mínima | 48px |
| Padding | 14px 20px |
| Raio | 16px |
| Tipografia | 16px / 600 |
| Fundo | `brand-600` |
| Texto | branco |
| Hover | `brand-500`, leve elevação |
| Active | `scale(0.99)` |
| Foco | outline 2px `slate-900`, offset 2px |

Variações por estado (via `[data-rating-state]` no `<form>`):

- `promoter`: fundo `promoter-700`, texto branco, ícone Google.
- `detractor`: fundo `detractor-500`, texto `detractor-950`, ícone de conversa.

### 8.2 Estrelas (`.rating-star`)

- Estrutura: `div.rating-group` com `label` envolvendo
  `input[type=radio].sr-only` + `svg` + texto `sr-only`, na ordem 1 → 5.
- Estado vazio: contorno `slate-500` com `fill: none`.
- Hover/seleção: `amber-600` preenchido, cobrindo a estrela tocada e as
  anteriores via `:has(~ ...)`.
- Tamanho do alvo: 44×44px (48×48px a partir de 380px); ícone 32–36px.
- Foco: outline no label via `:has(input:focus-visible)`.
- Sem dependência de JavaScript para marcar a nota.

### 8.3 Campo de texto

- Altura mínima 44px (input) / 112px (textarea).
- Borda `slate-500`, raio 12px, padding 12–14px.
- Placeholder `slate-500`.
- Foco: borda `brand-600` + ring 2px `brand-600/30`.
- Erro: mensagem abaixo com `role="alert"` e associação via
  `aria-describedby`.
- Ajuda do campo em `text-xs slate-500` (ex.: “De 10 a 1.000 caracteres”).

### 8.4 Card

- Fundo branco, borda `slate-200/80`, raio 24px.
- Sombra suave apenas no card público.
- Título com `font-display`, corpo com `font-sans`.
- Nunca aninhar mais de dois níveis de card.

### 8.5 Badge / chip

- Altura 24–28px, `rounded-full`, `text-xs font-semibold`.
- Promotor: `promoter-100` / `promoter-800`.
- Detrator: `detractor-100` / `detractor-800`.
- Neutro: `slate-100` / `slate-700`.

### 8.6 Alerta

- Erro: fundo `danger-50`, borda `danger-200`, texto `danger-700`,
  `role="alert"`.
- Sucesso: fundo `promoter-50`, borda `promoter-200`, texto `promoter-800`.
- Ícone à esquerda, 20px, `aria-hidden`.

### 8.7 Input com ação (olho da senha)

- Estrutura: `div.relative` com `.form-input.pr-12` e um `button.input-action`
  absoluto à direita.
- Botão `type="button"`, alvo de 44×44px, `aria-label` dinâmico
  (“Mostrar senha” / “Ocultar senha”) e `aria-pressed`.
- Progressive enhancement: começa com `hidden` e o Stimulus libera ao conectar.
- Alterna `type` entre `password` e `text`; os ícones (olho / olho cortado)
  também usam `hidden`.
- Nunca submete o formulário nem altera o valor digitado.

---

## 9. Páginas

### 9.1 `/r/:slug` — Avaliação pública (primeira tela)

**Objetivo:** o cliente escolhe uma nota com o mínimo de fricção.

Ordem visual:

1. Logo + nome do tenant (kicker) + nome da unidade (`h1`).
2. Pergunta central em `font-display` (“Como foi sua experiência hoje?”).
3. Microcopy de tempo (“Sua opinião leva menos de 1 minuto.”).
4. Cinco estrelas interativas (radio group acessível).
5. Hint dinâmico por estado (`aria-live="polite"`).
6. CTA único que muda de rótulo/cor conforme a nota.
7. Microcopy de privacidade.
8. Rodapé “Powered by Aprova”.

**Regras de negócio preservadas**

- Nota ≥ 4 → o servidor grava `redirected_google` e redireciona para
  `google_place_url`.
- Nota ≤ 3 → o servidor renderiza o formulário privado.
- O front-end apenas envia `rating`; a decisão continua no backend.

**Não fazer**

- Pedir comentário antes da nota.
- Exibir dois botões concorrentes.
- Esconder o CTA até o JavaScript carregar.
- Usar modal, pop-up ou download de app.

### 9.2 `/r/:slug/feedback` — Feedback privado

- Cabeçalho com badge da nota (`detractor-100` / `detractor-800`).
- Título empático, sem culpar o cliente.
- Comentário obrigatório (10–1.000 caracteres), nome e WhatsApp opcionais.
- CTA “Enviar Feedback Privado” em `brand-600`.
- Rodapé com aviso de privacidade (LGPD no pós-MVP).

### 9.3 `/r/:slug/thank-you` — Confirmação

- Ícone de check em `promoter-100/700`.
- Título direto (“Obrigado pelo seu feedback!”).
- Texto confirmando envio à gerência.
- Sem CTA secundário para evitar novo envio.

### 9.4 Painel administrativo

- Sidebar 288px (`lg`), header 64px, conteúdo em `slate-50`.
- Ações primárias em `brand-600`; sucesso em `promoter-700`.
- Tabelas/listas com bordas `slate-200`, cabeçalhos `slate-500`.
- Gráficos em `brand-600` com grade `slate-200`.
- Manter uma única `<main>` e um único `<h1>` por página.

### 9.5 `/login` — Acesso do tenant

- Card centralizado `max-w-sm` (`.auth-card`) sobre `.auth-page`, com o mesmo
  gradiente radial suave do fluxo público.
- Marca: bloco `brand-600` de 56×56px com o escudo/check
  (`shared/_brand_mark`), “Aprova” logo abaixo em `font-display` e a frase
  “Entre com seu e-mail e senha fornecidos pelo administrador.”
- E-mail e senha sempre vazios; os exemplos ficam apenas como placeholder
  (`seu@email.com`, `••••••`).
- Senha com olho de visibilidade (ver 8.7).
- CTA “Entrar” em `brand-600`, largura total, altura mínima 48px.
- Abaixo do CTA: “Esqueceu a senha? Solicite uma nova ao administrador.” —
  texto simples, sem link, pois não há autoatendimento no MVP.
- Erro de credenciais em `danger-50/200/700` com `role="alert"` e texto
  direto, sem ícone.
- Inputs em 16px no mobile (`text-base sm:text-sm`) para evitar o auto-zoom
  do iOS ao focar o campo.

---

## 10. Conteúdo e tom de voz

- **Público:** acolhedor, direto, sem jargão. “Como foi sua experiência hoje?”,
  “Conte-nos o que aconteceu”, “Obrigado pelo seu feedback!”.
- **Painel:** objetivo e orientado a ação. “Marcar como respondido”,
  “Responder via WhatsApp”, “Abrir no Google”.
- **Erros:** dizer o que aconteceu e como resolver, sem culpar.
- Usar “você”; evitar “senhor(a)” e excesso de exclamações.
- Não prometer prazo de resposta que o produto não controla.

---

## 11. Checklist de entrega de UI

- [ ] Contraste AA verificado nos textos e CTAs.
- [ ] Alvos de toque ≥44×44px (48px no público).
- [ ] Foco visível e ordem de tabulação lógica.
- [ ] Layout validado em 390px, 768px e 1440px.
- [ ] Nenhum CLS perceptível no carregamento (logo e hints reservados).
- [ ] `prefers-reduced-motion` respeitado.
- [ ] Estados de erro, vazio, carregando e sucesso definidos.
- [ ] Nenhum emoji usado como ícone.
- [ ] Textos revisados em português.
- [ ] Regras de negócio do PRD preservadas.

---

## 12. Mapa de implementação

| Arquivo | Responsabilidade |
|---|---|
| `app/assets/tailwind/application.css` | tokens `@theme` + classes de componente |
| `app/views/layouts/application.html.erb` | fontes e `lang` do fluxo público |
| `app/views/layouts/admin.html.erb` | fontes do painel |
| `app/views/public_reviews/show.html.erb` | primeira tela de avaliação |
| `app/views/public_reviews/feedback.html.erb` | formulário privado |
| `app/views/public_reviews/thank_you.html.erb` | confirmação |
| `app/views/admin/sessions/new.html.erb` | login do tenant |
| `app/views/shared/_brand_mark.html.erb` | marca reutilizável (escudo/check) |
| `app/javascript/controllers/rating_controller.js` | estado do CTA e validação |
| `app/javascript/controllers/password_visibility_controller.js` | mostrar/ocultar senha |
| `test/controllers/public_reviews_controller_test.rb` | cobertura das regras da tela |
| `test/controllers/admin/sessions_controller_test.rb` | cobertura da tela de login |
