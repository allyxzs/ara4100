# ARA 4100 · Planner · Dogs
# Crystal core for the local-first trilingual pet care agent.
# The web interface in index.html mirrors this logic in the browser;
# this module is the tested, language-primary implementation.
module Ara4100
  VERSION = "1.0.0"
  NUMBER = 4100
  THEME = {"en" => "Dogs", "pt" => "Cachorros", "es" => "Perros"}
  ROLE = {"en" => "Planner", "pt" => "Planejador", "es" => "Planificador"}
  EMOJI = "🐶"
  IDEAS = [
      {"en" => "Morning walk", "pt" => "Passeio da manhã", "es" => "Paseo de la mañana"},
      {"en" => "Training session", "pt" => "Treino de comandos", "es" => "Sesión de entrenamiento"},
      {"en" => "Play and enrichment", "pt" => "Brincadeira e enriquecimento", "es" => "Juego y enriquecimiento"},
      {"en" => "Grooming check", "pt" => "Conferir pelagem e unhas", "es" => "Revisar pelaje y uñas"}
  ]
  LABELS = {
    "en" => {"total" => "Total", "confirmed" => "confirmed", "guests" => "Guests", "moments" => "Moments"},
    "pt" => {"total" => "Total", "confirmed" => "confirmados", "guests" => "Convidados", "moments" => "Momentos"},
    "es" => {"total" => "Total", "confirmed" => "confirmados", "guests" => "Invitados", "moments" => "Momentos"},
  }

  struct Task
    getter title : String
    property done : Bool
    def initialize(@title : String, @done : Bool = false); end
  end

  struct Guest
    getter name : String
    getter table : Int32
    property confirmed : Bool
    def initialize(@name : String, @table : Int32 = 1, @confirmed : Bool = false); end
  end

  struct Moment
    getter time : String
    getter note : String
    def initialize(@time : String, @note : String); end
  end

  # Days between today and the pet care date (negative when past).
  def self.countdown_days(today : Time, care_date : Time) : Int32
    ((care_date - today).total_days).ceil.to_i
  end

  def self.budget_total(amounts : Array(Float64)) : Float64
    amounts.sum.round(2)
  end

  def self.tasks_done(tasks : Array(Task)) : Int32
    tasks.count(&.done)
  end

  def self.confirmed_count(guests : Array(Guest)) : Int32
    guests.count(&.confirmed)
  end

  def self.guests_at_table(guests : Array(Guest), table : Int32) : Array(Guest)
    guests.select { |g| g.table == table }
  end

  def self.sorted_moments(moments : Array(Moment)) : Array(Moment)
    moments.sort_by(&.time)
  end

  def self.search_ideas(query : String, lang : String = "en") : Array(String)
    q = query.downcase
    IDEAS.compact_map { |idea| idea[lang] if idea[lang].downcase.includes?(q) }
  end

  def self.welcome(name : String, lang : String = "en") : String
    "#{EMOJI} #{name} — #{THEME[lang]}!"
  end

  def self.summary(lang : String = "en") : String
    "ARA #{NUMBER} · #{ROLE[lang]} · #{THEME[lang]} #{EMOJI}"
  end


  # Detailed pet care playbook mirrored by the web interface.
  PLAYBOOK = {
    "en" => ["Set the date and budget cap", "List guests without sending anything", "Assign responsibilities", "Prepare a plan B for weather and delays", "Record moments during the pet care", "Write thank-you notes afterwards"],
    "pt" => ["Defina a data e o teto de orçamento", "Liste fichas e documentos do pet", "Distribua responsabilidades", "Prepare um plano B para clima e atrasos", "Registre momentos durante a cuidado do pet", "Escreva agradecimentos depois"],
    "es" => ["Define la fecha y el tope de presupuesto", "Lista fichas y documentos de la mascota", "Asigna responsabilidades", "Prepara un plan B para clima y retrasos", "Registra momentos durante la cuidado de la mascota", "Escribe agradecimientos después"],
  }
  BUDGET_CATEGORIES = {
    "en" => ["venue", "food", "drinks", "decoration", "music", "photos", "favors", "transport", "contingency"],
    "pt" => ["local", "comida", "bebidas", "decoração", "música", "fotos", "lembrancinhas", "transporte", "imprevistos"],
    "es" => ["lugar", "comida", "bebidas", "decoración", "música", "fotos", "recuerditos", "transporte", "imprevistos"],
  }
  ETIQUETTE = {
    "en" => ["Confirm attendance early", "Arrive on time", "Ask before photographing children", "Thank the host", "Offer to help clean up", "Respect dietary and accessibility needs"],
    "pt" => ["Confirme presença cedo", "Chegue no horário", "Peça antes de fotografar crianças", "Agradeça ao anfitrião", "Ofereça ajuda na limpeza", "Respeite necessidades alimentares e de acessibilidade"],
    "es" => ["Confirma asistencia temprano", "Llega a tiempo", "Pregunta antes de fotografiar niños", "Agradece al anfitrión", "Ofrece ayuda para limpiar", "Respeta necesidades alimentarias y de accesibilidad"],
  }

  def self.playbook(lang : String = "en") : Array(String)
    PLAYBOOK[lang]? || PLAYBOOK["en"]
  end

  def self.budget_categories(lang : String = "en") : Array(String)
    BUDGET_CATEGORIES[lang]? || BUDGET_CATEGORIES["en"]
  end

  def self.etiquette(lang : String = "en") : Array(String)
    ETIQUETTE[lang]? || ETIQUETTE["en"]
  end

  def self.budget_share(total : Float64, guests : Int32) : Float64
    return 0.0 if guests <= 0
    (total / guests).round(2)
  end

  def self.progress(done : Int32, total : Int32) : Float64
    return 0.0 if total <= 0
    (done.to_f / total * 100).round(1)
  end

  def self.retrospective(moments : Array(Moment), lang : String = "en") : String
    sorted = sorted_moments(moments)
    return summary(lang) if sorted.empty?
    "#{summary(lang)} · #{sorted.size} #{LABELS[lang]["moments"]} · #{sorted.first.time} → #{sorted.last.time}"
  end


  TIMELINE = {
    "en" => ["Welcome guests", "Opening moment", "Main pet care", "Food and drinks", "Photos and memories", "Closing toast", "Thank-you round"],
    "pt" => ["Receber o pet com calma", "Momento de abertura", "Celebração principal", "Comida e bebidas", "Fotos e memórias", "Brinde de encerramento", "Rodada de agradecimentos"],
    "es" => ["Recibir a la mascota con calma", "Momento de apertura", "Celebración principal", "Comida y bebidas", "Fotos y recuerdos", "Brindis de cierre", "Ronda de agradecimientos"],
  }
  FAQ = {
    "en" => ["Keep guest data on the device only", "Set a budget cap before shopping", "Always prepare a plan B", "Confirm accessibility needs early", "Save memories the same day"],
    "pt" => ["Mantenha dados do pet só no aparelho", "Defina um teto antes das compras", "Sempre prepare um plano B", "Confirme acessibilidade cedo", "Salve memórias no mesmo dia"],
    "es" => ["Mantén datos de la mascota solo en el dispositivo", "Define un tope antes de comprar", "Prepara siempre un plan B", "Confirma accesibilidad temprano", "Guarda recuerdos el mismo día"],
  }

  def self.timeline(lang : String = "en") : Array(String)
    TIMELINE[lang]? || TIMELINE["en"]
  end

  def self.faq(lang : String = "en") : Array(String)
    FAQ[lang]? || FAQ["en"]
  end

  def self.privacy_note(lang : String = "en") : String
    case lang
    when "pt" then "Dados do pet e do tutor apenas no aparelho; sem contas, sem rastreamento. Saúde educativa, não substitui veterinário."
    when "es" then "Datos de la mascota y del tutor solo en el dispositivo; sin cuentas, sin rastreo. Salud educativa, no reemplaza al veterinario."
    else           "Pet and guardian data stays on the device; no accounts, no tracking. Health content is educational, not a substitute for a veterinarian."
    end
  end
end
