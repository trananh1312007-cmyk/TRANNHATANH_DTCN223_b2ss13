USE RikkeiClinicDB;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    --  LỖI LOGIC:
    -- Trigger đang kiểm tra NEW.status
    -- nên mọi UPDATE có status = 'Completed'
    -- đều bị chặn, kể cả cập nhật hợp lệ

    IF NEW.status = 'Completed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc phep thao tac tren lich kham nay!';

    END IF;

END //

DELIMITER ;


-- appointment_id = 104 hiện đang là 'Pending'
-- Đây là cập nhật hợp lệ:
-- Pending -> Completed

--  Nhưng trigger cũ vẫn chặn

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;


-- Để kiểm tra một lịch khám trước đó đã hoàn thành hay chưa
-- phải dùng OLD.status

-- Vì:
-- OLD.status = trạng thái trước khi UPDATE
-- NEW.status = trạng thái sau khi UPDATE

-- Ta cần biết dữ liệu cũ có phải 'Completed' không
-- để khóa chỉnh sửa các lịch đã đóng sổ



DROP TRIGGER IF EXISTS PreventStatusRevert;



DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    --  FIX:
    -- Nếu trạng thái cũ đã là Completed
    -- thì cấm mọi chỉnh sửa

    IF OLD.status = 'Completed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc phep thay doi lich kham da Completed!';

    END IF;

END //

DELIMITER ;


-- Hợp lệ:
-- Pending -> Completed
UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;


-- appointment_id = 105 đang là Completed

-- Bị chặn vì lịch đã đóng sổ
UPDATE Appointments
SET status = 'Cancelled'
WHERE appointment_id = 105;


SELECT * FROM Appointments;
