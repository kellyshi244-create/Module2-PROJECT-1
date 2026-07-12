#SQL PROJECT
#CREATING THE DATABASE AND ITS TABLES
-- Create the database
CREATE DATABASE HumanitarianProgramDB;
USE HumanitarianProgramDB;

#Jurisdiction_hierachy table
CREATE TABLE jurisdiction_hierachy (
		id INTEGER PRIMARY KEY AUTO_INCREMENT,
        name VARCHAR(30) UNIQUE NOT NULL,
		level VARCHAR(20) NOT NULL CHECK (level in ('County', 'Sub-county', 'Village')),
        parent VARCHAR(30) NULL, 
        FOREIGN KEY (parent)
        REFERENCES jurisdiction_hierachy(name)
        ON DELETE CASCADE);
#Village locations table
CREATE TABLE village_locations (
		village_id INTEGER PRIMARY KEY AUTO_INCREMENT,
        village VARCHAR(30) NOT NULL,
        total_population INTEGER NOT NULL CHECK(total_population>=0),
        FOREIGN KEY(village) REFERENCES jurisdiction_hierachy(name) 
        ON DELETE CASCADE);
#Beneficiary partner table
CREATE TABLE beneficiary_partner_data (
		partner_id INTEGER PRIMARY KEY AUTO_INCREMENT,
        partner VARCHAR(30) NOT NULL,
        village VARCHAR(30) NOT NULL,
        beneficiaries INTEGER NOT NULL CHECK (beneficiaries>=0),
        beneficiary_type VARCHAR(30) NOT NULL CHECK(beneficiary_type IN ('Individuals', 'Households')),
        FOREIGN KEY(village) 
        REFERENCES village_locations(village)
        ON DELETE CASCADE
        );    

INSERT INTO jurisdiction_hierachy (id, name, level, parent)
VALUES
(1, 'Nairobi', 'County', NULL),
(2, 'Kiambu', 'County', NULL),
(3, 'Mombasa', 'County', NULL),
(4, 'Westlands', 'Sub-County', 'Nairobi'),
(5, 'Kasarani', 'Sub-County', 'Nairobi'),
(6, 'Lari', 'Sub-County', 'Kiambu'),
(7, 'Gatundu South', 'Sub-County', 'Kiambu'),
(8, 'Kisauni', 'Sub-County', 'Mombasa'),
(9, 'Likoni', 'Sub-County', 'Mombasa'),
(10, 'Parklands', 'Village', 'Westlands'),
(11, 'Kangemi', 'Village', 'Westlands'),
(12, 'Roysambu', 'Village', 'Kasarani'),
(13, 'Githurai', 'Village', 'Kasarani'),
(14, 'Kiamwangi', 'Village', 'Lari'),
(15, 'Lari Town', 'Village', 'Lari'),
(16, 'Kamwangi', 'Village', 'Gatundu South'),
(17, 'Kisauni Town', 'Village', 'Kisauni'),
(18, 'Mtopanga', 'Village', 'Kisauni'),
(19, 'Likoni Town', 'Village', 'Likoni'),
(20, 'Shika Adabu', 'Village', 'Likoni');

INSERT INTO village_locations (village_id, village, total_population)
VALUES
(1, 'Parklands', 15000),
(2, 'Kangemi', 18000),
(3, 'Roysambu', 13000),
(4, 'Githurai', 12500),
(5, 'Kiamwangi', 12800),
(6, 'Lari Town', 9485),
(7, 'Kamwangi', 5212),
(8, 'Kisauni Town', 20500),
(9, 'Mtopanga', 15500),
(10, 'Likoni Town', 12000),
(11, 'Shika Adabu', 9000);

INSERT INTO beneficiary_partner_data (partner_id, partner, village, beneficiaries, beneficiary_type)
VALUES
(1, 'IRC', 'Parklands', 1450, 'Individuals'),
(2, 'NRC', 'Parklands', 50, 'Households'),
(3, 'SCI', 'Kangemi', 1123, 'Individuals'),
(4, 'IMC', 'Kangemi', 1245, 'Individuals'),
(5, 'CESVI', 'Roysambu', 5200, 'Individuals'),
(6, 'IMC', 'Githurai', 70, 'Households'),
(7, 'IRC', 'Githurai', 2100, 'Individuals'),
(8, 'SCI', 'Kiamwangi', 1800, 'Individuals'),
(9, 'IMC', 'Lari Town', 1340, 'Individuals'),
(10, 'CESVI', 'Kamwangi',55, 'Households'),
(11, 'IRC', 'Kisauni Town', 4500, 'Individuals'),
(12, 'SCI', 'Kisauni Town', 1670, 'Individuals'),
(13, 'IMC', 'Mtopanga', 1340, 'Individuals'),
(14, 'CESVI', 'Likoni Town', 4090, 'Individuals'),
(15, 'IRC', 'Shika Adabu', 2930, 'Individuals'),
(16, 'SCI', 'Shika Adabu', 5200, 'Individuals');
SELECT * FROM beneficiary_partner_data;
SELECT * FROM jurisdiction_hierachy;
SELECT * FROM village_locations;
#-------------------------------------------------------------------------------------------------
#---QUESTIONS
#-------------------------------------------------------------------------------------------------
#QUESTION 1: Aggregate Functions, GROUP BY & CASE WHEN
#A)Total beneficiaries per partner (Households → Individuals)
SELECT partner,
    SUM(
        CASE
            WHEN beneficiary_type = 'Households'
            THEN beneficiaries * 6
            ELSE beneficiaries
        END
    ) AS total_beneficiaries_per_partner
