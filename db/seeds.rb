# SEED-01: Dados mínimos de demonstração (idempotente)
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

if outlet.accesses.none?
  12.times do |i|
    outlet.accesses.create!(
      ip_address: "192.168.1.#{10 + i}",
      user_agent: "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
      created_at: (12 - i).hours.ago
    )
  end
end

if outlet.reviews.none?
  # Avaliações promotoras (4-5 estrelas -> redirecionadas ao Google)
  [ 5, 5, 4, 5, 4 ].each_with_index do |rating, idx|
    outlet.reviews.create!(
      rating: rating,
      action_taken: "redirected_google",
      status: "replied",
      ip_address: "192.168.1.#{20 + idx}",
      created_at: (10 - idx).hours.ago
    )
  end

  # Avaliações detratoras (1-3 estrelas -> retidas internamente com sugestão de IA)
  detractor_samples = [
    {
      rating: 2,
      comment: "A pizza chegou fria na mesa e demorou quase 50 minutos para ser servida.",
      customer_name: "Carlos Eduardo",
      customer_contact: "5511998765432",
      ip_address: "192.168.1.50",
      created_at: 3.hours.ago,
      suggestion: "Olá Carlos! Lamentamos muito pela demora e pela temperatura da sua pizza. Esse não é o padrão da Bella Napoli. Gostaria de conversar com você para compensarmos essa experiência na sua próxima visita.",
      sentiment: "frustrado"
    },
    {
      rating: 3,
      comment: "O sabor da pizza é ótimo, mas o atendimento estava bastante confuso hoje.",
      customer_name: "Mariana Silva",
      customer_contact: "5511987654321",
      ip_address: "192.168.1.51",
      created_at: 2.hours.ago,
      suggestion: "Olá Mariana! Obrigado pelo elogio à nossa pizza e por nos alertar sobre o atendimento. Já alinhamos com a equipe de salão para melhorar a agilidade. Esperamos recebê-la novamente em breve!",
      sentiment: "neutro_negativo"
    },
    {
      rating: 1,
      comment: "Pedimos uma opção sem cebola por alergia e veio com cebola. Muito perigoso.",
      customer_name: nil,
      customer_contact: nil,
      ip_address: "192.168.1.52",
      created_at: 1.hour.ago,
      suggestion: "Sentimos muitíssimo por essa falha grave no seu pedido. Segurança alimentar é prioridade para nós e já reforçamos o protocolo de conferência na cozinha para que isso jamais se repita.",
      sentiment: "critico"
    }
  ]

  detractor_samples.each do |sample|
    review = outlet.reviews.create!(
      rating: sample[:rating],
      action_taken: "internal_feedback",
      comment: sample[:comment],
      customer_name: sample[:customer_name],
      customer_contact: sample[:customer_contact],
      status: "pending",
      ip_address: sample[:ip_address],
      created_at: sample[:created_at]
    )

    review.create_ai_suggestion!(
      suggested_text: sample[:suggestion],
      sentiment_detected: sample[:sentiment],
      tokens_used: 85,
      model_used: "llama3-8b-8192"
    )
  end
end
