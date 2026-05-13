USE QLBONGDA;
-- a. Xử lý chuỗi, ngày giờ 
-- 1. Cho biết NGAYTD, TENCLB1, TENCLB2, KETQUA các trận đấu diễn ra vào tháng 3 trên sân nhà mà không bị thủng lưới.
SELECT td.NGAYTD, clb1.TENCLB AS TENCLB1, clb2.TENCLB AS TENCLB2, td.KETQUA
FROM TRANDAU td
JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
WHERE MONTH(td.NGAYTD) = 3
AND(
  ( td.MASAN = clb1.MASAN
  AND CAST(SUBSTRING_INDEX(td.KETQUA,'-',-1) AS UNSIGNED) = 0 )
  OR
  ( td.MASAN = clb2.MASAN
  AND CAST(SUBSTRING_INDEX(td.KETQUA,'-',1) AS UNSIGNED) = 0 )
);

-- 2. Cho biết mã số, họ tên, ngày sinh của những cầu thủ có họ lót là “Công”. 
SELECT MACT, HOTEN, NGAYSINH
FROM CAUTHU
WHERE HOTEN LIKE '% Công %';

 

-- 3. Cho biết mã số, họ tên, ngày sinh của những cầu thủ có họ không phải là họ “Nguyễn “.
SELECT MACT, HOTEN, NGAYSINH
FROM CAUTHU
WHERE  HOTEN NOT LIKE 'Nguyễn %';

 

-- 4. Cho biết mã huấn luyện viên, họ tên, ngày sinh, địa chỉ của những huấn luyện viên Việt Nam có tuổi nằm trong khoảng 35-40. 
SELECT MAHLV, TENHLV, NGAYSINH, DIACHI
FROM HUANLUYENVIEN
WHERE MAQG = 'VN'
AND (YEAR(CURDATE()) - YEAR(NGAYSINH)) BETWEEN 35 AND 40;

 

-- 5. Cho biết tên câu lạc bộ có huấn luyện viên trưởng sinh vào ngày 20 tháng 8 năm 2019.
SELECT clb.TENCLB
FROM HLV_CLB hlvclb 
LEFT JOIN HUANLUYENVIEN hlv ON hlvclb.MAHLV = hlv.MAHLV
LEFT JOIN CAULACBO clb ON hlvclb.MACLB = clb.MACLB 
WHERE hlvclb.VAITRO ='HLV Chính'
AND hlv.NGAYSINH = '2019-08-20';

 

