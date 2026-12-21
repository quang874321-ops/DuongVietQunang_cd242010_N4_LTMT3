

USE QLChamCongTinhLuong;
GO
CREATE OR ALTER FUNCTION fn_TinhGioQuyDoiGLV (
    @GioVao DATETIME,
    @GioRa DATETIME,
    @HeSoLuong DECIMAL(4, 2),
    @GioOTDuyet FLOAT
)
RETURNS FLOAT
AS
BEGIN
    DECLARE @SoPhutThucTe INT;
    DECLARE @SoGioChuan FLOAT;

    IF @GioVao IS NULL OR @GioRa IS NULL OR @GioRa <= @GioVao
        RETURN 0;

    -- Tính tổng số phút thực tế và quy ra giờ
    SET @SoPhutThucTe = DATEDIFF(MINUTE, @GioVao, @GioRa);
    SET @SoGioChuan = ROUND(CAST(@SoPhutThucTe AS FLOAT) / 60.0, 2);

    -- Giới hạn tối đa 8h cho ca chuẩn trước khi cộng OT
    IF @SoGioChuan > 8.0 SET @SoGioChuan = 8.0;

    RETURN ROUND((@SoGioChuan * CAST(@HeSoLuong AS FLOAT)) + (ISNULL(@GioOTDuyet, 0) * 1.5), 2);
END;
GO

CREATE OR ALTER VIEW vw_ChiTietChamCongNhanVien
AS
SELECT 
    pc.MaChamCong,
    nv.MaNV,
    nv.HoTen,
    nv.BoPhan,
    clv.TenCa,
    pc.NgayLamViec,
    pc.GioVaoThucTe,
    pc.GioRaThucTe,
    pc.GioOTDuyet,
    pc.SoGioQuyDoiGLV,
    clv.PhuCapCa,
    pc.ThuongKPI,
    pc.TienPhat,
    pc.TrangThai
FROM PHAN_CONG_CHAM_CONG pc
INNER JOIN NHAN_VIEN nv ON pc.MaNV = nv.MaNV
INNER JOIN CA_LAM_VIEC clv ON pc.MaCa = clv.MaCa;
GO

CREATE OR ALTER VIEW vw_BaoCaoBangLuongKeToan
AS
SELECT 
    bl.MaBangLuong,
    bl.KyLuong,
    nv.MaNV,
    nv.HoTen,
    nv.BoPhan,
    nv.LoaiHopDong,
    nv.LuongCoBanGio,
    bl.TongGioGLV,
    bl.TongPhuCap,
    bl.TongThuongKPI,
    bl.TongTienPhat,
    bl.ThucLanh,
    bl.TrangThaiChot
FROM BANG_LUONG_KY bl
INNER JOIN NHAN_VIEN nv ON bl.MaNV = nv.MaNV;
GO

CREATE OR ALTER PROCEDURE sp_DuyetChamCongVaQuyDoiGLV
    @MaChamCong INT,
    @MaNV_QuanLy VARCHAR(20),
    @GioOTDuyet FLOAT,
    @ThuongKPI DECIMAL(18, 2),
    @TienPhat DECIMAL(18, 2)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @GioVao DATETIME, @GioRa DATETIME, @HeSo DECIMAL(4, 2), @GLV FLOAT;

        SELECT 
            @GioVao = pc.GioVaoThucTe,
            @GioRa = pc.GioRaThucTe,
            @HeSo = clv.HeSoLuong
        FROM PHAN_CONG_CHAM_CONG pc
        INNER JOIN CA_LAM_VIEC clv ON pc.MaCa = clv.MaCa
        WHERE pc.MaChamCong = @MaChamCong;

        -- Gọi hàm tính giờ quy đổi GLV
        SET @GLV = dbo.fn_TinhGioQuyDoiGLV(@GioVao, @GioRa, @HeSo, @GioOTDuyet);

        -- Cập nhật bản ghi chấm công
        UPDATE PHAN_CONG_CHAM_CONG
        SET GioOTDuyet = ISNULL(@GioOTDuyet, 0),
            SoGioQuyDoiGLV = @GLV,
            ThuongKPI = ISNULL(@ThuongKPI, 0),
            TienPhat = ISNULL(@TienPhat, 0),
            TrangThai = N'Đã duyệt'
        WHERE MaChamCong = @MaChamCong;

        -- Ghi nhật ký hệ thống
        INSERT INTO NHAT_KY_HE_THONG (MaNV, HanhDong, DoiTuongTacDong, LyDo)
        VALUES (@MaNV_QuanLy, N'Duyệt chấm công & Quy đổi GLV', N'MaChamCong = ' + CAST(@MaChamCong AS VARCHAR(10)), N'Xác nhận công thực tế');

        COMMIT TRANSACTION;
        PRINT N'Đã duyệt chấm công và cập nhật giờ GLV thành công!';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
