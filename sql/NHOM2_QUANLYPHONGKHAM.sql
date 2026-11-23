--Cài đặt CSDL NHÓM 2


---------------------------------------------------------------------------------------------------------------------------------------------------
--DDL:
--Tạo và dùng database:
create database QUANLY_PHONGKHAM;
use QUANLY_PHONGKHAM;

--Bảng CHUC_VU:
create table CHUC_VU (
    MaChucVu char(6) not null primary key,
    TenChucVu nvarchar(50) not null unique,
    MoTa nvarchar(255) not null
);

--Bảng NHAN_VIEN:
create table NHAN_VIEN (
    MaNV char(6) not null primary key,
    HoTen nvarchar(100) not null,
    NgaySinh date not null check (DATEDIFF(year, NgaySinh, GETDATE()) >= 18),
    GioiTinh nvarchar(3) not null check(GioiTinh in (N'Nam', N'Nữ')),
    SDT char(10) not null unique,
    MaChucVu char(6) not null,
    MaNV_QL char(6),

    --Cập nhật mã chức vụ thì sẽ thay đổi bên bảng NHAN_VIEN
    constraint FK_NhanVien_ChucVu foreign key (MaChucVu) references CHUC_VU(MaChucVu) on update cascade,

    --Khóa ngoại đệ quy
    constraint FK_NVQuanLy foreign key (MaNV_QL) references NHAN_VIEN(MaNV) 
);



--Bảng BENH_NHAN:
create table BENH_NHAN (
    MaBN char(8) not null primary key,
    HoTen nvarchar(100) not null,
    NgaySinh date not null check (NgaySinh between '1900-01-01' and getdate()),
    GioiTinh nvarchar(3) not null check (GioiTinh in (N'Nam', N'Nữ')),
    DiaChi nvarchar(200) not null,

    --SQL Server không cho lưu 2 giá trị NULL trong 1 cột UNIQUE nhưng các hệ quản trị CSDL khác cho phép.
    SoBHYT char(15) unique,

    SDT char(10) not null,
    SoTaiKhoan varchar(20)
);

--Bảng DICH_VU:
create table DICH_VU (
    MaDV varchar(6) not null primary key,
    TenDV nvarchar(100) not null,
    DonViTinh nvarchar(20) not null,
    DonGiaNiemYet decimal(12,0) not null check (DonGiaNiemYet > 0)
);

--Bảng THUOC_VTYT:
create table THUOC_VTYT (
    MaThuoc char(8) not null primary key,
    TenThuoc nvarchar(200) not null,
    HamLuong nvarchar(50),
    DonViTinh nvarchar(10) not null,
    QuyCach nvarchar(50),
    DonGiaNiemYet decimal(12,0) not null check (DonGiaNiemYet > 0) 
);

--Bảng BENH:
create table BENH (
    MaBenh varchar(10) not null primary key,
    TenBenh nvarchar(100) not null,
    MoTa nvarchar(255) not null,
    MaChuongICD varchar(10) not null
);

--Bảng NGUOI_NHA:
create table NGUOI_NHA (
    MaBN char(8) not null,
    SDTLienHe char(10) not null,
    HoTenNguoiNha nvarchar(100) not null,
    MoiQuanHe nvarchar(20) not null,
    constraint PK_NguoiNha primary key (MaBN, SDTLienHe),

    --Bệnh nhân bị cập nhật hay xóa sẽ kéo theo người nhà
    constraint FK_BenhNhan_NguoiNha foreign key (MaBN) references BENH_NHAN(MaBN) on update cascade on delete cascade
);

--Bảng PHIEU_KHAM:
create table PHIEU_KHAM (
    SoPhieu char(6) not null primary key,
    KyHieu char(7) not null,
    NgayLap datetime not null default getdate() check (NgayLap <= getdate()),
    KhuThuTien nvarchar(50) not null,
    KhuChiDinh nvarchar(50) not null,
    TienTamUng decimal(12,0) not null default 0 check (TienTamUng >= 0),
    MaNVThuNgan char(6) not null,
    MaBN char(8) not null,
    
    --Cập nhật nhân viên thì sẽ thay đổi trong bảng PHIEU_KHAM
    constraint FK_PhieuKham_NhanVien foreign key (MaNVThuNgan) references NHAN_VIEN(MaNV) on update cascade,

    --Cập nhật bệnh nhân thì sẽ thay đổi trong bảng PHIEU_KHAM
    constraint FK_PhieuKham_BenhNhan foreign key (MaBN) references BENH_NHAN(MaBN) on update cascade
);


--Bảng CHI_TIET_DV:
create table CHI_TIET_DV (
    SoPhieu char(6) not null,
    MaDV varchar(6) not null,
    MaNVThucHien char(6) not null,
    NhomChiTra nvarchar(10) not null check (NhomChiTra in (N'BHYT', N'Thu phí', N'Dịch vụ')),
    SoLuong int not null default 1 check (SoLuong >= 1),
    DonGiaThucTe decimal(12,0) not null check (DonGiaThucTe >= 0),
    TyLeBHYT decimal(5,2) not null default 0 check (TyLeBHYT between 0 and 100),
    constraint PK_CTDV primary key (SoPhieu, MaDV, NhomChiTra, MaNVThucHien),
    --Phiếu khám bị cập nhật sẽ thay đổi trong CHI_TIET_DV
    constraint FK_CTDV_PhieuKham foreign key (SoPhieu) references PHIEU_KHAM(SoPhieu) on update cascade,

    --Dịch vụ bị cập nhật sẽ thay đổi trong bảng CHI_TIET_DV
    constraint FK_CTDV_DichVu foreign key (MaDV) references DICH_VU(MaDV) on update cascade,

    --Khóa ngoại tham chiếu tới NHAN_VIEN
    constraint FK_CTDV_NhanVien foreign key (MaNVThucHien) references NHAN_VIEN(MaNV)

);