-- 6. Cho biết tên câu lạc bộ, tên tỉnh mà CLB đang đóng có số bàn thắng nhiều nhất tính đến hết vòng 3 năm 2009. 
SELECT clb.TENCLB, t.TENTINH
FROM BANGXH bxh
JOIN CAULACBO clb ON bxh.MACLB = clb.MACLB
JOIN TINH t ON clb.MATINH = t.MATINH
WHERE bxh.NAM = 2009
AND bxh.VONG = 3
AND CAST(SUBSTRING_INDEX(bxh.HIEUSO,'-',1) AS UNSIGNED) = (
    SELECT MAX(CAST(SUBSTRING_INDEX(HIEUSO,'-',1) AS UNSIGNED))
    FROM BANGXH
    WHERE NAM = 2009
    AND VONG = 3
);
-- b. Truy vấn con 
-- 1. Cho biết mã câu lạc bộ, tên câu lạc bộ, tên sân vận động, địa chỉ và số lượng cầu thủ nước ngoài (Có quốc tịch khác “Việt Nam”) tương ứng của các câu lạc bộ có nhiều hơn 2 cầu thủ nước ngoài. 
SELECT clb.MACLB, clb.TENCLB, svd.TENSAN, svd.DIACHI, COUNT(ct.MACT) AS SoLuongCauThuNuocNgoai
FROM CAULACBO clb
JOIN SANVD svd ON clb.MASAN = svd.MASAN
JOIN CAUTHU ct ON clb.MACLB = ct.MACLB
WHERE ct.MAQG <> 'VN'
GROUP BY clb.MACLB, clb.TENCLB, svd.TENSAN, svd.DIACHI
HAVING COUNT(ct.MACT) > 2;
-- 2. Cho biết tên câu lạc bộ, tên tỉnh mà CLB đang đóng có hiệu số bàn thắng bại cao nhất năm 2009. 
SELECT clb.TENCLB, t.TENTINH
FROM BANGXH bxh
JOIN CAULACBO clb ON bxh.MACLB = clb.MACLB
JOIN TINH t ON clb.MATINH = t.MATINH
WHERE bxh.NAM = 2009
AND bxh.VONG = (
    SELECT MAX(VONG)
    FROM BANGXH
    WHERE NAM = 2009
)
AND ( CAST(SUBSTRING_INDEX(bxh.HIEUSO,'-',1) AS SIGNED) - CAST(SUBSTRING_INDEX(bxh.HIEUSO,'-',-1) AS SIGNED) ) = (
    SELECT MAX( CAST(SUBSTRING_INDEX(HIEUSO,'-',1) AS SIGNED) - CAST(SUBSTRING_INDEX(HIEUSO,'-',-1) AS SIGNED) )
    FROM BANGXH
    WHERE NAM = 2009
    AND VONG = (
        SELECT MAX(VONG)
        FROM BANGXH
        WHERE NAM = 2009
    )
);
-- 3. Cho biết danh sách các trận đấu ( NGAYTD, TENSAN, TENCLB1, TENCLB2, KETQUA) của câu lạc bộ CLB có thứ hạng thấp nhất trong bảng xếp hạng vòng 3 năm 2009. 
SELECT td.NGAYTD, svd.TENSAN, clb1.TENCLB AS TENCLB1, clb2.TENCLB AS TENCLB2, td.KETQUA
FROM TRANDAU td
JOIN SANVD svd ON td.MASAN = svd.MASAN
JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
WHERE td.MACLB1 = (
    SELECT MACLB
    FROM BANGXH
    WHERE NAM = 2009
    AND VONG = 3
    AND HANG = (
        SELECT MAX(HANG)
        FROM BANGXH
        WHERE NAM = 2009
        AND VONG = 3
    )
)
OR td.MACLB2 = (
    SELECT MACLB
    FROM BANGXH
    WHERE NAM = 2009
    AND VONG = 3
    AND HANG = (
        SELECT MAX(HANG)
        FROM BANGXH
        WHERE NAM = 2009
        AND VONG = 3
    )
);
-- 4. Cho biết mã câu lạc bộ, tên câu lạc bộ đã tham gia thi đấu với tất cả các câu lạc bộ còn lại (kể cả sân nhà và sân khách) trong mùa giải năm 2009. 
SELECT clb.MACLB, clb.TENCLB
FROM CAULACBO clb
JOIN (
    SELECT MACLB
    FROM (
        SELECT MACLB1 AS MACLB, MACLB2 AS DOITHU
        FROM TRANDAU td 
        WHERE NAM = 2009

        UNION

 

        SELECT MACLB2 AS MACLB, MACLB1 AS DOITHU
        FROM TRANDAU td
        WHERE NAM = 2009
    )TK_DOI_THU
    GROUP BY MACLB
    HAVING COUNT(DISTINCT DOITHU) = (
        SELECT COUNT(*) - 1
        FROM CAULACBO
    )
) kq
ON clb.MACLB = kq.MACLB;
-- 5. Cho biết mã câu lạc bộ, tên câu lạc bộ đã tham gia thi đấu với tất cả các câu lạc bộ còn lại ( chỉ tính sân nhà) trong mùa giải năm 2009. 
SELECT clb.MACLB, clb.TENCLB
FROM CAULACBO clb
JOIN (
    SELECT MACLB
    FROM (
        SELECT td.MACLB1 AS MACLB, td.MACLB2 AS DOITHU
        FROM TRANDAU td
        JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
        WHERE td.NAM = 2009
        AND td.MASAN = clb1.MASAN

 

        UNION

 

        SELECT td.MACLB2 AS MACLB, td.MACLB1 AS DOITHU
        FROM TRANDAU td
        JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
        WHERE td.NAM = 2009
        AND td.MASAN = clb2.MASAN
    ) TK_GAP_DOITHU_TREN_SAN_NHA
    GROUP BY MACLB
    HAVING COUNT(DISTINCT DOITHU) = (
        SELECT COUNT(*) - 1
        FROM CAULACBO
    )
) kq
ON clb.MACLB = kq.MACLB;

 

