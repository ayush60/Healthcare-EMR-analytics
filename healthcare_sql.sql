use healthcare;
select * from lab_test;
desc lab_test;
Alter table lab_test rename column ï»¿Lab_Result_ID to Result_ID;
update lab_test set numeric_result_value ='0' where trim(numeric_result_value)=" ";
Alter table lab_test modify column Numeric_Result_value decimal(10,2);
select * from insurance_claims;
alter table insurance_claims rename column ï»¿Claim_ID to Claim_ID;
desc insurance_claims;
select * from department;
alter table department rename column ï»¿Department_ID to Department_ID;
select * from visit;
alter table visit rename column ï»¿Visit_ID to Visit_ID;
select * from department;
select * from doctor;
alter table doctor rename column ï»¿Doctor_ID to Doctor_ID;

SET GLOBAL local_infile = 1;
select * from patient;
select * from treatment;
alter table treatment rename column ï»¿Treatment_ID to Treatment_ID;

select * from billing;
alter table billing rename column ï»¿Bill_ID to Bill_ID;

select * from insurance_policy;

alter table insurance_policy rename column ï»¿Policy_Number to Policy_Number;

SET SQL_SAFE_UPDATES = 1;

UPDATE lab_test SET Numeric_Result_Value = NULL WHERE Numeric_Result_Value = 0;

-- 1. Total Patients
select * from patient;
select count(patient_id) "Total Patient" from patient;

-- 2. Chronic Patient Rate (%) 
select round((sum(Patient_Status = 'Chronic')/count(patient_status))*100,2) 'Chronic Patient Rate %' from patient ;

-- 3. New Patient Registrations by month 
select date_format(STR_TO_DATE(Registration_Date, '%d-%m-%Y'), '%Y-%m') Reg_Month , count(distinct(patient_id)) from patient 
group by reg_Month  order by reg_month;

-- 4. Total Visits
select * from visit;
select count(distinct(visit_id)) 'Total Visits' from visit;

-- 5. Visits by Type  
select visit_type , count(visit_id) 'Visiter' from visit group by visit_type order by visiter desc;

-- 6. Visit Completion Rate (%)
select round((sum(visit_status='Completed')/count(Visit_status))*100,2) 'Visit Completion Rate (%)' from visit;

-- 7. Monthly Visit Trend  
SELECT visit_month, COUNT(Visit_ID) AS visits
FROM (
  SELECT Visit_ID,
         DATE_FORMAT(STR_TO_DATE(Visit_Date,'%d-%m-%Y'), '%Y-%m') AS visit_month
  FROM visit
) t
GROUP BY visit_month
ORDER BY visit_month;

-- 8. Top Diagnosis  -> Migraine (2,039)
SELECT Diagnosis AS top_diagnosis, COUNT(*) AS visits
FROM visit
GROUP BY Diagnosis
ORDER BY visits DESC
LIMIT 1;

-- 9. Treatment Success Rate (%)  -> 33.01
SELECT ROUND(SUM(Outcome = 'Successful') / COUNT(*) * 100, 2) AS 'Treatment success rate %'
FROM treatment;

-- 10. Total Revenue Billed ($)  -> 25,405,894.69
SELECT ROUND(SUM(Amount_Billed_Dollar), 2) AS total_revenue_billed
FROM billing;

-- 11. Payment Collection Rate (%)  -> 42.98
SELECT ROUND(SUM(Patient_Paid_Dollar) / SUM(Amount_Billed_Dollar) * 100, 2) AS payment_collection_rate_pct
FROM billing;

-- 12. Claim Denial Rate (%)  -> 9.24
SELECT ROUND(SUM(Claim_Status = 'Denied') / COUNT(Claim_ID) * 100, 2) AS claim_denial_rate_pct
FROM insurance_claims;



