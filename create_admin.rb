user = User.find_or_create_by(username: 'caiozhang') do |u|
  u.email = 'caiozhang@example.com'
  u.password = 'Aa123456'
  u.password_confirmation = 'Aa123456'
  u.active = true
  u.approved = true
end
user.grant_admin!
puts '管理员账户创建成功！'