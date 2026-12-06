/* =====================================================================
   SSMS LAB: Brinson performance attribution
   ---------------------------------------------------------------------
   THE PROJECT
   A tested Python and SQL implementation of Brinson attribution: allocation, selection and interaction by
   sector, plus the Brinson-Fachler variant. It reproduces Wikipedia's worked example before running on
   any portfolio.
   WHY IT MATTERS FOR THE JOB
   Performance and reporting teams explain where a fund's return came from, every month, for clients,
   GIPS composites and portfolio managers.
   DATA
   Test case: worked example on Wikipedia, "Performance attribution". Practice table: made-up teaching data.
   HOW TO USE THIS LAB
   1. Open SSMS and connect to your SQL Server (e.g. localhost\SQLEXPRESS).
   2. Run PART A once (select it, press F5).
   3. Try each question in PART B yourself, then compare with PART C.
   4. Practise the three interview questions in PART D out loud.
   ===================================================================== */
IF DB_ID('PortfolioLab') IS NULL CREATE DATABASE PortfolioLab;
GO
USE PortfolioLab;
GO
/* ---------------------------------------------------------------------
   Brinson-Hood-Beebower (per sector i)
   Allocation  = (wp - wb) x rb        over- or underweighting the sector
   Selection   = wb x (rp - rb)        picking better stocks within the sector
   Interaction = (wp - wb) x (rp - rb) the combination of both
   The three effects add up exactly to portfolio return minus benchmark return: that is the check.
   --------------------------------------------------------------------- */

/* =========================== PART A  Set up =========================== */
DROP TABLE IF EXISTS dbo.attribution_input;
CREATE TABLE dbo.attribution_input (
    case_name NVARCHAR(30) NOT NULL,
    sector    NVARCHAR(30) NOT NULL,
    wp DECIMAL(9,6) NOT NULL,  -- portfolio weight
    wb DECIMAL(9,6) NOT NULL,  -- benchmark weight
    rp DECIMAL(9,6) NOT NULL,  -- portfolio return in sector
    rb DECIMAL(9,6) NOT NULL,  -- benchmark return in sector
    PRIMARY KEY (case_name, sector)
);
-- Test case (Wikipedia): allocation 0.60%, selection 1.40%, interaction 0.40%, total 2.40%
INSERT INTO dbo.attribution_input VALUES (N'wiki_test', N'Equities', 0.90, 0.70, 0.05, 0.03);
-- TEACHING DATA (made up for practice, not a real fund)
INSERT INTO dbo.attribution_input VALUES
 (N'practice', N'Banks',      0.30, 0.20,  0.040,  0.030),
 (N'practice', N'Energy',     0.10, 0.20, -0.020,  0.010),
 (N'practice', N'Healthcare', 0.25, 0.25,  0.050,  0.030),
 (N'practice', N'Tech',       0.35, 0.35,  0.010,  0.020);
GO

/* =========================== PART B  Questions =========================== */
-- Q1  Compute wiki_test and confirm 0.006, 0.014 and 0.004 (this is the unit test).
-- Q2  practice: the three effects for each sector.
-- Q3  practice: show the effects sum to portfolio return minus benchmark return.
-- Q4  practice: did active return come mainly from allocation or selection? Best and worst sector? One sentence.
-- Q5  (Advanced) Brinson-Fachler: allocation = (wp - wb) x (rb - Rb_total). What changes, and does the total change?

/* =========================== PART C  Answers =========================== */
-- A1 / A2
SELECT case_name, sector,
       (wp - wb) * rb        AS allocation,
       wb * (rp - rb)        AS selection,
       (wp - wb) * (rp - rb) AS interaction
FROM dbo.attribution_input ORDER BY case_name, sector;

-- A3
SELECT case_name,
       SUM((wp - wb) * rb + wb * (rp - rb) + (wp - wb) * (rp - rb)) AS sum_of_effects,
       SUM(wp * rp) - SUM(wb * rb)                                  AS active_return
FROM dbo.attribution_input GROUP BY case_name;

-- A4  Active return +0.35%: allocation +0.20% (mainly the Banks overweight), selection -0.25%, interaction +0.40%.
--     Best selection: Healthcare +0.50%; worst: Energy -0.60%.
--     "Active return was +0.35%. Allocation added 0.20%, mainly from overweighting Banks, but stock selection
--      cost 0.25% overall: strong picks in Healthcare were outweighed by Energy and Tech."

-- A5
WITH tot AS (SELECT case_name, SUM(wb * rb) AS rb_total FROM dbo.attribution_input GROUP BY case_name)
SELECT a.case_name, a.sector,
       (a.wp - a.wb) * (a.rb - t.rb_total) AS allocation_bf,
       a.wb * (a.rp - a.rb)                AS selection,
       (a.wp - a.wb) * (a.rp - a.rb)       AS interaction
FROM dbo.attribution_input a JOIN tot t ON t.case_name = a.case_name
ORDER BY a.case_name, a.sector;
-- Active weights sum to zero, so the sum of (wp - wb) x Rb_total is 0: sector allocation effects change, the total does not.

/* =========================== PART D  Interview practice ===========================
   Q1. Explain allocation and selection in plain English.
   Model answer: Allocation asks whether you put more money in the right sectors: overweighting a sector that did well adds value. Selection asks whether, inside each sector, your holdings beat that sector's benchmark.

   Q2. What is the difference between Brinson-Hood-Beebower and Brinson-Fachler?
   Model answer: Fachler measures allocation against the total benchmark return, so overweighting a sector that rose, but less than the market, counts as negative. Sector allocation effects change, but the totals are the same, because active weights sum to zero.

   Q3. How do you know your attribution code is right?
   Model answer: It reproduces a published worked example exactly, and the three effects always add up to the active return. Both are automated tests that run before the code touches a real portfolio.

   ================================================================================== */