-- c. Bài tập về Rule 
-- 1. Khi thêm cầu thủ mới, kiểm tra vị trí trên sân của cầu thủ chỉ thuộc một trong các vị trí sau: Thủ môn, tiền đạo, tiền vệ, trung vệ, hậu vệ. 
ALTER TABLE CAUTHU
ADD CONSTRAINT chk_vitri
CHECK ( VITRI IN ('Thủ môn', 'Tiền đạo', 'Tiền vệ', 'Trung vệ', 'Hậu vệ') );

 

-- 2. Khi phân công huấn luyện viên, kiểm tra vai trò của huấn luyện vi ên chỉ thuộc một trong các vai trò sau: HLV chính, HLV phụ, HLV thể lực, HLV thủ môn.
ALTER TABLE HLV_CLB
ADD CONSTRAINT chk_vaitro
CHECK ( VAITRO IN ('HLV Chính', 'HLV phụ', 'HLV thể lực', 'HLV thủ môn') ); 
-- 3. Khi thêm cầu thủ mới, kiểm tra cầu thủ đó có tuổi phải đủ 18 trở lên (chỉ tính năm sinh) 
DELIMITER $
CREATE TRIGGER trgr_tuoi_cauthu
BEFORE INSERT
ON CAUTHU
FOR EACH ROW
BEGIN

 

    IF YEAR(CURDATE()) - YEAR(NEW.NGAYSINH) < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cau thu phai du 18 tuoi';
    END IF;

 

END$
DELIMITER ;

 

-- 4. Kiểm tra kết quả trận đấu có dạng số_bàn_thắng- số_bàn_thua.
ALTER TABLE TRANDAU
ADD CONSTRAINT chk_ketqua
CHECK ( KETQUA REGEXP '^[0-9]+-[0-9]+$' );

 

-- d. Bài tập về View 
-- 1. Cho biết mã số, họ tên, ngày sinh, địa chỉ và vị trí của các cầu thủ thuộc đội bónNg “SHB Đà Nẵng” có quốc tịch “Bra-xin”. 
SELECT MACT, HOTEN, NGAYSINH, DIACHI, VITRI
FROM CAUTHU ct, CAULACBO clb, QUOCGIA qg
WHERE ct.MACLB = clb.MACLB 
AND TENCLB = 'SHB Đà Nẵng'
AND ct.MAQG = qg.MAQG
AND TENQG = 'Bra-xin';

 

-- 2. Cho biết kết quả (MATRAN, NGAYTD, TENSAN, TENCLB1, TENCLB2, KETQUA) các trận đấu vòng 3 của mùa bóng năm 2009. 
SELECT MATRAN, NGAYTD, svd.TENSAN, clb1.TENCLB AS 'TENCLB1', clb2.TENCLB AS 'TENCLB2', KETQUA
FROM TRANDAU td, SANVD svd, CAULACBO clb1, CAULACBO clb2
WHERE clb1.MACLB = td.MACLB1 
AND clb2.MACLB = td.MACLB2
AND svd.MASAN = td.MASAN 
AND VONG = 3 
and NAM = 2009;
-- 3. Cho biết mã huấn luyện viên, họ tên, ngày sinh, địa chỉ, vai trò và tên CLB đang làm việc của các huấn luyện viên có quốc tịch “Việt Nam”. 
SELECT hlv.MAHLV, TENHLV, NGAYSINH, DIACHI, VAITRO, TENCLB
FROM HUANLUYENVIEN hlv, HLV_CLB, CAULACBO clb, QUOCGIA qg
WHERE hlv.MAHLV = HLV_CLB.MAHLV
AND HLV_CLB.MACLB = clb.MACLB
AND hlv.MAQG = qg.MAQG AND TENQG = 'Việt Nam';

 

