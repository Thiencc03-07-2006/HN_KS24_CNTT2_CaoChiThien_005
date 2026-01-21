CREATE DATABASE Enrollment_Courses;
USE Enrollment_Courses;

/*
PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU 
*/
CREATE TABLE Students(
	student_id int primary key auto_increment,
	full_name varchar(50) not null,
	email varchar(50) not null unique,
	phone varchar(11) not null,
	balance decimal(10,2) check (balance >= 0) default 0
);

CREATE TABLE Student_Profiles (
	profile_id int primary key auto_increment,
	student_id int not null,
	address varchar(100) not null,
    education_level varchar(50) not null,
	bio text not null,
    foreign key (student_id) references Students(student_id)
);

CREATE TABLE Courses (
	course_id int primary key auto_increment,
	course_name varchar(50) not null,
    description text,
	price decimal(10,2) check (price>=0),
	duration int not null check(duration>0) ,
	status enum('Active','Inactive') not null
);

CREATE TABLE Enrollments(
	enrollment_id int primary key auto_increment,
	student_id int not null,
	course_id int not null,
	enrollment_date datetime default current_timestamp,
	status enum('Active', 'Pending', 'Cancelled'),
    foreign key (student_id) references Students(student_id),
    foreign key (course_id) references Courses(course_id)
);

CREATE TABLE Payments(
	payment_id int primary key auto_increment,
	enrollment_id int not null,
	amount decimal(10,2) check (amount>=0) not null,
	payment_date datetime default current_timestamp,
	payment_method varchar(20),
    foreign key (enrollment_id) references Enrollments(enrollment_id)
);

/*
  Viết script INSERT tối thiểu 5 bản ghi mẫu cho mỗi bảng. Dữ liệu phải đảm bảo tính logic và khớp khóa ngoại giữa các bảng liên kết (Ví dụ: Không thể tạo phiếu thanh toán cho một mã đăng ký không tồn tại).
*/
INSERT INTO Students(student_id,full_name,email,phone,balance) VALUES
(1,'Nguyen Van A','anv@gmail.com','901111111',5000000),
(2,'Tran Thi B','btt@yahoo.com','902222222',0),
(3,'Le Van C','cle@gmail.com','903333333',1200000),
(4,'Pham Minh D','dpham@hotmail.com','904444444',200000),
(5,'Hoang Anh E','ehoang@gmail.com','905555555',10000000);

INSERT INTO Student_Profiles( profile_id,student_id,address,education_level,bio) VALUES
(101,1,'Ha Noi','University','Yeu thich lap trinh'),
(102,2,'Da Nang','High School','Muon hoc thiet ke'),
(103,3,'HCM','Master','Chuyen gia du lieu'),
(104,4,'Can Tho','College','Nguoi moi bat dau'),
(105,5,'Hai Phong','PhD','Nghien cuu sinh');

INSERT INTO Courses(course_id,course_name,price,duration,status) VALUES
(1,'Fullstack Java',2000000,40,'Active'),
(2,'Python for Data Science',1500000,30,'Active'),
(3,'ReactJS Advanced',1200000,20,'Inactive'),
(4,'Graphic Design Basic',800000,15,'Active'),
(5,'MySQL Database Master',500000,10,'Active');

INSERT INTO Enrollments(enrollment_id,student_id,course_id,enrollment_date,status) VALUES
(1001,1,1,'2023-11-15','Active'),
(1002,2,4,'2023-11-20','Active'),
(1003,1,2,'2024-1-5','Pending'),
(1004,3,5,'2023-12-12','Cancelled'),
(1005,4,1,'2024-1-18','Active');

INSERT INTO Payments(payment_id,enrollment_id,amount,payment_date,payment_method) VALUES
(501,1001,2000000,'2023-11-15','Banking'),
(502,1002,800000,'2023-11-20','Credit Card'),
(503,1005,2000000,'2024-1-18','Wallet'),
(504,1004,500000,'2023-12-12','Banking'),
(505,1001,0,'2023-10-16','Voucher');

/*
  Viết câu lệnh UPDATE để giảm giá 10% cho tất cả các khóa học (Courses) đang có trạng thái là 'Inactive' (để khuyến khích đăng ký lại).
*/
UPDATE Courses 
SET 
    price = price * 0.9
WHERE
    status = 'Inactive';

/*
  Viết câu lệnh DELETE để xóa các bản ghi trong bảng Đăng ký (Enrollments) có trạng thái là 'Cancelled' và được tạo trước ngày 01/01/2024 .
*/
DELETE FROM Enrollments 
WHERE
    status = 'Cancelled'
    AND enrollment_date < '2024-01-01';

/*
PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
*/