--Bảng CHAN_DOAN:
create table CHAN_DOAN (
    MaBenh varchar(10) not null,
    SoPhieu char(6) not null,
    MaNVChanDoan char(6) not null,
    LoaiChanDoan nvarchar(20) not null check (LoaiChanDoan in (N'Bệnh chính', N'Bệnh kèm theo')),
    constraint PK_ChanDoan primary key (MaBenh, SoPhieu, MaNVChanDoan),
    
    --Bệnh bị cập nhật sẽ thay đổi trong bảng CHAN_DOAN
    constraint FK_ChanDoan_Benh foreign key (MaBenh) references BENH(MaBenh) on update cascade,

    --Phiếu khám bị cập nhật sẽ thay đổi trong CHAN_DOAN
    constraint FK_ChanDoan_PhieuKham foreign key (SoPhieu) references PHIEU_KHAM(SoPhieu) on update cascade,

    --Khóa ngoại tham chiếu tới NHAN_VIEN
    constraint FK_ChanDoan_NhanVien foreign key (MaNVChanDoan) references NHAN_VIEN(MaNV)
);

--Bảng DON_THUOC:
create table DON_THUOC (
    SoPhieu char(6) not null,
    MaThuoc char(8) not null,
    MaNVChiDinh char(6) not null,
    NhomChiTra nvarchar(10) not null check (NhomChiTra in (N'BHYT', N'Thu phí', N'Dịch vụ')),
    SoLuong int not null check (SoLuong >= 1),
    DonGiaThucTe decimal(12,0) not null check (DonGiaThucTe >= 0),
    TyLeBHYT decimal(5,2) not null default 0 check (TyLeBHYT between 0 and 100),
    LieuDung nvarchar(100) not null,
    CachDung nvarchar(100) not null,
    ThoiGianDung nvarchar(50) not null,
    constraint PK_DT primary key (SoPhieu, MaThuoc, NhomChiTra, MaNVChiDinh),

    --Phiếu khám bị cập nhật sẽ thay đổi trong DON_THUOC
    constraint FK_DT_PhieuKham foreign key (SoPhieu) references PHIEU_KHAM(SoPhieu) on update cascade,

    --Thuốc hay VTYT bị cập nhật sẽ thay đổi trong bảng DON_THUOC
    constraint FK_CDT_ThuocVTYT foreign key (MaThuoc) references THUOC_VTYT(MaThuoc) on update cascade,

    --Khóa ngoại tham chiếu tới NHAN_VIEN
    constraint FK_DT_NhanVien foreign key (MaNVChiDinh) references NHAN_VIEN(MaNV)
);






-----------------------------------------------------------------------------------------------------------------------------
-- DML: 

-- 1. Bảng CHUC_VU
INSERT INTO CHUC_VU (MaChucVu, TenChucVu, MoTa) VALUES
('CV1001', N'Trưởng khoa', N'Quản lý chuyên môn, phân công lịch trực và nhân sự toàn khoa'),
('CV1002', N'Bác sĩ điều trị', N'Thăm khám lâm sàng, chẩn đoán bệnh, ra y lệnh điều trị và kê đơn thuốc'),
('CV1003', N'Bác sĩ phẫu thuật', N'Chủ trì và thực hiện các ca phẫu thuật, thủ thuật can thiệp'),
('CV1004', N'Điều dưỡng', N'Thực hiện y lệnh, cấp phát thuốc, theo dõi và chăm sóc người bệnh'),
('CV1005', N'Bác sĩ chẩn đoán hình ảnh', N'Thực hiện và đọc kết quả siêu âm, chụp X-quang, CT Scanner, MRI'),
('CV1006', N'Bác sĩ xét nghiệm', N'Thực hiện và phân tích các xét nghiệm huyết học, sinh hóa, miễn dịch, vi sinh'),
('CV1007', N'Thu ngân', N'Tiếp nhận phiếu thu, thu tiền tạm ứng, xuất hóa đơn và quyết toán viện phí'),
('CV1008', N'Dược sĩ thủ kho', N'Quản lý xuất nhập kho, bảo quản và cấp phát thuốc, vật tư y tế');


-- 2. Bảng NHAN_VIEN
INSERT INTO NHAN_VIEN (MaNV, HoTen, NgaySinh, GioiTinh, SDT, MaChucVu, MaNV_QL) VALUES
('NV0001', N'PGS.TS. Trần Văn Minh', '1970-01-10', N'Nam', '0905183920', 'CV1001', NULL),
('NV0002', N'ThS.BS. Nguyễn Thị Lan', '1982-05-14', N'Nữ', '0914294018', 'CV1002', 'NV0001'),
('NV0003', N'BSCKI. Lê Hoàng Nam', '1985-09-20', N'Nam', '0983105928', 'CV1002', 'NV0001'),
('NV0004', N'BSCKII. Trần Đình Quang', '1980-03-25', N'Nam', '0935719284', 'CV1003', 'NV0001'),
('NV0005', N'CNĐD. Phạm Thị Mai', '1988-12-05', N'Nữ', '0774819205', 'CV1004', 'NV0001'),
('NV0006', N'ĐD. Hoàng Văn Hùng', '1995-03-18', N'Nam', '0836291840', 'CV1004', 'NV0005'),
('NV0007', N'ĐD. Vũ Thị Hoa', '1996-07-22', N'Nữ', '0905928174', 'CV1004', 'NV0005'),
('NV0008', N'ThS.BS. Đặng Văn Khoa', '1990-10-11', N'Nam', '0919482015', 'CV1005', 'NV0001'),
('NV0009', N'BS. Bùi Thị Ngọc', '1993-02-28', N'Nữ', '0708492018', 'CV1005', 'NV0001'),
('NV0010', N'BSCKI. Phan Quốc Tuấn', '1986-11-15', N'Nam', '0978391052', 'CV1006', 'NV0001'),
('NV0011', N'CNXN. Lê Thị Bích', '1994-06-20', N'Nữ', '0859301842', 'CV1006', 'NV0010'),
('NV0012', N'Nguyễn Thị Trinh', '1994-04-12', N'Nữ', '0948192038', 'CV1007', 'NV0001'),
('NV0013', N'Hồ Thanh Tâm', '1997-08-19', N'Nữ', '0967204918', 'CV1007', 'NV0001'),
('NV0014', N'DS. Ngô Đình Triết', '1987-06-15', N'Nam', '0935829104', 'CV1008', 'NV0001'),
('NV0015', N'DS. Dương Thùy Linh', '1992-11-03', N'Nữ', '0793840291', 'CV1008', 'NV0014');


