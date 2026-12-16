-- Silver tables in Care_Database: a copy of the silver tables in Care_LakeHouse.
-- Run this once. The Fabric pipeline refills these tables on every run.
-- Columns and types match the notebook, so the copy matches them by name.

CREATE TABLE silver.log_event (
    source_log_id       nvarchar(50)  NOT NULL PRIMARY KEY,
    home                nvarchar(200),
    home_id             nvarchar(50),
    resident            nvarchar(200),
    resident_id         nvarchar(50),
    category            nvarchar(200),
    item                nvarchar(200),
    title               nvarchar(400),
    description_clean   nvarchar(max),
    log_datetime        datetime2(0),
    logged_by           nvarchar(100),
    witnessed_by        nvarchar(100),
    edited_by           nvarchar(100),
    edited_at           datetime2(0),
    amount_1            nvarchar(400),
    amount_2            nvarchar(400),
    amount_one_key      nvarchar(100),
    amount_two_key      nvarchar(100),
    bookmark            bit,
    log_date            date,
    shift_type          nvarchar(10),
    week_start_date     date,
    source_file         nvarchar(100),
    transformed_at      datetime2(0)
);

CREATE TABLE silver.data_exception (
    source_file         nvarchar(100),
    row_number          int,
    source_log_id       nvarchar(50),
    failed_field        nvarchar(100),
    raw_value           nvarchar(max),
    exception_code      nvarchar(100),
    exception_detail    nvarchar(400),
    logged_at           datetime2(0)
);

CREATE TABLE silver.mood (
    source_log_id       nvarchar(50)  NOT NULL PRIMARY KEY,
    resident_id         nvarchar(50),
    log_datetime        datetime2(0),
    log_date            date,
    week_start_date     date,
    logged_by           nvarchar(100),
    shift_type          nvarchar(10),
    mood_label          nvarchar(50),
    mood_score          int,
    bookmark            bit,
    source_file         nvarchar(100),
    transformed_at      datetime2(0)
);

CREATE TABLE silver.communication (
    source_log_id       nvarchar(50)  NOT NULL PRIMARY KEY,
    resident_id         nvarchar(50),
    log_datetime        datetime2(0),
    log_date            date,
    week_start_date     date,
    logged_by           nvarchar(100),
    shift_type          nvarchar(10),
    communication_label nvarchar(50),
    communication_score int,
    description_clean   nvarchar(max),
    bookmark            bit,
    source_file         nvarchar(100),
    transformed_at      datetime2(0)
);

CREATE TABLE silver.medication (
    source_log_id       nvarchar(50)  NOT NULL PRIMARY KEY,
    resident_id         nvarchar(50),
    log_datetime        datetime2(0),
    log_date            date,
    week_start_date     date,
    logged_by           nvarchar(100),
    shift_type          nvarchar(10),
    medication_round    nvarchar(100),
    medication_status   nvarchar(100),
    description_clean   nvarchar(max),
    source_file         nvarchar(100),
    transformed_at      datetime2(0)
);

CREATE TABLE silver.appointment (
    source_log_id           nvarchar(50)  NOT NULL PRIMARY KEY,
    resident_id             nvarchar(50),
    log_datetime            datetime2(0),
    log_date                date,
    week_start_date         date,
    logged_by               nvarchar(100),
    appointment_type        nvarchar(400),
    appointment_status      nvarchar(100),
    scheduled_datetime      datetime2(0),
    scheduled_end_datetime  datetime2(0),
    supported_by_staff      bit,
    completed               bit,
    description_clean       nvarchar(max),
    source_file             nvarchar(100),
    transformed_at          datetime2(0)
);

CREATE TABLE silver.incident (
    source_log_id       nvarchar(50)  NOT NULL PRIMARY KEY,
    resident_id         nvarchar(50),
    log_datetime        datetime2(0),
    log_date            date,
    week_start_date     date,
    logged_by           nvarchar(100),
    shift_type          nvarchar(10),
    incident_type       nvarchar(100),
    incident_detail     nvarchar(400),
    witnessed_by        nvarchar(100),
    description_clean   nvarchar(max),
    bookmark            bit,
    source_file         nvarchar(100),
    transformed_at      datetime2(0)
);

CREATE TABLE silver.activity (
    source_log_id       nvarchar(50)  NOT NULL PRIMARY KEY,
    resident_id         nvarchar(50),
    log_datetime        datetime2(0),
    log_date            date,
    week_start_date     date,
    logged_by           nvarchar(100),
    activity_type       nvarchar(400),
    activity_status     nvarchar(50),
    is_housework        bit,
    staff_involved      bit,
    description_clean   nvarchar(max),
    source_file         nvarchar(100),
    transformed_at      datetime2(0)
);

CREATE TABLE silver.staff_shift (
    staff_name          nvarchar(100) NOT NULL,
    shift_date          date          NOT NULL,
    week_start_date     date,
    shift_type          nvarchar(10)  NOT NULL,
    first_log_datetime  datetime2(0),
    last_log_datetime   datetime2(0),
    log_count           int,
    source_file         nvarchar(100) NOT NULL,
    transformed_at      datetime2(0),
    PRIMARY KEY (source_file, staff_name, shift_date, shift_type)
);

CREATE TABLE silver.load_run (
    source_file         nvarchar(100),
    week_start_date     date,
    rows_received       int,
    rows_deleted        int,
    rows_duplicate      int,
    rows_rejected       int,
    rows_loaded         int,
    run_status          nvarchar(50),
    notebook_run_at     datetime2(0)
);
