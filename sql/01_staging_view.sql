-- Run once in Care_Database before the bronze pipeline.
-- Renames columns so they have no spaces (Parquet can't take spaces in column names)
-- and adds updated_at, the change-tracking column the pipeline uses as its watermark.
CREATE VIEW staging.care_logs AS
SELECT
    id,
    Home             AS home,
    [Home ID]        AS home_id,
    Resident         AS resident,
    [Resident ID]    AS resident_id,
    Category         AS category,
    Item             AS item,
    Title            AS title,
    Description      AS description,
    Deleted          AS deleted,
    [Time logged]    AS time_logged,
    [Logged by]      AS logged_by,
    [Witnessed by]   AS witnessed_by,
    [Edited by]      AS edited_by,
    [Edited at]      AS edited_at,
    [Amount 1]       AS amount_1,
    [Amount 2]       AS amount_2,
    [Amount one key] AS amount_one_key,
    [Amount two key] AS amount_two_key,
    Bookmark         AS bookmark,
    COALESCE([Edited at], [Time logged]) AS updated_at
FROM staging.care_logs_raw;
