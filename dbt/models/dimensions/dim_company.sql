select * from (values
 ('CTC-001','GreenLeaf Landscaping','Home Services',120.00),
 ('CTC-002','BrightPath Education','Education',85.00),
 ('CTC-003','QuickFix Auto Repair','Automotive',210.00),
 ('CTC-004','Summit Dental Group','Healthcare',165.00)
) as t(company_id, company_name, industry, benchmark_avg_revenue_per_user)
