# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# db/seeds.rb
# Criar administrador padrão
admin = User.create!(
  name: 'Administrador',
  email: 'admin@transporteescolar.com',
  password: 'admin123',
  role: 'admin'
)
puts "Administrador criado: #{admin.email}"

# Criar motoristas
5.times do |i|
  driver = Driver.create!(
    name: "Motorista #{i+1}",
    email: "motorista#{i+1}@transporteescolar.com",
    contact: "(11) 9#{rand(1000..9999)}-#{rand(1000..9999)}"
  )

  user = User.create!(
    name: driver.name,
    email: driver.email,
    password: 'driver123',
    role: 'driver'
  )

  puts "Motorista criado: #{driver.name}"
end

# Criar veículos
vehicles = [
  { plate: 'ABC1234', model: 'Mercedes-Benz Sprinter', capacity: 16 },
  { plate: 'DEF5678', model: 'Volkswagen Kombi', capacity: 9 },
  { plate: 'GHI9012', model: 'Fiat Ducato', capacity: 15 },
  { plate: 'JKL3456', model: 'Ford Transit', capacity: 14 },
  { plate: 'MNO7890', model: 'Renault Master', capacity: 16 }
]

vehicles.each_with_index do |v, index|
  vehicle = Vehicle.create!(
    plate: v[:plate],
    model: v[:model],
    capacity: v[:capacity],
    driver_id: index + 1
  )
  puts "Veículo criado: #{vehicle.plate} - #{vehicle.model}"
end

# Criar alunos
30.times do |i|
  student = User.create!(
    name: "Aluno #{i+1}",
    email: "aluno#{i+1}@escola.com",
    password: 'aluno123',
    role: 'student'
  )
  puts "Aluno criado: #{student.name}"
end

# Criar rotas
routes = [
  { name: 'Rota Norte', date: Date.today },
  { name: 'Rota Sul', date: Date.today },
  { name: 'Rota Leste', date: Date.today },
  { name: 'Rota Oeste', date: Date.today },
  { name: 'Rota Centro', date: Date.today }
]

routes.each_with_index do |r, index|
  route = Route.create!(
    name: r[:name],
    date: r[:date],
    driver_id: index + 1,
    vehicle_id: index + 1
  )
  puts "Rota criada: #{route.name}"

  # Criar pontos de parada para cada rota
  # Coordenadas fictícias (ajustar para coordenadas reais conforme necessário)
  base_lat = -23.550520 + (index * 0.01)
  base_lng = -46.633308 + (index * 0.01)

  5.times do |i|
    point = RoutePoint.create!(
      route: route,
      latitude: base_lat + (i * 0.005),
      longitude: base_lng + (i * 0.005),
      stop_time: Time.now.beginning_of_day + (7.hours + (i * 15).minutes),
      description: "Parada #{i+1} - #{r[:name]}"
    )
    puts "  Ponto criado: #{point.description}"
  end
end

puts "Seeds concluídos com sucesso!"