-- 3. Bảng BENH_NHAN
INSERT INTO BENH_NHAN (MaBN, HoTen, NgaySinh, GioiTinh, DiaChi, SoBHYT, SDT, SoTaiKhoan) VALUES
('26000011', N'Nguyễn Văn An', '1985-03-12', N'Nam', N'45 Nguyễn Trãi, P. Hải Châu, TP. Đà Nẵng', 'DN4481234567890', '0905381942', '0041000382914'),
('26000012', N'Trần Thị Mai', '2009-07-15', N'Nữ', N'12 Lê Lợi, P. Hải Châu, TP. Đà Nẵng', 'HS4481234567891', '0983194052', '103872914028'),
('26000023', N'Lê Hoàng Long', '1978-11-20', N'Nam', N'218 Cách Mạng Tháng 8, P. Cẩm Lệ, TP. Đà Nẵng', NULL, '0935172849', NULL),
('26000024', N'Phạm Thị Hương', '1998-05-04', N'Nữ', N'34 Điện Biên Phủ, P. Thanh Khê, TP. Đà Nẵng', 'DN4481234567893', '0775492816', '19036281940125'),
('26000035', N'Hoàng Văn Tuấn', '1965-09-30', N'Nam', N'87 Hoàng Văn Thụ, P. Hải Châu, TP. Đà Nẵng', 'DN4481234567894', '0914285931', NULL),
('26000136', N'Vũ Thị Lan', '2000-12-01', N'Nữ', N'160 Hùng Vương, P. Hải Châu, TP. Đà Nẵng', 'GD4481234567895', '0905824190', '0451000391824'),
('26000147', N'Đặng Minh Quân', '1983-04-18', N'Nam', N'52 Trường Chinh, P. An Khê, TP. Đà Nẵng', 'DN4481234567896', '0979401825', '21510001948201'),
('26000168', N'Bùi Thị Thanh', '2005-08-22', N'Nữ', N'210 Nguyễn Văn Linh, P. Thanh Khê, TP. Đà Nẵng', 'SV4481234567897', '0836195724', NULL),
('26000169', N'Ngô Quốc Bảo', '1995-06-14', N'Nam', N'74 Bạch Đằng, P. Hải Châu, TP. Đà Nẵng', 'GD4481234567898', '0708392154', '8201948301'),
('26000210', N'Dương Thu Hà', '1989-02-25', N'Nữ', N'95 Quang Trung, P. Hải Châu, TP. Đà Nẵng', 'DN4481234567899', '0919385021', '101874920183'),
('26000211', N'Lý Hải Nam', '1970-10-10', N'Nam', N'18 Lê Duẩn, P. Hải Châu, TP. Đà Nẵng', 'DN4481234567900', '0905471938', NULL),
('26000212', N'Hồ Thị Ngọc', '1994-01-05', N'Nữ', N'63 Hàm Nghi, P. Thanh Khê, TP. Đà Nẵng', 'GD4481234567901', '0948291037', '0381000492817'),
('26000223', N'Đỗ Thành Đạt', '1988-07-19', N'Nam', N'105 Đường 2 Tháng 9, P. Hòa Cường, TP. Đà Nẵng', 'DN4481234567902', '0967382914', '56110002948190'),
('26000244', N'Tạ Thị Mây', '2008-03-30', N'Nữ', N'39 Trần Phú, P. Hải Châu, TP. Đà Nẵng', 'HS4481234567903', '0794820153', NULL),
('26000245', N'Trần Văn Đức', '2003-03-30', N'Nam', N'112 Phan Châu Trinh, P. Hải Châu, TP. Đà Nẵng', 'DN4481234567904', '0859302814', NULL);


-- 4. Bảng DICH_VU
INSERT INTO DICH_VU (MaDV, TenDV, DonViTinh, DonGiaNiemYet) VALUES
('MT87', N'Siêu âm', N'Lần', 196000),
('MT89', N'Dịch vụ khác', N'Lần', 24100),
('MT92', N'Giường bệnh', N'Ngày', 185100),
('MT94', N'Phẫu thuật', N'Ca', 661000),
('MT111', N'Dịch vụ tổng hợp', N'Lần', 2600000),
('MT112', N'Thủ thuật', N'Lần', 34000);


-- 5. Bảng THUOC_VTYT
----Đơn giá niêm yết chuẩn của BHYT.
INSERT INTO THUOC_VTYT (MaThuoc, TenThuoc, HamLuong, DonViTinh, QuyCach, DonGiaNiemYet) VALUES
('TH000001', N'Paracetamol', '500mg', N'Viên', N'Hộp 10 vỉ x 10 viên', 500),
('TH000002', N'Amoxicillin', '500mg', N'Viên', N'Hộp 10 vỉ x 10 viên', 2000),
('TH000003', N'Omeprazole', '20mg', N'Viên', N'Hộp 3 vỉ x 10 viên', 3000),
('TH000004', N'Cefuroxim', '500mg', N'Viên', N'Hộp 2 vỉ x 10 viên', 6000),
('TH000005', N'Berberin', '50mg', N'Viên', N'Lọ 100 viên', 300),
('TH000006', N'Salbutamol', '4mg', N'Viên', N'Hộp 10 vỉ x 10 viên', 400),
('TH000007', N'Amlodipin', '5mg', N'Viên', N'Hộp 3 vỉ x 10 viên', 1200),
('TH000008', N'Metformin', '850mg', N'Viên', N'Hộp 5 vỉ x 10 viên', 1500),
('TH000009', N'Insulin Regular', '100IU/ml', N'Lọ', N'Hộp 1 lọ 10ml', 120000),
('TH000010', N'Dung dịch Natri Clorid', '0.9%', N'Chai', N'Chai nhựa 500ml', 10000),

--Một số loại vật tư y tế không có hàm lượng
('TH000011', N'Bơm tiêm vô trùng', NULL, N'Cái', N'Hộp 100 cái 5ml', 2000),
('TH000012', N'Kim tiêm y tế', NULL, N'Cái', N'Hộp 100 cái 23G', 1000),
('TH000013', N'Gạc y tế tiệt trùng', NULL, N'Gói', N'Gói 10 miếng', 5000),


('TH000014', N'Cồn y tế Ethanol', '70 độ', N'Chai', N'Chai 500ml', 20000),
('TH000015', N'Vitamin C', '500mg/5ml', N'Ống', N'Hộp 10 ống', 4000);


