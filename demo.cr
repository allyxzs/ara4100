# Command-line demo for ARA 4100 (Crystal).
# Run with: crystal run src/demo.cr -- [en|pt|es]
require "./ara4100"

lang = ARGV[0]? || "en"
lang = "en" unless %w[en pt es].includes?(lang)

puts Ara4100.summary(lang)
puts Ara4100.privacy_note(lang)
puts
puts "== Ideas =="
Ara4100::IDEAS.each { |idea| puts "- #{idea[lang]}" }
puts
puts "== Playbook =="
Ara4100.playbook(lang).each_with_index { |step, i| puts "#{i + 1}. #{step}" }
puts
puts "== Budget categories =="
puts Ara4100.budget_categories(lang).join(", ")
puts
puts "== Etiquette =="
Ara4100.etiquette(lang).each { |tip| puts "* #{tip}" }
puts
tasks = [Ara4100::Task.new("venue", true), Ara4100::Task.new("cake")]
guests = [Ara4100::Guest.new("Ana", 1, true), Ara4100::Guest.new("Bob", 1)]
moments = [Ara4100::Moment.new("19:00", "arrival"), Ara4100::Moment.new("20:30", "toast")]
puts "Tasks: #{Ara4100.tasks_done(tasks)}/#{tasks.size} (#{Ara4100.progress(Ara4100.tasks_done(tasks), tasks.size)}%)"
puts "Guests confirmed: #{Ara4100.confirmed_count(guests)}/#{guests.size}"
puts "Budget total: #{Ara4100.budget_total([120.0, 45.5, 30.0])}"
puts "Per guest: #{Ara4100.budget_share(195.5, guests.size)}"
puts Ara4100.retrospective(moments, lang)
puts Ara4100.welcome("Allyson", lang)
