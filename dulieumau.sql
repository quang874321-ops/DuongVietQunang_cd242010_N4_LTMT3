-- =========================================================================
-- FILE 2: DỮ LIỆU MẪU PHÂN HỆ CHẤM CÔNG & TÍNH LƯƠNG
-- =========================================================================

USE QLChamCongTinhLuong;
GO

-- 1. Dữ liệu mẫu NHAN_VIEN
INSERT INTO NHAN_VIEN (MaNV, HoTen, VaiTro, BoPhan, LoaiHopDong, LuongCoBanGio, TaiKhoan, MatKhau) VALUES
('NV01', N'Dương Việt Quang', N'Quản lý nhà hàng', N'Điều hành', N'Chính thức', 45000, 'quangdv', '123456'),
('NV02', N'Vũ Danh Sơn', N'Tổ trưởng ca', N'Sảnh', N'Chính thức', 32000, 'sonvd', '123456'),
('NV03', N'Cao Văn Nghĩa', N'Nhân viên', N'Sảnh', N'Part-time', 25000, 'nghiacv', '123456'),
('NV04', N'Nguyễn Công Huy', N'Nhân viên', N'Bếp', N'Chính thức', 30000, 'huync', '123456'),
('NV05', N'Lê Thị Mai', N'Quản trị viên', N'Hệ thống', N'Chính thức', 40000, 'mailt', '123456');

-- 2. Dữ liệu mẫu CA_LAM_VIEC
INSERT INTO CA_LAM_VIEC (MaCa, TenCa, GioBatDau, GioKetThuc, HeSoLuong, PhuCapCa) VALUES
('CA_SANG', N'Ca Sáng Tiêu Chuẩn (8h)', '08:00:00', '16:00:00', 1.0, 0),
('CA_TOI', N'Ca Tối Tiêu Chuẩn (8h)', '15:00:00', '23:00:00', 1.0, 30000),
('CA_GAY', N'Ca Gãy Trưa - Tối', '10:00:00', '21:00:00', 1.0, 50000),
('CA_LE', N'Ca Ngày Lễ / Tết', '08:00:00', '16:00:00', 2.0, 100000);

-- 3. Dữ liệu mẫu PHAN_CONG_CHAM_CONG
INSERT INTO PHAN_CONG_CHAM_CONG (MaNV, MaCa, NgayLamViec, GioVaoThucTe, GioRaThucTe, GioOTDuyet, SoGioQuyDoiGLV, ThuongKPI, TienPhat, MinhChungURL, TrangThai) VALUES
('NV03', 'CA_TOI', '2026-12-20', '2026-12-20 15:02:00', '2026-12-20 23:00:00', 0, 8.0, 50000, 0, 'uploads/mc_nghia_2012.jpg', N'Đã duyệt'),
('NV03', 'CA_GAY', '2026-12-21', '2026-12-21 10:20:00', '2026-12-21 21:00:00', 1.0, 9.5, 40000, 20000, 'uploads/mc_nghia_2112.jpg', N'Đã duyệt'),
('NV04', 'CA_TOI', '2026-12-20', '2026-12-20 14:55:00', '2026-12-20 23:30:00', 0.5, 8.75, 60000, 0, 'uploads/mc_huy_2012.jpg', N'Đã duyệt'),
('NV04', 'CA_LE', '2026-12-21', '2026-12-21 08:00:00', '2026-12-21 16:00:00', 0, 16.0, 100000, 0, NULL, N'Đã duyệt');

-- 4. Dữ liệu mẫu BANG_LUONG_KY
INSERT INTO BANG_LUONG_KY (MaBangLuong, MaNV, KyLuong, TongGioGLV, TongPhuCap, TongThuongKPI, TongTienPhat, ThucLanh, TrangThaiChot) VALUES
('BL_122026_NV03', 'NV03', '12/2026', 17.5, 80000, 90000, 20000, 587500, N'Đã chốt'),
('BL_122026_NV04', 'NV04', '12/2026', 24.75, 130000, 160000, 0, 1032500, N'Chưa chốt');

-- 5. Dữ liệu mẫu NHAT_KY_HE_THONG
INSERT INTO NHAT_KY_HE_THONG (MaNV, HanhDong, DoiTuongTacDong, LyDo) VALUES
('NV02', N'Xác nhận minh chứng bước 1', N'MaChamCong = 1 (NV03)', N'Hoàn thành tốt công việc phục vụ sảnh'),
('NV01', N'Duyệt chấm công & Chốt lương', N'BL_122026_NV03', N'Khóa sổ kỳ lương tháng 12/2026');
GO