-- 6. Bảng BENH
--Bệnh theo đúng ICD-10 quốc tế.
INSERT INTO BENH (MaBenh, TenBenh, MoTa, MaChuongICD) VALUES
('J00', N'Viêm mũi họng cấp (Cảm lạnh)', N'Hắt hơi, chảy nước mũi, nghẹt mũi, đau rát họng', 'CH10'),
('I10', N'Tăng huyết áp vô căn', N'Huyết áp tâm thu >= 140 mmHg hoặc tâm trương >= 90 mmHg', 'CH09'),
('E11.9', N'Đái tháo đường týp 2', N'Tăng glucose máu mạn tính, khát nhiều, tiểu nhiều', 'CH04'),
('K29.7', N'Viêm dạ dày, không đặc hiệu', N'Cồn cào, đau tức thượng vị, ợ chua, khó tiêu', 'CH11'),
('J20.9', N'Viêm phế quản cấp, không đặc hiệu', N'Ho khan hoặc ho có đờm, khò khè, sốt nhẹ', 'CH10'),
('J18.9', N'Viêm phổi, không đặc hiệu', N'Sốt cao, khó thở, ho có đờm đặc, ran ẩm đáy phổi', 'CH10'),
('K30', N'Chứng khó tiêu', N'Đầy bụng, khó tiêu, ậm ạch sau khi ăn', 'CH11'),
('M54.5', N'Đau vùng thắt lưng', N'Đau nhức cơ xương khớp, hạn chế vận động cột sống lưng', 'CH13'),
('J45.9', N'Hen phế quản, không đặc hiệu', N'Cơn khó thở rít, khò khè xuất hiện về đêm hoặc sáng sớm', 'CH10'),
('E03.9', N'Suy giáp, không đặc hiệu', N'Mệt mỏi, sợ lạnh, tăng cân, da khô, mạch chậm', 'CH04'),
('N39.0', N'Nhiễm trùng đường tiết niệu', N'Đi tiểu buốt, tiểu rắt, nước tiểu đục, đau tức vùng hạ vị', 'CH14'),
('L30.9', N'Viêm da, không đặc hiệu', N'Ngứa, xuất hiện ban đỏ, sẩn mụn nước ngoài da', 'CH12'),
('H10.9', N'Viêm kết mạc, không đặc hiệu', N'Đỏ mắt, cộm xốn, ngứa mắt, tiết nhiều rỉ mắt', 'CH07'),
('K80.2', N'Sỏi túi mật không viêm', N'Đau quặn từng cơn vùng hạ sườn phải lan lên vai phải', 'CH11'),
('G43.9', N'Đau nửa đầu (Migraine)', N'Đau nửa đầu theo nhịp mạch, sợ ánh sáng và tiếng ồn', 'CH06');

-- 7. Bảng NGUOI_NHA
INSERT INTO NGUOI_NHA (MaBN, SDTLienHe, HoTenNguoiNha, MoiQuanHe) VALUES
('26000011', '0905918273', N'Trần Thị Thu', N'Vợ'),
('26000012', '0914829104', N'Trần Văn Hùng', N'Bố'),
('26000023', '0983719205', N'Lê Hoàng Nam', N'Con'),
('26000024', '0935619284', N'Nguyễn Văn Khang', N'Chồng'),
('26000035', '0774918203', N'Hoàng Văn Dũng', N'Con'),
('26000136', '0836910284', N'Vũ Văn Đạt', N'Bố'),
('26000147', '0905102948', N'Đặng Thị Kim', N'Vợ'),
('26000168', '0919203847', N'Bùi Văn Tám', N'Bố'),
('26000210', '0978491028', N'Dương Văn Hải', N'Chồng'),
('26000211', '0859201847', N'Lý Hải Đăng', N'Con'),
('26000212', '0948301928', N'Trần Văn Trọng', N'Chồng'),
('26000223', '0967192840', N'Đỗ Thị Thúy', N'Vợ'),
('26000244', '0935820194', N'Tạ Văn Long', N'Bố');

-- 8. Bảng PHIEU_KHAM
-- Khu Thu Tiền và Khu Chỉ Định có thể khác nhau.
-- Chỉ bệnh nhân nội trú mới đóng tạm ứng.
INSERT INTO PHIEU_KHAM (SoPhieu, KyHieu, NgayLap, KhuThuTien, KhuChiDinh, TienTamUng, MaNVThuNgan, MaBN) VALUES
('676200', '1K24TLT', '2026-07-23 07:30:00', N'Thu VP Ngoại trú', N'Thu VP Ngoại trú', 0, 'NV0012', '26000011'),
('676201', '1K24TLT', '2026-07-23 09:15:00', N'Thu VP Ngoại trú', N'Thu VP Ngoại trú', 0, 'NV0012', '26000012'),
('676202', '1K24TLT', '2026-07-24 08:00:00', N'Thu VP nội trú A', N'Thu VP nội trú A', 1500000, 'NV0013', '26000023'),
('676203', '1K24TLT', '2026-07-24 10:45:00', N'Thu VP BHYT', N'Thu VP BHYT', 0, 'NV0013', '26000024'),
('676204', '1K24TLT', '2026-07-25 08:30:00', N'Thu VP nội trú A', N'Thu VP nội trú A', 5000000, 'NV0012', '26000035'),
('676205', '1K24TLT', '2026-07-25 14:10:00', N'Thu VP BHYT', N'Thu VP BHYT', 0, 'NV0012', '26000136'),
('676206', '1K24TLT', '2026-07-26 09:00:00', N'Thu VP nội trú B', N'Thu VP nội trú B', 500000, 'NV0013', '26000147'),
('676207', '1K24TLT', '2026-07-26 15:20:00', N'Thu VP Ngoại trú', N'Thu VP Ngoại trú', 0, 'NV0013', '26000168'),
('676208', '1K24TLT', '2026-07-27 07:45:00', N'Thu VP BHYT', N'Thu VP BHYT', 0, 'NV0012', '26000169'),
('676209', '1K24TLT', '2026-07-27 11:15:00', N'Thu VP Ngoại trú', N'Thu VP Ngoại trú', 0, 'NV0012', '26000210'),
('676210', '1K24TLT', '2026-07-28 08:15:00', N'Thu VP nội trú A', N'Thu VP nội trú A', 5000000, 'NV0013', '26000211'),
('676211', '1K24TLT', '2026-07-28 13:45:00', N'Thu VP Ngoại trú', N'Thu VP Ngoại trú', 0, 'NV0013', '26000212'),
('676212', '1K24TLT', '2026-07-29 10:00:00', N'Thu VP nội trú B', N'Thu VP nội trú B', 7000000, 'NV0012', '26000223'),
('676213', '1K24TLT', '2026-07-29 14:30:00', N'Thu VP BHYT', N'Thu VP BHYT', 0, 'NV0012', '26000244'),
('676214', '1K24TLT', '2026-07-30 08:50:00', N'Thu VP Ngoại trú', N'Thu VP Ngoại trú', 0, 'NV0013', '26000245');


