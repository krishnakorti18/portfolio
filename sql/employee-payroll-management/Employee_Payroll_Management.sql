/*
Employee & Payroll Management System
SQL Server / SSMS
Schema for 11 related tables.
*/

CREATE DATABASE EmployeePayrollDB;
GO

USE EmployeePayrollDB;
GO

CREATE TABLE Departments (
    department_id     INT IDENTITY(1,1) PRIMARY KEY,
    department_name   VARCHAR(100) NOT NULL UNIQUE,
    location          VARCHAR(100) NOT NULL,
    created_date      DATE NOT NULL
);

CREATE TABLE JobRoles (
    job_role_id       INT IDENTITY(1,1) PRIMARY KEY,
    job_title         VARCHAR(100) NOT NULL,
    department_id     INT NOT NULL,
    min_salary        DECIMAL(12,2) NOT NULL,
    max_salary        DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_jobroles_dept FOREIGN KEY (department_id) REFERENCES Departments(department_id),
    CONSTRAINT chk_jobroles_salary_range CHECK (max_salary >= min_salary)
);

CREATE TABLE Employees (
    employee_id       INT IDENTITY(1,1) PRIMARY KEY,
    first_name        VARCHAR(50) NOT NULL,
    last_name         VARCHAR(50) NOT NULL,
    gender            CHAR(1) NOT NULL,
    date_of_birth     DATE NOT NULL,
    email             VARCHAR(150) NOT NULL UNIQUE,
    phone             VARCHAR(20) NOT NULL,
    hire_date         DATE NOT NULL,
    department_id     INT NOT NULL,
    job_role_id       INT NOT NULL,
    manager_id        INT NULL,
    employment_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_emp_dept FOREIGN KEY (department_id) REFERENCES Departments(department_id),
    CONSTRAINT fk_emp_role FOREIGN KEY (job_role_id) REFERENCES JobRoles(job_role_id),
    CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES Employees(employee_id),
    CONSTRAINT chk_emp_gender CHECK (gender IN ('M','F','O')),
    CONSTRAINT chk_emp_status CHECK (employment_status IN ('Active','Resigned','Terminated')),
    CONSTRAINT chk_emp_dob CHECK (date_of_birth < hire_date)
);

CREATE TABLE Salaries (
    salary_id          INT IDENTITY(1,1) PRIMARY KEY,
    employee_id        INT NOT NULL,
    basic_salary       DECIMAL(12,2) NOT NULL,
    hra                DECIMAL(12,2) NOT NULL DEFAULT 0,
    da                 DECIMAL(12,2) NOT NULL DEFAULT 0,
    special_allowance  DECIMAL(12,2) NOT NULL DEFAULT 0,
    effective_date     DATE NOT NULL,
    CONSTRAINT fk_salary_emp FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT chk_salary_positive CHECK (basic_salary > 0),
    CONSTRAINT uq_salary_emp_date UNIQUE (employee_id, effective_date)
);

CREATE TABLE LeaveTypes (
    leave_type_id      INT IDENTITY(1,1) PRIMARY KEY,
    leave_type_name    VARCHAR(50) NOT NULL UNIQUE,
    max_days_allowed   INT NOT NULL
);

CREATE TABLE LeaveRequests (
    leave_request_id   INT IDENTITY(1,1) PRIMARY KEY,
    employee_id        INT NOT NULL,
    leave_type_id      INT NOT NULL,
    start_date         DATE NOT NULL,
    end_date           DATE NOT NULL,
    days_requested     INT NOT NULL,
    status             VARCHAR(20) NOT NULL DEFAULT 'Pending',
    approved_by        INT NULL,
    request_date       DATE NOT NULL,
    CONSTRAINT fk_leave_emp FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT fk_leave_type FOREIGN KEY (leave_type_id) REFERENCES LeaveTypes(leave_type_id),
    CONSTRAINT fk_leave_approver FOREIGN KEY (approved_by) REFERENCES Employees(employee_id),
    CONSTRAINT chk_leave_status CHECK (status IN ('Pending','Approved','Rejected')),
    CONSTRAINT chk_leave_dates CHECK (end_date >= start_date)
);

