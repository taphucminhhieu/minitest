create database minitest ;
use minitest;

drop database minitest;

create table Zones (
	zone_id varchar(5) primary key not null,
    zone_name varchar(100) not null,
    area_square_meters decimal(10,2),
    light_condition varchar(50),
    status varchar(20) check (status IN ('Available', 'Occupied', 'Maintenance'))
);

create table Crops (
	crop_id varchar(5) primary key not null , 
    crop_name varchar(100) not null,
    growth_time_days int not null,
    water_requirement varchar(50) not null,
    expected_yield decimal(10,2) not null
);

create table Planting_Logs(
	log_id int primary key not null auto_increment,
    
    zone_id varchar(5) not null,
    foreign key (zone_id) REFERENCES Zones  (zone_id),
    
    crop_id varchar(5) not null, 
	foreign key (crop_id) REFERENCES Crops  (crop_id),   
    
    planting_date date not null,
    last_watered datetime default current_timestamp on update current_timestamp,
    is_automated boolean default 0
);

create table Harvests(
	harvest_id int primary key not null auto_increment,
    
    log_id int not null,
	foreign key (log_id) REFERENCES Planting_Logs (log_id),
    
    harvest_date date not null,
    actual_yield decimal(10,2) not null,
    
    quality_grade varchar(10) not null
);



insert into Zones (zone_id, zone_name, area_square_meters, light_condition,status)
value 
('Z01', 'Khu nhà màng 01', 50.5, 'Full Sun', 'Occupied'),
('Z02', 'Khu thủy canh 02', 30.0, 'Partial Shade', 'Occupied'),
('Z03', 'Vườn rau gia vị', 15.0, 'Full Sun', 'Available'),
('Z04', 'Nhà kính trung tâm', 100.0, 'Full Sun', 'Occupied'),
('Z05', 'Khu thực nghiệm', 25.0, 'Shade', 'Maintenance');


insert into Crops(crop_id, crop_name, growth_time_days, water_requirement, expected_yield)
value 
('C01', 'Xà lách thủy tinh', 45, 'High', 2.5),
('C02', 'Cà chua Cherry', 90, 'Medium', 5.0),
('C03', 'Cải bó xôi', 35, 'High', 1.8),
('C04', 'Dưa lưới Nhật', 85, 'Medium', 4.0),
('C05', 'Ớt chuông', 110, 'Medium', 3.5);

insert into Planting_Logs(log_id, zone_id, crop_id, planting_date, last_watered, is_automated)
value 
(1, 'Z01', 'C02', '2025-10-01', '2025-11-10 08:00:00', 1),
(2, 'Z02', 'C01', '2025-11-05', '2025-11-10 17:30:00', 1),
(3, 'Z01', 'C03', '2025-11-08', NULL, 0),
(4, 'Z04', 'C04', '2025-09-15', '2025-11-11 09:00:00', 1),
(5, 'Z04', 'C05', '2025-11-01', '2025-11-11 10:00:00', 1);

insert into Harvests(harvest_id, log_id, harvest_date, actual_yield, quality_grade)
value 
(1, 1, '2025-12-30', 250.0, 'A'),
(2, 4, '2025-12-10', 380.5, 'A'),
(3, 6, '2025-11-25', 65.0, 'B'),
(4, 2, '2025-12-20', 0.0, 'C');


-- 4. sản lượng dự kiến của cây 'C01' tăng thêm 10% 

update Crops
set expected_yield = expected_yield *1.1
where  crop_id = 'C01';

-- 5. cập nhật status của khi vực 'Z03' thành  'Maintenance'

update Zones
set status = 'Maintenance'
where zone_id = 'Z03';

-- 6. xoá các bản ghi thu hoạch có actual _yield bằng 0 hoặc quality_grade là 'C'

delete from Harvests
where actual_yield = 0 or quality_grade = 'C';

-- 7. Thêm rằng buộc cho cột  area_square_meters diện tihcs > 0

ALTER TABLE Zones
ADD CONSTRAINT chk_area CHECK (area_square_meters > 0);

alter table Zones
add constraint area check (area_square_meters > 0);

