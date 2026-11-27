docker compose up -d                                    # поднять (setup.sql создаст таблицы, роли, RLS; журналирование из compose command)
docker compose exec db psql -U postgres -d university -f /checks.sql   # прогнать все проверки
docker compose exec db psql -U postgres -d university   # зайти в psql
docker compose logs db | grep -E "connection|UPDATE|statement"   # посмотреть журнал подключений и изменений
docker compose down                                     # выключить
docker compose down -v                                  # выключить и стереть БД