FROM beneficiary_partner_data
GROUP BY partner;
#B)Number of villages served per partner
SELECT partner, 
COUNT(DISTINCT village) AS villages_per_partner
FROM beneficiary_partner_data
GROUP BY partner;
#C)Average beneficiaries per village
SELECT village,
	AVG(
        CASE
            WHEN beneficiary_type='Households'
            THEN beneficiaries*6
            ELSE beneficiaries
        END
    ) AS average_beneficiaries_per_village
FROM beneficiary_partner_data
GROUP BY village;
#D)Partners serving more than 5000 beneficiaries
SELECT partner,
    SUM(
        CASE
            WHEN beneficiary_type='Households' THEN beneficiaries*6
            ELSE beneficiaries
        END
    ) AS total_beneficiaries
FROM beneficiary_partner_data
GROUP BY partner
HAVING total_beneficiaries > 5000;
#E)Villages with multiple partners
SELECT village,
    COUNT(DISTINCT partner) AS partners
FROM beneficiary_partner_data
GROUP BY village
HAVING COUNT(DISTINCT partner) > 1;
#----------------------------------------------------------------------------------------------------------------------


#QUESTION 2:Joins & Combined Queries
#A)Join beneficiary_partner_data and village_locations to 
#calculate coverage per village (beneficiaries / total_population).
SELECT vl.village, vl.total_population,
	SUM(
        CASE
            WHEN bpd.beneficiary_type='Households'
            THEN bpd.beneficiaries*6
            ELSE bpd.beneficiaries
        END
    ) AS beneficiaries,

    ROUND(
        SUM(
            CASE
                WHEN bpd.beneficiary_type='Households'
                THEN bpd.beneficiaries*6
                ELSE bpd.beneficiaries
            END
        ) / vl.total_population *100,
        2
    ) AS coverage_percentage

FROM village_locations vl
JOIN beneficiary_partner_data bpd
ON vl.village=bpd.village
GROUP BY vl.village, vl.total_population;
#B)Create a combined query showing all villages and partners serving them, 
#including villages with no partners using UNION.
#Concepts: INNER JOIN, LEFT JOIN, UNION
SELECT vl.village, bpd.partner
FROM village_locations vl
LEFT JOIN beneficiary_partner_data bpd
ON vl.village=bpd.village

UNION

SELECT village, partner
FROM beneficiary_partner_data;
#-----------------------------------------------------------------------------------------------------------------------------------


#QUESTION3. Nested Queries
#A)Find villages where coverage is above the average village coverage.
SELECT * FROM (
				SELECT vl.village,
				SUM(
					CASE
					WHEN beneficiary_type='Households' THEN beneficiaries*6
					ELSE beneficiaries
				END
					) / vl.total_population AS coverage
	FROM village_locations vl
    JOIN beneficiary_partner_data bpd
    ON vl.village=bpd.village
	GROUP BY vl.village, vl.total_population
) coverage_table

WHERE coverage > (
					SELECT AVG(coverage)
					FROM (
							SELECT SUM(
										CASE
											WHEN beneficiary_type='Households' THEN beneficiaries*6
										ELSE beneficiaries
										END
						)/vl.total_population AS coverage
		FROM village_locations vl
        JOIN beneficiary_partner_data bpd
        ON vl.village=bpd.village
		GROUP BY vl.village, vl.total_population
    ) avg_table
);
#B)Partners above average beneficiaries
SELECT partner,total_beneficiaries
FROM (
		SELECT partner,
		SUM(
            CASE
                WHEN beneficiary_type='Households'
                THEN beneficiaries*6
                ELSE beneficiaries
            END
			) AS total_beneficiaries

    FROM beneficiary_partner_data
	GROUP BY partner
) partner_totals