-- 4. Cho biết mã câu lạc bộ, tên câu lạc bộ, tên sân vận động, địa chỉ và số lượng cầu thủ nước ngoài (có quốc tịch khác “Việt Nam”) tương ứng của các câu lạc bộ nhiều hơn 2 cầu thủ nước ngoài.
SELECT clb.MACLB, TENCLB, TENSAN, svd.DIACHI, COUNT(MACT) AS 'Số lượng cầu thủ nước ngoài'
FROM CAULACBO clb, SANVD svd, CAUTHU ct, QUOCGIA qg
WHERE clb.MASAN = svd.MASAN
AND clb.MACLB = ct.MACLB
AND ct.MAQG = qg.MAQG
AND TENQG <> 'Việt Nam'
GROUP BY clb.MACLB, TENCLB, TENSAN, svd.DIACHI
HAVING COUNT(MACT) > 2;

 


-- 5. Cho biết tên tỉnh, số lượng câu thủ đang thi đấu ở vị trí tiền đạo trong các câu lạc bộ thuộc địa bàn tỉnh đó quản lý. 
SELECT TENTINH, COUNT(MACT) AS 'Số lượng cầu thủ đang thi đấu ở vị trí tiền đạo'
FROM TINH 
LEFT JOIN CAULACBO clb ON TINH.MATINH = clb.MATINH 
LEFT JOIN CAUTHU ct ON clb.MACLB = ct.MACLB AND VITRI = 'Tiền đạo'
GROUP BY TENTINH;

 

-- 6. Cho biết tên câu lạc bộ,tên tỉnh mà CLB đang đóng nằm ở vị trí cao nhất của bảng xếp hạng của vòng 3 năm 2009.
SELECT TENCLB, TENTINH
FROM CAULACBO clb, TINH, BANGXH bxh
WHERE bxh.MACLB = clb.MACLB
AND clb.MATINH = TINH.MATINH
AND VONG = 3 
AND NAM = 2009 
AND HANG = 1;

-- 7. Cho biết tên huấn luyện viên đang nắm giữ một vị trí trong 1 câu lạc bộ mà chưa có số điện thoại. 
SELECT hlv.TENHLV
FROM HUANLUYENVIEN hlv
JOIN HLV_CLB hc ON hlv.MAHLV = hc.MAHLV
WHERE hlv.DIENTHOAI IS NULL
AND hc.VAITRO IS NOT NULL;

 

-- 8. Liệt kê các huấn luyện viên thuộc quốc gia Việt Nam chưa làm công tác huấn luyện tại bất kỳ một câu lạc bộ
SELECT hlv.TENHLV
FROM HUANLUYENVIEN hlv
JOIN QUOCGIA qg ON hlv.MAQG = qg.MAQG
LEFT JOIN HLV_CLB hc ON hlv.MAHLV = hc.MAHLV
WHERE qg.TENQG = 'Việt Nam'
AND hc.MACLB IS NULL;

 

-- 9. Cho biết kết quả các trận đấu đã diễn ra (MACLB1, MACLB2, NAM, VONG, SOBANTHANG,SOBANTHUA). 
SELECT MACLB1, MACLB2, NAM, VONG,
  GREATEST( 
    CAST(SUBSTRING_INDEX(KETQUA,'-',1) AS UNSIGNED), 
    CAST(SUBSTRING_INDEX(KETQUA,'-',-1) AS UNSIGNED)
    ) AS SOBANTHANG,
    LEAST(
        CAST(SUBSTRING_INDEX(KETQUA,'-',1) AS UNSIGNED),
        CAST(SUBSTRING_INDEX(KETQUA,'-',-1) AS UNSIGNED)
    ) AS SOBANTHUA
FROM TRANDAU;

 

-- 10. Cho biết kết quả các trận đấu trên sân nhà (MACLB, NAM, VONG, SOBANTHANG, SOBANTHUA). 
SELECT MACLB, NAM, VONG, SOBANTHANG, SOBANTHUA
    FROM (
        SELECT td.MACLB1 AS MACLB, td.MACLB2 AS DOITHU, NAM, VONG, 
    CAST(SUBSTRING_INDEX(KETQUA,'-',1) AS UNSIGNED)  AS SOBANTHANG, 
        CAST(SUBSTRING_INDEX(KETQUA,'-',-1) AS UNSIGNED)  AS SOBANTHUA
        FROM TRANDAU td
        JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
        WHERE td.NAM = 2009
        AND td.MASAN = clb1.MASAN

 

        UNION ALL

 

        SELECT td.MACLB2 AS MACLB, td.MACLB1 AS DOITHU, NAM, VONG, 
        CAST(SUBSTRING_INDEX(KETQUA,'-',-1) AS UNSIGNED)  AS SOBANTHANG, 
        CAST(SUBSTRING_INDEX(KETQUA,'-',1) AS UNSIGNED)  AS SOBANTHUA
        FROM TRANDAU td
        JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
        WHERE td.NAM = 2009
        AND td.MASAN = clb2.MASAN
    ) TK_GAP_DOITHU_TREN_SAN_NHA;