-- 9. Bảng CHI_TIET_DV 
--Đơn giá thực tế tùy theo nhóm chi trả là BHYT/Thu phí hay Dịch vụ sẽ khác nhau.
--Nếu là BHYT/Thu phí sẽ đúng giá gốc của Bộ Y Tế quy định.
INSERT INTO CHI_TIET_DV (SoPhieu, MaDV, MaNVThucHien, NhomChiTra, SoLuong, DonGiaThucTe, TyLeBHYT) VALUES
('676200', 'MT89', 'NV0002', N'BHYT', 1, 24100, 80.00),
('676201', 'MT87', 'NV0008', N'BHYT', 1, 196000, 80.00),

--Bệnh nhân không có BHYT.
('676202', 'MT87', 'NV0009', N'Thu phí', 1, 196000, 0.00),
('676202', 'MT92', 'NV0005', N'Thu phí', 3, 185100, 0.00),


('676203', 'MT87', 'NV0008', N'BHYT', 1, 196000, 80.00),
('676204', 'MT92', 'NV0005', N'BHYT', 4, 185100, 80.00),
('676204', 'MT111', 'NV0003', N'Dịch vụ', 1, 9600000, 0.00),
('676205', 'MT89', 'NV0002', N'BHYT', 1, 24100, 80.00),
('676206', 'MT112', 'NV0004', N'BHYT', 1, 34000, 80.00),
('676206', 'MT92', 'NV0006', N'BHYT', 2, 185100, 80.00),
('676207', 'MT87', 'NV0009', N'BHYT', 1, 196000, 80.00),
('676208', 'MT112', 'NV0003', N'BHYT', 1, 34000, 80.00),
('676209', 'MT87', 'NV0008', N'BHYT', 1, 196000, 80.00),
('676210', 'MT92', 'NV0007', N'BHYT', 3, 185100, 80.00),
('676210', 'MT112', 'NV0004', N'Dịch vụ', 1, 5593000, 0.00),
('676211', 'MT89', 'NV0002', N'BHYT', 1, 24100, 80.00),
('676212', 'MT94', 'NV0004', N'Dịch vụ', 1, 5415000, 0.00),
('676212', 'MT92', 'NV0005', N'BHYT', 4, 185100, 80.00),
('676213', 'MT87', 'NV0008', N'BHYT', 1, 196000, 80.00),
('676214', 'MT89', 'NV0003', N'BHYT', 1, 24100, 80.00);


-- 10. Bảng CHAN_DOAN 
--Ngoài bệnh chính, bệnh nhân có thể mắc bệnh kèm.
INSERT INTO CHAN_DOAN (MaBenh, SoPhieu, MaNVChanDoan, LoaiChanDoan) VALUES
('J00', '676200', 'NV0002', N'Bệnh chính'),
('I10', '676201', 'NV0003', N'Bệnh chính'),
('E11.9', '676202', 'NV0002', N'Bệnh chính'),
('I10', '676202', 'NV0002', N'Bệnh kèm theo'),
('K29.7', '676203', 'NV0003', N'Bệnh chính'),
('J18.9', '676204', 'NV0002', N'Bệnh chính'),
('J20.9', '676205', 'NV0003', N'Bệnh chính'),
('M54.5', '676206', 'NV0004', N'Bệnh chính'),
('K30', '676207', 'NV0002', N'Bệnh chính'),
('H10.9', '676208', 'NV0003', N'Bệnh chính'),
('E03.9', '676209', 'NV0002', N'Bệnh chính'),
('J45.9', '676210', 'NV0003', N'Bệnh chính'),
('I10', '676210', 'NV0003', N'Bệnh kèm theo'),
('L30.9', '676211', 'NV0002', N'Bệnh chính'),
('K80.2', '676212', 'NV0004', N'Bệnh chính'),
('N39.0', '676213', 'NV0003', N'Bệnh chính'),
('G43.9', '676214', 'NV0002', N'Bệnh chính');


-- 11. Bảng DON_THUOC 
--Đơn giá thực tế tùy theo nhóm chi trả là BHYT/Thu phí hay Dịch vụ sẽ khác nhau.
--Nếu là BHYT/Thu phí sẽ đúng giá gốc của Bộ Y Tế quy định.
INSERT INTO DON_THUOC (SoPhieu, MaThuoc, MaNVChiDinh, NhomChiTra, SoLuong, DonGiaThucTe, TyLeBHYT, LieuDung, CachDung, ThoiGianDung) VALUES
('676200', 'TH000001', 'NV0014', N'BHYT', 15, 500, 80.00, N'1 viên/lần, ngày 3 lần', N'Uống sau ăn khi sốt', N'05 ngày'),
('676201', 'TH000007', 'NV0015', N'BHYT', 30, 1200, 80.00, N'1 viên/lần, ngày 1 lần', N'Uống buổi sáng', N'30 ngày'),

----Bệnh nhân không có BHYT.
('676202', 'TH000008', 'NV0014', N'Thu phí', 60, 1500, 0.00, N'1 viên/lần, ngày 2 lần', N'Uống cùng bữa ăn', N'30 ngày'),
('676202', 'TH000007', 'NV0014', N'Thu phí', 30, 1200, 0.00, N'1 viên/lần, ngày 1 lần', N'Uống buổi sáng', N'30 ngày'),

