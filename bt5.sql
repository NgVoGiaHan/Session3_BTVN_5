/* =============================================================================
   
   1. THIẾT KẾ LUỒNG XỬ LÝ "BẪY DỮ LIỆU" (EDGE CASES):
      - Trường hợp số lượng âm (Quantity = -5): 
        => Giải pháp: Thiết lập ràng buộc CHECK (Quantity > 0) ở cấp độ DDL. 
           Nếu dùng DML, phải luôn kiểm tra điều kiện WHERE Quantity > 0.
      - Trường hợp trùng sản phẩm (Add to cart món đã có):
        => Giải pháp: Không INSERT dòng mới để tránh trùng lặp dữ liệu. Thay vào đó, 
           sử dụng cơ chế "ON DUPLICATE KEY UPDATE" hoặc kiểm tra để UPDATE cộng 
           dồn số lượng vào dòng cũ.

   2. CÁC "CHỐT CHẶN" AN TOÀN KHI THỰC THI:
      - Tất cả lệnh UPDATE, DELETE, SELECT phải có WHERE UserID = ? để đảm bảo 
        người dùng chỉ thao tác được trên giỏ hàng của chính mình.
   =============================================================================
*/

-- BƯỚC 1: KHỞI TẠO CƠ SỞ DỮ LIỆU (Môi trường giả lập)
CREATE DATABASE IF NOT EXISTS shopping_cart_db;
USE shopping_cart_db;

CREATE TABLE IF NOT EXISTS CART_ITEMS (
    CartItemID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0), -- Chốt chặn số lượng âm
    AddedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (UserID, ProductID) -- Đảm bảo một người - một món không bị lặp dòng
);

-- BƯỚC 2: THỰC THI NHÓM LỆNH DML CHO VÒNG ĐỜI GIỎ HÀNG

-- Tính năng 1: Add to cart (Thêm lốc sữa - Giả sử User 1, Product 101)
-- Sử dụng INSERT INTO ... ON DUPLICATE KEY UPDATE để xử lý việc trùng mặt hàng
INSERT INTO CART_ITEMS (UserID, ProductID, Quantity) 
VALUES (1, 101, 1)
ON DUPLICATE KEY UPDATE Quantity = Quantity + 1;

-- Tính năng 2: View cart (Xem giỏ hàng của mình)
SELECT ProductID, Quantity, AddedDate 
FROM CART_ITEMS 
WHERE UserID = 1; -- Chốt chặn bảo mật theo UserID

-- Tính năng 3: Update quantity (Đổi từ 1 lên 5 lốc)
UPDATE CART_ITEMS 
SET Quantity = 5 
WHERE UserID = 1 AND ProductID = 101; -- Chặn đúng người, đúng món

-- Tính năng 4: Remove item (Xóa món khỏi giỏ)
DELETE FROM CART_ITEMS 
WHERE UserID = 1 AND ProductID = 101;


-- BƯỚC 3: KIỂM TRA DỮ LIỆU SAU CÙNG
SELECT * FROM CART_ITEMS;

/* KẾT LUẬN: 
   Hệ thống đã vận hành trơn tru vòng đời giỏ hàng, đồng thời ngăn chặn được 
   các lỗi logic về số lượng âm và trùng lặp sản phẩm thông qua việc kết hợp 
   ràng buộc UNIQUE và logic DML thông minh.
*/