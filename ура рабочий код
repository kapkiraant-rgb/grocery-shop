create table if not exists categories (
  id int auto_increment primary key,
  category_name varchar(100) not null,
  description text
);

create table if not exists manufacturers (
  id int auto_increment primary key,
  company_name varchar(100) not null,
  country varchar(50),
  phone varchar(20)
);

create table if not exists suppliers (
  id int auto_increment primary key,
  supplier_name varchar(100) not null,
  inn varchar(12) unique,
  phone varchar(20)
);

create table if not exists tax_declarations (
  id int auto_increment primary key,
  declaration_number varchar(50) unique,
  declaration_date date,
  tax_amount decimal(10,2)
);

create table if not exists products (
  id int auto_increment primary key,
  product_name varchar(150) not null,
  category_id int,
  manufacturer_id int,
  supplier_id int,
  declaration_id int,
  price decimal(10,2),
  quantity_in_stock int,
  ed_izm varchar(20) default 'шт'
);

insert into categories (category_name) values ('Молочные продукты'), ('Выпечка'), ('Напитки');
insert into manufacturers (company_name, country) values ('Простоквашино', 'Россия'), ('Хлебзавод 1', 'Россия');
insert into suppliers (supplier_name, inn) values ('ООО Поставка', '7701234567'), ('ИП Иванов', '7701234568');
insert into tax_declarations (declaration_number, tax_amount) values ('ДТ-001', 5000.00);

insert into products (product_name, category_id, manufacturer_id, supplier_id, declaration_id, price, quantity_in_stock) values
('Молоко 3.2%', 1, 1, 1, 1, 85.00, 40),
('Кефир 1%', 1, 1, 1, 1, 75.00, 30),
('Батон нарезной', 2, 2, 2, 1, 45.00, 50),
('Хлеб Бородинский', 2, 2, 2, 1, 50.00, 25),
('Сок яблочный', 3, 1, 1, 1, 120.00, 15);





аналитическая часть


drop table if exists import_sales;

create table import_sales (
  id int auto_increment primary key,
  tovar varchar(100),
  kategoria varchar(50),
  cena varchar(20),
  kolvo varchar(20),
  data_prodazhi varchar(30)
);

insert into import_sales (tovar, kategoria, cena, kolvo, data_prodazhi) values
('Кефир 1%','Молочка','89,90','50','01.12.2023'),
('Молоко 2.5%','молочка ','75.00','80','2023-12-01'),
('Батон нарезной','Хлеб','40.00','100','02.12.2023'),
('Сыр Гауда','Молочка','520.00',NULL,'03.12.2023'),
('Торт Наполеон','Кондитерка','650.00','10','03.12.2023'),
('Кефир 1%','Молочка','89,90','50','01.12.2023'),
('Вода минеральная 1.5л','Напитки','55.00','200','05.12.2023'),
('Сок апельсиновый 1л','Напитки','115.00','60','05.12.2023'),
('Макароны перья 500г','Бакалея','85.00','150','06.12.2023'),
('Яблоки гала','Фрукты','120.00','90','07.12.2023'),
('Шоколад молочный','Кондитерка','110.00','45','08.12.2023'),
('Сахар песок 1кг','Бакалея','65.50','70','09.12.2023'),
('Рис 1кг','бакалея','95.00','60','09.12.2023'),
('Йогурт клубника','МОЛОЧКА','55.00','120','10.12.2023'),
('Сливки 20%','Молочка','180.00','30','11.12.2023'),
('Кефир 1%','Молочка','99999.00','5','12.12.2023'),
('Хлеб дарницкий','Хлеб','35.00','90','12.12.2023'),
('Пельмени Сибирские','Заморозка','350.00','40','13.12.2023'),
('Пельмени Сибирские','Заморозка',NULL,'40','13.12.2023'),
('Масло сливочное','Молочка','210.00','25','14.12.2023'),
('Чай черный 100пак','Бакалея','230.00','35','15.12.2023'),
('Кофе растворимый','Бакалея','480.00','20','15.12.2023'),
('Вода газ 0.5','Напитки','35.00','300','16.12.2023'),
('Сыр плавленый','Молочка','95.00','-10','16.12.2023');

delete i1 from import_sales i1, import_sales i2
where i1.id > i2.id
  and i1.tovar = i2.tovar
  and i1.kategoria = i2.kategoria
  and i1.cena = i2.cena
  and i1.kolvo = i2.kolvo
  and i1.data_prodazhi = i2.data_prodazhi;

update import_sales set kategoria = trim(kategoria);
update import_sales set kategoria = 'Молочка' where lower(kategoria) = 'молочка';
update import_sales set kategoria = 'Бакалея' where lower(kategoria) = 'бакалея';

alter table import_sales add column cena_num decimal(10,2);
alter table import_sales add column kolvo_num int;
alter table import_sales add column data_d date;

update import_sales set cena_num = CONVERT(REPLACE(cena, ',', '.'), DECIMAL(10,2));
update import_sales set kolvo_num = CONVERT(kolvo, SIGNED);

update import_sales set data_d =
  case
    when data_prodazhi like '%.%' then STR_TO_DATE(data_prodazhi, '%d.%m.%Y')
    else STR_TO_DATE(data_prodazhi, '%Y-%m-%d')
  end;

update import_sales set cena_num = 89.90 where id = 16;
update import_sales set kolvo_num = 10 where id = 24;

select avg(cena_num) as srednee,
       stddev_samp(cena_num) as standart_otklonenie,
       variance(cena_num) as dispersiya,
       min(cena_num) as minimum,
       max(cena_num) as maksimum
from import_sales;

select cena_num, count(*) as chasto
from import_sales where cena_num is not null
group by cena_num order by count(*) desc limit 1;

select avg(cena_num) as mediana from (
  select cena_num,
         row_number() over (order by cena_num) as rn,
         count(*) over () as n
  from import_sales where cena_num is not null
) t
where rn in ( floor((n+1)/2), ceil((n+1)/2) );

select tovar, cena_num, dense_rank() over (order by cena_num desc) as mesto
from import_sales where cena_num is not null;

select tovar, cena_num, ntile(4) over (order by cena_num desc) as gruppa
from import_sales where cena_num is not null;

select tovar, data_d, cena_num,
       lag(cena_num) over (order by data_d) as pred_cena,
       cena_num - lag(cena_num) over (order by data_d) as raznica
from import_sales where cena_num is not null;

select tovar, data_d, cena_num,
       avg(cena_num) over (order by data_d rows between 2 preceding and current row) as skolz_srednee_3
from import_sales where cena_num is not null;





триггеры, процедуры, функции

create table if not exists price_history (
  id int auto_increment primary key,
  product_id int,
  old_price decimal(10,2),
  new_price decimal(10,2),
  change_date date
);

create table if not exists stats_info (
  id int auto_increment primary key,
  name varchar(50),
  cnt int
);

insert into stats_info (name, cnt) 
select 'tovary', count(*) from products;

create table if not exists products_backup like products;

drop trigger if exists trg_tovar_insert;
create trigger trg_tovar_insert after insert on products
for each row update stats_info set cnt = cnt + 1 where name = 'tovary';

drop trigger if exists trg_tovar_delete;
create trigger trg_tovar_delete after delete on products
for each row update stats_info set cnt = cnt - 1 where name = 'tovary';


проверка триггеров

insert into products (product_name, category_id, manufacturer_id, supplier_id, declaration_id, price, quantity_in_stock)
values ('Тестовый товар', 1, 1, 1, 1, 10.00, 1);

select * from stats_info;

delete from products where product_name = 'Тестовый товар';

select * from stats_info;