('676203', 'TH000003', 'NV0015', N'BHYT', 14, 3000, 80.00, N'1 viên/lần, ngày 2 lần', N'Uống trước ăn 30 phút', N'07 ngày'),
('676203', 'TH000002', 'NV0015', N'BHYT', 28, 2000, 80.00, N'2 viên/lần, ngày 2 lần', N'Uống sau ăn', N'07 ngày'),
('676204', 'TH000004', 'NV0014', N'BHYT', 14, 6000, 80.00, N'1 viên/lần, ngày 2 lần', N'Uống sau ăn', N'07 ngày'),
('676204', 'TH000001', 'NV0014', N'BHYT', 10, 500, 80.00, N'1 viên/lần khi sốt', N'Uống sau ăn', N'Khi sốt'),
('676205', 'TH000002', 'NV0015', N'BHYT', 20, 2000, 80.00, N'2 viên/lần, ngày 2 lần', N'Uống sau ăn', N'05 ngày'),
('676206', 'TH000001', 'NV0014', N'BHYT', 15, 500, 80.00, N'1 viên/lần, ngày 3 lần', N'Uống sau ăn khi đau', N'05 ngày'),
('676207', 'TH000005', 'NV0015', N'BHYT', 30, 300, 80.00, N'2 viên/lần, ngày 3 lần', N'Uống sau ăn', N'05 ngày'),
('676208', 'TH000015', 'NV0014', N'BHYT', 10, 4000, 80.00, N'1 ống/lần, ngày 1 lần', N'Uống buổi sáng sau ăn', N'10 ngày'),
('676209', 'TH000015', 'NV0015', N'BHYT', 20, 4000, 80.00, N'1 ống/lần, ngày 2 lần', N'Uống sau ăn sáng, trưa', N'10 ngày'),
('676210', 'TH000006', 'NV0014', N'BHYT', 20, 400, 80.00, N'1 viên/lần, ngày 2 lần', N'Uống sau ăn', N'10 ngày'),
('676210', 'TH000010', 'NV0014', N'BHYT', 2, 10000, 80.00, N'1 chai/ngày', N'Truyền tĩnh mạch chậm', N'02 ngày'),
('676211', 'TH000015', 'NV0015', N'BHYT', 10, 4000, 80.00, N'1 ống/lần, ngày 1 lần', N'Uống sau ăn sáng', N'10 ngày'),
('676212', 'TH000010', 'NV0014', N'BHYT', 4, 10000, 80.00, N'1 chai/ngày truyền dịch', N'Truyền tĩnh mạch', N'04 ngày'),
('676212', 'TH000011', 'NV0014', N'Dịch vụ', 4, 3000, 0.00, N'1 cái/lần tiêm thuốc', N'Tiêm thuốc hậu phẫu', N'Hậu phẫu'),
('676212', 'TH000013', 'NV0014', N'BHYT', 2, 5000, 80.00, N'Thay băng vết mổ 1 lần/ngày', N'Băng bó vết mổ', N'02 ngày'),
('676213', 'TH000004', 'NV0015', N'BHYT', 14, 6000, 80.00, N'1 viên/lần, ngày 2 lần', N'Uống sau ăn', N'07 ngày'),
('676214', 'TH000001', 'NV0015', N'BHYT', 10, 500, 80.00, N'1 viên/lần khi đau đầu', N'Uống sau ăn', N'Khi có cơn');

--12. Phòng khám cần cập nhật đơn giá niêm yết mới cho dịch vụ thủ thuật có mã 'MT112' từ 34000 VNĐ thành 39000 VNĐ.
UPDATE DICH_VU 
SET DonGiaNiemYet = 39000 
WHERE MaDV = 'MT112';

--13. Bệnh nhân Vũ Thị Lan (mã '26000136') cần thay đổi số điện thoại thành '0331356751' và địa chỉ thành '456 Nguyễn Thị Minh Khai, P. Hải Châu, TP. Đà Nẵng'.
UPDATE BENH_NHAN 
SET SDT = '0331356751', DiaChi = N'456 Nguyễn Thị Minh Khai, P. Hải Châu, TP. Đà Nẵng' 
WHERE MaBN = '26000136';

--14. Thu ngân cần xóa thông tin người nhà của bệnh nhân Bùi Thị Thanh (mã '26000168') có số điện thoại liên hệ là '0919203847'
DELETE FROM NGUOI_NHA 
WHERE MaBN = '26000168' AND SDTLienHe = '0919203847';

--15. Phòng khám cần xóa dòng chỉ định dịch vụ Thủ thuật (MT112) diện Dịch vụ trên phiếu '676210'.
DELETE FROM CHI_TIET_DV 
WHERE SoPhieu = '676210' AND MaDV = 'MT112' AND NhomChiTra = N'Dịch vụ';





--------------------------------------------------------------------------------------------------------------
--DQL:
--1. Phòng khám triển khai chương trình sàng lọc sức khỏe định kì cho người trong độ tuổi lao động (sinh từ 1990 đến 2005) đang sống tại phường Hải Châu, cần danh sách xếp từ lớn tuổi đến nhỏ tuổi để gọi mời theo thứ tự.
SELECT MaBN, HoTen, NgaySinh, GioiTinh, DiaChi, SDT
FROM BENH_NHAN
WHERE DiaChi LIKE N'%P. Hải Châu%' --Lọc theo phường
AND NgaySinh BETWEEN '1990-01-01' AND '2005-12-31' --Lọc theo độ tuổi
ORDER BY NgaySinh ASC; --Người sinh sớm nhất lên đầu

--2. Bác sĩ trực cần tra cứu nhanh thông tin, triệu chứng của các mặt bệnh thuộc chuyên khoa Hô hấp (CH10) và Tiêu hóa (CH11) để đối chiếu biểu hiện lâm sàng.
SELECT MaBenh, TenBenh, MoTa, MaChuongICD    
FROM BENH
WHERE MaChuongICD IN ('CH10', 'CH11') --Chỉ xét 2 chương cần thống kê
ORDER BY MaChuongICD ASC,  TenBenh ASC;

--3. Cần rà soát 3 phiếu khám có số tiền tạm ứng cao nhất (trong khoảng từ 500.000 đến 10.000.000 đồng) để rà soát chi phí thực tế phát sinh và chuẩn bị sẵn thủ tục quyết toán khi xuất viện . 
--3 phiếu khám có tiền tạm ứng cao nhất
SELECT TOP 3 SoPhieu, CAST(NgayLap as DATE) as NgayLap, KhuThuTien, TienTamUng, MaBN
FROM PHIEU_KHAM
WHERE TienTamUng BETWEEN 500000 AND 10000000  --Chỉ lấy phiếu khám có tạm ứng hợp lệ
ORDER BY TienTamUng DESC, SoPhieu ASC;  --Tạm ứng cao nhất lên đầu