CREATE OR ALTER PROCEDURE sp_TongHopVaChotBangLuong
    @MaNV VARCHAR(20),
    @KyLuong VARCHAR(20), -- Ví dụ: '12/2026'
    @Thang INT,
    @Nam INT,
    @MaNV_QuanLy VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TongGLV FLOAT, @TongPhuCap DECIMAL(18, 2), @TongKPI DECIMAL(18, 2), @TongPhat DECIMAL(18, 2);
        DECLARE @DonGiaGio DECIMAL(18, 2), @ThucLanh DECIMAL(18, 2), @MaBangLuong VARCHAR(20);

        -- Lấy đơn giá lương cơ bản giờ của nhân viên
        SELECT @DonGiaGio = LuongCoBanGio FROM NHAN_VIEN WHERE MaNV = @MaNV;

        -- Tổng hợp dữ liệu từ các ca đã duyệt trong tháng/năm
        SELECT 
            @TongGLV = ISNULL(SUM(pc.SoGioQuyDoiGLV), 0),
            @TongPhuCap = ISNULL(SUM(clv.PhuCapCa), 0),
            @TongKPI = ISNULL(SUM(pc.ThuongKPI), 0),
            @TongPhat = ISNULL(SUM(pc.TienPhat), 0)
        FROM PHAN_CONG_CHAM_CONG pc
        INNER JOIN CA_LAM_VIEC clv ON pc.MaCa = clv.MaCa
        WHERE pc.MaNV = @MaNV 
          AND MONTH(pc.NgayLamViec) = @Thang 
          AND YEAR(pc.NgayLamViec) = @Nam
          AND pc.TrangThai = N'Đã duyệt';

        -- Tính thực lãnh
        SET @ThucLanh = ROUND((@TongGLV * @DonGiaGio) + @TongPhuCap + @TongKPI - @TongPhat, 0);
        SET @MaBangLuong = 'BL_' + REPLACE(@KyLuong, '/', '') + '_' + @MaNV;

        -- Thêm mới hoặc cập nhật bảng lương kỳ
        IF EXISTS (SELECT 1 FROM BANG_LUONG_KY WHERE MaBangLuong = @MaBangLuong)
        BEGIN
            UPDATE BANG_LUONG_KY
            SET TongGioGLV = @TongGLV,
                TongPhuCap = @TongPhuCap,
                TongThuongKPI = @TongKPI,
                TongTienPhat = @TongPhat,
                ThucLanh = @ThucLanh,
                TrangThaiChot = N'Đã chốt'
            WHERE MaBangLuong = @MaBangLuong;
        END
        ELSE
        BEGIN
            INSERT INTO BANG_LUONG_KY (MaBangLuong, MaNV, KyLuong, TongGioGLV, TongPhuCap, TongThuongKPI, TongTienPhat, ThucLanh, TrangThaiChot)
            VALUES (@MaBangLuong, @MaNV, @KyLuong, @TongGLV, @TongPhuCap, @TongKPI, @TongPhat, @ThucLanh, N'Đã chốt');
        END

        -- Lưu vết Audit Log
        INSERT INTO NHAT_KY_HE_THONG (MaNV, HanhDong, DoiTuongTacDong, LyDo)
        VALUES (@MaNV_QuanLy, N'Chốt bảng lương kỳ', @MaBangLuong, N'Khóa sổ kỳ lương ' + @KyLuong);

        COMMIT TRANSACTION;
        SELECT * FROM vw_BaoCaoBangLuongKeToan WHERE MaBangLuong = @MaBangLuong;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
