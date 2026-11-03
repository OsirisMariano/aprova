# SEED-01/SEED-02: Dados mínimos de demonstração (idempotente)
# Execução: bin/rails db:seed

tenant = Tenant.find_or_initialize_by(email: "demo@aprova.app")
tenant.assign_attributes(
  name: "Pizzaria Bella Napoli",
  password: "password123",
  password_confirmation: "password123",
  status: "active"
)
tenant.save!

settings = TenantSetting.find_or_initialize_by(tenant: tenant)
settings.assign_attributes(
  telegram_chat_id: ENV.fetch("DEMO_TELEGRAM_CHAT_ID", "123456789"),
  telegram_verification_code: "APROVA",
  auto_ai_response: true
)
settings.save!

outlet = Outlet.find_or_initialize_by(slug: "pizzaria-bella-napoli")
outlet.assign_attributes(
  tenant: tenant,
  name: "Pizzaria Bella Napoli - Unidade Centro",
  google_place_url: "https://search.google.com/local/writereview?placeid=ChIJN1t_tDeuEmsRUsoyG83frY4",
  logo_url: "https://ui-avatars.com/api/?name=Bella+Napoli&background=ef4444&color=fff&size=128"
)
outlet.save!

DEMO_META_AVALIACOES = 300
reviews_count = outlet.reviews.count

if reviews_count < DEMO_META_AVALIACOES
  faltam = DEMO_META_AVALIACOES - reviews_count

  # Preserva avaliacoes manuais existentes (quando vieram do seed original)
  promotora_count = 0
  detratora_count = 0

  # Gera acessos até ~700 para fechar o funil visualmente
  current_accesses = outlet.accesses.count
  target_accesses = 700
  if current_accesses < target_accesses
    base_ip = 10
    (target_accesses - current_accesses).times do |i|
      idx = current_accesses + i
      outlet.accesses.create!(
        ip_address: "192.168.10.#{(base_ip + idx) % 250 + 1}",
        user_agent: "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
        created_at: rand(1..90).days.ago.change(hour: rand(11..22), min: rand(0..59))
      )
    end
  end

  # Monta bloco de promotoras 4-5 estrelas
  ratings_promotoras = []
  # Mantém proporção: 150 x 5★ + 100 x 4★
  faltam_promotoras = [faltam, 250].min
  # Se já existirem promotoras, ajusta para completar até meta
  ratings_promotoras.concat(Array.new(150) { 5 })
  ratings_promotoras.concat(Array.new(100) { 4 })
  ratings_promotoras = ratings_promotoras.sample(faltam_promotoras)

  ratings_promotoras.each_with_index do |rating, idx|
    outlet.reviews.create!(
      rating: rating,
      action_taken: "redirected_google",
      status: "replied",
      ip_address: "10.0.#{rand(1..50)}.#{rand(10..250)}",
      created_at: rand(1..90).days.ago.change(hour: rand(11..23), min: rand(0..59))
    )
    promotora_count += 1
  end

  # Detratoras 1-3 estrelas
  detrator_templates = [
    { rating: 1, comment: "A pizza chegou fria e muito tarde. Fiquei extremamente insatisfeito com o prazo de entrega.", suggestion: "Sentimos muitíssimo pela demora e pela pizza fria. Esse não é o nosso padrão. Vamos entrar em contato para compensar essa experiência.", sentiment: "critico" },
    { rating: 1, comment: "Pedimos sem cebola por alergia e veio com cebola. Isso é muito perigoso e inaceitável.", suggestion: "Pedimos desculpas pelo erro grave. Segurança alimentar é nossa prioridade. Já reforçamos com a cozinha para que isso nunca mais aconteça.", sentiment: "critico" },
    { rating: 2, comment: "Demorou quase uma hora para chegar. Quando chegou, estava morna e faltava parte do pedido.", suggestion: "Lamentamos muito pela demora e pela confusão no pedido. Vamos verificar com a equipe e entramos em contato para resolver.", sentiment: "frustrado" },
    { rating: 2, comment: "O sabor não estava igual às outras vezes. Ficou bem abaixo do que esperávamos.", suggestion: "Obrigado por nos alertar. Vamos repassar seu feedback para a cozinha e melhorar esse ponto. Esperamos uma nova chance.", sentiment: "frustrado" },
    { rating: 2, comment: "Atendimento demorado e pouco simpático. Esperava muito mais da Pizzaria Bella Napoli.", suggestion: "Pedimos sinceras desculpas pelo atendimento. Já conversamos com a equipe para reverter esse comportamento.", sentiment: "frustrado" },
    { rating: 3, comment: "Pizza boa, mas a entrega atrasou bastante. Com um pouco mais de agilidade ficaria perfeito.", suggestion: "Obrigado pelo elogio. Vamos trabalhar para melhorar os prazos de entrega sem perder a qualidade.", sentiment: "neutro_negativo" },
    { rating: 3, comment: "Gostamos da pizza, mas faltou atenção no pedido. Veio sem um dos itens que solicitamos.", suggestion: "Pedimos desculpas pela falha. Vamos corrigir e garantir mais atenção nas conferências.", sentiment: "neutro_negativo" },
    { rating: 3, comment: "Massa estava boa, mas o recheio veio em pouca quantidade comparado ao preço.", suggestion: "Obrigado pelo feedback. Vamos revisar as porções para manter o equilíbrio entre qualidade e preço.", sentiment: "neutro_negativo" }
  ]

  faltam_detratoras = [faltam - promotora_count, 50].min
  detratora_distribution = []
  detratora_distribution.concat(Array.new(20) { 1 })
  detratora_distribution.concat(Array.new(15) { 2 })
  detratora_distribution.concat(Array.new(15) { 3 })
  detratora_distribution = detratora_distribution.sample(faltam_detratoras)

  # Status: 20 pending / 20 replied / 10 archived
  statuses_pool = []
  statuses_pool.concat(Array.new(20) { "pending" })
  statuses_pool.concat(Array.new(20) { "replied" })
  statuses_pool.concat(Array.new(10) { "archived" })
  statuses_pool = statuses_pool.sample(faltam_detratoras)

  detratora_distribution.each_with_index do |rating, idx|
    tpl = detrator_templates.select { |t| t[:rating] == rating }.sample || detrator_templates.sample
    review = outlet.reviews.create!(
      rating: rating,
      action_taken: "internal_feedback",
      comment: tpl[:comment],
      customer_name: [nil, "Cliente #{rand(1000..9999)}"].sample,
      customer_contact: [nil, "55119#{rand(10000000..99999999)}"].sample,
      status: statuses_pool[idx],
      ip_address: "172.16.#{rand(1..30)}.#{rand(10..250)}",
      created_at: rand(1..90).days.ago.change(hour: rand(18..23), min: rand(0..59))
    )

    review.create_ai_suggestion!(
      suggested_text: tpl[:suggestion],
      sentiment_detected: tpl[:sentiment],
      tokens_used: rand(70..95),
      model_used: "llama3-8b-8192"
    )
    detratora_count += 1
  end
end

puts "Aprova seed concluído:"
puts "  Tenant: #{tenant.email} (#{tenant.name})"
puts "  Outlet: #{outlet.name} (/r/#{outlet.slug})"
puts "  Reviews: #{outlet.reviews.count} (google: #{outlet.reviews.redirected_google.count} | interno: #{outlet.reviews.internal_feedback.count})"
puts "  Pendentes na caixa: #{outlet.reviews.internal_feedback.pending.count}"
puts "  Accesses: #{outlet.accesses.count}"