CREATE TABLE Attendance (
    attendance_id      INT IDENTITY(1,1) PRIMARY KEY,
    employee_id        INT NOT NULL,
    attendance_date    DATE NOT NULL,
    check_in_time      TIME NULL,
    check_out_time     TIME NULL,
    status             VARCHAR(20) NOT NULL,
    hours_worked       DECIMAL(4,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_att_emp FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT chk_att_status CHECK (status IN ('Present','Absent','Half-Day','On Leave','WFH')),
    CONSTRAINT uq_att_emp_date UNIQUE (employee_id, attendance_date)
);

CREATE TABLE PerformanceReviews (
    review_id           INT IDENTITY(1,1) PRIMARY KEY,
    employee_id         INT NOT NULL,
    reviewer_id         INT NOT NULL,
    review_period       VARCHAR(20) NOT NULL,
    rating              DECIMAL(2,1) NOT NULL,
    goals_met_percent   DECIMAL(5,2) NOT NULL,
    comments            VARCHAR(255),
    review_date         DATE NOT NULL,
    CONSTRAINT fk_perf_emp FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT fk_perf_reviewer FOREIGN KEY (reviewer_id) REFERENCES Employees(employee_id),
    CONSTRAINT chk_perf_rating CHECK (rating BETWEEN 1.0 AND 5.0)
);

CREATE TABLE Payroll (
    payroll_id          INT IDENTITY(1,1) PRIMARY KEY,
    employee_id         INT NOT NULL,
    pay_month           INT NOT NULL,
    pay_year            INT NOT NULL,
    gross_salary        DECIMAL(12,2) NOT NULL,
    total_deductions    DECIMAL(12,2) NOT NULL DEFAULT 0,
    bonus_amount        DECIMAL(12,2) NOT NULL DEFAULT 0,
    net_salary          DECIMAL(12,2) NOT NULL,
    payment_date        DATE NULL,
    payment_status      VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_payroll_emp FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT chk_payroll_month CHECK (pay_month BETWEEN 1 AND 12),
    CONSTRAINT chk_payroll_status CHECK (payment_status IN ('Paid','Pending')),
    CONSTRAINT uq_payroll_emp_period UNIQUE (employee_id, pay_month, pay_year)
);

CREATE TABLE Deductions (
    deduction_id        INT IDENTITY(1,1) PRIMARY KEY,
    payroll_id          INT NOT NULL,
    deduction_type      VARCHAR(50) NOT NULL,
    amount              DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_ded_payroll FOREIGN KEY (payroll_id) REFERENCES Payroll(payroll_id),
    CONSTRAINT chk_ded_type CHECK (deduction_type IN ('Provident Fund','Professional Tax','Income Tax','Loan Repayment','Other'))
);

CREATE TABLE Bonuses (
    bonus_id             INT IDENTITY(1,1) PRIMARY KEY,
    employee_id          INT NOT NULL,
    bonus_type           VARCHAR(50) NOT NULL,
    amount               DECIMAL(12,2) NOT NULL,
    bonus_date           DATE NOT NULL,
    CONSTRAINT fk_bonus_emp FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT chk_bonus_type CHECK (bonus_type IN ('Performance','Festival','Referral','Retention','Project Completion'))
);

CREATE INDEX idx_emp_dept       ON Employees(department_id);
CREATE INDEX idx_emp_role       ON Employees(job_role_id);
CREATE INDEX idx_att_date       ON Attendance(attendance_date);
CREATE INDEX idx_payroll_period ON Payroll(pay_year, pay_month);
CREATE INDEX idx_leave_emp      ON LeaveRequests(employee_id);
CREATE INDEX idx_perf_emp       ON PerformanceReviews(employee_id);
