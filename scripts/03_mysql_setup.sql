-- =============================================================================
-- Script: 03_mysql_setup.sql
-- Purpose: Create database schema for Austin AV Safety project
-- Author: Abdul Zarbi
-- =============================================================================

CREATE DATABASE IF NOT EXISTS austin_av_safety;
USE austin_av_safety;

CREATE TABLE IF NOT EXISTS av_companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    parent_company VARCHAR(100),
    phase VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS nhtsa_incidents (
    id INT AUTO_INCREMENT PRIMARY KEY,
    report_id VARCHAR(50),
    company VARCHAR(100),
    report_type VARCHAR(50),
    report_date DATE,
    incident_year INT,
    city VARCHAR(100),
    state VARCHAR(5),
    is_austin BOOLEAN DEFAULT FALSE,
    make VARCHAR(50),
    model VARCHAR(100),
    narrative TEXT,
    INDEX idx_company (company),
    INDEX idx_city (city),
    INDEX idx_state (stte)
);

INSERT INTO av_companies (company_name, parent_company, phase) VALUES
('Waymo', 'Alphabet', 'Deployed'),
('Cruise/GM', 'GM', 'Ceased'),
('Tesla', 'Tesla Inc.', 'Deployed'),
('Avride', 'Avride Inc.', 'Testing'),
('VW ADMT', 'Volkswagen', 'Testing'),
('Argo AI', 'Ford/VW', 'Shutdown'),
('Ford', 'Ford', 'Testing'),
('Mobileye', 'Intel', 'Testing'),
('Transdev', 'Transdev', 'Testing');