--4. Dược sĩ thủ kho cần lập danh sách các loại thuốc đóng gói theo hộp, tính theo viên, lọ hoặc ống để kiểm kê định kỳ, xếp theo đơn giá giảm dần để ưu tiên kiểm tra các mặt hàng giá trị cao.
-- Thuốc đóng gói theo hộp, đơn vị tính là viên, lọ hoặc ống
SELECT MaThuoc, TenThuoc, HamLuong, DonViTinh, QuyCach, DonGiaNiemYet
FROM THUOC_VTYT
WHERE DonViTinh IN (N'Viên', N'Lọ', N'Ống')  --Lọc theo đơn vị tính
AND QuyCach LIKE N'Hộp%' --Quy cách bắt đầu bằng "Hộp"
ORDER BY DonGiaNiemYet DESC;  --Giá cao nhất lên đầu

--5. Bộ phận thu ngân cần xem chi tiết các dịch vụ đã chỉ định trên từng phiếu khám, kèm tên bệnh nhân, nhóm chi trả và thành tiền để đối chiếu viện phí.
--Chi tiết dịch vụ trên từng phiếu khám
SELECT pk.SoPhieu, CAST(pk.NgayLap AS DATE) AS NgayLap, bn.HoTen, dv.TenDV, ct.NhomChiTra,
       ct.SoLuong,
      ct.DonGiaThucTe,
      ct.SoLuong * ct.DonGiaThucTe  AS ThanhTien --Thành tiền = số lượng * đơn giá thực tế
FROM PHIEU_KHAM pk
INNER JOIN BENH_NHAN bn ON bn.MaBN = pk.MaBN
INNER JOIN CHI_TIET_DV ct ON ct.SoPhieu = pk.SoPhieu
INNER JOIN DICH_VU dv ON dv.MaDV = ct.MaDV
ORDER BY pk.SoPhieu; 

--6. Phòng khám cần xem chi tiết thuốc/vật tư đã cấp phát trên từng phiếu khám, kèm thu ngân lập, phần BHYT chi trả và phần bệnh nhân phải trả của từng dòng. 
-- Chi tiết thuốc/vật tư, tiền BHYT và tiền bệnh nhân trả 
SELECT pk.SoPhieu, bn.HoTen AS BenhNhan, nv.HoTen AS ThuNgan, t.TenThuoc,
      ct.SoLuong * ct.DonGiaThucTe AS ThanhTien,
       CAST(ct.SoLuong * ct.DonGiaThucTe * ct.TyLeBHYT / 100.0 AS DECIMAL(12,0))  AS TienBHYTTra, --TyLeBHYT tính theo %
     ct.SoLuong * ct.DonGiaThucTe
              - CAST(ct.SoLuong * ct.DonGiaThucTe * ct.TyLeBHYT / 100.0 AS DECIMAL(12,0)) AS TienBNTra
FROM PHIEU_KHAM pk
INNER JOIN BENH_NHAN bn ON bn.MaBN = pk.MaBN
INNER JOIN NHAN_VIEN nv ON nv.MaNV = pk.MaNVThuNgan
INNER JOIN DON_THUOC ct ON ct.SoPhieu = pk.SoPhieu
INNER JOIN THUOC_VTYT t ON t.MaThuoc = ct.MaThuoc
ORDER BY pk.SoPhieu;

--7. Điều dưỡng muốn xem các bệnh nhân không có người nhà đi kèm để phân công hỗ trợ trong công tác khám chữa bệnh.
-- Danh sách bệnh nhân không có người nhà đi cùng.
SELECT bn.MaBN, bn.HoTen, bn.GioiTinh, DATEDIFF(YEAR, bn.NgaySinh, GETDATE()) AS Tuoi,
bn.DiaChi, bn.SDT
FROM BENH_NHAN bn
LEFT JOIN NGUOI_NHA nn ON bn.MaBN = nn.MaBN
WHERE nn.MaBN IS NULL
ORDER BY bn.MaBN ASC;

--8. Thống kê theo từng dịch vụ gồm số phiếu khám đã dùng, tổng số lượng và tổng thành tiền, chỉ xét những dịch vụ có tổng thành tiền từ 1.000.000 trở lên nhằm phân tích những dịch vụ đóng góp doanh thu cao trong kỳ.
SELECT dv.MaDV, dv.TenDV,
       COUNT(DISTINCT ct.SoPhieu) AS SoPhieuKham, --Đếm số phiếu khám không trùng
       SUM(ct.SoLuong) AS TongSoLuong,
      SUM(ct.SoLuong * ct.DonGiaThucTe) AS TongThanhTien
FROM DICH_VU dv
INNER JOIN CHI_TIET_DV ct ON ct.MaDV = dv.MaDV
GROUP BY dv.MaDV, dv.TenDV
HAVING SUM(ct.SoLuong * ct.DonGiaThucTe) >= 1000000 --Lọc sau khi gom nhóm
ORDER BY SUM(ct.SoLuong * ct.DonGiaThucTe) DESC; --Doanh thu cao nhất lên đầu

--9. Thống kê tần suất xuất hiện của từng bệnh trong chẩn đoán phiếu khám để chuẩn bị thuốc hoặc vật tư liên quan cho khám và điều trị.
--Thống kê tần suất xuất hiện của từng bệnh
SELECT b.MaBenh, b.TenBenh, COUNT(DISTINCT cd.SoPhieu) AS SoLuotChanDoan
FROM BENH b
JOIN CHAN_DOAN cd ON b.MaBenh = cd.MaBenh
GROUP BY b.MaBenh, b.TenBenh
ORDER BY SoLuotChanDoan DESC, b.TenBenh ASC;

--10. Tổng số lượng đã cấp phát thực tế của từng danh mục thuốc và vật tư y tế để dược sĩ thủ kho kịp thời lập dự trù nhập hàng bổ sung.
-- Thống kê tổng số lượng thuốc/vật tư y tế đã cấp phát
SELECT t.MaThuoc, t.TenThuoc, t.DonViTinh,
 SUM(ct.SoLuong) AS TongSoLuongXuat
FROM THUOC_VTYT t
JOIN DON_THUOC ct ON t.MaThuoc = ct.MaThuoc
GROUP BY t.MaThuoc, t.TenThuoc, t.DonViTinh
ORDER BY TongSoLuongXuat DESC, t.TenThuoc ASC;