WHERE total_beneficiaries > (
								SELECT AVG(total_beneficiaries)
								FROM(
									SELECT
									SUM(
										CASE
											WHEN beneficiary_type='Households' THEN beneficiaries*6
										ELSE beneficiaries
										END
										) AS total_beneficiaries

FROM beneficiary_partner_data
GROUP BY partner
) avg_partner
);

#-----------------------------------------------------------------------------------------------------------------------------
USE humanitarianprogramdb;
#QUESTION 4. CTEs
#A) Create a district-level summary showing total beneficiaries, total population, coverage using a CTE.
WITH DistrictSummary AS (
						SELECT jh.parent AS county, jh.name AS sub_county,
						SUM(
							CASE
								WHEN bpd.beneficiary_type='Households' THEN bpd.beneficiaries*6
							ELSE bpd.beneficiaries
							END
) total_beneficiaries,
SUM(vl.total_population) total_population
FROM jurisdiction_hierachy jh
JOIN jurisdiction_hierachy village
ON village.parent=jh.name
JOIN village_locations vl
ON village.name=vl.village
LEFT JOIN beneficiary_partner_data bpd
ON vl.village=bpd.village
WHERE jh.level='Sub-County'
GROUP BY jh.parent, jh.name
)
SELECT *,
ROUND(total_beneficiaries/total_population*100,2) coverage
FROM DistrictSummary;
#B)Rank districts by coverage using a window function inside a CTE.
#-------------------------------------------------------------------------------------------------------------------------


#QUESTION 5. Window Functions
#A)Rank partners based on total beneficiaries (RANK() OVER).
SELECT partner,
				SUM(
					CASE
						WHEN beneficiary_type='Households' THEN beneficiaries*6
					ELSE beneficiaries
					END
) total_beneficiaries,
RANK() OVER(ORDER BY SUM(
						CASE
							WHEN beneficiary_type='Households' THEN beneficiaries*6
						ELSE beneficiaries
						END) DESC
) partner_rank
FROM beneficiary_partner_data
GROUP BY partner;
#B)Rank districts within each region based on beneficiaries served (PARTITION BY).
WITH DistrictSummary AS (
							SELECT jh.parent county, jh.name sub_county,
							SUM(
								CASE
								WHEN beneficiary_type='Households' THEN beneficiaries*6
								ELSE beneficiaries
								END) beneficiaries
FROM jurisdiction_hierachy jh
JOIN jurisdiction_hierachy village
ON village.parent=jh.name
LEFT JOIN beneficiary_partner_data bpd
ON village.name=bpd.village
WHERE jh.level='Sub-County'
GROUP BY jh.parent, jh.name
)
SELECT county, sub_county, beneficiaries,
RANK() OVER(PARTITION BY county ORDER BY beneficiaries DESC) district_rank
FROM DistrictSummary;
#C)Top Performing Partner per Sub-County
WITH PartnerDistrict AS (
							SELECT jh.parent county, village.parent sub_county, partner,
							SUM(
								CASE
									WHEN beneficiary_type='Households' THEN beneficiaries*6
								ELSE beneficiaries
								END) total_beneficiaries
FROM beneficiary_partner_data bpd
JOIN jurisdiction_hierachy village
ON bpd.village=village.name
JOIN jurisdiction_hierachy jh
ON village.parent=jh.name
GROUP BY jh.parent, village.parent, partner
)
SELECT * FROM (
				SELECT *,
				ROW_NUMBER() OVER(PARTITION BY sub_county ORDER BY total_beneficiaries DESC) rn
                FROM PartnerDistrict
)x
WHERE rn=1;
#----------------------------------------------------------------------------------------------------------------------------------


#QUESTION 6. Views
#A)Create view district_summary with district-level beneficiaries, population, coverage, number of partners.
CREATE VIEW district_summary AS
							SELECT county.name AS county, subcounty.name AS sub_county,
                            SUM(
								CASE
									WHEN bpd.beneficiary_type='Households' THEN bpd.beneficiaries*6
								ELSE bpd.beneficiaries
								END) AS total_beneficiaries,
SUM(vl.total_population) AS total_population,
ROUND(SUM(
			CASE
				WHEN bpd.beneficiary_type='Households' THEN bpd.beneficiaries*6
				ELSE bpd.beneficiaries
				END)/SUM(vl.total_population)*100,2) AS coverage,
COUNT(DISTINCT bpd.partner) AS number_of_partners
FROM jurisdiction_hierachy county
JOIN jurisdiction_hierachy subcounty
ON subcounty.parent=county.name
JOIN jurisdiction_hierachy village
ON village.parent=subcounty.name
JOIN village_locations vl
ON village.name=vl.village
LEFT JOIN beneficiary_partner_data bpd
ON vl.village=bpd.village
WHERE county.level='County'
GROUP BY county.name, subcounty.name;

