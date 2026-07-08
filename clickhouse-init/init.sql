CREATE DATABASE IF NOT EXISTS broker_report;

CREATE USER IF NOT EXISTS admin
IDENTIFIED WITH plaintext_password BY 'adminpass';

GRANT ALL ON broker_report.* TO admin;