--11. Bộ phận thu ngân cần lập bảng quyết toán viện phí để xác định số tiền người bệnh cần nộp hoặc số tiền viện phí thừa cơ sở y tế phải hoàn trả lại. 
WITH ChiTiet AS (
--Tạo bảng tạm tính thành tiền = đơn giá thực tế * số lượng và số tiền BHYT đã chi trả
    SELECT SoPhieu, SoLuong * DonGiaThucTe AS ThanhTien,
           CAST(SoLuong * DonGiaThucTe * TyLeBHYT / 100.0 AS DECIMAL(12,0)) AS TienBHYT
    FROM CHI_TIET_DV
    UNION ALL
    SELECT SoPhieu, SoLuong * DonGiaThucTe AS ThanhTien,
           CAST(SoLuong * DonGiaThucTe * TyLeBHYT / 100.0 AS DECIMAL(12,0)) AS TienBHYT
    FROM DON_THUOC
)
SELECT pk.SoPhieu, bn.HoTen, CAST(pk.NgayLap as DATE) as NgayLap, pk.TienTamUng,
    SUM(ct.ThanhTien) AS TongChiPhi,
    SUM(ct.TienBHYT) AS TienBHYTTra,
    SUM(ct.ThanhTien - ct.TienBHYT) AS TienBNTra,
    (SUM(ct.ThanhTien - ct.TienBHYT) - pk.TienTamUng) AS SoTienPhaiThuThem,
    CASE 
        WHEN (SUM(ct.ThanhTien - ct.TienBHYT) - pk.TienTamUng) > 0 THEN N'Cần thu thêm'
        WHEN (SUM(ct.ThanhTien - ct.TienBHYT) - pk.TienTamUng) < 0 THEN N'Cần hoàn trả'
        ELSE N'Đã thanh toán đủ'
    END AS TrangThaiQuyetToan --Theo dõi trạng thái quyết toán viện phí
FROM PHIEU_KHAM pk
JOIN BENH_NHAN bn ON pk.MaBN = bn.MaBN
JOIN ChiTiet ct ON pk.SoPhieu = ct.SoPhieu
GROUP BY pk.SoPhieu, bn.HoTen, pk.NgayLap, pk.TienTamUng
ORDER BY pk.NgayLap DESC, pk.SoPhieu DESC;

--12. Lọc ra danh sách các bệnh nhân mắc Đái tháo đường (E11.9) để đưa vào diện theo dõi đặc biệt.
-- Lọc danh sách bệnh nhân mắc Đái tháo đường (E11.9)
SELECT *
FROM BENH_NHAN
WHERE MaBN IN (
    SELECT pk.MaBN
    FROM CHAN_DOAN cd
    JOIN PHIEU_KHAM pk ON cd.SoPhieu = pk.SoPhieu
    WHERE cd.MaBenh = 'E11.9'
);





--------------------------------------------------------------------------------------------------------------
--VIEW:
--1. View báo cáo thanh toán phiếu khám: VW_PHIEUKHAM_THANHTOAN 
--View 1: Thanh toán của từng phiếu khám
create view VW_PHIEUKHAM_THANHTOAN as
with ChiTiet as (
select SoPhieu, SoLuong * DonGiaThucTe as ThanhTien,
        CAST(SoLuong * DonGiaThucTe * TyLeBHYT / 100.0 AS DECIMAL(12,0)) AS TienBHYT
from CHI_TIET_DV
union all
select SoPhieu, SoLuong * DonGiaThucTe as ThanhTien,
       CAST(SoLuong * DonGiaThucTe * TyLeBHYT / 100.0 AS DECIMAL(12,0)) AS TienBHYT
from DON_THUOC)

select pk.SoPhieu, bn.HoTen, CAST(pk.NgayLap as DATE) as NgayLap ,pk.TienTamUng,
    sum(ct.ThanhTien) as TongChiPhi,
    sum(ct.TienBHYT) as TienBHYTTra,
    sum(ct.ThanhTien - ct.TienBHYT) as TienBNTra,
    (sum(ct.ThanhTien - ct.TienBHYT) - pk.TienTamUng) as SoTienPhaiThuThem,
    case 
        when (sum(ct.ThanhTien - ct.TienBHYT) - pk.TienTamUng) > 0 then N'Cần thu thêm'
        when (sum(ct.ThanhTien - ct.TienBHYT) - pk.TienTamUng) < 0 then N'Cần hoàn trả'
        else N'Đã thanh toán đủ'
    end as TrangThaiQuyetToan
from PHIEU_KHAM pk
join BENH_NHAN bn on pk.MaBN = bn.MaBN
join ChiTiet ct on pk.SoPhieu = ct.SoPhieu
group by pk.SoPhieu, bn.HoTen, pk.NgayLap, pk.TienTamUng;
go
select * from VW_PHIEUKHAM_THANHTOAN;

--2. View bảo mật thông tin nhân viên: VW_NHANVIEN_CONGKHAI 
--View 2: Thông tin công khai của nhân viên, ẩn ngày sinh và SĐT
create view VW_NHANVIEN_CONGKHAI as
select NV.MaNV, NV.HoTen, NV.GioiTinh, CV.TenChucVu, NV.MaNV_QL
from NHAN_VIEN NV 
inner join CHUC_VU CV on NV.MaChucVu = CV.MaChucVu;
go
select * from VW_NHANVIEN_CONGKHAI;

--3. View truy vết chẩn đoán của bệnh nhân: VW_CHANDOAN_BENHNHAN
--View 3: Lịch sử chẩn đoán của bệnh nhân qua từng phiếu khám
create view VW_CHANDOAN_BENHNHAN as
select BN.MaBN, 
BN.HoTen, 
PK.SoPhieu, 
CAST(PK.NgayLap AS DATE) AS NgayLap,
BE.MaBenh, 
BE.TenBenh, 
CD.LoaiChanDoan
from BENH_NHAN BN inner join PHIEU_KHAM PK on BN.MaBN = PK.MaBN
inner join CHAN_DOAN CD on PK.SoPhieu = CD.SoPhieu
inner join BENH BE on CD.MaBenh = BE.MaBenh;
go
select * from VW_CHANDOAN_BENHNHAN order by MaBN, NgayLap;





--------------------------------------------------------------------------------------------------------------
--INDEX:

--Clustered index cho bảng PHIEU_KHAM:
create clustered index IDX_SoPhieu on PHIEU_KHAM(SoPhieu);

--Non-clustered index cho bảng BENH
create index IDX_TenBenh on BENH(TenBenh);

--Non-clustered index cho bảng PHIEU_KHAM
create index IDX_MaBN on PHIEU_KHAM(MaBN);