SELECT * FROM district_summary;
#B)Create view partner_summary with partner name, villages served, districts reached, total beneficiaries.
CREATE VIEW partner_summary AS
								SELECT bpd.partner,
								COUNT(DISTINCT bpd.village) AS villages_served,
								COUNT(DISTINCT village.parent) AS districts_reached,
								SUM(
									CASE
										WHEN beneficiary_type='Households' THEN beneficiaries*6
									ELSE beneficiaries
									END) AS total_beneficiaries
FROM beneficiary_partner_data bpd
JOIN jurisdiction_hierachy village
ON bpd.village=village.name
GROUP BY partner;

SELECT * FROM partner_summary;
#--------------------------------------------------------------------------------------------------------------------------------

#QUESTION7: TRIGGERS
#A)Trigger on beneficiary_partner_data to log a message when a new record is inserted
CREATE TABLE beneficiary_logs(
								log_id INT AUTO_INCREMENT PRIMARY KEY,
								partner VARCHAR(30),
								village VARCHAR(30),
								action_time DATETIME,
								message VARCHAR(100)
);
#B) Trigger to Prevent Negative Beneficiaries
DELIMITER $$
CREATE TRIGGER trg_check_beneficiaries
BEFORE INSERT
ON beneficiary_partner_data
FOR EACH ROW
			BEGIN
			IF NEW.beneficiaries < 0 THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT='Beneficiaries cannot be negative';
			END IF;
END$$
DELIMITER ;
#Test
INSERT INTO beneficiary_partner_data
(partner,village,beneficiaries,beneficiary_type)
VALUES
('IRC','Parklands',-20,'Individuals');
#----------------------------------------------------------------------------------------------------------------------------

#QUESTION8. Stored Procedures
#A) GetPartnerReport(partner_name) → returns villages served, districts served, total beneficiaries, partner ranking.
DELIMITER $$
CREATE PROCEDURE GetPartnerReport(
	IN partner_name VARCHAR(30))
BEGIN
	WITH PartnerTotals AS (SELECT partner,
							SUM(
								CASE
									WHEN beneficiary_type='Households' THEN beneficiaries*6
									ELSE beneficiaries
									END) total_beneficiaries
	FROM beneficiary_partner_data
	GROUP BY partner
)
	SELECT ps.partner, ps.villages_served, ps.districts_reached, ps.total_beneficiaries,
	RANK() OVER(ORDER BY ps.total_beneficiaries DESC)AS partner_rank
	FROM partner_summary ps
	WHERE ps.partner=partner_name;
END$$
DELIMITER ;

#Test
CALL GetPartnerReport('IRC');
#B) GetDistrictImpact(district_name) → returns region, district population, total beneficiaries, 
#coverage rate, number of partners
DELIMITER $$
CREATE PROCEDURE GetDistrictImpact
	(IN district_name VARCHAR(30))
BEGIN
		SELECT *
		FROM district_summary
		WHERE sub_county=district_name;
END$$
DELIMITER ;
CALL GetDistrictImpact('Westlands');


#----------------------------------------------------------------------------------
#QUESTION9. Bonus Challenge
#A)Partners Operating in More Than 3 Villages
SELECT partner,
COUNT(DISTINCT village) AS villages
FROM beneficiary_partner_data
GROUP BY partner
HAVING COUNT(DISTINCT village)>3;
#B)Districts (Sub-Counties) with More Than 10,000 Beneficiaries
SELECT village.parent AS sub_county,
		SUM(
			CASE
				WHEN beneficiary_type='Households' THEN beneficiaries*6
				ELSE beneficiaries
				END) total_beneficiaries
FROM beneficiary_partner_data bpd
JOIN jurisdiction_hierachy village
ON bpd.village=village.name
GROUP BY village.parent
HAVING total_beneficiaries>10000;
#C)Partner Dominating Each District (Highest Beneficiaries)
WITH DistrictPartnerTotals AS(
	SELECT village.parent AS sub_county, partner,
	SUM(
		CASE
			WHEN beneficiary_type='Households' THEN beneficiaries*6
		ELSE beneficiaries
		END) total_beneficiaries
FROM beneficiary_partner_data bpd
JOIN jurisdiction_hierachy village
ON bpd.village=village.name
GROUP BY village.parent, partner
)
SELECT sub_county, partner, total_beneficiaries
FROM (
		SELECT *,
		ROW_NUMBER() OVER(PARTITION BY sub_county ORDER BY total_beneficiaries DESC) AS rn
		FROM DistrictPartnerTotals
)x
WHERE rn=1;










