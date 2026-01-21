create database test;
use test;

create table Readers (
    reader_id int auto_increment primary key,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(15),
    created_at DATE DEFAULT (CURDATE())
);

CREATE TABLE Membership_Details (
    membership_id INT AUTO_INCREMENT PRIMARY KEY,
    reader_id INT NOT NULL UNIQUE,
    membership_level VARCHAR(20) CHECK (membership_level IN ('Standard', 'VIP')),
    expiry_date DATE NOT NULL,
    cccd VARCHAR(20) UNIQUE NOT NULL,
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id)
);

CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255)
);

CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    author VARCHAR(100),
    category_id INT,
    price DECIMAL(10,2) CHECK (price > 0),
    stock_quantity INT CHECK (stock_quantity >= 0),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Loan_Records (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    reader_id INT NOT NULL,
    book_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    CHECK (due_date > borrow_date),
    FOREIGN KEY (reader_id) REFERENCES Readers(reader_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);
-- Chèn dữ liệu
insert into Readers (full_name, email, phone_number, created_at) values
('Nguyen Van A', 'vana@gmail.com', '0901111111', '2022-01-15'),
('Tran Thi B', 'thib@gmail.com', '0902222222', '2022-05-20'),
('Le Van C', 'levanc@yahoo.com', '0903333333', '2023-10-02'),
('Pham Thi D', 'phamd@gmail.com', '0904444444', '2023-5-11'),
('Hoang Van E', 'hoange@gmail.com', '0905555555', '2024-12-01');

insert into Membership_Details (card_number,reader_id, card_rank,expiry_date,citizen_id) values
('CARD-001','1','Standard','2022-01-15','123456789'),
('CARD-002','2','VIP','2022-05-20','234567890'),
('CARD-003','3','Standard','2023-10-02','345678901'),
('CARD-004','4','VIP','25','2023-5-11','456789012'),
('CARD-005','5','Standard','25','2024-12-01','567890123');

insert into Categories (category_id,	category_name,description) values
('1','IT','Sách về công nghệ thông tin và lập trình'),
('2','Kinh Te','Sách kinh doanh, tài chính, khởi nghiệp'),
('3','Van Hoc','Tiểu thuyết, truyện ngắn, thơ'),
('4','Ngoai Ngu','Sách học tiếng Anh, Nhật, Hàn'),
('5','Lich Su','Sách nghiên cứu lịch sử, văn hóa');

insert into Loan_Records (loan_id, reader_id, book_id, borrow_date, due_date, return_date) values 
('101','1','1','2023-11-15','2023-11-22','2023-11-20'),
('102','2','2','2023-01-12','2023-8-12','2023-5-12'),
('103','3','3','2024-01-10','2024-01-17','NULL'),
('104','4','4','2023-05-20','2023-05-27','NULL'),
('105','5','5','2024-01-18','2024-01-25','NULL');

insert into Books (book_id, title, author, category_id, price, stock_quantity) values
('1','Clean Code','Robert C. Martin','1','450000','10'),
('2','Dac Nhan Tam','Dale Carnegie','2','150000','50'),
('3','Harry Potter 1','J.K. Rowling','3','250000','5'),
('4','IELTS Reading','Cambridge','4','180000','0'),
('5','Dai Viet Su Ky','Le Van Huu','5','300000','20');

-- Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ. 
select b.book_id, b.title, b.price from Books b
join Categories c on b.category_id = c.category_id
where c.category_name = 'IT'
and b.price > 200000;
-- Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
select reader_id, full_name, email from Readers
where year(created_at) = 2022 and email like'%@gmail.com';
-- Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).
select book_id, title, price from Books
order by price desc
limit 5 offset 2;
--  TRUY VẤN DỮ LIỆU NÂNG CAO
-- Viết truy vấn để hiển thị các thông tin gômg: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.   
select lr.loan_id, r.full_name, b.title,lr.borrow_date, lr.return_date from Loan_Records lr
join Readers r on lr.reader_id = r.reader_id
join Books b on lr.book_id = b.book_id
where lr.return_date is null;
-- Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
select c.category_name, SUM(b.stock_quantity) AS total_stock from Categories c
join Books b on c.category_id = b.category_id
group by c.category_name
having total_stock > 10;
-- Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
select r.full_name
from Readers r
join Membership_Details m on r.reader_id = m.reader_id
where m.membership_level = 'VIP'
  and r.reader_id not in  (
      select lr.reader_id from Loan_Records lr
      join Books b on lr.book_id = b.book_id
      where b.price > 300000
  );
 --  INDEX VÀ VIEW 
 -- Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
create index idx_loan_dates on Loan_Records (borrow_date, return_date);
-- Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả. 
create view vw_overdue_loans as
select lr.loan_id, r.full_name, b.title, lr.borrow_date, lr.due_date from Loan_Records lr
join Readers r on lr.reader_id = r.reader_id
join Books b on lr.book_id = b.book_id
where lr.return_date is null and CURDATE() > lr.due_date;
-- TRIGGER
--  Viết Trigger trg_after_loan_insert
create trigger  trg_after_loan_insert