-- 8. thiết lập giá trị mặc định cho cột is_automated trong bảng Planting_Logs là 1 (True)

alter table Planting_Logs
alter column is_automated  set default 1;  -- true  

-- 9.  Thêm cột fertilizer_type(varchar(50)) vào bảng Crops để quản lý loại phân bón 

alter table Crops 
add fertilizer_type varchar(50) ; 

-- 10. liệt kê tất cả các loại cây có thời gian sinh trưởng (growth_time_days) dưới 50 ngày

select  crop_id, crop_name, growth_time_days
from  Crops
where growth_time_days < 50; 

-- 11. lấy thông tin của các khu vực có điều kiện ánh sáng là 'full sun' 

select zone_name, area_square_meters 
from Zones
where light_condition ='Full Sun';

-- 12. Hiển thị danh sách các loại cây  sắp xếp theo sản lượng giảm dần

select crop_name, expected_yield
from Crops
order by expected_yield desc ;

-- 13. lấy 3 nhật ký trồng trọ  mới nhất
select crop_id, crop_name, growth_time_days, water_requirement, expected_yield
from Crops
order by  growth_time_days 
limit 3;

-- 14. Hiển thị , bỏ qua khu vực đầu tiên và lấy 2 khu vực tiếp theo 

select zone_name , status
from Zones
limit  2 offset 1;

-- 15. cật nhập last_watered thành thời gian hiện tại cho tất cả các nhật ký có is_automated =1

SET SQL_SAFE_UPDATES = 0;
update Planting_Logs
set  last_watered = now()
where is_automated = 1;

-- 16. chuyển đổi toàn bộ crops_name trong bảng Crops thành chữ in hoa

UPDATE Crops
SET crop_name = UPPER(crop_name);

-- 17. Xoá các khu vực (Zones ) có trạng thái là 'Maintenance' 

delete from Zones
where  status = 'Maintenance';

-- 18.Hiển thị  của các khu vuẹc trông cây trạng thái occupied

select 
	P.log_id, 
    Z.zone_name, 
    C.crop_name, 
    P.planting_date 
from Planting_Logs P
join Zones Z on P.zone_id = Z.zone_id
join Crops C on P.crop_id = C.crop_id
where Z.status = 'Occupied';
 
-- 19. liêkt kê tất cả các khu vuẹc và số lần đã tìm được trồng trọt trong quá khứ.Hiển thị cả những khu vuẹc chưa từng trồng cây nào

select Z.zone_name, count(P.log_id) as planting_count
from Zones Z
left join Planting_Logs P on Z.zone_id = P.zone_id
group by Z.zone_id, Z.zone_name;

-- 20. Tính tổng sản lượng thực tế được theo từng loại cây trồng 

select C.crop_name,sum(H.actual_yield) as total_actual_yield
from Crops C
join Planting_Logs P on C.crop_id = P.crop_id
join Harvests H on P.log_id = H.log_id
group by C.crop_id, C.crop_name;

-- 21. thống kê số lượng cây trồng khác nhau mà mỗi khu vuẹc từng canh tác chỉ hiển thị các khi vực đã troòng từ 2 loại cây trở lên
 
SELECT 
    Z.zone_name, 
    COUNT(DISTINCT P.crop_id) AS so_loai_cay
FROM Zones Z
JOIN Planting_Logs P ON Z.zone_id = P.zone_id
GROUP BY Z.zone_name
HAVING COUNT(DISTINCT P.crop_id) >= 2;

-- 22. tìm các loại cây có sản lượng dự kiến cao hơn mức trung của tất cả các loại cây trong hệ thống

SELECT crop_name, expected_yield
FROM Crops
WHERE expected_yield > (SELECT AVG(expected_yield) FROM Crops);

-- 23. hiển thị các loại cây trồng loại cây 'Cà chua Cherry'

SELECT 
    P.log_id, 
    Z.zone_name, 
    C.crop_name, 
    P.planting_date
FROM Planting_Logs P
JOIN Crops C ON P.crop_id = C.crop_id
JOIN Zones Z ON P.zone_id = Z.zone_id
WHERE C.crop_name = 'CÀ CHUA CHERRY';
