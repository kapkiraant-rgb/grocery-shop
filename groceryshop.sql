{\rtf1\ansi\ansicpg1251\cocoartf2870
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fnil\fcharset0 HelveticaNeue;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\deftab560
\pard\pardeftab560\slleading20\partightenfactor0

\f0\fs26 \cf0 use grocery_store;\
select database();\
\
DELIMITER $$\
\
create procedure stat_products()\
begin\
  select avg(price) as srednee,\
     sum(price) as summa,\
      max(price) as maksimum,\
   min(price) as minimum\
  from products;\
end $$\
\
create table price_history (\
  id int auto_increment primary key,\
  product_id int,\
  old_price decimal(10,2),\
  new_price decimal(10,2),\
  change_date date\
);\
\
create procedure add_price_history (IN pid int, IN oldp decimal(10,2), IN newp decimal(10,2))\
begin\
  insert into price_history (product_id, old_price, new_price, change_date)\
  values (pid, oldp, newp, CURDATE());\
end $$\
\
create function count_expensive(min_cena decimal(10,2)) returns int\
READS SQL DATA\
begin\
  declare cnt int;\
  select count(*) into cnt from products where price > min_cena;\
  return cnt;\
end $$\
\
create function stock_value() returns decimal(15,2)\
READS SQL DATA\
begin\
  declare summa decimal(15,2);\
  select sum(price * quantity_in_stock) into summa from products;\
  return summa;\
end $$\
\
DELIMITER ;\
\
CALL stat_products();\
\
CALL add_price_history(1, 90.00, 95.00);\
CALL add_price_history(3, 85.00, 90.00);\
select * from price_history;\
\
select count_expensive(100) as tovarov_dorozhe_100;\
select stock_value() as summa_sklada;\
\
create table stats_info (\
  id int auto_increment primary key,\
  name varchar(50),\
  cnt int\
);\
\
insert into stats_info (name, cnt) values ('tovary', (select count(*) from products));\
select * from stats_info;\
\
DELIMITER $$\
create trigger trg_tovar_insert AFTER INSERT ON products\
for each row\
begin\
  update stats_info set cnt = cnt + 1 where name = 'tovary';\
end $$\
\
create trigger trg_tovar_delete AFTER DELETE ON products\
for each row\
begin\
  update stats_info set cnt = cnt - 1 where name = 'tovary';\
end $$\
DELIMITER ;\
\
insert into products (product_name, category_id, manufacturer_id, supplier_id, declaration_id, price, quantity_in_stock)\
values ('\uc0\u1058 \u1077 \u1089 \u1090 \u1086 \u1074 \u1099 \u1081  \u1090 \u1086 \u1074 \u1072 \u1088 ', 1, 1, 1, 1, 10.00, 1);\
\
select * from stats_info;\
\
delete from products where product_name = '\uc0\u1058 \u1077 \u1089 \u1090 \u1086 \u1074 \u1099 \u1081  \u1090 \u1086 \u1074 \u1072 \u1088 ';\
select * from stats_info;\
\
create table products_backup like products;\
\
DELIMITER $$\
create procedure backup_products()\
begin\
  declare done int default 0;\
  declare v_name varchar(150);\
  declare v_cat int;\
  declare v_man int;\
  declare v_sup int;\
  declare v_dec int;\
  declare v_price decimal(10,2);\
  declare v_qty int;\
\
  declare cur cursor for\
    select product_name, category_id, manufacturer_id, supplier_id, declaration_id, price, quantity_in_stock from products;\
\
  declare continue handler for not found set done = 1;\
\
  open cur;\
  poisk: loop\
    fetch cur into v_name, v_cat, v_man, v_sup, v_dec, v_price, v_qty;\
    if done = 1 then leave poisk; end if;\
    insert into products_backup (product_name, category_id, manufacturer_id, supplier_id, declaration_id, price, quantity_in_stock)\
    values (v_name, v_cat, v_man, v_sup, v_dec, v_price, v_qty);\
  end loop;\
  close cur;\
end $$\
DELIMITER ;\
\
CALL backup_products();\
select * from products_backup;\
\
create table categories_backup like categories;\
\
DELIMITER $$\
create procedure backup_categories()\
begin\
  declare done int default 0;\
  declare v_id int;\
  declare v_name varchar(100);\
  declare cur2 cursor for select id, category_name from categories;\
  declare continue handler for not found set done = 1;\
  open cur2;\
  cikl: loop\
    fetch cur2 into v_id, v_name;\
    if done = 1 then leave cikl; end if;\
    insert into categories_backup (id, category_name) values (v_id, v_name);\
  end loop;\
  close cur2;\
end $$\
DELIMITER ;\
\
CALL backup_categories();\
select * from categories_backup;\
\
create table import_sales (\
  id int auto_increment primary key,\
  tovar varchar(100),\
  kategoria varchar(50),\
  cena varchar(20),\
  kolvo varchar(20),\
  data_prodazhi varchar(30)\
);\
\
insert into import_sales (tovar, kategoria, cena, kolvo, data_prodazhi) values\
('\uc0\u1050 \u1077 \u1092 \u1080 \u1088  1%','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','89,90','50','01.12.2023'),\
('\uc0\u1052 \u1086 \u1083 \u1086 \u1082 \u1086  2.5%','\u1084 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072  ','75.00','80','2023-12-01'),\
('\uc0\u1041 \u1072 \u1090 \u1086 \u1085  \u1085 \u1072 \u1088 \u1077 \u1079 \u1085 \u1086 \u1081 ','\u1061 \u1083 \u1077 \u1073 ','40.00','100','02.12.2023'),\
('\uc0\u1057 \u1099 \u1088  \u1043 \u1072 \u1091 \u1076 \u1072 ','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','520.00',NULL,'03.12.2023'),\
('\uc0\u1058 \u1086 \u1088 \u1090  \u1053 \u1072 \u1087 \u1086 \u1083 \u1077 \u1086 \u1085 ','\u1050 \u1086 \u1085 \u1076 \u1080 \u1090 \u1077 \u1088 \u1082 \u1072 ','650.00','10','03.12.2023'),\
('\uc0\u1050 \u1077 \u1092 \u1080 \u1088  1%','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','89,90','50','01.12.2023'),\
('\uc0\u1042 \u1086 \u1076 \u1072  \u1084 \u1080 \u1085 \u1077 \u1088 \u1072 \u1083 \u1100 \u1085 \u1072 \u1103  1.5\u1083 ','\u1053 \u1072 \u1087 \u1080 \u1090 \u1082 \u1080 ','55.00','200','05.12.2023'),\
('\uc0\u1057 \u1086 \u1082  \u1072 \u1087 \u1077 \u1083 \u1100 \u1089 \u1080 \u1085 \u1086 \u1074 \u1099 \u1081  1\u1083 ','\u1053 \u1072 \u1087 \u1080 \u1090 \u1082 \u1080 ','115.00','60','05.12.2023'),\
('\uc0\u1052 \u1072 \u1082 \u1072 \u1088 \u1086 \u1085 \u1099  \u1087 \u1077 \u1088 \u1100 \u1103  500\u1075 ','\u1041 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ','85.00','150','06.12.2023'),\
('\uc0\u1071 \u1073 \u1083 \u1086 \u1082 \u1080  \u1075 \u1072 \u1083 \u1072 ','\u1060 \u1088 \u1091 \u1082 \u1090 \u1099 ','120.00','90','07.12.2023'),\
('\uc0\u1064 \u1086 \u1082 \u1086 \u1083 \u1072 \u1076  \u1084 \u1086 \u1083 \u1086 \u1095 \u1085 \u1099 \u1081 ','\u1050 \u1086 \u1085 \u1076 \u1080 \u1090 \u1077 \u1088 \u1082 \u1072 ','110.00','45','08.12.2023'),\
('\uc0\u1057 \u1072 \u1093 \u1072 \u1088  \u1087 \u1077 \u1089 \u1086 \u1082  1\u1082 \u1075 ','\u1041 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ','65.50','70','09.12.2023'),\
('\uc0\u1056 \u1080 \u1089  1\u1082 \u1075 ','\u1073 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ','95.00','60','09.12.2023'),\
('\uc0\u1049 \u1086 \u1075 \u1091 \u1088 \u1090  \u1082 \u1083 \u1091 \u1073 \u1085 \u1080 \u1082 \u1072 ','\u1052 \u1054 \u1051 \u1054 \u1063 \u1050 \u1040 ','55.00','120','10.12.2023'),\
('\uc0\u1057 \u1083 \u1080 \u1074 \u1082 \u1080  20%','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','180.00','30','11.12.2023'),\
('\uc0\u1050 \u1077 \u1092 \u1080 \u1088  1%','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','99999.00','5','12.12.2023'),\
('\uc0\u1061 \u1083 \u1077 \u1073  \u1076 \u1072 \u1088 \u1085 \u1080 \u1094 \u1082 \u1080 \u1081 ','\u1061 \u1083 \u1077 \u1073 ','35.00','90','12.12.2023'),\
('\uc0\u1055 \u1077 \u1083 \u1100 \u1084 \u1077 \u1085 \u1080  \u1057 \u1080 \u1073 \u1080 \u1088 \u1089 \u1082 \u1080 \u1077 ','\u1047 \u1072 \u1084 \u1086 \u1088 \u1086 \u1079 \u1082 \u1072 ','350.00','40','13.12.2023'),\
('\uc0\u1055 \u1077 \u1083 \u1100 \u1084 \u1077 \u1085 \u1080  \u1057 \u1080 \u1073 \u1080 \u1088 \u1089 \u1082 \u1080 \u1077 ','\u1047 \u1072 \u1084 \u1086 \u1088 \u1086 \u1079 \u1082 \u1072 ',NULL,'40','13.12.2023'),\
('\uc0\u1052 \u1072 \u1089 \u1083 \u1086  \u1089 \u1083 \u1080 \u1074 \u1086 \u1095 \u1085 \u1086 \u1077 ','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','210.00','25','14.12.2023'),\
('\uc0\u1063 \u1072 \u1081  \u1095 \u1077 \u1088 \u1085 \u1099 \u1081  100\u1087 \u1072 \u1082 ','\u1041 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ','230.00','35','15.12.2023'),\
('\uc0\u1050 \u1086 \u1092 \u1077  \u1088 \u1072 \u1089 \u1090 \u1074 \u1086 \u1088 \u1080 \u1084 \u1099 \u1081 ','\u1041 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ','480.00','20','15.12.2023'),\
('\uc0\u1042 \u1086 \u1076 \u1072  \u1075 \u1072 \u1079  0.5','\u1053 \u1072 \u1087 \u1080 \u1090 \u1082 \u1080 ','35.00','300','16.12.2023'),\
('\uc0\u1057 \u1099 \u1088  \u1087 \u1083 \u1072 \u1074 \u1083 \u1077 \u1085 \u1099 \u1081 ','\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ','95.00','-10','16.12.2023');\
\
select * from import_sales;\
\
select id, tovar, ISNULL(cena) as net_ceni, ISNULL(kolvo) as net_kolvo from import_sales;\
select id, tovar, COALESCE(cena, '\uc0\u1085 \u1077 \u1090  \u1094 \u1077 \u1085 \u1099 ') as zamena from import_sales;\
select count(*) as propuskov_ceny from import_sales where cena is null;\
select count(*) as propuskov_kolvo from import_sales where kolvo is null;\
\
select tovar, kategoria, cena, kolvo, data_prodazhi, count(*) as povtorov\
from import_sales\
group by tovar, kategoria, cena, kolvo, data_prodazhi\
having count(*) > 1;\
\
delete i1 from import_sales i1, import_sales i2\
where i1.id > i2.id\
  and i1.tovar = i2.tovar\
  and i1.kategoria = i2.kategoria\
  and i1.cena = i2.cena\
  and i1.kolvo = i2.kolvo\
  and i1.data_prodazhi = i2.data_prodazhi;\
\
select count(*) from import_sales;\
\
update import_sales set kategoria = trim(kategoria);\
update import_sales set kategoria = '\uc0\u1052 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ' where lower(kategoria) = '\u1084 \u1086 \u1083 \u1086 \u1095 \u1082 \u1072 ';\
update import_sales set kategoria = '\uc0\u1041 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ' where lower(kategoria) = '\u1073 \u1072 \u1082 \u1072 \u1083 \u1077 \u1103 ';\
\
select distinct kategoria from import_sales;\
\
alter table import_sales add column cena_num decimal(10,2);\
alter table import_sales add column kolvo_num int;\
alter table import_sales add column data_d date;\
\
update import_sales set cena_num = CONVERT(REPLACE(cena, ',', '.'), DECIMAL(10,2));\
update import_sales set kolvo_num = CONVERT(kolvo, SIGNED);\
\
update import_sales set data_d =\
  case\
    when data_prodazhi like '%.%' then STR_TO_DATE(data_prodazhi, '%d.%m.%Y')\
    else STR_TO_DATE(data_prodazhi, '%Y-%m-%d')\
  end;\
\
select tovar, cena, cena_num, kolvo, kolvo_num, data_prodazhi, data_d from import_sales;\
\
select avg(cena_num) as srednee, stddev(cena_num) as otklonenie,\
       max(cena_num) as maks, min(cena_num) as minim\
from import_sales;\
\
select * from import_sales where cena_num > 1000;\
select * from import_sales where kolvo_num < 0;\
\
update import_sales set cena_num = 89.90 where id = 16;\
update import_sales set kolvo_num = 10 where id = 24;\
\
select avg(cena_num) as srednee,\
       stddev_samp(cena_num) as standart_otklonenie,\
       variance(cena_num) as dispersiya,\
       min(cena_num) as minimum,\
       max(cena_num) as maksimum\
from import_sales;\
\
select cena_num, count(*) as chasto\
from import_sales where cena_num is not null\
group by cena_num order by count(*) desc limit 1;\
\
select avg(cena_num) as mediana from (\
  select cena_num,\
         row_number() over (order by cena_num) as rn,\
         count(*) over () as n\
  from import_sales where cena_num is not null\
) t\
where rn in ( floor((n+1)/2), ceil((n+1)/2) );\
\
select 'Q1' as kvartil, avg(cena_num) as znachenie from (\
  select cena_num, ntile(4) over (order by cena_num) as gr from import_sales where cena_num is not null\
) t where gr = 1\
union all\
select 'Q2', avg(cena_num) from (\
  select cena_num, ntile(4) over (order by cena_num) as gr from import_sales where cena_num is not null\
) t where gr in (2,3)\
union all\
select 'Q3', avg(cena_num) from (\
  select cena_num, ntile(4) over (order by cena_num) as gr from import_sales where cena_num is not null\
) t where gr = 4;\
\
select tovar, cena_num, dense_rank() over (order by cena_num desc) as mesto\
from import_sales where cena_num is not null;\
\
select tovar, cena_num, ntile(4) over (order by cena_num desc) as gruppa\
from import_sales where cena_num is not null;\
\
select tovar, data_d, cena_num,\
       lag(cena_num) over (order by data_d) as pred_cena,\
       cena_num - lag(cena_num) over (order by data_d) as raznica\
from import_sales where cena_num is not null;\
\
select tovar, data_d, cena_num,\
       avg(cena_num) over (order by data_d rows between 2 preceding and current row) as skolz_srednee_3\
from import_sales where cena_num is not null;\
\
DELIMITER $$\
create procedure stat_import (OUT sr decimal(10,2), OUT mx decimal(10,2), OUT mn decimal(10,2))\
begin\
  select avg(cena_num), max(cena_num), min(cena_num) into sr, mx, mn from import_sales;\
end $$\
DELIMITER ;\
\
CALL stat_import(@sr, @mx, @mn);\
select @sr as srednee, @mx as maksimum, @mn as minimum;}