-- 11. Cho biết kết quả các trận đấu trên sân khách (MACLB, NAM, VONG, SOBANTHANG,SOBANTHUA). 
SELECT MACLB, NAM, VONG, SOBANTHANG, SOBANTHUA
    FROM (
        SELECT td.MACLB1 AS MACLB, td.MACLB2 AS DOITHU, NAM, VONG, 
    CAST(SUBSTRING_INDEX(KETQUA,'-',1) AS UNSIGNED)  AS SOBANTHANG, 
        CAST(SUBSTRING_INDEX(KETQUA,'-',-1) AS UNSIGNED)  AS SOBANTHUA
        FROM TRANDAU td
        JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
        WHERE td.NAM = 2009
        AND td.MASAN = clb2.MASAN

 

        UNION ALL

 

        SELECT td.MACLB2 AS MACLB, td.MACLB1 AS DOITHU, NAM, VONG, 
        CAST(SUBSTRING_INDEX(KETQUA,'-',-1) AS UNSIGNED)  AS SOBANTHANG, 
        CAST(SUBSTRING_INDEX(KETQUA,'-',1) AS UNSIGNED)  AS SOBANTHUA
        FROM TRANDAU td
        JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
        WHERE td.NAM = 2009
        AND td.MASAN = clb1.MASAN
    ) TK_GAP_DOITHU_TREN_SAN_KHACH;

 

-- 12. Cho biết danh sách các trận đấu (NGAYTD, TENSAN, TENCLB1, TENCLB2, KETQUA) của câu lạc bộ CLB đang xếp hạng cao nhất tính đến hết vòng 3 năm 2009. 
SELECT td.NGAYTD, svd.TENSAN, clb1.TENCLB AS 'TENCLB1', clb2.TENCLB AS 'TENCLB2', td.KETQUA
FROM TRANDAU td
JOIN SANVD svd ON td.MASAN = svd.MASAN
JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
WHERE td.MACLB1 IN (
    SELECT MACLB 
    FROM BANGXH 
    WHERE HANG = 1 AND VONG = 3 AND NAM = 2009
)
OR td.MACLB2 IN (
    SELECT MACLB 
    FROM BANGXH 
    WHERE HANG = 1 AND VONG = 3 AND NAM = 2009
);

 

-- 13. Cho biết danh sách các trận đấu (NGAYTD, TENSAN, TENCLB1, TENCLB2, KETQUA) của câu lạc bộ CLB có thứ hạng thấp nhất trong bảng xếp hạng vòng 3 năm 2009. 
SELECT td.NGAYTD, svd.TENSAN, clb1.TENCLB AS TENCLB1, clb2.TENCLB AS TENCLB2, td.KETQUA
FROM TRANDAU td
JOIN SANVD svd ON td.MASAN = svd.MASAN
JOIN CAULACBO clb1 ON td.MACLB1 = clb1.MACLB
JOIN CAULACBO clb2 ON td.MACLB2 = clb2.MACLB
WHERE td.MACLB1 = (
    SELECT MACLB
    FROM BANGXH
    WHERE NAM = 2009
    AND VONG = 3
    AND HANG = (
        SELECT MAX(HANG)
        FROM BANGXH
        WHERE NAM = 2009
        AND VONG = 3
    )
)
OR td.MACLB2 = (
    SELECT MACLB
    FROM BANGXH
    WHERE NAM = 2009
    AND VONG = 3
    AND HANG = (
        SELECT MAX(HANG)
        FROM BANGXH
        WHERE NAM = 2009
        AND VONG = 3
    )
);