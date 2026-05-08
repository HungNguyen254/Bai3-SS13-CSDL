create table price_check_logs(
	id int primary key auto_increment,
    old_name varchar(50),
    new_name varchar(50),
    old_price decimal(10,2),
    new_price decimal(10,2),
    old_stock int,
    new_stock int,
    status varchar(100)
);
alter table price_check_logs
add column price_after_before decimal(10,2);
delimiter // 
create trigger after_update_price 
after update on medicines for each row
begin
	declare status_mid varchar(200);
    declare price_after_and_before decimal(10,2);
    select price_after_before into price_after_and_before from price_check_logs;
    select status into status_mid from price_check_logs;
	if new.price > old.price then
		set status_mid = 'Tăng giá';
        set price_after_and_before = new.price - old.price;
       insert into price_check_logs (old_name,new_name,old_price,new_price,old_stock,new_stock,status,price_after_before) value
        (old.name,new.name,old.price,new.price,old.stock,new.stock,status_mid,price_after_and_before);
	else
		set status_mid = 'Giảm giá';
        set price_after_and_before = old.price - new.price;
         insert into price_check_logs (old_name,new_name,old_price,new_price,old_stock,new_stock,status,price_after_before) value
        (old.name,new.name,old.price,new.price,old.stock,new.stock,status_mid,price_after_and_before);
    end if;
    if new.price <= 0 then
    signal sqlstate '45000'
    set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
    end if;
    if new.price = old.price and new.name != old.name and new.stock != old.stock then
		update medicines
        set price = new.price;
        end if;
end
// delimiter ;

update medicines
set price = 350000
where medicine_id = 2;

update medicines
set name = 'thuoc khang sinh4', price = 400000,stock = '300'
where medicine_id = 2;