/*
- Câu 1 (5đ): Lấy danh sách các khóa học (course_name, price, duration) có giá lớn hơn 1.000.000 VNĐ và thời lượng trên 30 giờ.
*/
SELECT 
    course_name, price, duration
FROM
    Courses
WHERE
    price > 1000000 AND duration > 30;

/*
- Câu 2 (5đ): Tìm thông tin học viên (full_name, email) có email thuộc tên miền '@gmail.com' và số dư tài khoản (balance) lớn hơn 500.000 VNĐ.
*/
SELECT 
    full_name, email
FROM
    Students
WHERE
    email LIKE '%@gmail.com'
        AND balance > 500000;

/*
- Câu 3 (5đ): Hiển thị Top 3 khóa học có giá cao nhất, sắp xếp giảm dần. Sử dụng LIMIT và OFFSET để bỏ qua khóa học đắt nhất (lấy từ khóa thứ 2 đến thứ 4).
*/
SELECT 
    *
FROM
    Courses
ORDER BY price DESC
LIMIT 3 OFFSET 1;

/*
PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
*/

/*
- Câu 1 (6đ): Viết câu lệnh truy vấn để hiển thị các thông tin gồm: Tên học viên, Tên khóa học, Ngày đăng ký và Trạng thái đăng ký. Chỉ lấy các bản ghi có trạng thái là 'Active'.
*/
SELECT 
    s.full_name, c.course_name, e.enrollment_date, e.status
FROM
    enrollments e
        JOIN
    students s ON e.student_id = s.student_id
        JOIN
    courses c ON e.course_id = c.course_id
WHERE
    e.status = 'Active';

/*
- Câu 2 (7đ): Tính tổng doanh thu (amount) của từng phương thức thanh toán (payment_method). Chỉ hiển thị phương thức nào có tổng doanh thu trên 2.000.000 VNĐ.
*/
SELECT 
    payment_method, SUM(amount)
FROM
    Payments
GROUP BY payment_method
HAVING SUM(amount) > 2000000;

/*
- Câu 3 (7đ): Tìm ra thông tin khóa học (course_name) chưa từng có học viên nào đăng ký (không tồn tại course_id trong bảng Enrollments).
*/

SELECT 
    course_name
FROM
    courses
WHERE
    course_id NOT IN (SELECT 
            course_id
        FROM
            Enrollments);

/*
PHẦN 4: INDEX VÀ VIEW
*/

/*
- Câu 1 (5đ): Tạo một Index tên là idx_student_email trên cột email của bảng Students để tối ưu hóa việc tìm kiếm học viên theo địa chỉ thư điện tử.
*/
CREATE INDEX idx_student_email on Students(email);

/*
- Câu 2 (5đ): Tạo một View tên là vw_student_enrollments hiển thị: Mã học viên, Tên học viên, Tổng số khóa học đã đăng ký (chỉ tính trạng thái 'Active') và Tổng số tiền đã thanh toán.
*/
CREATE VIEW vw_student_enrollments AS
    SELECT 
        s.student_id,
        s.full_name,
        COUNT(e.enrollment_id),
        SUM(p.amount)
    FROM
        Students s
            LEFT JOIN
        (select * from enrollments where status = 'Active')  e ON s.student_id = e.student_id
            JOIN
        Payments p ON e.enrollment_id = p.enrollment_id
    GROUP BY s.student_id;

delimiter //
CREATE trigger trg_after_payment_insert
after insert ON Payments
for each row
begin 
	update Enrollments set status='Active' where new.Enrollment_id=Enrollment_id;
end //
drop trigger trg_after_payment_insert;
INSERT INTO Payments(payment_id,enrollment_id,amount,payment_date,payment_method) VALUES
(509,1004,2000000,'2023-11-15','Banking')

/*
- Câu 2 (5đ): Viết Trigger trg_prevent_duplicate_enrollment. Trước khi INSERT vào bảng Enrollments, kiểm tra xem học viên đó đã đăng ký khóa học này chưa (kể cả trạng thái 'Pending' hay 'Active'). Nếu đã có, hãy hủy thao tác và báo lỗi: "Học viên đã đăng ký khóa học này rồi!".
*/
delimiter //
CREATE trigger trg_prevent_duplicate_enrollment
before insert ON Enrollments
for each row
begin 
	if((select count(*) from Enrollments where student_id = new.student_id and course_id=new.course_id)>0)
    then signal sqlstate '45000'
    set message_text ='Học viên đã đăng ký khóa học này rồi!';
    end if;
end //

INSERT INTO Enrollments(enrollment_id,student_id,course_id,enrollment_date,status) VALUES
(1007,1,1,'2023-11-15','Active')