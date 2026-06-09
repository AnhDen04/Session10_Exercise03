--Tạo bảng employees
CREATE TABLE employees
(
    id       BIGSERIAL PRIMARY KEY,
    name     VARCHAR(150) NOT NULL,
    position VARCHAR(100),
    salary   NUMERIC(15, 2)
);

--Tạo bảng employees_log
CREATE TABLE employees_log
(
    log_id      BIGSERIAL PRIMARY KEY,
    employee_id BIGINT,
    operation   VARCHAR(10),
    old_data    JSONB,
    new_data    JSONB,
    change_time TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

--Viết Function
CREATE OR REPLACE FUNCTION log_employee_changes()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
BEGIN
    -- Xử lý chèn log cho INSERT
    IF TG_OP = 'INSERT' THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, TG_OP, NULL, to_jsonb(NEW));
        -- Xử lý chèn log cho UPDATE
    ELSIF TG_OP = 'UPDATE' THEN
        -- Khi UPDATE, có cả dữ liệu cũ và mới
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, TG_OP, to_jsonb(OLD), to_jsonb(NEW));
        -- Xử lý chèn log cho DELETE
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (OLD.id, TG_OP, to_jsonb(OLD), NULL);
    END IF;
    RETURN NULL;
END;
$$;

--Tạo Trigger gắn với bảng employees
CREATE TRIGGER trg_log_employees
    AFTER INSERT OR UPDATE OR DELETE
    ON employees
    FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

--Thực hành: chèn, cập nhật và xóa dữ liệu nhân viên

-- Thêm mới dữ liệu (INSERT)
INSERT INTO employees (name, position, salary)
VALUES ('Nguyễn Văn A', 'Developer', 15000000);

--Cập nhật dữ liệu (UPDATE): Thăng chức và tăng lương cho nhân viên A
UPDATE employees
SET position = 'Senior Developer',
    salary   = 25000000
WHERE id = 1;

--Xóa dữ liệu (DELETE): Xóa nhân viên A khỏi công ty
DELETE
FROM employees
WHERE id = 1;

--Kiểm tra thấy toàn bộ log đều chính xác 
